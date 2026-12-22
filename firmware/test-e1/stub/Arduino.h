// Minimaler Arduino-Ersatz + Modell der Mechanik für den Test der E1-Firmware auf dem PC
#pragma once
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <cstdlib>
#include <cmath>
#include <string>
#include <set>
#include <deque>
#define HIGH 1
#define LOW 0
#define INPUT_PULLUP 2
#define OUTPUT 1
#define CHANGE 1
#define F(x) x
using std::abs;
template<class T> T constrain(T v, T a, T b) { return v < a ? a : v > b ? b : v; }
struct PowerCut {}; struct Hang {};
struct Ev { uint64_t t; int pin, val; };   // Benutzer: Pegelwechsel an Drehgeber (8, 14) und Knopf (15)
struct World {
  uint64_t us = 0; int pin[40] = {0};
  double motor = 0, ring = 0;              // in Fächern (1 = 12,41°), Motor vor Spiel
  double backlash = 0.6/12.41, bias = 0;   // Spiel; bias = Verschiebung der Schaltschwelle je Kante (Fächer)
  int lastPhase = -1; long steps = 0; int badSteps = 0; bool mirrored = false;   // mirrored: Motorkabel vertauscht, dreht andersherum
  double jamAt = 1e9; long cutAt = -1;     // Klemmstelle (Ringposition), Stromausfall nach n Schritten
  bool full[29] = {false}; std::multiset<int> tray; std::deque<std::pair<uint64_t,uint64_t>> press; std::string err;
  // Zusätze für den Massentest
  std::deque<Ev> ev; void (*isr)() = nullptr; uint64_t cutUs = ~0ull, hangUs = ~0ull; bool user = false;
  double slotErr[29] = {0}, edgeNoise = 0, stepLoss = 0; uint32_t rng = 1;
  double rnd() { rng ^= rng << 13; rng ^= rng >> 17; rng ^= rng << 5; return rng / 4294967296.0; }
  void tick() {
    while (!ev.empty() && ev.front().t <= us) { Ev e = ev.front(); ev.pop_front(); pin[e.pin] = e.val; if (e.pin != 15 && isr) isr(); }
    if (us >= hangUs) { hangUs = ~0ull; throw Hang(); }
    if (us >= cutUs) { cutUs = ~0ull; throw PowerCut(); } }
  double slot() { double p = ring; return p - 29*std::floor(p/29); }
  bool sensor() {                          // HIGH = Schlitz (k=1..28), Breite 0,5
    double p = slot(); int k = (int)std::lround(p); if (k % 29 == 0) return false; 
    double d = 0.25 + bias - std::fabs(p - k - slotErr[k % 29]);
    if (edgeNoise > 0 && std::fabs(d) < edgeNoise) return rnd() < 0.5 + 0.5 * d / edgeNoise;   // Flackern an der Kante
    return d > 0; }
  void open() {                            // Fach vor dem Fenster fällt heraus, sobald es >30 % offen ist
    double p = slot(); for (int k = 1; k <= 28; k++) if (full[k] && std::fabs(p - k) < 0.7) { full[k] = false; tray.insert(k); } }
  void coil() { static const int H[8] = {1,3,2,6,4,12,8,9}; int c = pin[5] | pin[7]<<1 | pin[26]<<2 | pin[29]<<3;
    if (!c) return; int ph = -1; for (int i = 0; i < 8; i++) if (H[i] == c) ph = i; if (ph < 0) return;
    if (lastPhase >= 0 && ph != lastPhase) { int d = (ph - lastPhase + 8) % 8; if (d == 1) move(mirrored ? -1 : 1); else if (d == 7) move(mirrored ? 1 : -1); else badSteps++; }
    lastPhase = ph; }
  void move(int d) { const double q = 29.0/(4075.7729*6); steps++; double m = motor + d*q;
    if (stepLoss > 0 && rnd() < stepLoss) return;   // Schrittverlust
    if (m > jamAt && d > 0) return;        // Ring klemmt: Motor verliert Schritte
    motor = m; if (motor - ring > backlash/2) ring = motor - backlash/2; if (ring - motor > backlash/2) ring = motor + backlash/2; open();
    if (cutAt >= 0 && steps >= cutAt) { cutAt = -1; throw PowerCut(); } }
};
extern World W;
inline uint32_t millis() { return W.us/1000; }
inline void delayMicroseconds(uint32_t u) { W.coil(); W.us += u; W.tick(); }
inline void delay(uint32_t m) { uint64_t e = W.us + (uint64_t)m*1000; while (!W.ev.empty() && W.ev.front().t < e) { if (W.ev.front().t > W.us) W.us = W.ev.front().t; W.tick(); } W.us = e; W.tick(); }
inline void pinMode(int, int) {}
inline void digitalWrite(int p, int v) { W.pin[p] = v; }
inline int digitalRead(int p) {
  if (p == 27) return W.sensor();
  if (W.user && (p == 8 || p == 14 || p == 15)) return W.pin[p];
  if (p == 15) { while (!W.press.empty() && W.press.front().second < W.us) W.press.pop_front(); return !(W.press.size() && W.press.front().first <= W.us); }
  return 1; }
inline int digitalPinToInterrupt(int p) { return p; }
inline void attachInterrupt(int, void(*f)(), int) { W.isr = f; }
inline void noInterrupts() {} inline void interrupts() {}
inline void tone(int, int) {} inline void noTone(int) {}
