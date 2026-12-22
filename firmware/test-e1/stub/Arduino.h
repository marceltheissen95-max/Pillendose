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
struct PowerCut {};
struct World {
  uint64_t us = 0; int pin[40] = {0};
  double motor = 0, ring = 0;              // in Fächern (1 = 12,41°), Motor vor Spiel
  double backlash = 0.6/12.41, bias = 0;   // Spiel; bias = Verschiebung der Schaltschwelle je Kante (Fächer)
  int lastPhase = -1; long steps = 0; int badSteps = 0;
  double jamAt = 1e9; long cutAt = -1;     // Klemmstelle (Ringposition), Stromausfall nach n Schritten
  bool full[29] = {false}; std::multiset<int> tray; std::deque<std::pair<uint64_t,uint64_t>> press; std::string err;
  double slot() { double p = ring; return p - 29*std::floor(p/29); }
  bool sensor() {                          // HIGH = Schlitz (k=1..28), Breite 0,5
    double p = slot(); int k = (int)std::lround(p); if (k % 29 == 0) return false; return std::fabs(p - k) < 0.25 + bias; }
  void open() {                            // Fach vor dem Fenster fällt heraus, sobald es >30 % offen ist
    double p = slot(); for (int k = 1; k <= 28; k++) if (full[k] && std::fabs(p - k) < 0.7) { full[k] = false; tray.insert(k); } }
  void coil() { static const int H[8] = {1,3,2,6,4,12,8,9}; int c = pin[5] | pin[7]<<1 | pin[26]<<2 | pin[29]<<3;
    if (!c) return; int ph = -1; for (int i = 0; i < 8; i++) if (H[i] == c) ph = i; if (ph < 0) return;
    if (lastPhase >= 0 && ph != lastPhase) { int d = (ph - lastPhase + 8) % 8; if (d == 1) move(1); else if (d == 7) move(-1); else badSteps++; }
    lastPhase = ph; }
  void move(int d) { const double q = 29.0/(4075.7729*6); steps++; double m = motor + d*q;
    if (m > jamAt && d > 0) return;        // Ring klemmt: Motor verliert Schritte
    motor = m; if (motor - ring > backlash/2) ring = motor - backlash/2; if (ring - motor > backlash/2) ring = motor + backlash/2; open();
    if (cutAt >= 0 && steps >= cutAt) { cutAt = -1; throw PowerCut(); } }
};
extern World W;
inline uint32_t millis() { return W.us/1000; }
inline void delayMicroseconds(uint32_t u) { W.coil(); W.us += u; }
inline void delay(uint32_t m) { W.us += (uint64_t)m*1000; }
inline void pinMode(int, int) {}
inline void digitalWrite(int p, int v) { W.pin[p] = v; }
inline int digitalRead(int p) {
  if (p == 27) return W.sensor();
  if (p == 15) { while (!W.press.empty() && W.press.front().second < W.us) W.press.pop_front(); return !(W.press.size() && W.press.front().first <= W.us); }
  return 1; }
inline int digitalPinToInterrupt(int p) { return p; }
inline void attachInterrupt(int, void(*)(), int) {}
inline void noInterrupts() {} inline void interrupts() {}
inline void tone(int, int) {} inline void noTone(int) {}
