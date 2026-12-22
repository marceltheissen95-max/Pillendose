// Massentest der E1: viele zufällige Geräte. Jedes wird über Drehknopf und Menü eingestellt (Uhr, Zeiten, Nachfüllen)
// und gibt dann alle 28 Fächer aus. Aufruf: massentest_e1 <erste Nummer> <Anzahl>
#include <Arduino.h>
#include <map>
#include <vector>
World W; unsigned char EE[256]; std::set<std::string> tooLong; std::string screen;
#include "../pillendose-e1/pillendose-e1.ino"
uint32_t RTC_DS3231::base = 1797984000;
static uint32_t R; static double rnd() { R ^= R << 13; R ^= R >> 17; R ^= R << 5; return R / 4294967296.0; }
static double uni(double a, double b) { return a + (b - a)*rnd(); }
static int ri(int a, int b) { return a + (int)(rnd()*(b - a + 1)); }
static uint64_t cur; static int ab = 3;          // Zeitzeiger des Benutzers, Gebertakt
static const int GRAY[4] = {0b00, 0b01, 0b11, 0b10};
void u_wait(double s) { cur += (uint64_t)(s*1e6); }
static int DIR = 1;
void u_turn(int n) { static int q = 2; int d = n > 0 ? 1 : -1; for (int i = 0; i < abs(n)*4; i++) { q = (q + d*DIR + 4) % 4; int g = GRAY[q];
    W.ev.push_back({cur, 8, g >> 1}); W.ev.push_back({cur, 14, g & 1}); cur += (uint64_t)uni(3000, 9000); } cur += 60000; }
void u_press(double len = 0) { if (len == 0) len = uni(0.08, 0.35); W.ev.push_back({cur, 15, 0}); cur += (uint64_t)(len*1e6); W.ev.push_back({cur, 15, 1}); u_wait(uni(0.15, 0.6)); }
void u_begin() { cur = W.us + 300000; }
// kürzester bzw. zufälliger Weg im Kreis
int way(int from, int to, int n) { int d = ((to - from) % n + n) % n; return rnd() < 0.5 && d ? d - n : d; }
struct Res { long dev=0, turns=0, sets=0, doses=0, cuts=0, offers=0, menus=0; std::map<std::string,long> err; double worst=0; std::map<int,long> hist; } S;
static long devNo; static int verbose = 0;
void fail(const char *w) { S.err[w]++; if (verbose++ < 12) printf("  Geraet %ld: %s (Fach %d, Ring %.2f, Zeit %.0f, Schale %zu, St %d Unb %d Ang %d)\n", devNo, w, cfg.pocket, W.slot(), (double)rtc.now().t, W.tray.size(), fault, cfg.unconfirmed, cfg.offer); }
void boot() { memset((void*)&cfg, 0, sizeof cfg); fault = false; alarmStart = 0; noteUntil = 0; redraw = true; phase = 0; encDelta = 0; W.lastPhase = -1; for (int p : {5,7,26,29}) W.pin[p] = 0;
  W.pin[15] = 1; for (int i = 0; i < 3; i++) { button(); W.us += 60000; } setup(); }   // Neustart: auch der Knopfzustand beginnt von vorn
void runUser() { W.hangUs = cur + 600000000ull; while (!W.ev.empty()) loop(); for (int i = 0; i < 20; i++) loop(); W.hangUs = ~0ull; }
double pos() { double h = W.slot() - cfg.pocket; if (h > 14.5) h -= 29; return h; }
void device(long no) {
  devNo = no; R = 2654435761u * (uint32_t)(no + 1) | 1; for (int i = 0; i < 8; i++) rnd();
  W = World(); W.user = true; W.pin[8] = W.pin[14] = W.pin[15] = 1; W.rng = R ^ 0x5555;
  W.us = (uint64_t)uni(1, 48)*86400ull*1000000;               // millis()-Überlauf nach 49,7 Tagen kommt bei vielen Geräten mitten im Betrieb vor
  W.bias = uni(-0.12, 0.12); W.backlash = uni(0, 0.10); W.edgeNoise = uni(0, 0.02); W.stepLoss = rnd() < 0.3 ? uni(0, 0.01) : 0;
  for (double &e : W.slotErr) e = uni(-0.02, 0.02);
  W.mirrored = rnd() < 0.3; W.ring = W.motor = uni(0, 29);                              // Ring sitzt nach dem Zusammenbau irgendwo
  memset(EE, 0, 256); boot(); S.dev++;
  // --- Uhr stellen
  int y = ri(2026, 2035), mo = ri(1, 12), d = ri(1, 28), t = ri(0, 1439);
  int m0;
  auto item = [&](int idx) { u_press(); u_turn(rnd() < 0.5 ? idx : idx - 7); u_press(); };
  bool wiz = rnd() < 0.7;                                     // 70 % folgen der Ersteinrichtung, die anderen überspringen sie und nehmen das Menü
  u_begin(); u_press(); if (wiz) u_press(); else { u_press(1.2); runUser(); if (!cfg.ready) fail("Einrichten nicht uebersprungen"); u_begin(); }
  if (!wiz) item(4);
  DateTime nx((uint32_t)(rtc.now().t + (cur - W.us)/1000000)); m0 = nx.hour()*60 + nx.minute();
  // Startwert der Anzeige = Uhr beim Öffnen; der Benutzer dreht, bis die Anzeige stimmt
  W.us = W.us; { int w = way(m0, t, 1440); if (abs(w) > 720) w = w > 0 ? w - 1440 : w + 1440; u_turn(w ? w : 1440); } u_press(); u_turn(way(nx.day(), d, 31) ?: 31); u_press(); u_turn(way(nx.month(), mo, 12) ?: 12); u_press(); u_turn((y - nx.year()) ?: 76); u_press();
  if (!wiz) { u_press(1.0); runUser(); }
  uint64_t set = cur;
  auto checkClock = [&](uint64_t since) {                     // Uhr = eingestellter Wert + seitdem vergangene Zeit
    double soll = (double)DateTime(y, mo, d, t/60, t%60, 0).t + ((double)W.us - (double)since)/1e6, ist = rtc.now().t; if (std::fabs(ist - soll) > 90) fail("Uhr falsch gestellt"); };
  if (!wiz) { checkClock(set); }
  // --- Einnahmezeiten
  int cnt = ri(1, 4); std::set<int> ts; while ((int)ts.size() < cnt) { int v = 5*ri(0, 287); bool ok = true; for (int q : ts) if (abs(q - v) < 60 || 1440 - abs(q - v) < 60) ok = false; if (ok) ts.insert(v); }
  std::vector<int> tv(ts.begin(), ts.end()); if (rnd() < 0.5 && cnt > 1) std::swap(tv[0], tv[cnt-1]);
  if (!wiz) { u_begin(); item(3); }
  { int w = way(cfg.count, cnt, 4); if (w) u_turn(w); } u_press();
  for (int i = 0; i < cnt; i++) { int w = way(cfg.minutes[i]/5, tv[i]/5, 288); if (w) u_turn(w); u_press(); }
  auto motor = [&]() { u_press(); u_wait(uni(3, 20)); if (W.mirrored) { u_turn(rnd() < 0.5 ? 1 : -1); u_wait(uni(3, 10)); } u_press(); u_wait(120); u_press(); };
  if (wiz) { motor(); u_press(); runUser(); checkClock(set); S.turns += 56; if (fault || !cfg.ready) fail("Ersteinrichtung"); }
  else { u_press(1.0); runUser(); }
  S.sets += 5 + cnt;
  if (cfg.count != cnt) fail("Anzahl falsch"); for (int i = 0; i < cnt; i++) if (cfg.minutes[i] != tv[i]) fail("Einnahmezeit falsch");
  // --- Motortest (jedes 4. Gerät), Nachfüllen
  if (!wiz) { u_begin(); item(5); motor(); u_press(1.0); runUser(); S.turns += 56; if (fault) fail("Motortest"); }
  u_begin(); item(0); u_press(); u_wait(75); u_press(); u_press(); runUser(); S.turns++;
  if (fault || cfg.pocket != 0 || std::fabs(pos()) > 0.25) { fail("Nachfuellen: Blindfach nicht vorne"); return; }
  for (int i = 1; i <= 28; i++) W.full[i] = true; W.open(); if (W.tray.size()) { fail("Tabletten fallen beim Fuellen heraus"); return; }
  // --- Betrieb, bis alle 28 Fächer leer sind
  int next = 1; uint64_t confirmAt = 0; bool prevU = false; uint32_t lastMinute = 0; long guard = 0; bool powerWas = false; uint32_t bootMin = minuteStamp(rtc.now());
  double pc = rnd() < 0.5 ? 0.0004 : 0;                       // Stromausfälle (je Minute)
  while (next <= 28 && ++guard < 400000) {
    DateTime now = rtc.now(); uint32_t mn = minuteStamp(now); int md = now.hour()*60 + now.minute();
    bool due = mn != lastMinute && mn != bootMin && std::find(tv.begin(), tv.end(), md) != tv.end(); lastMinute = mn;
    bool free0 = !cfg.unconfirmed && !cfg.offer && !fault && cfg.pocket < 28, block0 = cfg.unconfirmed || fault; int p0 = cfg.pocket;
    if (due && pc > 0 && rnd() < 0.10) W.cutUs = W.us + (uint64_t)(uni(0, 11)*1e6);   // Ausfall gern während der Ausgabe
    else if (pc > 0 && rnd() < pc) W.cutUs = W.us + (uint64_t)(uni(0, 1)*1e6);
    size_t t0 = W.tray.size(); uint8_t u0 = cfg.unconfirmed;
    try { loop(); if (due) loop(); }
    catch (PowerCut&) { S.cuts++; powerWas = true; W.ev.clear(); W.pin[15] = 1; confirmAt = 0;
      double off = rnd() < 0.5 ? uni(1, 3000) : uni(3000, 200000); W.us += (uint64_t)(off*1e6);
      size_t v = W.tray.size(); long st = W.steps; W.steps = 0; boot(); W.lastPhase = -1; { DateTime q = rtc.now(); int qm = q.hour()*60 + q.minute(); int qp = cfg.pocket; loop(); loop(); if (std::find(tv.begin(), tv.end(), qm) != tv.end()) { W.steps = 0; v = W.tray.size(); lastMinute = minuteStamp(q); if (cfg.pocket != qp) S.turns++; } }
      if (W.steps || W.tray.size() != v) fail("faehrt nach Stromausfall von allein"); W.steps += st; bootMin = minuteStamp(rtc.now()); continue; }
    if (due && free0) { if (cfg.pocket != p0 + 1) fail("Ausgabe zur Einnahmezeit fehlt"); }
    if (due && block0 && cfg.pocket != p0) fail("Ausgabe trotz offener Dosis");
    if (cfg.pocket != p0) { S.turns++; if (!due && !u0 && W.tray.size() && t0 == 0 && W.ev.empty() && confirmAt == 0) fail("Ausgabe ausserhalb der Zeit");
      double e = std::fabs(pos())*12.41; S.worst = std::max(S.worst, e); S.hist[(int)(e/0.25)]++; }
    // Inhalt der Schale: höchstens eine Dosis, immer die richtige
    if (W.tray.size() > 1) { fail("zwei Dosen in der Schale"); return; }
    if (W.tray.size() == 1 && *W.tray.begin() != next) { fail("falsches Fach ausgegeben"); return; }
    if (cfg.unconfirmed && !fault && W.tray.size() != 1) { fail("Einnahme gemeldet, Schale leer"); return; }
    // Benutzer öffnet manchmal ein Menü und geht weg: schließt sich von selbst, danach muss alles weiterlaufen
    if (rnd() < 0.0004 && !cfg.unconfirmed && !cfg.offer && !fault && confirmAt == 0 && W.cutUs == ~0ull) {
      int q = cfg.pocket; u_begin(); u_press(); u_turn(ri(1, 6)); if (rnd() < 0.7) u_press(); if (rnd() < 0.3) u_turn(ri(1, 9));
      // "Nachfuellen" und "Motor testen" brauchen eine weitere Bestätigung, die hier nicht kommt
      auto mi = std::vector<uint16_t>(cfg.minutes, cfg.minutes + 4); runUser(); for (int i = 0; i < 100; i++) loop();
      if (cfg.pocket != q && !cfg.unconfirmed) fail("offenes Menue verstellt das Fach"); if (mi != std::vector<uint16_t>(cfg.minutes, cfg.minutes + 4)) fail("offenes Menue verstellt die Zeiten");
      S.menus++; continue; }
    // Benutzer reagiert
    if ((cfg.unconfirmed || cfg.offer || fault) && confirmAt == 0) confirmAt = W.us + (uint64_t)((rnd() < 0.85 ? uni(5, 3300) : uni(3300, 90000))*1e6);
    if (confirmAt && W.us >= confirmAt && W.cutUs == ~0ull) {
      confirmAt = 0; if (!cfg.unconfirmed && !cfg.offer && !fault) continue;        // Angebot schon abgelaufen
      bool u = cfg.unconfirmed, f = fault, o = cfg.offer; int pk = cfg.pocket; if (o && !u && !f) S.offers++;
      if (u && !f) { W.tray.clear(); next++; S.doses++; }                            // nimmt die Tabletten, drückt dann
      uint32_t mPress = minuteStamp(rtc.now());          // Angebot kann genau beim Minutenwechsel vor dem Druck ablaufen, neue Dosis genau danach fällig werden
      u_begin(); u_press(); runUser(); if (cfg.pocket != pk) S.turns++;
      if (u && !f && cfg.unconfirmed && cfg.pocket == pk) fail("Bestaetigung nicht angenommen");
      if (f && fault) { fail("Stoerung nicht behebbar"); return; }
      if (o && !u && !f && cfg.pocket != pk + 1 && minuteStamp(rtc.now()) == mPress) fail("Angebot nicht ausgegeben");
      continue;
    }
    uint64_t nm = (uint64_t)(60 - rtc.now().t % 60)*1000000; uint64_t st = (cfg.unconfirmed || cfg.offer || fault) ? std::min<uint64_t>(nm, 7000000) : nm;
    if (confirmAt > W.us) st = std::min(st, confirmAt - W.us); W.us += std::max<uint64_t>(st, 1000);
  }
  if (next <= 28) fail("nicht alle Faecher ausgegeben");
  if (W.badSteps) fail("Schrittfolge");
}
int main(int c, char **v) {
  { W = World(); W.user = true; W.pin[8] = W.pin[14] = W.pin[15] = 1; W.isr = encISR; u_begin(); u_turn(10); delay(3000); int r = readEnc(); printf("Drehrichtung: %d\n", r); if (r == -10) DIR = -1; else if (r != 10) return 2; }
  long a = c > 1 ? atol(v[1]) : 0, n = c > 2 ? atol(v[2]) : 200;
  setvbuf(stdout, 0, _IOLBF, 0); for (long i = a; i < a + n; i++) try { device(i); } catch (Hang&) { fail("Menue haengt"); printf("   Bildschirm: %s\n", screen.substr(0, 200).c_str()); }
  printf("SUMME geraete=%ld faecherwechsel=%ld einstellungen=%ld dosen=%ld stromausfaelle=%ld nachfragen=%ld offene_menues=%ld max_fehler=%.2f\n", S.dev, S.turns, S.sets, S.doses, S.cuts, S.offers, S.menus, S.worst);
  printf("HIST"); for (auto &h : S.hist) printf(" %.2f:%ld", h.first*0.25, h.second); printf("\n");
  for (auto &e : S.err) printf("FEHLER %ld x %s\n", e.second, e.first.c_str());
  return !S.err.empty();
}
