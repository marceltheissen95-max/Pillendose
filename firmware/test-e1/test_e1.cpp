// Test der E1-Firmware auf dem PC:  g++ -std=c++17 -O2 -Istub test_e1.cpp -o /tmp/test_e1 && /tmp/test_e1
#include <Arduino.h>
World W; unsigned char EE[256]; std::set<std::string> tooLong; std::string screen;
#include "../pillendose-e1/pillendose-e1.ino"
uint32_t RTC_DS3231::base = 1797984000;      // 23.12.2026 00:00
static int fails = 0;
#define CHECK(c, ...) do { if (!(c)) { fails++; printf("FEHLER Zeile %d: ", __LINE__); printf(__VA_ARGS__); printf("\n"); } } while (0)
uint32_t nowS() { return W.us/1000000; }
void boot() { memset((void*)&cfg, 0, sizeof cfg); fault = false; alarmStart = 0; noteUntil = 0; redraw = true; phase = 0; W.lastPhase = -1; for (int p : {5,7,26,29}) W.pin[p] = 0; setup(); }
void idle(uint32_t sec) { uint64_t e = W.us + (uint64_t)sec*1000000; while (W.us < e) { loop(); if (!cfg.unconfirmed && !cfg.offer && !fault && W.press.empty()) W.us += 900000; else W.us += 90000; } }
void press(double in = 0.2) { uint64_t a = W.us + (uint64_t)(in*1e6); W.press.push_back({a, a + 150000}); }
void click() { press(); uint64_t e = W.us + 600000; while (W.us < e) loop(); }
void fresh(double bias, double bl, double off) {   // frisch gefüllt, Blindfach vorne, 1x täglich 08:00
  uint64_t t = 86400ull*1000000; W = World(); W.us = t; W.bias = bias; W.backlash = bl; W.ring = W.motor = off;
  memset(EE, 0, 256); boot(); cfg.ready = 1; cfg.pocket = 0; cfg.lastSlot = minuteStamp(rtc.now()); saveCfg(); for (int i = 1; i <= 28; i++) W.full[i] = true; }
double misalign() { return std::fabs(W.slot() - cfg.pocket)*12.41; }
int main() {
  double worst = 0;
  // 1: 28 Tage normal, mit Sensor-Toleranz, Spiel und Startfehler
  for (double b : {-0.1, 0.0, 0.1}) for (double bl : {0.0, 0.05, 0.1}) for (double off : {-0.08, 0.0, 0.08}) {
    fresh(b, bl, off);
    for (int d = 1; d <= 28; d++) { idle(86400/3 + 600);
      CHECK(cfg.pocket == d && W.tray == std::multiset<int>{d}, "Tag %d: Fach %d, Schale %zu", d, cfg.pocket, W.tray.size());
      CHECK(cfg.unconfirmed, "keine Erinnerung"); if (d > 1) worst = std::max(worst, misalign()); else worst = std::max(worst, misalign());
      W.tray.clear(); click(); CHECK(!cfg.unconfirmed, "nicht bestaetigt"); idle(86400*2/3 - 600); }
    idle(86400); CHECK(W.tray.empty() && cfg.pocket == 28, "nach Fach 28");
    homeBack(); CHECK(cfg.pocket == 0 && misalign() < 2.5 || W.slot() > 28.8, "Nullfahrt %.2f", W.slot());
    double h = W.slot(); if (h > 15) h -= 29; worst = std::max(worst, std::fabs(h)*12.41); CHECK(W.badSteps == 0, "Schrittfolge"); }
  printf("1 Normalbetrieb 27 x 28 Tage: groesster Stellungsfehler %.2f Grad\n", worst);
  // 2: nicht bestätigt -> keine zweite Dosis
  fresh(0, .05, 0); idle(86400*3); CHECK(cfg.pocket == 1 && W.tray.size() == 1, "zweite Dosis ohne Bestaetigung (%zu)", W.tray.size());
  // 3: bestätigt, während die nächste schon fällig ist -> erst auf Knopfdruck
  fresh(0, .05, 0); idle(86400 + 86400/3 + 900); CHECK(W.tray.size() == 1 && cfg.offer, "kein Angebot"); W.tray.clear(); click(); CHECK(W.tray.empty() && cfg.offer, "ohne Druck"); click(); idle(60); CHECK(W.tray == std::multiset<int>{2}, "Angebot nicht ausgegeben");
  // 4: Strom zur Einnahmezeit weg
  fresh(0, .05, 0); idle(7*3600); W.us += 3600ull*1000000 + 1800ull*1000000; boot(); idle(60); CHECK(cfg.offer && W.tray.empty(), "30 min spaeter: nur nachfragen"); click(); idle(30); CHECK(W.tray.size() == 1, "Ausgabe auf Knopfdruck");
  fresh(0, .05, 0); idle(7*3600); W.us += 5*3600ull*1000000; boot(); idle(600); CHECK(!cfg.offer && W.tray.empty(), "4 h spaeter: verpasst");
  // 5: Klemmen
  fresh(0, .05, 0); W.jamAt = 0.4; idle(9*3600); CHECK(fault, "Klemmen nicht erkannt"); W.jamAt = 1e9; click(); idle(60); CHECK(!fault, "Neustart nach Klemmen"); if (cfg.offer) { click(); idle(30); } CHECK(W.tray == std::multiset<int>{1} && cfg.pocket == 1, "nach Klemmen: Fach %d Schale %zu", cfg.pocket, W.tray.size());
  // 6: Stromausfall an jeder Stelle der Ausgabe (Fach 1, 2, 28), danach Knopf drücken
  int n = 0;
  for (int day : {1, 2, 5, 28}) for (long at = 5; at < 7500; at += 83) { fresh(0, .05, 0);
    for (int i = 1; i < day; i++) { idle(9*3600); W.tray.clear(); click(); idle(15*3600); }
    W.cutAt = W.steps + at; bool cut = false;
    try { idle(8*3600 + 300); } catch (PowerCut&) { cut = true; }
    W.cutAt = -1; if (!cut) continue; n++;
    W.us += 120ull*1000000; W.press.clear(); boot(); size_t vorher = W.tray.size(); idle(5); CHECK(fault, "Position nicht als unsicher erkannt"); CHECK(W.tray.size() == vorher, "faehrt ohne Knopfdruck");
    for (int k = 0; k < 6 && (fault || cfg.offer); k++) { click(); idle(60); }
    CHECK(W.tray == std::multiset<int>{day}, "Tag %d Schnitt %ld: Schale %zu (erstes %d), Fach %d", day, at, W.tray.size(), W.tray.empty() ? 0 : *W.tray.begin(), cfg.pocket);
    CHECK(!fault && cfg.pocket == day, "Tag %d Schnitt %ld: Fach %d Stoerung %d", day, at, cfg.pocket, fault); }
  printf("6 Stromausfall waehrend der Ausgabe: %d Faelle\n", n);
  // 7: Sensor tot
  fresh(-0.3, .05, 0); idle(9*3600); CHECK(fault, "toter Sensor nicht erkannt"); CHECK(W.tray.size() <= 1, "toter Sensor: mehrere Faecher");
  // 8: Nullfahrt mit noch vollen Fächern öffnet keines
  for (int day = 1; day <= 27; day++) { fresh(0, .05, 0); for (int i = 1; i <= day; i++) { idle(9*3600); W.tray.clear(); click(); idle(15*3600); } size_t t0 = W.tray.size(); CHECK(homeBack(), "Nullfahrt"); CHECK(W.tray.size() == t0, "Nullfahrt von Fach %d hat ein volles Fach geoeffnet", day); }
  // 10: Menü: Motor testen und Nachfüllen aus beliebiger Stellung (alles leer), Abbruch beim Nachfüllen
  for (double off : {0.0, 0.3, 3.4, 12.9, 28.6}) { fresh(0, .05, 0); for (int i = 1; i <= 28; i++) W.full[i] = false; W.ring = W.motor = off; cfg.pocket = POCKETS;
    press(0.2); press(4.0); press(100.0); motorTest(); W.press.clear(); CHECK(screen.find("28 von 28") != std::string::npos, "Motortest ab %.1f: %s", off, screen.c_str());
    press(0.2); press(40.0); press(45.0); refill(); W.press.clear(); double h = W.slot(); if (h > 15) h -= 29; CHECK(!fault && cfg.pocket == 0 && std::fabs(h) < 0.2, "Nachfuellen ab %.1f: Lage %.2f", off, h); }
  fresh(0, .05, 0); for (int i = 1; i <= 5; i++) { idle(9*3600); W.tray.clear(); click(); idle(15*3600); }
  press(0.2); { uint64_t a = W.us + 40000000; W.press.push_back({a, a + 1500000}); } refill(); W.press.clear(); W.us += 2000000; button();
  CHECK(!fault && cfg.pocket == 5 && misalign() < 2.5 && W.tray.empty(), "Abbruch Nachfuellen: Fach %d, %.2f", cfg.pocket, misalign());
  // 9: alle Textzeilen
  cfg.pocket = 0; press(0.2); W.us += 0; W.press.clear();
  press(0.2); showFillPlan();
  for (auto &s : tooLong) printf("zu lang fuer das Display: '%s'\n", s.c_str()); fails += tooLong.size();
  printf(fails ? "%d FEHLER\n" : "alles bestanden (%d Fehler)\n", fails); return fails != 0;
}
