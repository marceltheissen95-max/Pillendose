/*
  Pillendose v0.4 – Firmware-Entwurf (lötfreier Aufbau)
  ---------------------------------------------------------------
  Hardware (alles Standard-Module, z. B. AliExpress):
    Arduino Nano (ATmega328P, USB-C, Stiftleisten bereits gelötet)
    Nano I/O-Shield (Steckplatine, jeder Pin mit 5V/GND daneben)
    28BYJ-48 + ULN2003-Treiber           – dreht das Karussell
    DS3231 RTC-Modul (mit Knopfzelle)    – Uhrzeit, läuft auch ohne Strom weiter
    0,96" OLED SSD1306 I2C (128x64)      – Anzeige
    KY-040 Drehgeber mit Taster          – einzige Bedienung
    KY-003 Hallsensor-Modul + 6x2 mm Magnet – Nullposition (Blindfach)
    KY-006 Passiv-Summer-Modul (Signal bis zur Bestätigung)
  Alles nur gesteckt (Dupont-Kabel Buchse-Buchse), kein Löten.

  Keine App, kein WLAN, kein Bluetooth: alle Einstellungen am Gerät.

  Bibliotheken (Arduino-Bibliotheksverwalter):
    RTClib (Adafruit), U8g2 (olikraus)

  Bedienung:
    Drehen = Auswahl/Wert ändern, Drücken = OK
    Startbildschirm: Uhrzeit, nächste Einnahme, verbleibende Fächer
    Drücken im Startbildschirm -> Menü
    Bei fälliger Einnahme: Piepton (30 s, nach 15 min alle 5 min) + Anzeige, Drücken = quittieren
*/

#include <Wire.h>
#include <EEPROM.h>
#include <RTClib.h>
#include <U8x8lib.h>

// ---------------- Pins ----------------
const uint8_t PIN_ENC_A   = 2;
const uint8_t PIN_ENC_B   = 3;
const uint8_t PIN_ENC_SW  = 4;
const uint8_t PIN_HALL    = 5;   // LOW = Magnet erkannt
const uint8_t PIN_BUZZER  = 6;
const uint8_t PIN_MOT[4]  = {8, 9, 10, 11};
const uint8_t PIN_OLED_SCL = A0;
const uint8_t PIN_OLED_SDA = A1;   // DS3231 nutzt A4 (SDA) / A5 (SCL)

// ---------------- Mechanik ----------------
const uint8_t  SECTORS      = 29;     // muss zu N in pillendose.scad passen
const uint8_t  POCKETS      = SECTORS - 1;
const long     STEPS_REV    = 4076;   // Halbschritte je Umdrehung (28BYJ-48 real ~4075,8)
const uint16_t STEP_US      = 1200;   // Schrittpause, größer = langsamer/kräftiger
const uint8_t  MAX_TIMES    = 4;      // max. Einnahmen pro Tag

// ---------------- Einstellungen (EEPROM) ----------------
struct Settings {
  uint16_t magic;
  uint8_t  count;                 // Einnahmen pro Tag (1..4)
  uint16_t minutes[MAX_TIMES];    // Minuten seit Mitternacht
  int16_t  homeOffset;            // Feinjustage Nullposition [Halbschritte]
  uint8_t  pocket;                // aktuell über dem Loch stehendes Fach (0 = Blindfach)
  uint32_t lastDose;              // Unixzeit der letzten Ausgabe (Minute)
};
const uint16_t MAGIC = 0x5044;
Settings cfg;

RTC_DS3231 rtc;
// OLED an eigenen Pins (Software-I2C), damit jedes Modul sein eigenes Kabel
// am Steck-Shield hat und keine I2C-Leitung geteilt oder gelötet werden muss.
U8X8_SSD1306_128X64_NONAME_SW_I2C oled(PIN_OLED_SCL, PIN_OLED_SDA, U8X8_PIN_NONE);

long    motorPos   = 0;     // Halbschritte relativ zur Nullposition
uint8_t phase      = 0;
volatile int8_t encDelta = 0;

bool    alarmActive = false;
uint32_t alarmStart = 0;

// =====================================================================
//  Hilfsfunktionen
// =====================================================================
void saveCfg() { EEPROM.put(0, cfg); }

void loadCfg() {
  EEPROM.get(0, cfg);
  if (cfg.magic != MAGIC) {
    cfg.magic = MAGIC;
    cfg.count = 1;
    cfg.minutes[0] = 8 * 60;  cfg.minutes[1] = 13 * 60;
    cfg.minutes[2] = 18 * 60; cfg.minutes[3] = 22 * 60;
    cfg.homeOffset = 0;
    cfg.pocket = 0;
    cfg.lastDose = 0;
    saveCfg();
  }
}

void encISR() {
  static uint8_t last = 0;
  uint8_t s = (digitalRead(PIN_ENC_A) << 1) | digitalRead(PIN_ENC_B);
  static const int8_t tbl[16] = {0,-1,1,0, 1,0,0,-1, -1,0,0,1, 0,1,-1,0};
  static int8_t acc = 0;
  acc += tbl[(last << 2) | s];
  last = s;
  if (acc >= 4)  { encDelta++; acc = 0; }
  if (acc <= -4) { encDelta--; acc = 0; }
}

int8_t readEnc() {
  noInterrupts(); int8_t d = encDelta; encDelta = 0; interrupts();
  return d;
}

bool pressed() {                       // entprellter Tastendruck (Flanke)
  static bool lastState = HIGH;
  static uint32_t t = 0;
  bool s = digitalRead(PIN_ENC_SW);
  if (s != lastState && millis() - t > 40) {
    t = millis(); lastState = s;
    if (s == LOW) return true;
  }
  return false;
}

// ---------------- Motor ----------------
const uint8_t SEQ[8] = {0b1000,0b1100,0b0100,0b0110,0b0010,0b0011,0b0001,0b1001};

void coils(uint8_t m) { for (uint8_t i = 0; i < 4; i++) digitalWrite(PIN_MOT[i], (m >> i) & 1); }

void stepOnce(int8_t dir) {
  phase = (phase + (dir > 0 ? 1 : 7)) & 7;
  coils(SEQ[phase]);
  motorPos += dir;
  delayMicroseconds(STEP_US);
}

void motorOff() { coils(0); }

void moveTo(long target) {
  while (motorPos < target) stepOnce(+1);
  while (motorPos > target) stepOnce(-1);
  motorOff();
}

long pocketSteps(uint8_t p) {          // absolute Position von Fach p
  return (long)p * STEPS_REV / SECTORS;
}

// Nullposition suchen. Dreht RÜCKWÄRTS, damit nur bereits geleerte Fächer
// über das Loch laufen (erlaubter Bereich: Blindfach .. aktuelles Fach).
// Referenz ist die Magnetkante auf der Seite von Fach 1.
bool homing() {
  oled.clear(); oled.drawString(0, 3, "Referenzfahrt..");
  if (digitalRead(PIN_HALL) == LOW) {
    if (cfg.pocket == 0) {               // steht bereits am Blindfach: nicht bewegen
      motorPos = 0; motorOff(); return true;
    }
    // irgendwo zwischen Blindfach und Fach 1: vorwärts aus dem Magnetfeld
    // (dieser Weg liegt innerhalb der bereits geleerten Fächer)
    long g = 0;
    while (digitalRead(PIN_HALL) == LOW && g < STEPS_REV / SECTORS) { stepOnce(+1); g++; }
  }
  long guard = 0;
  while (digitalRead(PIN_HALL) == HIGH && guard < STEPS_REV + 200) { stepOnce(-1); guard++; }
  if (guard >= STEPS_REV + 200) { motorOff(); return false; }
  motorPos = -cfg.homeOffset;           // Magnetkante + Offset = Mitte Blindfach
  moveTo(0);
  return true;
}

// ---------------- Zeit ----------------
uint32_t minuteStamp(const DateTime &t) { return t.unixtime() / 60; }

int nextDoseIndex(const DateTime &now, uint16_t &inMin) {
  uint16_t m = now.hour() * 60 + now.minute();
  int best = -1; uint16_t bestD = 0xFFFF;
  for (uint8_t i = 0; i < cfg.count; i++) {
    uint16_t d = (cfg.minutes[i] + 1440 - m) % 1440;
    if (d == 0) d = 1440;
    if (d < bestD) { bestD = d; best = i; }
  }
  inMin = bestD;
  return best;
}

// Passiver Piezo (ca. 0,05 €), angesteuert mit 2,7 kHz (Resonanzfrequenz typischer Piezos)
void beep(uint16_t ms) { tone(PIN_BUZZER, 2700); delay(ms); noTone(PIN_BUZZER); }

// =====================================================================
//  Ausgabe
// =====================================================================
void dispense(const DateTime &now) {
  if (cfg.pocket >= POCKETS) {          // leer
    cfg.lastDose = minuteStamp(now);
    alarmActive = true; alarmStart = millis();
    return;
  }
  cfg.pocket++;
  moveTo(pocketSteps(cfg.pocket));
  // kleines Rütteln, damit festsitzende Tabletten fallen. Nur RÜCKWÄRTS
  // auslenken: vorwärts würde das nächste (volle) Fach über das Loch schieben.
  long target = motorPos;
  for (uint8_t i = 0; i < 3; i++) { moveTo(target - 30); moveTo(target); }
  cfg.lastDose = minuteStamp(now);
  saveCfg();
  alarmActive = true; alarmStart = millis();
}

// =====================================================================
//  Anzeige & Menü
// =====================================================================
void print2(uint8_t col, uint8_t row, uint8_t v) {
  char b[3] = {char('0' + v / 10), char('0' + v % 10), 0};
  oled.drawString(col, row, b);
}

void printTime(uint8_t col, uint8_t row, uint16_t minutes) {
  print2(col, row, minutes / 60); oled.drawString(col + 2, row, ":"); print2(col + 3, row, minutes % 60);
}

void homeScreen(const DateTime &now) {
  static uint32_t last = 0;
  if (millis() - last < 500) return;
  last = millis();
  oled.setFont(u8x8_font_px437wyse700b_2x2_r);
  printTime(3, 0, now.hour() * 60 + now.minute());
  oled.setFont(u8x8_font_chroma48medium8_r);
  uint16_t in; int i = nextDoseIndex(now, in);
  oled.drawString(0, 3, "Naechste: ");
  if (i >= 0) printTime(10, 3, cfg.minutes[i]);
  oled.drawString(0, 5, "Faecher:  ");
  print2(10, 5, POCKETS - cfg.pocket); oled.drawString(12, 5, "/"); print2(13, 5, POCKETS);
  if (alarmActive)
    oled.drawString(0, 7, cfg.pocket >= POCKETS ? "LEER! Befuellen " : "EINNAHME! [OK]  ");
  else
    oled.drawString(0, 7, "                ");
}

// Wert per Drehgeber einstellen (blockierend, mit Taster bestätigen)
int editValue(const char *title, int val, int minV, int maxV, int step, bool asTime) {
  oled.clear(); oled.drawString(0, 0, title);
  oled.drawString(0, 7, "Druecken = OK");
  while (true) {
    int8_t d = readEnc();
    if (d) { val += d * step; if (val < minV) val = maxV - ((minV - val) % (maxV - minV + 1)) + 1;
             if (val > maxV) val = minV; }
    oled.setFont(u8x8_font_px437wyse700b_2x2_r);
    if (asTime) printTime(3, 3, val);
    else { char b[8]; itoa(val, b, 10); oled.drawString(4, 3, "    "); oled.drawString(4, 3, b); }
    oled.setFont(u8x8_font_chroma48medium8_r);
    if (pressed()) return val;
  }
}

void showFillPlan() {
  // Fach n wird bei der n-ten Einnahme ab jetzt ausgegeben
  DateTime now = rtc.now();
  uint8_t page = 0;
  while (true) {
    oled.clear();
    oled.drawString(0, 0, "Fach -> Termin");
    DateTime t = now; uint16_t in; uint8_t p = 0;
    for (uint8_t n = 1; n <= POCKETS && p < (page + 1) * 6; n++) {
      int i = nextDoseIndex(t, in);
      t = t + TimeSpan((int32_t)in * 60);
      if (n > page * 6) {
        uint8_t row = 1 + (p - page * 6);
        print2(0, row, n);
        static const char *WD[] = {"So","Mo","Di","Mi","Do","Fr","Sa"};
        oled.drawString(3, row, WD[t.dayOfTheWeek()]);
        print2(6, row, t.day()); oled.drawString(8, row, ".");
        printTime(10, row, cfg.minutes[i]);
      }
      p++;
    }
    oled.drawString(0, 7, "Dreh=Blaett OK=x");
    while (true) {
      int8_t d = readEnc();
      if (d > 0 && page < (POCKETS - 1) / 6) { page++; break; }
      if (d < 0 && page > 0) { page--; break; }
      if (pressed()) return;
    }
  }
}

void menu() {
  const char *items[] = {"Uhrzeit stellen", "Einnahmezeiten", "Befuellen", "Fuellplan zeigen",
                         "Null justieren", "Zurueck"};
  const uint8_t n = 6;
  int8_t sel = 0;
  while (true) {
    oled.clear();
    for (uint8_t i = 0; i < n; i++) {
      oled.drawString(0, i + 1, i == sel ? ">" : " ");
      oled.drawString(2, i + 1, items[i]);
    }
    while (true) {
      int8_t d = readEnc();
      if (d) { sel = (sel + d + n) % n; break; }
      if (pressed()) goto chosen;
    }
    continue;
  chosen:
    switch (sel) {
      case 0: {
        DateTime now = rtc.now();
        int m = editValue("Uhrzeit", now.hour() * 60 + now.minute(), 0, 1439, 1, true);
        int dd = editValue("Tag", now.day(), 1, 31, 1, false);
        int mm = editValue("Monat", now.month(), 1, 12, 1, false);
        int yy = editValue("Jahr", now.year(), 2024, 2099, 1, false);
        rtc.adjust(DateTime(yy, mm, dd, m / 60, m % 60, 0));
        cfg.lastDose = minuteStamp(rtc.now());    // keine Sofort-Ausgabe nach Zeitänderung
        saveCfg();
        break;
      }
      case 1: {
        cfg.count = editValue("Anzahl pro Tag", cfg.count, 1, MAX_TIMES, 1, false);
        for (uint8_t i = 0; i < cfg.count; i++) {
          char t[17] = "Einnahme  ";
          t[9] = '1' + i;
          cfg.minutes[i] = editValue(t, cfg.minutes[i], 0, 1435, 5, true);
        }
        saveCfg();
        break;
      }
      case 2: {
        oled.clear(); oled.drawString(0, 2, "Deckel ab,");
        oled.drawString(0, 3, "Fach 1..28 nach"); oled.drawString(0, 4, "Fuellplan fuellen");
        if (!homing()) { oled.clear(); oled.drawString(0, 3, "Sensorfehler!"); delay(2000); break; }
        cfg.pocket = 0; cfg.lastDose = minuteStamp(rtc.now());
        saveCfg();
        showFillPlan();
        break;
      }
      case 3: showFillPlan(); break;
      case 4: {
        // Offset per Drehgeber einstellen, Karussell folgt live
        oled.clear(); oled.drawString(0, 0, "Blindfach mittig"); oled.drawString(0, 1, "ueber Loch drehen");
        oled.drawString(0, 7, "Druecken = OK");
        moveTo(0);
        while (!pressed()) {
          int8_t d = readEnc();
          if (d) { moveTo(motorPos + d * 4); }
        }
        cfg.homeOffset += motorPos;      // neue Mitte relativ zur Magnetkante
        motorPos = 0; motorOff();
        saveCfg();
        break;
      }
      default: oled.clear(); return;
    }
  }
}

// =====================================================================
void setup() {
  pinMode(PIN_ENC_A, INPUT_PULLUP);
  pinMode(PIN_ENC_B, INPUT_PULLUP);
  pinMode(PIN_ENC_SW, INPUT_PULLUP);
  pinMode(PIN_HALL, INPUT_PULLUP);
  pinMode(PIN_BUZZER, OUTPUT);
  for (uint8_t i = 0; i < 4; i++) pinMode(PIN_MOT[i], OUTPUT);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_A), encISR, CHANGE);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_B), encISR, CHANGE);

  oled.begin();
  oled.setFont(u8x8_font_chroma48medium8_r);
  loadCfg();

  if (!rtc.begin()) { oled.drawString(0, 3, "RTC fehlt!"); while (true) {} }
  if (rtc.lostPower()) rtc.adjust(DateTime(F(__DATE__), F(__TIME__)));

  // Nach Stromausfall: rückwärts auf Null, dann vorwärts zum gespeicherten Fach.
  // Dabei laufen nur bereits geleerte Fächer über das Loch.
  if (homing()) moveTo(pocketSteps(cfg.pocket));
  beep(60);
  oled.clear();
}

void loop() {
  DateTime now = rtc.now();
  uint32_t stamp = minuteStamp(now);
  uint16_t m = now.hour() * 60 + now.minute();

  // Fälligkeit prüfen (einmal pro Minute)
  if (stamp != cfg.lastDose) {
    for (uint8_t i = 0; i < cfg.count; i++)
      if (cfg.minutes[i] == m) { dispense(now); break; }
  }

  // Erinnerung per Piezo
  if (alarmActive) {
    // Signal, bis die Einnahme per Knopfdruck bestätigt wird:
    // erste 15 min alle 30 s, danach alle 5 min (endlos, bis bestätigt)
    static uint32_t lastBeep = 0;
    uint32_t sinceStart = millis() - alarmStart;
    uint32_t interval = sinceStart < 900000UL ? 30000UL : 300000UL;
    if (lastBeep < alarmStart || millis() - lastBeep >= interval) {
      lastBeep = millis(); beep(150); delay(100); beep(150); delay(100); beep(150);
    }
  }

  if (pressed()) {
    if (alarmActive) { alarmActive = false; oled.clear(); }
    else { menu(); }
  }
  readEnc();     // Drehungen im Startbildschirm ignorieren
  homeScreen(now);
}
