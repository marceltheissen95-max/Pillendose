/*
  Pillendose M1 – Nachrüstsatz "Erinnerung" (ohne Motor)
  ---------------------------------------------------------------
  Für die rein mechanische Pillendose M1: das Karussell wird weiterhin von Hand
  weitergeschaltet. Dieser Nachrüstsatz erinnert zur eingestellten Uhrzeit per
  Summer, bis die Ausgabe erkannt wird.

  Hardware (Standard-Module, alles gesteckt, kein Löten):
    Arduino Nano (ATmega328P, USB-C, Stiftleisten gelötet) + Nano I/O-Shield
    DS3231 RTC-Modul (mit Knopfzelle)      – Uhrzeit, läuft ohne Strom weiter
    0,96" OLED SSD1306 I2C (128x64)        – Anzeige
    KY-040 Drehgeber mit Taster            – Bedienung
    KY-006 Passiv-Summer                   – Erinnerung
    Ausgabe-Sensor an D5 (LOW = geschaltet), z. B. KY-021 Reed-Modul + Magnet 6x2 mm
      im mechanischen Schaltwerk. Jede Schaltung = ein Fach weiter.
  Kein Motor, kein Treiber.

  Bedienung:
    Startbildschirm: Uhrzeit, nächste Einnahme, verbleibende Fächer
    Einnahme fällig: Anzeige "EINNAHME!", Display blinkt, Piepen (15 min alle 30 s, danach alle 5 min),
      bis das Karussell weitergeschaltet wird (Sensor) oder der Drehknopf gedrückt wird.
    Bis 60 min vor der Zeit geschaltet: zählt als diese Einnahme, kein Alarm.
    Sonst außerhalb der Zeit geschaltet: Doppelton + Hinweis "Ausser Plan!".
    Drücken im Startbildschirm -> Menü

  Bibliotheken (Arduino-Bibliotheksverwalter): RTClib (Adafruit), U8g2 (olikraus)
*/

#include <Wire.h>
#include <EEPROM.h>
#include <RTClib.h>
#include <U8x8lib.h>

// ---------------- Pins (wie Pillendose v0.6, Motor-Pins bleiben frei) ----------------
const uint8_t PIN_ENC_A    = 2;
const uint8_t PIN_ENC_B    = 3;
const uint8_t PIN_ENC_SW   = 4;
const uint8_t PIN_SENSOR   = 5;   // Ausgabe-Sensor, LOW = geschaltet
const uint8_t PIN_BUZZER   = 6;
const uint8_t PIN_OLED_SCL = A0;
const uint8_t PIN_OLED_SDA = A1;  // DS3231 nutzt A4 (SDA) / A5 (SCL)

// ---------------- Konstanten ----------------
const uint8_t  SECTORS   = 29;    // 28 Fächer + Blindfach
const uint8_t  POCKETS   = SECTORS - 1;
const uint8_t  MAX_TIMES = 4;
const uint16_t EARLY_MIN = 60;    // so viele Minuten vor der Zeit zählt eine Ausgabe als diese Einnahme

// ---------------- Einstellungen (EEPROM) ----------------
struct Settings {
  uint16_t magic;
  uint8_t  count;                 // Einnahmen pro Tag (1..4)
  uint16_t minutes[MAX_TIMES];    // Minuten seit Mitternacht
  uint8_t  pocket;                // zuletzt ausgegebenes Fach (0 = Blindfach steht vorne)
  uint32_t lastDose;              // bis zu dieser Minute (Unixzeit/60) gibt es keinen neuen Alarm
};
const uint16_t MAGIC = 0x4D31;    // "M1"
Settings cfg;

RTC_DS3231 rtc;
// OLED an eigenen Pins (Software-I2C), damit jedes Modul sein eigenes Kabel am Shield hat
U8X8_SSD1306_128X64_NONAME_SW_I2C oled(PIN_OLED_SCL, PIN_OLED_SDA, U8X8_PIN_NONE);

volatile int8_t encDelta = 0;
bool        alarmActive = false;
uint32_t    alarmStart  = 0;
uint32_t    noteUntil   = 0;      // Hinweiszeile bis zu diesem millis()-Wert zeigen
const char *noteText    = "";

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

bool sensorEdge() {                    // entprellt: true bei jeder neuen Schaltung der Mechanik
  static bool last = HIGH;
  static uint32_t t = 0;
  bool s = digitalRead(PIN_SENSOR);
  if (s != last && millis() - t > 150) {
    t = millis(); last = s;
    if (s == LOW) return true;
  }
  return false;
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

// Passiver Piezo, 2,7 kHz (Resonanz typischer Piezos)
void beep(uint16_t ms) { tone(PIN_BUZZER, 2700); delay(ms); noTone(PIN_BUZZER); }

// =====================================================================
//  Ausgabe erkannt
// =====================================================================
void onDispensed(const DateTime &now) {
  cfg.pocket = (cfg.pocket < POCKETS) ? cfg.pocket + 1 : 0;   // nach Fach 28 kommt das Blindfach
  uint16_t in; nextDoseIndex(now, in);
  if (alarmActive) {
    alarmActive = false;
    noteText = "Danke!          "; noteUntil = millis() + 5000;
  } else if (in <= EARLY_MIN) {
    // kurz vor der Zeit genommen: zählt als diese Einnahme, deren Alarm entfällt
    cfg.lastDose = minuteStamp(now) + in;
    noteText = "Frueh genommen  "; noteUntil = millis() + 8000;
  } else {
    noteText = "Ausser Plan!    "; noteUntil = millis() + 30000UL;
    beep(80); delay(80); beep(80);
  }
  saveCfg();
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
    oled.drawString(0, 7, cfg.pocket >= POCKETS ? "LEER! Befuellen " : "EINNAHME!       ");
  else if (millis() < noteUntil)
    oled.drawString(0, 7, noteText);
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
  // Fach n wird bei der n-ten Einnahme ab jetzt genommen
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
  const char *items[] = {"Uhrzeit stellen", "Einnahmezeiten", "Neu befuellt", "Fach korrigieren",
                         "Fuellplan zeigen", "Zurueck"};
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
        cfg.lastDose = minuteStamp(rtc.now());     // kein Sofort-Alarm nach Zeitänderung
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
      case 2: {                           // Blindfach steht vorne, Fächer 1..28 sind gefüllt
        cfg.pocket = 0; cfg.lastDose = minuteStamp(rtc.now());
        saveCfg();
        showFillPlan();
        break;
      }
      case 3: {                           // falls die Zählung einmal nicht stimmt
        cfg.pocket = editValue("Fach vorne 0=B", cfg.pocket, 0, POCKETS, 1, false);
        saveCfg();
        break;
      }
      case 4: showFillPlan(); break;
      default: oled.clear(); return;
    }
  }
}

// =====================================================================
void setup() {
  pinMode(PIN_ENC_A, INPUT_PULLUP);
  pinMode(PIN_ENC_B, INPUT_PULLUP);
  pinMode(PIN_ENC_SW, INPUT_PULLUP);
  pinMode(PIN_SENSOR, INPUT_PULLUP);
  pinMode(PIN_BUZZER, OUTPUT);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_A), encISR, CHANGE);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_B), encISR, CHANGE);

  oled.begin();
  oled.setFont(u8x8_font_chroma48medium8_r);
  loadCfg();

  if (!rtc.begin()) { oled.drawString(0, 3, "RTC fehlt!"); while (true) {} }
  if (rtc.lostPower()) rtc.adjust(DateTime(F(__DATE__), F(__TIME__)));
  beep(60);
  oled.clear();
}

void loop() {
  DateTime now = rtc.now();
  uint32_t stamp = minuteStamp(now);
  uint16_t m = now.hour() * 60 + now.minute();

  // Fälligkeit prüfen (einmal pro Minute); eine vorab genommene Einnahme unterdrückt den Alarm
  if (stamp > cfg.lastDose) {
    for (uint8_t i = 0; i < cfg.count; i++)
      if (cfg.minutes[i] == m) {
        cfg.lastDose = stamp; saveCfg();
        alarmActive = true; alarmStart = millis();
        break;
      }
  }

  if (sensorEdge()) { onDispensed(now); oled.clear(); }

  // Erinnerung: erste 15 min alle 30 s, danach alle 5 min, bis geschaltet oder gedrückt
  if (alarmActive) {
    static uint32_t lastBeep = 0;
    uint32_t sinceStart = millis() - alarmStart;
    uint32_t interval = sinceStart < 900000UL ? 30000UL : 300000UL;
    if (lastBeep < alarmStart || millis() - lastBeep >= interval) {
      lastBeep = millis(); beep(150); delay(100); beep(150); delay(100); beep(150);
    }
  }

  if (pressed()) {
    if (alarmActive) { alarmActive = false; oled.clear(); }   // stummschalten ohne Ausgabe
    else { menu(); }
  }
  readEnc();
  homeScreen(now);

  // Lichtsignal ohne LED: während der Erinnerung blinkt das ganze Display (1 Hz)
  static bool dark = false;
  bool wantDark = alarmActive && ((millis() / 500) % 2);
  if (wantDark != dark) { oled.setPowerSave(wantDark); dark = wantDark; }
}
