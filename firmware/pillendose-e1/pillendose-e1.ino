/*
  Pillendose E1 – vollelektrisch: Motor gibt zur eingestellten Uhrzeit ein Fach aus
  ---------------------------------------------------------------------------------
  Hardware (alles gesteckt, kein Löten):
    Waveshare RP2040-Zero MIT Stiftleisten
    2,0" TFT-Modul ST7789 240x320 (SPI) mit EC11-Drehgeber
    DS3231 RTC-Modul (mit Knopfzelle CR2032)
    TCRT5000 IR-Modul (Digitalausgang DO), schaut auf den Schlitzkranz des Napfs
    passiver Piezo-Summer KY-006 (S und GND)
    Schrittmotor 28BYJ-48 (5 V) + ULN2003-Treiberplatine an 5V des RP2040-Zero
    Versorgung über USB-C, 5 V / mind. 1 A

  Getriebe: Ritzel 12 Zähne -> Zahnkranz 72 Zähne (6:1).
  Schlitzkranz: 28 Schlitze. Steht ein Fach genau vor dem Fenster, ist ein Schlitz unter dem Sensor
  (DO = HIGH). Beim Blindfach fehlt der Schlitz: Dieser lange Steg ist die Nullmarke.

  Sicherheitsregeln:
    * Eine neue Ausgabe erfolgt nur, wenn die vorherige bestätigt wurde (Drehknopf drücken).
      Sonst lägen zwei Dosen in der Schale.
    * Rückwärts laufen nur schon geleerte Fächer am Fenster vorbei. Nullfahrt deshalb immer rückwärts.
    * War das Gerät zur Einnahmezeit ohne Strom, wird bis 60 min danach gefragt, später nur "Verpasst" gezeigt.
      Es wird nie etwas nachträglich von allein ausgegeben.
    * Bleibt der Fächerring stehen (Sensor sieht keinen Wechsel), stoppt der Motor und meldet "Klemmt".

  Bedienung:
    Startbildschirm: Uhrzeit, nächste Einnahme, volle Fächer
    Drehknopf drücken: bei Alarm = eingenommen, sonst Menü. Lang drücken (0,8 s) im Menü = zurück.

  Arduino IDE:
    Boardverwalter-URL: https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json
    Board: "Raspberry Pi Pico/RP2040" -> "Waveshare RP2040 Zero"
    Bibliotheken: Adafruit ST7735 and ST7789 Library, Adafruit GFX Library, RTClib (alle Adafruit)
*/
#include <Wire.h>
#include <SPI.h>
#include <EEPROM.h>
#include <RTClib.h>
#include <Adafruit_GFX.h>
#include <Adafruit_ST7789.h>

// ---------------- Pins RP2040-Zero (nur Stiftleisten, GP9-GP13 sind Lötpunkte) ----------------
const uint8_t PIN_SDA = 0, PIN_SCL = 1;                                // DS3231
const uint8_t PIN_TFT_SCK = 2, PIN_TFT_MOSI = 3, PIN_TFT_DC = 4, PIN_TFT_RST = 6;   // CS an GND, BL an 3V3
const uint8_t PIN_MOT[4] = {5, 7, 26, 29};                             // ULN2003 IN1..IN4
const uint8_t PIN_ENC_A = 8, PIN_ENC_B = 14, PIN_ENC_SW = 15;          // Drehgeber
const uint8_t PIN_SENSOR = 27;                                         // TCRT5000 DO (HIGH = Schlitz)
const uint8_t PIN_BUZZER = 28;                                         // KY-006 S

// ---------------- Mechanik ----------------
const uint8_t SECTORS = 29, POCKETS = SECTORS - 1;
const float   SPS     = 4075.7729f * 6.0f / SECTORS;   // Halbschritte je Fach (Getriebe 63,68395:1) = 843,3
const int8_t  VOR     = 1;                             // Drehsinn: bei falscher Richtung -1 (Menü "Motor testen")
const uint16_t STEP_US = 1100, START_US = 2400;        // Halbschrittzeit im Lauf / beim Anfahren
const uint8_t RUETTELN = 5;                            // Rüttelbewegungen nach der Ausgabe (nur rückwärts)

// ---------------- Einnahmen ----------------
const uint8_t  MAX_TIMES = 4;
const uint16_t LATE_MIN  = 60;     // so lange nach der Zeit wird eine versäumte Ausgabe noch angeboten

struct Settings {
  uint16_t magic;
  uint8_t  count;
  uint16_t minutes[MAX_TIMES];
  uint8_t  pocket;                 // Fach vor dem Fenster (0 = Blindfach)
  uint8_t  moving;                 // Motor lief beim letzten Speichern: 1 = Fahrt, 2 = Ausgabe (Position unsicher)
  uint8_t  unconfirmed;            // 1 = Dosis liegt noch unbestätigt in der Schale
  uint8_t  offer;                  // 1 = fällige Ausgabe wartet auf Knopfdruck
  uint32_t lastSlot;               // letzte bearbeitete Einnahmezeit (Minuten-Zeitstempel)
};
const uint16_t MAGIC = 0x4531;     // "E1"
Settings cfg;

RTC_DS3231 rtc;
Adafruit_ST7789 tft(&SPI, -1, PIN_TFT_DC, PIN_TFT_RST);
const uint16_t BG = ST77XX_BLACK, FG = ST77XX_WHITE, ACC = 0xFD20, DIM = 0x8410;

volatile int16_t encDelta = 0;
bool     fault = false;            // Klemmt / Nullmarke nicht gefunden
uint32_t alarmStart = 0;
uint32_t noteUntil = 0;
const char *noteText = "";
bool     redraw = true;

void saveCfg() { EEPROM.put(0, cfg); EEPROM.commit(); }
uint32_t minuteStamp(const DateTime &t) { return t.unixtime() / 60; }

// =====================================================================
//  MOTOR
// =====================================================================
static const uint8_t HALF[8] = {0b0001, 0b0011, 0b0010, 0b0110, 0b0100, 0b1100, 0b1000, 0b1001};
uint8_t  phase = 0;
uint16_t stepDelay = START_US;
void motorOff() { for (uint8_t i = 0; i < 4; i++) digitalWrite(PIN_MOT[i], LOW); stepDelay = START_US; }
void step1(int8_t dir) {
  phase = (phase + (dir * VOR > 0 ? 1 : 7)) & 7;
  for (uint8_t i = 0; i < 4; i++) digitalWrite(PIN_MOT[i], (HALF[phase] >> i) & 1);
  delayMicroseconds(stepDelay);
  if (stepDelay > STEP_US) stepDelay -= 10;          // sanft anfahren
}
void run(int32_t n) { int8_t d = n < 0 ? -1 : 1; for (int32_t i = abs(n); i > 0; i--) step1(d); }
void reversePause() { delay(60); stepDelay = START_US; }

// Sensor mit Hysterese: Wechsel gilt erst nach 12 gleichen Schritten (0,18° am Fächerring)
struct Edge {
  bool state; uint8_t cnt = 0;
  Edge() { state = digitalRead(PIN_SENSOR); }
  bool changed() {
    if (digitalRead(PIN_SENSOR) != state) { if (++cnt >= 12) { state = !state; cnt = 0; return true; } }
    else cnt = 0;
    return false;
  }
};
const uint8_t EDGE_LAG = 12;

// Ein Fach weiter. Die Mitte des Stegs zwischen zwei Schlitzen wird aus beiden Kanten gemessen; damit fällt die
// Schaltschwelle des Sensors heraus. true = angekommen.
bool advanceOne(uint8_t why = 1) {
  uint8_t from = cfg.pocket;
  if (from >= POCKETS) return false;
  cfg.moving = why; saveCfg();
  Edge e; int32_t pos = 0, leave = -1, enter = -1;
  int32_t target = lroundf(SPS), limit = lroundf(1.15f * SPS);
  while (pos < target) {
    step1(1); pos++;
    if (e.changed()) {
      if (!e.state) leave = pos - EDGE_LAG;
      else if (leave >= 0 || pos > 0.4f * SPS) {
        enter = pos - EDGE_LAG;
        int32_t t = leave >= 0 ? (leave + enter) / 2 + lroundf(SPS / 2) : enter + lroundf(SPS / 4);
        if (leave >= 0 || abs(t - target) > SPS / 10) target = t;
      }
    }
    if (pos >= target && enter < 0 && target < limit) target = limit;   // Schlitz noch nicht gesehen: etwas weiter suchen
  }
  if (enter < 0) { motorOff(); return false; }        // kein Schlitz gekommen: klemmt
  cfg.pocket = from + 1;
  return true;
}
void shake() {      // löst klebrige Tabletten: nur rückwärts, dort liegt nur das schon geleerte Fach
  int32_t a = lroundf(0.65f * SPS);      // 8 Grad
  for (uint8_t i = 0; i < RUETTELN; i++) { reversePause(); run(-a); reversePause(); run(a); }
}
// Rückwärts zur Nullmarke: Mitte des langen Stegs (1,5 Teilungen). Danach steht das Blindfach vor dem Fenster.
// Rückwärts laufen nur geleerte Fächer am Fenster vorbei, und die Fahrt endet genau auf der Mitte (kein Überfahren,
// sonst ginge Fach 28 auf).
bool homeBack() {
  if (cfg.pocket == 0 && !cfg.moving && digitalRead(PIN_SENSOR) == LOW) return true;    // steht schon dort
  cfg.moving = cfg.moving ? cfg.moving : 1; saveCfg(); stepDelay = START_US;
  Edge e;
  if (!e.state) {              // Start auf einem Steg: vorwärts bis zum nächsten Schlitz (höchstens das gerade fällige Fach)
    int32_t k = 0, lim = lroundf((cfg.pocket == POCKETS ? 1.7f : 0.9f) * SPS);   // alles leer: darf weiter suchen
    while (k < lim) { step1(1); k++; if (e.changed()) break; }
    if (k >= lim) { motorOff(); return false; }
    run(EDGE_LAG);
  }
  reversePause();
  int32_t dark = -1, max = lroundf(SPS * (SECTORS + 2));       // dark = Schritte auf dem aktuellen Steg, -1 = über Schlitz
  for (int32_t i = 0; i < max; i++) {
    step1(-1);
    if (e.changed()) dark = e.state ? -1 : EDGE_LAG;
    else if (dark >= 0) dark++;
    if (dark >= lroundf(0.75f * SPS)) {                        // normaler Steg ist nur 0,5 Teilungen lang
      motorOff(); cfg.pocket = 0; cfg.moving = 0; saveCfg(); return true;
    }
  }
  motorOff(); return false;
}

// Position nach Stromausfall während der Fahrt neu bestimmen: rückwärts zur Null, dann vorwärts über leere Fächer
bool recover() {
  uint8_t p = cfg.pocket;
  if (cfg.moving == 0) cfg.moving = 1;
  if (!homeBack()) return false;
  while (cfg.pocket < p) if (!advanceOne()) { cfg.pocket = p; saveCfg(); return false; }
  motorOff(); cfg.moving = 0; saveCfg(); return true;
}

// =====================================================================
//  EINGABE, TON
// =====================================================================
void encISR() {
  static uint8_t last = 0; static int8_t acc = 0;
  static const int8_t tbl[16] = {0,-1,1,0, 1,0,0,-1, -1,0,0,1, 0,1,-1,0};
  uint8_t s = (digitalRead(PIN_ENC_A) << 1) | digitalRead(PIN_ENC_B);
  acc += tbl[(last << 2) | s]; last = s;
  if (acc >= 4)  { encDelta++; acc = 0; }
  if (acc <= -4) { encDelta--; acc = 0; }
}
int readEnc() { noInterrupts(); int d = encDelta; encDelta = 0; interrupts(); return d; }
enum Btn { NONE, SHORT, LONG };
Btn button() {      // kurz = beim Loslassen, lang = nach 0,8 s
  static bool down = false, fired = false; static uint32_t t = 0;
  bool s = digitalRead(PIN_ENC_SW) == LOW;
  if (s && !down && millis() - t > 40) { down = true; fired = false; t = millis(); }
  else if (s && down && !fired && millis() - t > 800) { fired = true; return LONG; }
  else if (!s && down && millis() - t > 40) { down = false; t = millis(); if (!fired) return SHORT; }
  return NONE;
}
bool waitOrPress(uint16_t ms) {      // wartet, bricht aber ab, sobald der Knopf gedrückt wird
  for (uint32_t t = millis(); millis() - t < ms; delay(5)) if (digitalRead(PIN_ENC_SW) == LOW) return true;
  return false;
}
void remind() {                      // 3 Töne; ein Knopfdruck währenddessen geht nicht verloren
  for (uint8_t i = 0; i < 3; i++) {
    tone(PIN_BUZZER, 2700); bool p = waitOrPress(150); noTone(PIN_BUZZER);
    if (p || waitOrPress(100)) return;
  }
}
void beep(uint16_t ms, uint16_t f = 2700) { tone(PIN_BUZZER, f); delay(ms); noTone(PIN_BUZZER); }

// =====================================================================
//  EINNAHMEPLAN
// =====================================================================
int nextDoseIndex(const DateTime &now, uint16_t &inMin) {
  uint16_t m = now.hour() * 60 + now.minute(); int best = -1; uint16_t bestD = 0xFFFF;
  for (uint8_t i = 0; i < cfg.count; i++) {
    uint16_t d = (cfg.minutes[i] + 1440 - m) % 1440; if (d == 0) d = 1440;
    if (d < bestD) { bestD = d; best = i; }
  }
  inMin = bestD; return best;
}
// jüngste Einnahmezeit, die jetzt oder früher lag (Minuten-Zeitstempel)
uint32_t lastDueStamp(const DateTime &now) {
  uint32_t st = minuteStamp(now), best = 0; uint16_t m = now.hour() * 60 + now.minute();
  for (uint8_t i = 0; i < cfg.count; i++) {
    uint32_t s = st - (m + 1440 - cfg.minutes[i]) % 1440;
    if (s > best) best = s;
  }
  return best;
}
void note(const char *t, uint32_t ms) { noteText = t; noteUntil = millis() + ms; redraw = true; }

// Ein Fach ausgeben. Erst nach bestätigter vorheriger Dosis aufrufen.
void dispense() {
  cfg.offer = 0;
  if (cfg.pocket >= POCKETS) { saveCfg(); note("LEER!", 60000UL); beep(400, 1500); return; }
  tft.fillRect(0, 190, 320, 50, BG); tft.setTextSize(3); tft.setTextColor(ACC, BG); tft.setCursor(20, 205); tft.print("Ausgabe ...");
  bool ok = advanceOne(2);
  if (ok) { cfg.unconfirmed = 1; saveCfg(); shake(); cfg.moving = 0; }
  else fault = true;
  motorOff(); saveCfg();
  alarmStart = millis(); redraw = true;
}

// wird jede Runde aufgerufen
void schedule(const DateTime &now) {
  uint32_t due = lastDueStamp(now), st = minuteStamp(now);
  if (due > cfg.lastSlot) {                           // neue Einnahmezeit erreicht
    cfg.lastSlot = due;
    bool ask = st - due <= LATE_MIN && (fault || cfg.unconfirmed || st != due);   // Störung, alte Dosis liegt noch, Strom war weg
    if (cfg.pocket >= POCKETS)     note("LEER! Fuellen", 3600000UL);
    else if (ask)                  { cfg.offer = 1; alarmStart = millis(); redraw = true; }
    else if (st == due)            { dispense(); return; }                        // pünktlich
    else                           note("Verpasst!", 3600000UL);
    saveCfg();
  }
  if (cfg.offer && st > cfg.lastSlot + LATE_MIN) { cfg.offer = 0; saveCfg(); note("Verpasst!", 3600000UL); }
}

// =====================================================================
//  ANZEIGE
// =====================================================================
void hhmm(char *b, uint16_t m) { sprintf(b, "%02u:%02u", m / 60, m % 60); }
void text(int16_t x, int16_t y, uint8_t size, uint16_t col, const char *s) {
  tft.setTextSize(size); tft.setTextColor(col, BG); tft.setCursor(x, y); tft.print(s);
}
void homeScreen(const DateTime &now) {
  static uint16_t lastMin = 0xFFFF; static bool lastNote = false;
  bool nt = millis() < noteUntil; uint16_t m = now.hour() * 60 + now.minute();
  if (!redraw && m == lastMin && nt == lastNote) return;
  if (redraw) tft.fillScreen(BG);
  redraw = false; lastMin = m; lastNote = nt;
  char b[32], t[8];
  hhmm(b, m); text(70, 20, 6, FG, b);
  uint16_t in; int i = nextDoseIndex(now, in);
  if (i >= 0) { hhmm(t, cfg.minutes[i]); sprintf(b, "Naechste: %s", t); text(20, 100, 3, ACC, b); }
  sprintf(b, "Voll: %2u von %u", POCKETS - cfg.pocket, POCKETS); text(20, 140, 3, FG, b);
  tft.fillRect(0, 185, 320, 55, BG);
  if (fault)                { text(20, 190, 3, ST77XX_RED, "Stoerung!"); text(20, 220, 2, FG, cfg.moving == 2 && !cfg.unconfirmed ? "Druecken = zu Ende geben" : "Pruefen, dann druecken"); }
  else if (cfg.unconfirmed) { text(20, 190, 3, ST77XX_RED, "EINNEHMEN!"); text(20, 220, 2, FG, "Schale leeren, druecken"); }
  else if (cfg.offer)       { text(20, 190, 3, ST77XX_RED, "Einnahme faellig"); text(20, 220, 2, FG, "Druecken = ausgeben"); }
  else if (nt)              text(20, 200, 3, FG, noteText);
}
bool waitOk(const char *a, const char *b, const char *c) {   // kurz = OK, lang = abbrechen
  tft.fillScreen(BG); text(10, 20, 3, ACC, a); text(10, 80, 2, FG, b); text(10, 110, 2, FG, c);
  text(10, 215, 2, DIM, "Kurz = OK, lang = zurueck");
  while (true) { Btn k = button(); if (k == SHORT) return true; if (k == LONG) return false; delay(2); }
}
int editValue(const char *title, int val, int minV, int maxV, int stepV, bool asTime) {
  int old = val; char b[12]; bool dirty = true;
  tft.fillScreen(BG); text(10, 10, 3, ACC, title); text(10, 215, 2, DIM, "Kurz = OK, lang = zurueck");
  while (true) {
    int d = readEnc(), n = maxV - minV + 1;
    if (d) { val += d * stepV; while (val < minV) val += n; while (val > maxV) val -= n; dirty = true; }
    if (dirty) { if (asTime) hhmm(b, val); else sprintf(b, "%-5d", val); text(70, 90, 6, FG, b); dirty = false; }
    Btn k = button(); if (k == SHORT) return val; if (k == LONG) return old;
    delay(2);
  }
}
void showFillPlan() {
  static const char *WD[] = {"So","Mo","Di","Mi","Do","Fr","Sa"};
  DateTime now = rtc.now(); uint8_t page = 0; const uint8_t PER = 8;
  while (true) {
    tft.fillScreen(BG); text(10, 5, 2, ACC, "Fach  ->  Termin");
    DateTime t = now; uint16_t in; char b[40], hm[8];
    for (uint8_t n = cfg.pocket + 1, z = 0; n <= POCKETS && z < (page + 1) * PER; n++, z++) {
      int i = nextDoseIndex(t, in); t = t + TimeSpan((int32_t)in * 60);
      if (z >= page * PER) { hhmm(hm, cfg.minutes[i]);
        sprintf(b, "%2u   %s %02u.%02u.  %s", n, WD[t.dayOfTheWeek()], t.day(), t.month(), hm);
        text(10, 30 + (z - page * PER) * 22, 2, FG, b); }
    }
    text(10, 222, 1, DIM, "Drehen = blaettern, Druecken = fertig");
    while (true) {
      int d = readEnc();
      if (d > 0 && (page + 1) * PER < POCKETS - cfg.pocket) { page++; break; }
      if (d < 0 && page > 0) { page--; break; }
      if (button() != NONE) return;
      delay(2);
    }
  }
}

// ---------------- Abläufe ----------------
void busy(const char *t) { tft.fillScreen(BG); text(20, 100, 3, ACC, t); }
void refill() {
  if (!waitOk("Nachfuellen", "Blindfach faehrt vor.", "Schale vorher leeren.")) return;
  uint8_t before = cfg.pocket;
  busy("Faehrt zur Null");
  if (!homeBack()) { fault = true; return; }
  if (!waitOk("Jetzt fuellen", "Fach 1 bis 28 fuellen.", "Ring nicht drehen!")) {     // abgebrochen: zurück zum alten Fach
    busy("Faehrt zurueck");
    while (cfg.pocket < before) if (!advanceOne()) { fault = true; break; }
    motorOff(); if (!fault) cfg.moving = 0; saveCfg(); return;
  }
  cfg.unconfirmed = 0; cfg.offer = 0; fault = false;
  cfg.lastSlot = minuteStamp(rtc.now()); saveCfg(); showFillPlan();
}
void extraDose() {
  if (cfg.unconfirmed || fault) { waitOk("Geht nicht", "Erst Schale leeren und", "Einnahme bestaetigen."); return; }
  if (!waitOk("Jetzt ausgeben?", "Naechstes Fach sofort.", "Fehlt spaeter im Plan.")) return;
  dispense();
}
// Vor dem ersten Befüllen (alle Fächer leer): Drehsinn und Sensor prüfen, eine volle Umdrehung
void motorTest() {
  if (!waitOk("Motor testen", "NUR MIT LEEREN FAECHERN!", "Dreht eine volle Runde.")) return;
  busy("Test laeuft ...");
  cfg.pocket = POCKETS;
  bool ok = homeBack(); uint8_t n = 0;
  while (ok && cfg.pocket < POCKETS) { ok = advanceOne(); if (ok) n++; }
  if (ok) ok = homeBack();
  motorOff(); cfg.moving = 0; cfg.pocket = POCKETS; saveCfg();     // Fächer gelten als leer, bis nachgefüllt wurde
  char b[32]; sprintf(b, "%u von %u erkannt", n, POCKETS);
  waitOk(ok ? "Alles in Ordnung" : "Fehler", b, ok ? "Blindfach steht vorne." : "Poti/Kabel pruefen.");
}
void sensorTest() {
  tft.fillScreen(BG); text(10, 10, 3, ACC, "Sensor testen"); text(10, 60, 2, FG, "Drehen = Motor (LEER!)");
  text(10, 215, 2, DIM, "Druecken = fertig"); cfg.moving = 1; cfg.pocket = POCKETS; saveCfg();   // Fächer gelten als leer, Position danach neu suchen
  while (button() == NONE) {
    int d = readEnc(); if (d) { run((int32_t)constrain(d, -5, 5) * 40); motorOff(); }
    bool s = digitalRead(PIN_SENSOR); text(10, 110, 4, s ? ST77XX_GREEN : ST77XX_YELLOW, s ? "Schlitz " : "Steg    ");
    delay(10);
  }
}
void menu() {
  const char *items[] = {"Nachfuellen", "Jetzt ausgeben", "Fuellplan", "Einnahmezeiten", "Uhr stellen", "Motor testen", "Sensor testen", "Zurueck"};
  const int n = 8; int sel = 0; const int H = 29;
  while (true) {
    tft.fillScreen(BG);
    for (int i = 0; i < n; i++) text(20, 6 + i * H, 3, i == sel ? ACC : FG, items[i]);
    int choice = -1;
    while (choice < 0) {
      int d = readEnc();
      if (d) { text(20, 6 + sel * H, 3, FG, items[sel]); sel = ((sel + d) % n + n) % n; text(20, 6 + sel * H, 3, ACC, items[sel]); }
      Btn k = button(); if (k == SHORT) choice = sel; if (k == LONG) choice = n - 1;
      delay(2);
    }
    switch (choice) {
      case 0: refill(); redraw = true; return;
      case 1: extraDose(); redraw = true; return;
      case 2: showFillPlan(); break;
      case 3: {
        cfg.count = editValue("Anzahl pro Tag", cfg.count, 1, MAX_TIMES, 1, false);
        for (uint8_t i = 0; i < cfg.count; i++) { char t[16]; sprintf(t, "Einnahme %u", i + 1); cfg.minutes[i] = editValue(t, cfg.minutes[i], 0, 1439, 5, true); }
        cfg.lastSlot = minuteStamp(rtc.now()); saveCfg(); break;     // Änderung löst nichts rückwirkend aus
      }
      case 4: {
        DateTime now = rtc.now();
        int m = editValue("Uhrzeit", now.hour() * 60 + now.minute(), 0, 1439, 1, true);
        int dd = editValue("Tag", now.day(), 1, 31, 1, false), mm = editValue("Monat", now.month(), 1, 12, 1, false);
        int yy = editValue("Jahr", now.year(), 2024, 2099, 1, false);
        rtc.adjust(DateTime(yy, mm, dd, m / 60, m % 60, 0)); cfg.lastSlot = minuteStamp(rtc.now()); saveCfg(); break;
      }
      case 5: motorTest(); break;
      case 6: sensorTest(); redraw = true;
              if (waitOk("Nullfahrt", "Zurueck zum Blindfach.", "Nur mit leeren Faechern!")) { busy("Faehrt zur Null"); fault = !homeBack(); cfg.pocket = POCKETS; saveCfg(); }
              return;
      default: redraw = true; return;
    }
  }
}
void onPress() {
  if (fault) {              // Störung behoben: Position neu suchen. Eine angefangene Ausgabe wird zu Ende geführt, weil
                            // das Fach schon halb offen gewesen sein kann (sonst stimmen Schale und Plan nicht überein).
    bool dose = cfg.moving == 2 && !cfg.unconfirmed;
    busy("Suche Position"); fault = !recover(); redraw = true;
    if (fault) { if (dose) { cfg.moving = 2; saveCfg(); } }
    else if (dose) dispense();
  } else if (cfg.unconfirmed) {
    cfg.unconfirmed = 0; saveCfg();
    if (cfg.offer) { alarmStart = millis(); redraw = true; } else note("Danke!", 5000);
  } else if (cfg.offer) dispense();
  else menu();
}

// =====================================================================
void setup() {
  for (uint8_t i = 0; i < 4; i++) { pinMode(PIN_MOT[i], OUTPUT); digitalWrite(PIN_MOT[i], LOW); }
  pinMode(PIN_ENC_A, INPUT_PULLUP); pinMode(PIN_ENC_B, INPUT_PULLUP); pinMode(PIN_ENC_SW, INPUT_PULLUP);
  pinMode(PIN_SENSOR, INPUT_PULLUP); pinMode(PIN_BUZZER, OUTPUT);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_A), encISR, CHANGE);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_B), encISR, CHANGE);
  EEPROM.begin(256); EEPROM.get(0, cfg);
  SPI.setSCK(PIN_TFT_SCK); SPI.setTX(PIN_TFT_MOSI);
  tft.init(240, 320); tft.setRotation(1); tft.fillScreen(BG);
  Wire.setSDA(PIN_SDA); Wire.setSCL(PIN_SCL); Wire.begin();
  if (!rtc.begin()) { text(10, 100, 3, ST77XX_RED, "RTC fehlt!"); while (true) delay(1000); }
  if (rtc.lostPower()) rtc.adjust(DateTime(F(__DATE__), F(__TIME__)));
  if (cfg.magic != MAGIC || cfg.count < 1 || cfg.count > MAX_TIMES || cfg.pocket > POCKETS) {
    cfg = Settings(); cfg.magic = MAGIC; cfg.count = 1;
    cfg.minutes[0] = 8 * 60; cfg.minutes[1] = 13 * 60; cfg.minutes[2] = 18 * 60; cfg.minutes[3] = 22 * 60;
    cfg.pocket = POCKETS;                              // gilt als leer, bis "Nachfuellen" gewählt wurde
    cfg.lastSlot = minuteStamp(rtc.now()); saveCfg();
  }
  // Stromausfall während der Fahrt: Position unsicher. Nicht von allein fahren, sondern nachfragen.
  if (cfg.moving) fault = true;
  beep(60); alarmStart = millis();
}

void loop() {
  DateTime now = rtc.now();
  schedule(now);
  if (cfg.unconfirmed || cfg.offer || fault) {             // Erinnerung: 15 min alle 30 s, danach alle 5 min
    static uint32_t lastBeep = 0; uint32_t age = millis() - alarmStart;
    if ((int32_t)(lastBeep - alarmStart) < 0 || lastBeep == 0 || millis() - lastBeep >= (age < 900000UL ? 30000UL : 300000UL)) {
      lastBeep = millis(); remind();
    }
    static bool inv = false; bool w = (millis() / 500) % 2;   // Display blinkt (Hintergrundlicht hängt fest an 3V3)
    if (w != inv) { inv = w; tft.invertDisplay(inv); }
  } else { static uint32_t t = 0; if (millis() - t > 1000) { t = millis(); tft.invertDisplay(false); } }
  if (button() == SHORT) onPress();
  readEnc();
  homeScreen(now);
  delay(5);
}
