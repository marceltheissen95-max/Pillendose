/*
  Pillendose M4 – Steuerbox im Deckel (Erinnerung, ohne Motor)
  ---------------------------------------------------------------
  Das Fächerrad wird weiterhin mit der Taste weitergeschaltet. Die Steuerbox erinnert
  zur eingestellten Uhrzeit (Summer + blinkendes Display), bis ein Fachwechsel erkannt wird.

  Hardware (alles gesteckt, Dupont-Kabel Buchse-Buchse, kein Löten):
    Waveshare RP2040-Zero MIT Stiftleisten (Variante "RP2040-Zero-M")
    2,0" TFT-Modul ST7789 240x320 (SPI) mit EC11-Drehgeber und Taster
    DS3231 RTC-Modul (mit Knopfzelle CR2032)
    TCRT5000 IR-Modul (Digitalausgang DO)    – schaut auf den Schlitzkranz des Napfs
    aktives Summer-Modul, 3-polig, mit Transistor (Low-Level-Trigger)
    Versorgung über USB-C (5-V-Netzteil, Kabel oben an der Bedienplatte)
  Alle Module laufen an 3V3 vom RP2040-Zero. 3V3 und GND gibt es nur je einmal an der Stiftleiste:
  verteilt über zwei Hebelklemmen (WAGO 221-415), Dupont-Kabel dafür halbiert und abisoliert.

  Fachsensor: In Ruhestellung steht ein Schlitz unter dem Sensor (DO = HIGH, nichts reflektiert).
  Beim Weiterschalten läuft genau ein Steg darunter durch (DO = LOW). Jede LOW-Phase = 1 Fach.
  Empfindlichkeit am Poti des TCRT5000 so einstellen, dass die LED auf dem Steg an und über
  dem Schlitz aus ist (Menü "Sensor testen" zeigt den Zustand an).

  Bedienung:
    Startbildschirm: Uhrzeit, nächste Einnahme, verbleibende Fächer
    Einnahme fällig: "EINNAHME!", Display blinkt, Piepen (15 min alle 30 s, danach alle 5 min),
      bis weitergeschaltet wird (Sensor) oder der Drehknopf gedrückt wird.
    Bis 60 min vor der Zeit geschaltet: zählt als diese Einnahme, kein Alarm.
    Sonst außerhalb der Zeit geschaltet: Doppelton + Hinweis "Ausser Plan!".
    Drücken im Startbildschirm -> Menü. Taster am Modul = Zurück.

  Arduino IDE:
    Boardverwalter-URL: https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json
    Board: "Raspberry Pi Pico/RP2040" -> "Waveshare RP2040 Zero"
    Bibliotheken: Adafruit ST7735 and ST7789 Library, Adafruit GFX Library, RTClib (alle Adafruit)
    Erstes Aufspielen: BOOT-Taste halten, USB einstecken, dann hochladen.
*/

#include <Wire.h>
#include <SPI.h>
#include <EEPROM.h>
#include <RTClib.h>
#include <Adafruit_GFX.h>
#include <Adafruit_ST7789.h>

// ---------------- Pins RP2040-Zero ----------------
// Nur Pins an den beiden Stiftleisten (GP0-GP8, GP14, GP15, GP26-GP29). GP9-GP13 liegen als Lötpunkte
// an der Unterkante und sind ohne Löten nicht erreichbar.
const uint8_t PIN_TFT_SCK  = 2;   // TFT "SCL"/"SCK"  (SPI0 SCK)
const uint8_t PIN_TFT_MOSI = 3;   // TFT "SDA"/"MOSI" (SPI0 TX)
const uint8_t PIN_TFT_DC   = 4;   // TFT "DC"/"RS"
const uint8_t PIN_TFT_CS   = 5;   // TFT "CS"
const uint8_t PIN_TFT_RST  = 6;   // TFT "RES"/"RST"
const uint8_t PIN_TFT_BL   = 7;   // TFT "BLK"/"BL" (Hintergrundlicht)
const uint8_t PIN_SDA      = 0;   // DS3231 SDA (I2C0)
const uint8_t PIN_SCL      = 1;   // DS3231 SCL
const uint8_t PIN_ENC_A    = 8;   // Drehgeber A (am Modul oft "A", "S1" oder "CLK")
const uint8_t PIN_ENC_B    = 14;  // Drehgeber B ("B", "S2" oder "DT")
const uint8_t PIN_ENC_SW   = 15;  // Drehgeber drücken ("PUSH", "SW")
const uint8_t PIN_KEY      = 26;  // zusätzlicher Taster am Modul ("KEY", "K0") = Zurück
const uint8_t PIN_SENSOR   = 27;  // TCRT5000 DO
const uint8_t PIN_BUZZER   = 28;  // Summer-Modul I/O
const bool    BUZ_ACTIVE_LOW = true;   // Low-Level-Trigger-Modul; bei High-Level-Modul false

// ---------------- Konstanten ----------------
const uint8_t  SECTORS   = 29;    // 28 Fächer + Blindfach
const uint8_t  POCKETS   = SECTORS - 1;
const uint8_t  MAX_TIMES = 4;
const uint16_t EARLY_MIN = 60;

struct Settings {
  uint16_t magic;
  uint8_t  count;
  uint16_t minutes[MAX_TIMES];
  uint8_t  pocket;                // zuletzt ausgegebenes Fach (0 = Blindfach steht vorne)
  uint32_t lastDose;
};
const uint16_t MAGIC = 0x4D34;    // "M4"
Settings cfg;

RTC_DS3231 rtc;
Adafruit_ST7789 tft(&SPI, PIN_TFT_CS, PIN_TFT_DC, PIN_TFT_RST);

const uint16_t BG = ST77XX_BLACK, FG = ST77XX_WHITE, ACC = 0xFD20 /*orange*/, DIM = 0x8410;

volatile int16_t encDelta = 0;
bool     alarmActive = false;
uint32_t alarmStart  = 0;
uint32_t noteUntil   = 0;
const char *noteText = "";
bool     redraw      = true;

// =====================================================================
void saveCfg() { EEPROM.put(0, cfg); EEPROM.commit(); }
void loadCfg() {
  EEPROM.get(0, cfg);
  if (cfg.magic != MAGIC || cfg.count < 1 || cfg.count > MAX_TIMES) {
    cfg.magic = MAGIC; cfg.count = 1;
    cfg.minutes[0] = 8 * 60;  cfg.minutes[1] = 13 * 60;
    cfg.minutes[2] = 18 * 60; cfg.minutes[3] = 22 * 60;
    cfg.pocket = 0; cfg.lastDose = 0;
    saveCfg();
  }
}

void encISR() {
  static uint8_t last = 0; static int8_t acc = 0;
  static const int8_t tbl[16] = {0,-1,1,0, 1,0,0,-1, -1,0,0,1, 0,1,-1,0};
  uint8_t s = (digitalRead(PIN_ENC_A) << 1) | digitalRead(PIN_ENC_B);
  acc += tbl[(last << 2) | s]; last = s;
  if (acc >= 4)  { encDelta++; acc = 0; }
  if (acc <= -4) { encDelta--; acc = 0; }
}
int readEnc() { noInterrupts(); int d = encDelta; encDelta = 0; interrupts(); return d; }

bool edge(uint8_t pin, bool &last, uint32_t &t, uint16_t ms) {   // entprellte fallende Flanke
  bool s = digitalRead(pin);
  if (s != last && millis() - t > ms) { t = millis(); last = s; if (s == LOW) return true; }
  return false;
}
bool pressed() { static bool l = HIGH; static uint32_t t = 0; return edge(PIN_ENC_SW, l, t, 40); }
bool back()    { static bool l = HIGH; static uint32_t t = 0; return edge(PIN_KEY, l, t, 40); }
bool sensorStep() { static bool l = HIGH; static uint32_t t = 0; return edge(PIN_SENSOR, l, t, 60); }

void buzz(bool on) { digitalWrite(PIN_BUZZER, (on ^ BUZ_ACTIVE_LOW) ? HIGH : LOW); }
void beep(uint16_t ms) { buzz(true); delay(ms); buzz(false); }

uint32_t minuteStamp(const DateTime &t) { return t.unixtime() / 60; }
int nextDoseIndex(const DateTime &now, uint16_t &inMin) {
  uint16_t m = now.hour() * 60 + now.minute();
  int best = -1; uint16_t bestD = 0xFFFF;
  for (uint8_t i = 0; i < cfg.count; i++) {
    uint16_t d = (cfg.minutes[i] + 1440 - m) % 1440;
    if (d == 0) d = 1440;
    if (d < bestD) { bestD = d; best = i; }
  }
  inMin = bestD; return best;
}

// ---------------- Anzeige ----------------
void hhmm(char *b, uint16_t m) { sprintf(b, "%02u:%02u", m / 60, m % 60); }
void text(int16_t x, int16_t y, uint8_t size, uint16_t col, const char *s) {
  tft.setTextSize(size); tft.setTextColor(col, BG); tft.setCursor(x, y); tft.print(s);
}

void homeScreen(const DateTime &now) {
  static uint16_t lastMin = 0xFFFF; static bool lastAlarm = false, lastNote = false;
  bool note = millis() < noteUntil;
  uint16_t m = now.hour() * 60 + now.minute();
  if (!redraw && m == lastMin && alarmActive == lastAlarm && note == lastNote) return;
  if (redraw) tft.fillScreen(BG);
  redraw = false; lastMin = m; lastAlarm = alarmActive; lastNote = note;
  char b[24];
  hhmm(b, m); text(70, 20, 6, FG, b);
  uint16_t in; int i = nextDoseIndex(now, in);
  if (i >= 0) { hhmm(b, cfg.minutes[i]); sprintf(b + 8, "Naechste: %s", b); text(20, 110, 3, ACC, b + 8); }
  sprintf(b, "Faecher: %2u/%u", POCKETS - cfg.pocket, POCKETS); text(20, 150, 3, FG, b);
  tft.fillRect(0, 195, 320, 45, BG);
  if (alarmActive) text(20, 200, 4, ST77XX_RED, cfg.pocket >= POCKETS ? "LEER! Fuellen" : "EINNAHME!");
  else if (note)   text(20, 205, 3, FG, noteText);
}

void onDispensed(const DateTime &now) {
  cfg.pocket = (cfg.pocket < POCKETS) ? cfg.pocket + 1 : 0;
  uint16_t in; nextDoseIndex(now, in);
  if (alarmActive) { alarmActive = false; noteText = "Danke!"; noteUntil = millis() + 5000; }
  else if (in <= EARLY_MIN) { cfg.lastDose = minuteStamp(now) + in; noteText = "Frueh genommen"; noteUntil = millis() + 8000; }
  else { noteText = "Ausser Plan!"; noteUntil = millis() + 30000UL; beep(80); delay(80); beep(80); }
  saveCfg(); redraw = true;
}

// Wert einstellen (Drehen, Drücken = OK, Taster = abbrechen -> alter Wert)
int editValue(const char *title, int val, int minV, int maxV, int step, bool asTime) {
  int old = val; char b[12];
  tft.fillScreen(BG); text(10, 10, 3, ACC, title); text(10, 210, 2, DIM, "Druecken = OK   Taste = zurueck");
  bool dirty = true;
  while (true) {
    int d = readEnc();
    if (d) { val += d * step; while (val < minV) val += (maxV - minV + 1); while (val > maxV) val -= (maxV - minV + 1); dirty = true; }
    if (dirty) { if (asTime) hhmm(b, val); else sprintf(b, "%-5d", val); text(70, 90, 6, FG, b); dirty = false; }
    if (pressed()) return val;
    if (back()) return old;
  }
}

void showFillPlan() {
  static const char *WD[] = {"So","Mo","Di","Mi","Do","Fr","Sa"};
  DateTime now = rtc.now(); uint8_t page = 0; const uint8_t PER = 8;
  while (true) {
    tft.fillScreen(BG); text(10, 5, 2, ACC, "Fach  ->  Termin");
    DateTime t = now; uint16_t in; char b[32];
    for (uint8_t n = 1; n <= POCKETS && n <= (page + 1) * PER; n++) {
      int i = nextDoseIndex(t, in); t = t + TimeSpan((int32_t)in * 60);
      if (n > page * PER) {
        char hm[6]; hhmm(hm, cfg.minutes[i]);
        sprintf(b, "%2u   %s %02u.%02u.  %s", n, WD[t.dayOfTheWeek()], t.day(), t.month(), hm);
        text(10, 30 + (n - 1 - page * PER) * 22, 2, FG, b);
      }
    }
    text(10, 222, 1, DIM, "Drehen = blaettern, Druecken = fertig");
    while (true) {
      int d = readEnc();
      if (d > 0 && page < (POCKETS - 1) / PER) { page++; break; }
      if (d < 0 && page > 0) { page--; break; }
      if (pressed() || back()) return;
    }
  }
}

void sensorTest() {
  tft.fillScreen(BG); text(10, 10, 3, ACC, "Sensor testen");
  text(10, 200, 2, DIM, "Taste schalten, zaehlt mit");
  int steps = 0; char b[24]; int lastS = -1;
  while (!pressed() && !back()) {
    int s = digitalRead(PIN_SENSOR);
    if (sensorStep()) steps++;
    if (s != lastS || true) {
      text(10, 70, 4, s ? ST77XX_GREEN : ST77XX_YELLOW, s ? "Schlitz " : "Steg    ");
      sprintf(b, "Schritte: %d  ", steps); text(10, 130, 3, FG, b);
      lastS = s;
    }
    delay(20);
  }
}

void menu() {
  const char *items[] = {"Uhrzeit stellen", "Einnahmezeiten", "Neu befuellt", "Fach korrigieren",
                         "Fuellplan zeigen", "Sensor testen", "Zurueck"};
  const uint8_t n = 7; int sel = 0;
  while (true) {
    tft.fillScreen(BG);
    for (uint8_t i = 0; i < n; i++) text(20, 12 + i * 32, 3, i == sel ? ACC : FG, items[i]);
    tft.fillTriangle(4, 14 + sel * 32, 4, 32 + sel * 32, 14, 23 + sel * 32, ACC);
    int choice = -1;
    while (choice < 0) {
      int d = readEnc();
      if (d) { tft.fillRect(0, 10 + sel * 32, 18, 26, BG); text(20, 12 + sel * 32, 3, FG, items[sel]);
               sel = ((sel + d) % n + n) % n;
               text(20, 12 + sel * 32, 3, ACC, items[sel]); tft.fillTriangle(4, 14 + sel * 32, 4, 32 + sel * 32, 14, 23 + sel * 32, ACC); }
      if (pressed()) choice = sel;
      if (back()) choice = n - 1;
    }
    switch (choice) {
      case 0: {
        DateTime now = rtc.now();
        int m  = editValue("Uhrzeit", now.hour() * 60 + now.minute(), 0, 1439, 1, true);
        int dd = editValue("Tag", now.day(), 1, 31, 1, false);
        int mm = editValue("Monat", now.month(), 1, 12, 1, false);
        int yy = editValue("Jahr", now.year(), 2024, 2099, 1, false);
        rtc.adjust(DateTime(yy, mm, dd, m / 60, m % 60, 0));
        cfg.lastDose = minuteStamp(rtc.now()); saveCfg(); break;
      }
      case 1: {
        cfg.count = editValue("Anzahl pro Tag", cfg.count, 1, MAX_TIMES, 1, false);
        for (uint8_t i = 0; i < cfg.count; i++) {
          char t[16]; sprintf(t, "Einnahme %u", i + 1);
          cfg.minutes[i] = editValue(t, cfg.minutes[i], 0, 1435, 5, true);
        }
        saveCfg(); break;
      }
      case 2: cfg.pocket = 0; cfg.lastDose = minuteStamp(rtc.now()); saveCfg(); showFillPlan(); break;
      case 3: cfg.pocket = editValue("Fach vorne (0=Blind)", cfg.pocket, 0, POCKETS, 1, false); saveCfg(); break;
      case 4: showFillPlan(); break;
      case 5: sensorTest(); break;
      default: redraw = true; return;
    }
  }
}

// =====================================================================
void setup() {
  pinMode(PIN_ENC_A, INPUT_PULLUP); pinMode(PIN_ENC_B, INPUT_PULLUP);
  pinMode(PIN_ENC_SW, INPUT_PULLUP); pinMode(PIN_KEY, INPUT_PULLUP);
  pinMode(PIN_SENSOR, INPUT_PULLUP);
  pinMode(PIN_BUZZER, OUTPUT); buzz(false);
  pinMode(PIN_TFT_BL, OUTPUT); digitalWrite(PIN_TFT_BL, HIGH);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_A), encISR, CHANGE);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_B), encISR, CHANGE);

  EEPROM.begin(256);
  loadCfg();
  SPI.setSCK(PIN_TFT_SCK); SPI.setTX(PIN_TFT_MOSI);
  tft.init(240, 320);
  tft.setRotation(1);              // quer, Drehknopf rechts (bei Bedarf 3)
  tft.fillScreen(BG);
  Wire.setSDA(PIN_SDA); Wire.setSCL(PIN_SCL); Wire.begin();
  if (!rtc.begin()) { text(10, 100, 3, ST77XX_RED, "RTC fehlt!"); while (true) delay(1000); }
  if (rtc.lostPower()) rtc.adjust(DateTime(F(__DATE__), F(__TIME__)));
  beep(60);
}

void loop() {
  DateTime now = rtc.now();
  uint32_t stamp = minuteStamp(now);
  uint16_t m = now.hour() * 60 + now.minute();

  if (stamp > cfg.lastDose) {
    for (uint8_t i = 0; i < cfg.count; i++)
      if (cfg.minutes[i] == m) { cfg.lastDose = stamp; saveCfg(); alarmActive = true; alarmStart = millis(); break; }
  }

  if (sensorStep()) onDispensed(now);

  if (alarmActive) {
    static uint32_t lastBeep = 0;
    uint32_t interval = (millis() - alarmStart) < 900000UL ? 30000UL : 300000UL;
    if (lastBeep < alarmStart || millis() - lastBeep >= interval) {
      lastBeep = millis(); beep(150); delay(100); beep(150); delay(100); beep(150);
    }
  }

  if (pressed()) {
    if (alarmActive) { alarmActive = false; redraw = true; }
    else menu();
  }
  back(); readEnc();
  homeScreen(now);

  // Lichtsignal: während der Erinnerung blinkt das Hintergrundlicht (1 Hz)
  digitalWrite(PIN_TFT_BL, (alarmActive && (millis() / 500) % 2) ? LOW : HIGH);
}
