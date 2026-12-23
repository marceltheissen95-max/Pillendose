/*
  Pillendose E2 – modulares Gerät, Ø 15 cm: 1 bis 3 stapelbare Ringe mit je 21 Fächern, ein Motor
  -----------------------------------------------------------------------------------------------
  Hardware (alles gesteckt, kein Löten), Anschlussplan: docs/e2/Anschluss.md
    Raspberry Pi Pico MIT Stiftleisten
    OLED 0,96" SSD1306 I2C (siehe anzeige.h, dort austauschbar)
    KY-040 Drehgeber, DS3231 mit Knopfzelle, TCRT5000 (DO), Summer-Modul mit 9012-Transistor oder KY-006
    28BYJ-48 (5 V) + ULN2003 an VBUS, Versorgung über USB, 5 V / mind. 1 A

  Mechanik: Ritzel 10 Zähne -> Treiberring 90 Zähne (9:1). Der Treiberring hat 23 Teilungen, 22 davon mit Schlitz.
  Steht er auf einer ganzen Teilung, ist ein Schlitz unter dem Sensor (DO = HIGH). Bei Teilung 0 fehlt der Schlitz (Nullmarke).
  Schritt 1-21 leert Ring 1. Dann rastet Ring 2 von selbst ein und dreht mit (Schritt 22-42), danach Ring 3 (43-63).
  Fachnummer = Zahl der Teilungen seit dem Start.

  Sicherheitsregeln:
    * Neue Ausgabe nur, wenn die vorherige bestätigt wurde. Sonst lägen zwei Dosen in der Schale.
    * Mit aufgesetzten Ringen fährt das Gerät nie zur Nullmarke (volle Fächer der oberen Ringe kämen am Loch vorbei).
      Nullfahrt nur beim Nachfüllen, wenn alle Ringe abgenommen sind.
    * Nach Stromausfall oder Klemmen genügt der gespeicherte Abschnitt: höchstens 2 Teilungen zurück bis zur nächsten
      Kante, dann das angefangene Fach zu Ende. Nie von allein, immer erst nach Knopfdruck.
    * War das Gerät zur Einnahmezeit ohne Strom, wird bis 60 min danach gefragt, später nur "Verpasst" gezeigt.
    * Hat die Uhr ihre Zeit verloren (Knopfzelle leer), wird nichts ausgegeben, bis sie gestellt ist.

  Bedienung: Drehknopf drücken = eingenommen bzw. Menü. Lang drücken (0,8 s) = zurück.

  Arduino IDE:
    Boardverwalter-URL: https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json
    Board: "Raspberry Pi Pico/RP2040" -> "Raspberry Pi Pico"
    Bibliotheken (Adafruit): Adafruit SSD1306, Adafruit GFX Library, RTClib
*/
#include <Wire.h>
#include <EEPROM.h>
#include <RTClib.h>
#include "anzeige.h"

// ---------------- Pins Raspberry Pi Pico (Nummern = GP; Display-Pins stehen in anzeige.h) ----------------
const uint8_t PIN_MOT[4] = {2, 3, 4, 5};                               // ULN2003 IN1..IN4
const uint8_t PIN_ENC_A = 6, PIN_ENC_B = 7, PIN_ENC_SW = 8;            // KY-040 CLK, DT, SW
const uint8_t PIN_ENC_VCC = 9;                                         // speist den KY-040 (unter 1 mA)
const uint8_t PIN_BUZZER = 15;                                         // Summer: Signal (S, OUT oder I/O)
const uint8_t PIN_RTC_VCC = 17, PIN_RTC_SDA = 18, PIN_RTC_SCL = 19;    // DS3231 an I2C1, vom Pin 17 gespeist (wenige mA)
const uint8_t PIN_SENSOR = 22;                                         // TCRT5000 DO (HIGH = Schlitz)

// ---------------- Mechanik ----------------
const uint8_t SECTORS = 23, PER_RING = SECTORS - 2, MAX_RINGS = 3;
const float   SPS     = 4075.7729f * 9.0f / SECTORS;   // Halbschritte je Teilung = 1594,9
const uint16_t STEP_US = 3000, START_US = 4500;        // Halbschrittzeit im Lauf / beim Anfahren (3 ms = 29 mN·m am Motor)
const uint8_t RUETTELN = 4;                            // Rüttelbewegungen nach der Ausgabe
const float   LUFT     = 0.055f;                       // Spiel je Mitnehmer in Teilungen (nur rückwärts wirksam)
const uint8_t RUCKE    = 20;                           // kurze schnelle Rucke vor jedem Rütteln, lösen im Fach verkeilte Tabletten (4 reichten in der Simulation nicht)
const uint16_t RUCK_US = 2000;                         // Halbschrittzeit dabei
const float   RUCKWEG  = 0.05f;                        // Weg eines Rucks am Ring in Teilungen (1 mm), dazu kommt das Spiel
const uint8_t WENIG    = 3;                            // ab so wenigen vollen Fächern wird der Vorrat hervorgehoben

// ---------------- Einnahmen ----------------
const uint8_t  MAX_TIMES = 4;
const uint16_t LATE_MIN  = 60;     // so lange nach der Zeit wird eine versäumte Ausgabe noch angeboten

enum Stage : uint8_t { REST = 0,   // steht genau auf Teilung "pocket"
  FIRST = 1,                       // unterwegs zu pocket+1, noch vor der Mitte des Stegs
  SECOND = 2,                      // unterwegs, hinter der Mitte des Stegs
  SHAKE = 3,                       // pocket ist erreicht und wird gerüttelt
  BACK = 4 };                      // fährt nach einer Störung vom Steg zum alten Schlitz zurück
struct Settings {
  uint16_t magic;
  uint8_t  count;
  uint16_t minutes[MAX_TIMES];
  uint8_t  rings;                  // aufgesetzte Ringe
  uint8_t  pocket;                 // zuletzt geleertes Fach (0 = Start, total() = leer)
  uint8_t  stage;                  // siehe Stage; alles außer REST beim Einschalten = Strom fiel während der Fahrt aus
  uint8_t  tries;                  // vergebliche Versuche am selben Fach
  uint16_t web;                    // gemessene Stegbreite in Halbschritten (0 = noch nicht gemessen)
  uint8_t  unconfirmed;            // 1 = Dosis liegt noch unbestätigt in der Schale
  uint8_t  offer;                  // 1 = fällige Ausgabe wartet auf Knopfdruck
  uint8_t  rev;                    // 1 = Motor dreht andersherum (wird beim Einrichten gewählt)
  uint8_t  ready;                  // 1 = Ersteinrichtung erledigt
  uint32_t lastSlot;               // letzte bearbeitete Einnahmezeit (Minuten-Zeitstempel)
};
const uint16_t MAGIC = 0x4541;     // Aufbau der gespeicherten Daten
Settings cfg;

RTC_DS3231 rtc;
volatile int16_t encDelta = 0;
bool     fault = false;            // Klemmt / Sensor sieht keine Kante / Strom fiel während der Fahrt aus
bool     clockLost = false;        // Uhr muss gestellt werden
uint32_t alarmStart = 0;
uint32_t noteUntil = 0;
const char *noteText = "";
bool     redraw = true;

uint8_t total() { return cfg.rings * PER_RING; }
uint8_t ringOf(uint8_t p) { return p ? (p - 1) / PER_RING + 1 : 1; }
void saveCfg() { EEPROM.put(0, cfg); EEPROM.commit(); }
void setStage(uint8_t s) { if (cfg.stage != s) { cfg.stage = s; saveCfg(); } }
uint32_t minuteStamp(const DateTime &t) { return t.unixtime() / 60; }

// =====================================================================
//  MOTOR
// =====================================================================
static const uint8_t HALF[8] = {0b0001, 0b0011, 0b0010, 0b0110, 0b0100, 0b1100, 0b1000, 0b1001};
uint8_t  phase = 0;
uint16_t stepDelay = START_US;
void motorOff() { for (uint8_t i = 0; i < 4; i++) digitalWrite(PIN_MOT[i], LOW); stepDelay = START_US; }
void step1(int8_t dir) {
  phase = (phase + ((dir > 0) != (cfg.rev != 0) ? 1 : 7)) & 7;
  for (uint8_t i = 0; i < 4; i++) digitalWrite(PIN_MOT[i], (HALF[phase] >> i) & 1);
  delayMicroseconds(stepDelay);
  if (stepDelay > STEP_US) stepDelay -= 15;          // sanft anfahren
}
void run(int32_t n) { int8_t d = n < 0 ? -1 : 1; for (int32_t i = abs(n); i > 0; i--) step1(d); }
void reversePause() { delay(60); stepDelay = START_US; }
int32_t part(float t) { return lroundf(t * SPS); }   // Teilungen -> Halbschritte

// Sensor mit Hysterese: Wechsel gilt erst nach 12 gleichen Schritten (0,12° am Treiberring)
const uint8_t EDGE_LAG = 12;
struct Edge {
  bool state; uint8_t cnt = 0;
  Edge() { state = digitalRead(PIN_SENSOR); }
  Edge(bool s) { state = s; }
  bool changed() {
    if (digitalRead(PIN_SENSOR) != state) { if (++cnt >= EDGE_LAG) { state = !state; cnt = 0; return true; } }
    else cnt = 0;
    return false;
  }
};
int32_t webW() { return cfg.web ? cfg.web : part(0.5f); }
void learnWeb(int32_t w) { if (w > SPS * 0.25f && w < SPS * 0.75f) cfg.web = cfg.web ? (3 * cfg.web + w) / 4 : w; }

// Fährt höchstens "max" Teilungen bis zur nächsten Kante. Ohne Kante geht es dieselbe Strecke zurück, damit
// wiederholte Versuche nicht wandern.
bool seekEdge(int8_t dir, float max, bool slot) {      // slot = Ausgangslage, die der Aufrufer annimmt
  stepDelay = START_US;
  Edge e(slot); int32_t k = 0, lim = part(max);
  while (k < lim) { step1(dir); k++; if (e.changed()) return true; }
  reversePause(); run(-dir * k); motorOff(); return false;
}
// Rückwärts über die nächste Kante und 0,2 Teilungen weiter. Steht der Ring genau auf einer Kante, flackert der Sensor;
// deshalb muss er danach wirklich umgeschaltet haben, sonst geht die Suche weiter.
const float DAHINTER = 0.2f;
bool seekBack(float max, bool slot) {                 // slot = false: Ziel ist der alte Schlitz, dort gilt gleich Abschnitt FIRST
  for (uint8_t i = 0; i < 3; i++) {
    if (!seekEdge(-1, max, slot)) return false;
    run(-part(DAHINTER / 2));
    if (!slot && digitalRead(PIN_SENSOR)) setStage(FIRST);
    stepDelay = START_US; run(-part(DAHINTER / 2)); reversePause();
    if (digitalRead(PIN_SENSOR) != slot) return true;
    if (cfg.stage == FIRST) setStage(BACK);
  }
  motorOff(); return false;
}
// Von Teilung "pocket" eine weiter. q = augenblicklicher Stand in Teilungen (0 = steht genau, sonst nach recover()).
// Das Ziel wird aus den Schlitzkanten berechnet, damit fallen Schaltschwelle und Getriebespiel heraus. true = angekommen.
bool advanceOne(float q = 0) {
  uint8_t from = cfg.pocket % SECTORS;
  bool toNull = from == SECTORS - 1;                 // Ziel ist die Nullmarke: dort kommt kein Schlitz, nur die Kante davor zählt
  bool exact = cfg.stage == REST;                    // steht genau auf der Teilung: dann muss die erste Kante bei 0,25 kommen
  if (cfg.stage != SECOND) setStage(FIRST);          // stage geht nie zurück: sonst wäre ein zweiter Stromausfall mehrdeutig
  Edge e(from != 0 && fabsf(q) < 0.25f);             // Lage, die zu q gehört; beim Flackern auf einer Kante zählt nicht der Zufallswert
  int32_t pos = part(q), leave = -1, enter = -1, target = part(1);
  while (pos < target) {
    step1(1); pos++;
    if (e.changed()) {
      if (!e.state) { if (exact && pos < part(0.1f)) break;               // viel zu früh: Sensor gestört
        if (enter < 0 && pos < part(0.5f)) { leave = pos - EDGE_LAG; if (toNull) target = leave + (webW() + part(1)) / 2; } }
      else if (enter < 0 && !toNull && (from == 0 || pos > (leave >= 0 ? leave + part(0.2f) : part(0.45f)))) {
        enter = pos - EDGE_LAG;
        if (leave >= 0) { learnWeb(enter - leave); target = (leave + enter) / 2 + part(0.5f); }
        else target = enter + (part(1) - webW()) / 2;                     // von der Nullmarke oder aus dem Steg: halbe Schlitzbreite weiter
      }
    }
    if (cfg.stage == FIRST && (leave >= 0 ? pos >= leave + webW() / 2 : from == 0 && pos >= part(0.5f))) { setStage(SECOND); stepDelay = START_US; }
    if (leave < 0 && enter < 0 && from != 0 && q > -0.4f && pos >= part(q + 0.45f) && pos >= part(0.45f)) break;   // Ende des Schlitzes nicht gesehen: nicht weiter öffnen
  }
  if (toNull ? leave < 0 : enter < 0) {              // keine Kante gekommen: klemmt oder Sensor gestört
    // Gleich in den alten Schlitz zurück. Gelingt das, ist die Lage beim nächsten Versuch eindeutig (FIRST), sonst steht der Sensor.
    if (leave >= 0 && from != 0) { reversePause(); seekBack(1.2f, false); }
    motorOff(); return false;
  }
  return true;
}
// Kurze Rucke von der Mitte nach hinten und wieder vor. Der Ring wird dabei plötzlich mitgenommen und gestoppt.
void jerk() {
  int32_t w = part(RUCKWEG + LUFT * ringOf(cfg.pocket));
  for (uint8_t i = 0; i < 2 * RUCKE; i++) { delay(30); stepDelay = RUCK_US; run(i % 2 ? w : -w); }
  reversePause();
}
// Löst hängende Tabletten: zurück (dort liegt nur das schon geleerte Fach) und ein kleines Stück über die Mitte hinaus.
// Beim ersten Rückweg muss der Anfang des Zielschlitzes nach etwa 0,3 Teilungen kommen. Kommt er viel früher, war der Ring
// kurz vor dem Ziel stehen geblieben: false.
bool shake() {
  int32_t a = part(0.60f + LUFT), o = part(0.05f), k = 0;
  jerk(); jerk(); run(o); reversePause();
  Edge e(true);
  while (k < part(0.2f)) { step1(-1); k++; if (e.changed() && cfg.pocket % SECTORS) return false; }
  run(k - a - o); reversePause(); run(a + o);
  for (uint8_t i = 1; i < RUETTELN; i++) { reversePause(); run(-o); jerk(); run(-a); reversePause(); run(a + o); }
  reversePause(); run(-o);                                       // endet auf der Mitte
  return true;
}
// Angefangenes Fach nach Stromausfall oder Klemmen zu Ende bringen, ohne Nullfahrt. Gespeicherter Abschnitt und Sensor sagen
// zusammen, wo der Treiberring steht (0 = altes Fach, 1 = Ziel; Schlitze reichen je 0,25 um eine Teilung herum):
//   Steg              -> rückwärts in den alten Schlitz, dann neu anfahren
//   Schlitz, SECOND   -> Zielschlitz: rückwärts bis vor seinen Anfang (0,75), dann neu anfahren
//   Schlitz, FIRST    -> noch im alten Schlitz: einfach weiterfahren
//   Schlitz, BACK     -> eins von beiden: Das Ende des alten Schlitzes kommt vorwärts sofort, das des Zielschlitzes viel später
//   Start auf Null    -> kein alter Schlitz vorhanden: vorwärts bis zum Zielschlitz
// Die Abschnitte sind so gewählt, dass auch ein weiterer Stromausfall mittendrin richtig gedeutet wird.
bool finishMove() {
  if (cfg.stage == SHAKE) { cfg.pocket--; cfg.stage = SECOND; saveCfg(); }
  uint8_t from = cfg.pocket % SECTORS; bool toNull = from == SECTORS - 1, slot = digitalRead(PIN_SENSOR);
  float half = webW() / SPS / 2;
  if (from == 0) {
    if (!slot) { if (cfg.stage == FIRST) return advanceOne(); if (!seekEdge(1, 0.65f, false)) return false; reversePause(); run(part(0.05f)); reversePause(); }
    return seekBack(0.6f, true) && advanceOne(0.5f + half - DAHINTER);
  }
  if (slot && cfg.stage == BACK && !toNull) { if (seekEdge(1, 0.25f, true)) slot = false; else setStage(SECOND); reversePause(); }
  if (slot) {
    if (cfg.stage == SECOND && !toNull) return seekBack(0.6f, true) && advanceOne(0.5f + half - DAHINTER);
    if (cfg.tries) return seekBack(0.6f, true) && advanceOne(-0.5f + half - DAHINTER);     // Klemmte schon: erst prüfen, ob der Sensor schaltet
    return advanceOne();
  }
  uint8_t before = cfg.stage; setStage(BACK);
  if (!seekBack(1.2f, false)) { setStage(before); return false; }
  return advanceOne(0.5f - half - DAHINTER);
}
// Beim Start von der Null fehlt der alte Schlitz als Bezug, dort gibt es deshalb keinen zweiten Versuch.
bool giveUp() { return cfg.tries >= (cfg.stage != SHAKE && cfg.pocket % SECTORS == 0 ? 1 : 3); }
// Nullfahrt, NUR OHNE RINGE: Mitte des langen Stegs suchen, zuletzt vorwärts anfahren (Spiel). Danach passt Ring 1 auf den Mitnehmer.
bool homeBare() {
  stepDelay = START_US;
  Edge e; int32_t dark = -1, w0 = 0, last = -1; uint8_t n = 0;
  for (int32_t i = 0; i < part(SECTORS * 2 + 4); i++) {
    step1(1);
    if (e.changed()) {
      if (!e.state) dark = EDGE_LAG;
      else { if (dark >= 0) { last = dark - EDGE_LAG; if (last > part(0.25f) && last < part(0.75f)) {     // kürzere sind Flackern auf einer Kante
          if (!n || last < w0) w0 = last; n++; } } dark = -1; }
      if (n == 3) cfg.web = w0;                                              // drei normale Stege gemessen
    } else if (dark >= 0) dark++;
    if (n >= 3 && dark >= (webW() + part(1)) / 2) { motorOff(); return true; }
  }
  motorOff(); return false;
}
// Ring 1 liegt frisch auf: kurz hin und her, damit der Mitnehmer sicher in die Nut fällt. Über dem Loch steht dabei das leere Feld R.
void engage() { stepDelay = START_US; for (uint8_t i = 0; i < 3; i++) { run(-part(0.18f)); reversePause(); run(part(0.21f)); reversePause(); run(-part(0.03f)); reversePause(); } motorOff(); }

// =====================================================================
//  EINGABE, TON
// =====================================================================
volatile uint8_t encLast = 3;
void encISR() {      // zählt je Raste (4 Takte); in der Raststellung (beide HIGH) wird neu abgeglichen, damit nichts verrutscht
  static int8_t acc = 0;
  static const int8_t tbl[16] = {0,-1,1,0, 1,0,0,-1, -1,0,0,1, 0,1,-1,0};
  uint8_t s = (digitalRead(PIN_ENC_A) << 1) | digitalRead(PIN_ENC_B);
  acc += tbl[(encLast << 2) | s]; encLast = s;
  if (s == 3) { if (acc >= 2) encDelta++; else if (acc <= -2) encDelta--; acc = 0; }
}
// Jede Anzeige außer dem Startbild schließt sich nach 3 Minuten ohne Eingabe. Sonst würde ein offen gelassenes Menü die
// nächste Ausgabe verhindern (gefunden im Massentest).
const uint32_t IDLE_MS = 180000UL;
uint32_t lastInput = 0;
bool idle() { return millis() - lastInput > IDLE_MS; }
int readEnc() { noInterrupts(); int d = encDelta; encDelta = 0; interrupts(); if (d) lastInput = millis(); return d; }
enum Btn { NONE, SHORT, LONG };
Btn button() {      // kurz = beim Loslassen, lang = nach 0,8 s
  static bool down = false, fired = false; static uint32_t t = 0;
  bool s = digitalRead(PIN_ENC_SW) == LOW; if (s) lastInput = millis();
  if (s && !down && millis() - t > 40) { down = true; fired = false; t = millis(); }
  else if (s && down && !fired && millis() - t > 800) { fired = true; return LONG; }
  else if (!s && down && millis() - t > 40) { down = false; t = millis(); if (!fired) return SHORT; }
  return NONE;
}
bool waitOrPress(uint16_t ms) {      // wartet, bricht aber ab, sobald der Knopf gedrückt wird
  for (uint32_t t = millis(); millis() - t < ms; delay(5)) if (digitalRead(PIN_ENC_SW) == LOW) return true;
  return false;
}
// Pin in Ruhe hochohmig: so schweigen KY-006 und auch Module mit Transistor, die bei LOW tönen (Modul dann an 3,3 V, nie an 5 V)
void buzzerOff() { noTone(PIN_BUZZER); pinMode(PIN_BUZZER, INPUT); }
void remind() {                      // 3 Töne; ein Knopfdruck währenddessen geht nicht verloren
  for (uint8_t i = 0; i < 3; i++) {
    tone(PIN_BUZZER, 2700); bool p = waitOrPress(150); buzzerOff();
    if (p || waitOrPress(100)) return;
  }
}
void beep(uint16_t ms, uint16_t f = 2700) { tone(PIN_BUZZER, f); delay(ms); buzzerOff(); }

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

// Fach ausgeben bzw. nach Störung zu Ende bringen. Erst nach bestätigter vorheriger Dosis aufrufen.
void dispense(bool resume = false) {
  cfg.offer = 0;
  if (!resume && cfg.pocket >= total()) { saveCfg(); note("LEER!", 60000UL); beep(400, 1500); return; }
  anzMeldung(resume ? "Suche Position ..." : "Ausgabe ..."); saveCfg();
  bool ok = resume ? finishMove() : advanceOne();
  if (ok) { cfg.pocket++; cfg.unconfirmed = 1; cfg.stage = SHAKE; saveCfg(); ok = shake(); }
  if (ok) { cfg.stage = REST; cfg.tries = 0; } else cfg.tries++;
  fault = !ok;
  motorOff(); saveCfg();
  alarmStart = millis(); redraw = true;
}

// wird jede Runde aufgerufen
void schedule(const DateTime &now) {
  if (clockLost || !cfg.ready) return;
  uint32_t due = lastDueStamp(now), st = minuteStamp(now);
  if (due > cfg.lastSlot) {                           // neue Einnahmezeit erreicht
    cfg.lastSlot = due;
    bool ask = st - due <= LATE_MIN && (fault || cfg.unconfirmed || st != due);   // Störung, alte Dosis liegt noch, Strom war weg
    if (cfg.pocket >= total() && !fault) note("LEER!", 3600000UL);
    else if (ask)                  { cfg.offer = 1; alarmStart = millis(); redraw = true; }
    else if (st == due)            { dispense(); return; }                        // pünktlich
    else                           note("Verpasst!", 3600000UL);
    saveCfg();
  }
  if (cfg.offer && st > cfg.lastSlot + LATE_MIN) { cfg.offer = 0; saveCfg(); note("Verpasst!", 3600000UL); }
}

// =====================================================================
//  ANZEIGE (Inhalt; gezeichnet wird in anzeige.h)
// =====================================================================
const char *FUSS = "Kurz=OK lang=zurück";
void hhmm(char *b, uint16_t m) { sprintf(b, "%02u:%02u", (m / 60) % 100, m % 60); }
void homeScreen(const DateTime &now) {
  static uint16_t lastMin = 0xFFFF; static bool lastNote = false;
  bool nt = (int32_t)(noteUntil - millis()) > 0; uint16_t m = now.hour() * 60 + now.minute();
  if (!redraw && m == lastMin && nt == lastNote) return;
  redraw = false; lastMin = m; lastNote = nt;
  char uhr[12], t[12], n[32] = "", v[32]; hhmm(uhr, m);
  uint16_t in; int i = nextDoseIndex(now, in); uint8_t voll = total() - cfg.pocket;
  if (i >= 0) { hhmm(t, cfg.minutes[i]); sprintf(n, "Nächste Dosis %s", t); }
  sprintf(v, "Voll: %u von %u", voll, total());
  StartBild s = {uhr, n, v, "", "", voll <= WENIG};
  if (!cfg.ready)           { s.gross = "Neu"; s.klein = "Drücken = einrichten"; }
  else if (clockLost)       { s.gross = "Uhr falsch"; s.klein = "Drücken = stellen"; }
  else if (fault)           { s.gross = "Störung!"; s.klein = giveUp() ? "Drücken = Hilfe" : "Drücken = weiter"; }
  else if (cfg.unconfirmed) { s.gross = "EINNEHMEN"; s.klein = "Genommen? Drücken"; }
  else if (cfg.offer)       { s.gross = "Fällig"; s.klein = "Drücken = ausgeben"; }
  else if (nt)              { s.gross = noteText; s.klein = voll ? "" : "Bitte nachfüllen"; }
  anzStart(s, m % 4);
}
bool waitOk(const char *a, const char *b, const char *c, const char *d = "", bool patient = false) {   // kurz = OK, lang = abbrechen; patient = ohne Zeitgrenze
  anzFrage(a, b, c, d, FUSS);
  lastInput = millis();
  while (patient || !idle()) { Btn k = button(); if (k == SHORT) return true; if (k == LONG) return false; delay(2); }
  return false;
}
int editValue(const char *title, int val, int minV, int maxV, int stepV, bool asTime) {
  int old = val; char b[12]; bool dirty = true;
  while (!idle()) {
    int d = readEnc(), n = maxV - minV + 1;
    if (d) { val += d * stepV; while (val < minV) val += n; while (val > maxV) val -= n; dirty = true; }
    if (dirty) { if (asTime) hhmm(b, val); else sprintf(b, "%d", val); anzWert(title, b, FUSS); dirty = false; }
    Btn k = button(); if (k == SHORT) return val; if (k == LONG) return old;
    delay(2);
  }
  return old;
}
void showFillPlan() {                 // welches Fach gehört zu welchem Termin
  static const char *WD[] = {"So","Mo","Di","Mi","Do","Fr","Sa"};
  DateTime now = rtc.now(); uint8_t page = 0; const uint8_t PER = 5;
  while (true) {
    DateTime t = now; uint16_t in; char b[PER][32], hm[12]; const char *z[PER]; uint8_t rows = 0;
    for (uint8_t n = cfg.pocket + 1, k = 0; n <= total() && k < (page + 1) * PER; n++, k++) {
      int i = nextDoseIndex(t, in); t = t + TimeSpan((int32_t)in * 60);
      if (k >= page * PER) { hhmm(hm, cfg.minutes[i]); sprintf(b[rows], "%2u: %s %02u.%02u. %s", n, WD[t.dayOfTheWeek()], t.day(), t.month(), hm); z[rows] = b[rows]; rows++; }
    }
    anzListe("Fach: Termin (drehen)", z, rows, -1);
    while (true) {
      int d = readEnc();
      if (d > 0 && (page + 1) * PER < total() - cfg.pocket) { page++; break; }
      if (d < 0 && page > 0) { page--; break; }
      if (button() != NONE || idle()) return;
      delay(2);
    }
  }
}

// ---------------- Abläufe ----------------
void refill(bool force = false) {
  if (!force && (cfg.unconfirmed || fault)) { waitOk("Geht nicht", "Erst Schale leeren", "und bestätigen."); return; }
  if (!waitOk("Nachfüllen 1/3", "ALLE Ringe abnehmen!", "Sonst fallen", "Tabletten heraus.")) return;
  cfg.pocket = total(); cfg.offer = 0; cfg.stage = REST; cfg.tries = 0; cfg.unconfirmed = 0; fault = false; saveCfg();   // gilt als leer, bis alles fertig ist (auch bei Abbruch oder Stromausfall)
  anzMeldung("Motor fährt ...");
  if (!homeBare()) { waitOk("Fehler", "Sensor sieht keine", "Nullmarke. Menü:", "Motor testen"); return; }
  lastInput = millis();
  int r = editValue("2/3 Wie viele Ringe?", cfg.rings, 1, MAX_RINGS, 1, false);
  if (idle()) return;
  cfg.rings = r; cfg.pocket = total(); saveCfg();
  char b[24]; sprintf(b, r > 1 ? "R1 bis R%d nach vorn," : "R%d nach vorn,", r);
  if (!waitOk("3/3 Füllen, aufsetzen", b, "Fächer 1, 2, 3 ...", "füllen, aufsetzen.", true)) return;
  anzMeldung("Ring rastet ein ..."); engage();
  cfg.pocket = 0; cfg.stage = REST; cfg.unconfirmed = 0; cfg.offer = 0; fault = false;
  cfg.lastSlot = minuteStamp(rtc.now()); saveCfg(); showFillPlan();
}
void extraDose() {
  if (cfg.unconfirmed || fault || clockLost) { waitOk("Geht nicht", "Erst Schale leeren", "und bestätigen."); return; }
  if (!waitOk("Jetzt ausgeben?", "Nächstes Fach sofort.", "Es fehlt später", "im Plan.")) return;
  dispense();
}
// Von oben gesehen muss sich der Treiberring rechts herum drehen. Drehen am Knopf kehrt um, Drücken bestätigt.
bool checkDirection() {
  anzFrage("Drehrichtung", "Dreht rechts herum?", "Ja: Knopf drücken", "Nein: Knopf drehen", "Lang = zurück");
  lastInput = millis(); readEnc(); stepDelay = START_US;
  while (true) {
    step1(1);
    if (readEnc()) { cfg.rev = !cfg.rev; saveCfg(); reversePause(); }
    Btn k = button(); if (k != NONE || idle()) { motorOff(); return k == SHORT; }
  }
}
void sensorTest() {                   // zum Einstellen des Drehwiderstands auf dem TCRT5000
  bool first = true, old = false; lastInput = millis();
  while (button() == NONE && !idle()) {
    int d = readEnc(); if (d) { run((int32_t)constrain(d, -5, 5) * 60); motorOff(); }
    bool s = digitalRead(PIN_SENSOR);
    if (first || s != old) anzWert("Sensor: Knopf drehen", s ? "OFFEN" : "STEG", "Drücken = fertig");
    first = false; old = s; delay(10);
  }
}
// Ohne Ringe: Drehrichtung wählen, dann eine volle Umdrehung mit Zählung der Schlitze.
bool motorTest() {
  if (cfg.unconfirmed || fault) { waitOk("Geht nicht", "Erst Schale leeren", "und bestätigen."); return false; }
  if (!waitOk("Motor testen", "ALLE Ringe abnehmen!", "Danach neu füllen.")) return false;
  cfg.pocket = total(); cfg.offer = 0; cfg.web = 0; saveCfg();
  if (!checkDirection()) return false;
  while (true) {
    anzMeldung("Test läuft ...");
    bool ok = homeBare(); uint8_t n = 0, keep = cfg.pocket;
    cfg.pocket = 0;
    while (ok && n < SECTORS) { ok = advanceOne(); if (ok) { n++; cfg.pocket = n; } cfg.stage = REST; }
    cfg.pocket = keep; cfg.stage = REST; motorOff(); saveCfg();
    char b[32]; sprintf(b, "%u von %u erkannt", n, SECTORS);
    if (ok) { waitOk("Alles in Ordnung", b, ""); return true; }
    if (!waitOk("Fehler", b, "Weiter:", "Sensor einstellen")) return false;
    sensorTest();
  }
}
// Uhr und Zeiten werden nur übernommen, wenn alle Felder durchlaufen wurden (nicht nach Ablauf der 3 Minuten)
void editTimes() {
  uint16_t mi[MAX_TIMES]; memcpy(mi, cfg.minutes, sizeof mi);
  uint8_t c = editValue("Einnahmen pro Tag", cfg.count, 1, MAX_TIMES, 1, false);
  for (uint8_t i = 0; i < c; i++) { char t[16]; sprintf(t, "Einnahme %u", i + 1); mi[i] = editValue(t, mi[i], 0, 1439, 5, true); }
  if (idle()) return;
  cfg.count = c; memcpy(cfg.minutes, mi, sizeof mi);
  cfg.lastSlot = minuteStamp(rtc.now()); saveCfg();     // Änderung löst nichts rückwirkend aus
}
void editClock() {
  DateTime now = rtc.now();
  int m = editValue("Uhrzeit", now.hour() * 60 + now.minute(), 0, 1439, 1, true);
  int yy = editValue("Jahr", now.year() < 2026 ? 2026 : now.year(), 2026, 2099, 1, false), mm = editValue("Monat", now.month(), 1, 12, 1, false);
  static const uint8_t ML[] = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};
  int last = mm == 2 && yy % 4 == 0 ? 29 : ML[mm - 1];
  int dd = editValue("Tag", now.day() > last ? last : now.day(), 1, last, 1, false);
  if (idle()) return;
  rtc.adjust(DateTime(yy, mm, dd, m / 60, m % 60, 0)); clockLost = false; cfg.lastSlot = minuteStamp(rtc.now()); saveCfg();
}
// Erster Start: führt der Reihe nach durch alles, was vor dem Befüllen nötig ist
void firstSetup() {
  if (waitOk("Einrichten", "1 Uhr, 2 Zeiten,", "3 Motor. Noch keine", "Ringe aufsetzen!")) {
    editClock(); editTimes();
    if (!idle() && motorTest()) waitOk("Fertig!", "Jetzt im Menü", "Nachfüllen wählen.");
  }
  redraw = true;
  if (idle()) return;                                   // nicht zu Ende geführt: beim nächsten Druck von vorn
  cfg.lastSlot = minuteStamp(rtc.now()); cfg.ready = 1; saveCfg();
}
void menu() {
  static const char *items[] = {"Nachfüllen", "Jetzt ausgeben", "Füllplan", "Einnahmezeiten", "Uhr stellen", "Motor testen", "Zurück"};
  const int n = 7, VIEW = 5; int sel = 0;
  while (true) {
    int choice = -1; bool dirty = true;
    while (choice < 0) {
      if (idle()) { redraw = true; return; }
      int d = readEnc();
      if (d) { sel = ((sel + d) % n + n) % n; dirty = true; }
      if (dirty) { int top = sel < VIEW ? 0 : sel - VIEW + 1; anzListe("Menü", items + top, VIEW, sel - top); dirty = false; }
      Btn k = button(); if (k == SHORT) choice = sel; if (k == LONG) choice = n - 1;
      delay(2);
    }
    switch (choice) {
      case 0: refill(); redraw = true; return;
      case 1: extraDose(); redraw = true; return;
      case 2: showFillPlan(); break;
      case 3: editTimes(); break;
      case 4: editClock(); break;
      case 5: motorTest(); break;
      default: redraw = true; return;
    }
  }
}
void onPress() {
  redraw = true;
  if (!cfg.ready) firstSetup();
  else if (clockLost) editClock();
  else if (fault && giveUp()) { if (waitOk("Klemmt noch", "Schale leeren, Ringe", "abnehmen, prüfen und", "neu füllen.")) refill(true); }
  else if (fault) dispense(true);                       // das angefangene Fach kann schon halb offen gewesen sein, deshalb immer zu Ende führen
  else if (cfg.unconfirmed) {
    cfg.unconfirmed = 0; saveCfg();
    if (cfg.offer) alarmStart = millis(); else note("Danke!", 5000);
  } else if (cfg.offer) dispense();
  else menu();
}

// =====================================================================
void setup() {
  for (uint8_t i = 0; i < 4; i++) { pinMode(PIN_MOT[i], OUTPUT); digitalWrite(PIN_MOT[i], LOW); }
  pinMode(PIN_ENC_VCC, OUTPUT); digitalWrite(PIN_ENC_VCC, HIGH); pinMode(PIN_RTC_VCC, OUTPUT); digitalWrite(PIN_RTC_VCC, HIGH);
  pinMode(PIN_ENC_A, INPUT_PULLUP); pinMode(PIN_ENC_B, INPUT_PULLUP); pinMode(PIN_ENC_SW, INPUT_PULLUP);
  pinMode(PIN_SENSOR, INPUT_PULLUP); pinMode(PIN_BUZZER, INPUT);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_A), encISR, CHANGE);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_B), encISR, CHANGE);
  EEPROM.begin(256); EEPROM.get(0, cfg);
  delay(100); anzBegin();
  Wire1.setSDA(PIN_RTC_SDA); Wire1.setSCL(PIN_RTC_SCL);
  if (!rtc.begin(&Wire1)) { anzFrage("Fehler", "Uhr DS3231 fehlt.", "Kabel prüfen.", "", ""); while (true) { beep(100, 1500); delay(5000); } }
  clockLost = rtc.lostPower();
  if (cfg.magic != MAGIC || cfg.count < 1 || cfg.count > MAX_TIMES || cfg.rings < 1 || cfg.rings > MAX_RINGS || cfg.pocket > total() || cfg.stage > BACK) {
    cfg = Settings(); cfg.magic = MAGIC; cfg.count = 1; cfg.rings = 1;
    cfg.minutes[0] = 8 * 60; cfg.minutes[1] = 13 * 60; cfg.minutes[2] = 18 * 60; cfg.minutes[3] = 22 * 60;
    cfg.pocket = total();                              // gilt als leer, bis "Nachfüllen" gewählt wurde
    cfg.lastSlot = minuteStamp(rtc.now()); saveCfg();
  }
  if (cfg.stage != REST) fault = true;                 // Strom fiel während der Fahrt aus: nicht von allein fahren, sondern nachfragen
  beep(60); alarmStart = millis(); lastInput = millis();
}

void loop() {
  DateTime now = rtc.now();
  schedule(now);
  bool alarm = cfg.ready && (cfg.unconfirmed || cfg.offer || fault || clockLost);
  static bool inv = false, hell = true; static uint32_t lastBeep = 0;
  if (alarm) {                                         // Erinnerung: 15 min alle 30 s, danach alle 5 min
    uint32_t age = millis() - alarmStart;
    if ((int32_t)(lastBeep - alarmStart) < 0 || lastBeep == 0 || millis() - lastBeep >= (age < 900000UL ? 30000UL : 300000UL)) { lastBeep = millis(); remind(); }
  }
  bool w = alarm && (millis() / 500) % 2; if (w != inv) { inv = w; anzBlinken(inv); }
  bool h = alarm || millis() - lastInput < 120000UL; if (h != hell) { hell = h; anzHell(h); }
  if (button() == SHORT) onPress();
  readEnc();
  homeScreen(rtc.now());
  delay(5);
}
