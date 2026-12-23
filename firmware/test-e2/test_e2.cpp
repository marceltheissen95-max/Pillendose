// Massentest der E2: zufällige Geräte mit 1-3 Ringen. Ersteinrichtung und Nachfüllen über Knopf und Menü, dann Ausgabe aller Fächer
// mit Stromausfällen (auch mehrfach im selben Fach), Klemmen und hängendem Sensor. Aufruf: test_e2 <erste Nummer> <Anzahl>
#include <Arduino.h>
#include <map>
#include <vector>
#include <algorithm>
World W; unsigned char EE[256]; std::set<std::string> tooLong; std::string screen;
#include "../pillendose-e2/pillendose-e2.ino"
uint32_t RTC_DS3231::base = 1797984000; bool RTC_DS3231::lost = false;
static uint32_t R; static double rnd() { R ^= R << 13; R ^= R >> 17; R ^= R << 5; return R / 4294967296.0; }
static double uni(double a, double b) { return a + (b - a)*rnd(); }
static int ri(int a, int b) { return a + (int)(rnd()*(b - a + 1)); }
static uint64_t cur; static int DIR = 1;
void u_wait(double s) { cur += (uint64_t)(s*1e6); }
void u_turn(int n) { static const int G[4] = {0, 1, 3, 2}; static int q = 2; int d = n > 0 ? 1 : -1;
  for (int i = 0; i < abs(n)*4; i++) { q = (q + d*DIR + 4) % 4; W.ev.push_back({cur, 6, G[q] >> 1}); W.ev.push_back({cur, 7, G[q] & 1}); cur += (uint64_t)uni(3000, 9000); } cur += 60000; }
void u_press(double len = 0) { if (len == 0) len = uni(0.08, 0.35); W.ev.push_back({cur, 8, 0}); cur += (uint64_t)(len*1e6); W.ev.push_back({cur, 8, 1}); u_wait(uni(0.2, 0.6)); }
void u_begin() { cur = W.us + 300000; }
int way(int from, int to, int n) { int d = ((to - from) % n + n) % n; return rnd() < 0.5 && d ? d - n : d; }
static std::map<std::string, long> err, cnt; static double worst = 0; static long devNo; static int verbose = 0;
void fail(const std::string &w) { err[w]++; if (verbose++ < 10) printf("  Geraet %ld: %s (Fach %d, Abschnitt %d, Treiber %.2f, Ringe %.2f/%.2f/%.2f, Schale %zu, St %d Unb %d Ang %d Vers %d)\n", devNo, w.c_str(), cfg.pocket, cfg.stage, W.drv, W.ring[0], W.ring[1], W.ring[2], W.tray.size(), fault, cfg.unconfirmed, cfg.offer, cfg.tries); }
void boot() { memset((void*)&cfg, 0, sizeof cfg); fault = false; clockLost = false; alarmStart = noteUntil = 0; redraw = true; phase = 0; encDelta = 0; stepDelay = START_US; W.lastPhase = -1; for (int p : {2,3,4,5}) W.pin[p] = 0;
  W.pin[8] = 1; for (int i = 0; i < 3; i++) { button(); W.us += 60000; } setup(); W.isr = encISR; }
void runUser() { W.hangUs = cur + 900000000ull; while (!W.ev.empty()) loop(); for (int i = 0; i < 20; i++) loop(); W.hangUs = ~0ull; }
bool until(const char *s, double sec) { uint64_t e = W.us + (uint64_t)(sec*1e6); while (W.us < e) { if (screen.find(s) != std::string::npos) return true; loop(); } return false; }
static int FN; static bool seen, first; static double zero;
void place() { seen = screen.find("aufsetzen") != std::string::npos; zero = std::fabs(World::cent(W.drv));
  for (int i = 0; i < FN; i++) { W.ring[i] = uni(-0.015, 0.015); W.eng[i] = false; for (int k = 1; k <= 21; k++) W.full[i][k] = true; } W.rings = FN; W.open(); W.couple(); }
void device(long no) {
  devNo = no; R = 2654435761u*(uint32_t)(no + 1) | 1; for (int i = 0; i < 8; i++) rnd();
  W = World(); W.pin[6] = W.pin[7] = W.pin[8] = 1; W.rng = R ^ 0x5555; W.us = (uint64_t)uni(1, 48)*86400ull*1000000;
  W.bias = uni(-0.08, 0.08); W.backlash = uni(0.01, 0.12); W.slack = uni(0.03, 0.08); W.edgeNoise = uni(0, 0.02); W.stepLoss = rnd() < 0.3 ? uni(0, 0.004) : 0;
  for (double &e : W.slotErr) e = uni(-0.012, 0.012);
  W.mirrored = rnd() < 0.3; W.motor = W.drv = uni(0, 23); memset(EE, 0, 256); RTC_DS3231::lost = rnd() < 0.5; boot();
  int n = ri(1, 3), c = rnd() < 0.6 ? n : ri(1, 4); cnt["Geraete"]++; cnt["Ringe " + std::to_string(n)]++;
  // --- Ersteinrichtung: Uhr, Zeiten, Motor
  int y = ri(2026, 2035), mo = ri(1, 12), d = ri(1, 28), t = ri(0, 1439);
  DateTime nx(rtc.now()); int m0 = nx.hour()*60 + nx.minute(); u_begin(); u_press(); u_press();
  { DateTime q((uint32_t)(rtc.now().t + (cur - W.us)/1000000)); m0 = q.hour()*60 + q.minute(); }
  int w = way(m0, t, 1440); if (abs(w) > 720) w += w > 0 ? -1440 : 1440; if (w) u_turn(w); u_press(); { int y0 = std::max(2026, nx.year()); if (y != y0) u_turn(y - y0); } u_press();
  w = way(nx.month(), mo, 12); if (w) u_turn(w); u_press(); { static const int ML[] = {31,28,31,30,31,30,31,31,30,31,30,31}; int last = mo == 2 && y % 4 == 0 ? 29 : ML[mo-1]; w = way(std::min(nx.day(), last), d, last); } if (w) u_turn(w); u_press();
  uint64_t set = cur;
  std::set<int> ts; while ((int)ts.size() < c) { int v = 5*ri(0, 287); bool ok = true; for (int q : ts) if (abs(q - v) < 65 || 1440 - abs(q - v) < 65) ok = false; if (ok) ts.insert(v); }
  std::vector<int> tv(ts.begin(), ts.end()); w = way(1, c, 4); if (w) u_turn(w); u_press();
  for (int i = 0; i < c; i++) { w = way(cfg.minutes[i]/5, tv[i]/5, 288); if (w) u_turn(w); u_press(); }
  u_press(); u_wait(uni(3, 15)); if (W.mirrored) { u_turn(rnd() < 0.5 ? 1 : -1); u_wait(uni(3, 8)); } u_press(); u_wait(290); u_press(); u_press(); runUser();
  if (fault || cfg.count != c) fail("Ersteinrichtung");
  if (!cfg.ready || clockLost) { fail("Einrichten nicht fertig"); printf("   %s\n", screen.c_str()); return; }
  { double soll = (double)DateTime(y, mo, d, t/60, t%60, 0).t + ((double)W.us - (double)set)/1e6; if (std::fabs(soll - (double)rtc.now().t) > 90) fail("Uhr falsch gestellt"); }
  for (int i = 0; i < c; i++) if (cfg.minutes[i] != tv[i]) fail("Einnahmezeit falsch");
  // --- Nachfüllen: Menü, Ringe sind ab, Nullfahrt, Zahl der Ringe, füllen, aufsetzen
  auto fill = [&]() -> bool {
    W.rings = 0; for (int i = 0; i < 3; i++) W.eng[i] = false; W.tray.clear(); FN = n; seen = false;
    if (first) first = false; else u_begin(); u_press(); u_wait(150);                                   // bestätigt "Ringe abnehmen", wartet auf die Nullfahrt
    w = way(cfg.rings, n, 3); if (w) u_turn(w); u_press(); u_wait(uni(60, 900)); W.hook = place; W.ev.push_back({cur, 99, 0}); u_wait(5); u_press(); u_wait(30); u_press(); runUser();
    if (!seen) { fail("Nullfahrt"); printf("   %s\n", screen.c_str()); return false; }
    if (zero > 0.13) fail("Null ungenau"); if (cfg.pocket == 1 && cfg.unconfirmed && W.tray.count(1)) return true;                       // Einnahmezeit fiel genau in diese Minuten
    if (W.tray.size()) { fail("Faellt beim Aufsetzen"); return false; }
    if (!W.eng[0]) fail("Mitnehmer greift nicht");
    if (cfg.pocket || cfg.rings != n || fault) { fail("Nachfuellen"); return false; } return true; };
  u_begin(); u_press(); u_press(); first = true; if (!fill()) return;
  // --- Betrieb bis alles leer ist
  int next = 1, N = 21*n; uint64_t confirmAt = 0; uint32_t lastMin = 0, bootMin = minuteStamp(rtc.now()); long guard = 0; int mode = ri(0, 3);   // 0 ruhig, 1 Stromausfälle, 2 Klemmen, 3 Sensor hängt einmal
  int bad = mode >= 2 ? ri(1, N) : 0; bool broken = false;
  while (next <= N && ++guard < 600000) {
    DateTime now = rtc.now(); uint32_t mn = minuteStamp(now); int md = now.hour()*60 + now.minute();
    bool due = mn != lastMin && mn != bootMin && std::find(tv.begin(), tv.end(), md) != tv.end(); lastMin = mn;
    bool free0 = !cfg.unconfirmed && !cfg.offer && !fault && cfg.pocket < N; int p0 = cfg.pocket;
    if (mode == 1 && due && free0 && rnd() < 0.5) W.cutAt = W.steps + ri(1, rnd() < 0.5 ? 8500 : 80000);
    if (due && free0 && p0 + 1 == bad) { if (mode == 2) W.jamAt = W.motor + uni(0, 1.05); else W.stuck = ri(0, 1); broken = true; cnt[mode == 2 ? "Klemmer" : "Sensorfehler"]++; }
    auto cut = [&]() { cnt["Stromausfaelle"]++; W.ev.clear(); W.pin[8] = 1; confirmAt = 0; W.us += (uint64_t)((rnd() < 0.6 ? uni(1, 3000) : uni(3000, 200000))*1e6);
      size_t v = W.tray.size(); long st = W.steps; boot(); bool f = fault; if (f) for (int i = 0; i < 5; i++) loop(); if (f && (W.steps != st || W.tray.size() != v)) fail("faehrt nach Stromausfall von allein"); bootMin = lastMin = minuteStamp(rtc.now()); };
    auto check = [&]() { if (!W.err.empty()) { fail(W.err); return false; } if (W.tray.size() > 1) { fail("zwei Dosen in der Schale"); return false; }
      if (W.tray.size() == 1 && *W.tray.begin() != next) { fail("falsches Fach"); return false; } if (cfg.unconfirmed && !fault && W.tray.size() != 1) { fail("Einnahme gemeldet, Schale leer"); return false; } return true; };
    try { loop(); if (due) loop(); } catch (PowerCut&) { cut(); if (!check()) return; continue; }
    if (!check()) return;
    if (due && free0 && !broken && cfg.pocket != p0 + 1) fail("Ausgabe zur Einnahmezeit fehlt");
    if (due && !free0 && cfg.pocket != p0) fail("Ausgabe trotz offener Dosis");
    if (cfg.pocket != p0 && !fault && mode < 2) { double e = std::fabs(World::cent(W.ring[(cfg.pocket-1)/21] - ((cfg.pocket-1)%21 + 1)))*15.65; worst = std::max(worst, e); }
    if ((cfg.unconfirmed || cfg.offer || fault) && !confirmAt) confirmAt = W.us + (uint64_t)((rnd() < 0.85 ? uni(5, 3300) : uni(3300, 90000))*1e6);
    if (confirmAt && W.us >= confirmAt) {
      confirmAt = 0; if (!cfg.unconfirmed && !cfg.offer && !fault) continue;
      if (fault && broken && rnd() < 0.6) { W.jamAt = 1e9; W.stuck = -1; broken = false; }         // Benutzer behebt die Ursache (nicht immer beim ersten Mal)
      if (fault && giveUp()) { cnt["Aufgegeben und neu gefuellt"]++; W.jamAt = 1e9; W.stuck = -1; broken = false; bad = 0; u_begin(); u_press(); u_press(); first = true; if (!fill()) return; next = 1; continue; }
      bool u = cfg.unconfirmed, f = fault; if (u && !f) { W.tray.clear(); next++; cnt["Dosen"]++; }
      if (mode == 1 && !(u && !f) && rnd() < 0.5) W.cutAt = W.steps + ri(1, rnd() < 0.5 ? 8500 : 80000);                  // Stromausfall auch beim Weiterfahren
      u_begin(); u_press(); try { runUser(); } catch (PowerCut&) { W.hangUs = ~0ull; cut(); if (!check()) return; continue; }
      W.cutAt = -1; if (!check()) return;
      if (f && !broken && fault && cfg.tries == 0) fail("Stoerung nicht behebbar"); if (f && !fault) cnt["Stoerung behoben"]++;
      continue; }
    uint64_t nm = (uint64_t)(60 - rtc.now().t % 60)*1000000, st = (cfg.unconfirmed || cfg.offer || fault) ? std::min<uint64_t>(nm, 20000000) : nm;
    if (confirmAt > W.us) st = std::min(st, confirmAt - W.us); W.us += std::max<uint64_t>(st, 1000);
  }
  if (next <= N) fail("nicht alle Faecher ausgegeben"); if (W.badSteps) fail("Schrittfolge");
}
int main(int c, char **v) {
  { W = World(); W.pin[6] = W.pin[7] = W.pin[8] = 1; W.isr = encISR; u_begin(); u_turn(10); delay(3000); int r = readEnc(); if (r == -10) DIR = -1; else if (r != 10) { printf("Drehgeber %d\n", r); return 2; } }
  long a = c > 1 ? atol(v[1]) : 0, n = c > 2 ? atol(v[2]) : 100; setvbuf(stdout, 0, _IOLBF, 0);
  for (long i = a; i < a + n; i++) try { device(i); } catch (Hang&) { fail("Menue haengt"); printf("   Bildschirm: %s\n", screen.c_str()); } catch (PowerCut&) { fail("Test: Stromausfall an falscher Stelle"); W.cutAt = -1; }
  for (auto &e : cnt) printf("ZAHL %ld %s\n", e.second, e.first.c_str()); printf("GENAU %.2f Grad\n", worst);
  for (auto &s : tooLong) printf("ZU LANG %s\n", s.c_str());
  for (auto &e : err) printf("FEHLER %ld x %s\n", e.second, e.first.c_str()); return !err.empty();
}
