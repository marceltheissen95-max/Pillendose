// Minimaler Arduino-Ersatz + Modell der Mechanik für den Test der E2-Firmware auf dem PC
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
#define INPUT 0
#define OUTPUT 1
#define CHANGE 1
#define F(x) x
using std::abs;
template<class T> T constrain(T v, T a, T b) { return v < a ? a : v > b ? b : v; }
struct PowerCut {}; struct Hang {};
struct Ev { uint64_t t; int pin, val; };   // Benutzer: Pegelwechsel an Drehgeber (6, 7) und Knopf (8)
// Mechanik der E2 in Teilungen (1 = 15,65 Grad): Motor -> Spiel -> Treiberring -> Mitnehmer -> Ring 1 -> Mitnehmer -> Ring 2 -> Ring 3
struct World {
  uint64_t us = 0; int pin[40] = {0};
  double motor = 0, drv = 0, ring[3] = {0}; bool on[3] = {false}, eng[3] = {false}; int rings = 0;   // rings = aufgesetzte Module
  double backlash = 0.08, bias = 0, slack = 0.05, slip = 0.0;                                         // slack = Luft in der Nut
  int lastPhase = -1; long steps = 0; int badSteps = 0; bool mirrored = false;
  double jamAt = 1e9; int stuck = -1; long cutAt = -1;                                                 // Klemmstelle (Treiberring), Sensor hängt auf 0/1, Stromausfall nach n Schritten
  bool full[3][24] = {{false}}; std::multiset<int> tray; std::string err;
  std::deque<Ev> ev; void (*isr)() = nullptr; uint64_t cutUs = ~0ull, hangUs = ~0ull;
  void (*hook)() = nullptr;               // Benutzer setzt gefüllte Ringe auf
  double slotErr[23] = {0}, edgeNoise = 0, stepLoss = 0; uint32_t rng = 1;
  double rnd() { rng ^= rng << 13; rng ^= rng >> 17; rng ^= rng << 5; return rng / 4294967296.0; }
  void tick() {
    while (!ev.empty() && ev.front().t <= us) { Ev e = ev.front(); ev.pop_front(); if (e.pin == 99) { if (hook) hook(); continue; } pin[e.pin] = e.val; if (e.pin != 8 && isr) isr(); }
    if (us >= hangUs) { hangUs = ~0ull; throw Hang(); }
    if (us >= cutUs) { cutUs = ~0ull; throw PowerCut(); } }
  static double mod(double p) { return p - 23*std::floor(p/23); }
  static double cent(double p) { p = mod(p); return p > 11.5 ? p - 23 : p; }
  bool sensor() {                          // HIGH = Schlitz (k = 1..22), Breite 0,5; bei 0 fehlt er
    if (stuck >= 0) return stuck;
    double p = mod(drv); int k = (int)std::lround(p); if (k % 23 == 0) return false;
    double d = 0.25 + bias - std::fabs(p - k - slotErr[k % 23]);
    if (edgeNoise > 0 && std::fabs(d) < edgeNoise) return rnd() < 0.5 + 0.5 * d / edgeNoise;
    return d > 0; }
  void open() {                            // Fach k (1..21) eines Rings fällt, sobald es zu mehr als 20 % über dem Loch steht; darunter muss ein leeres Feld genau genug stehen
    for (int i = 0; i < rings; i++) for (int k = 1; k <= 21; k++) if (full[i][k] && std::fabs(cent(ring[i] - k)) < 0.8) {
      full[i][k] = false; tray.insert(21*i + k);
      for (int j = 0; j < i; j++) if (std::fabs(ring[j] - std::round(ring[j]) - (ring[i] - std::round(ring[i]))) > 0.15) err = "Ringe stehen nicht buendig"; } }
  void coil() { static const int H[8] = {1,3,2,6,4,12,8,9}; int c = pin[2] | pin[3]<<1 | pin[4]<<2 | pin[5]<<3;
    if (!c) return; int ph = -1; for (int i = 0; i < 8; i++) if (H[i] == c) ph = i; if (ph < 0) return;
    if (lastPhase >= 0 && ph != lastPhase) { int d = (ph - lastPhase + 8) % 8; if (d == 1) move(mirrored ? -1 : 1); else if (d == 7) move(mirrored ? 1 : -1); else badSteps++; }
    lastPhase = ph; }
  void couple() {                          // Mitnehmer i sitzt auf Treiberring (i=0) bzw. Ring i-1; Ring 2/3 haben ihre Nut 21 Teilungen weiter
    for (int i = 0; i < rings; i++) { double c = i ? ring[i-1] - 21 : drv, rel = cent(c - ring[i]);
      if (!eng[i]) { if (rel <= 0.002 && rel >= -slack) eng[i] = true; else continue; }
      if (rel > 0) ring[i] += rel; else if (rel < -slack) ring[i] += rel + slack; } }
  void move(int d) { const double q = 23.0/(4075.7729*9); steps++; double m = motor + d*q;
    if (stepLoss > 0 && rnd() < stepLoss) return;
    if (m > jamAt && d > 0) return;        // klemmt: Motor verliert Schritte
    motor = m; if (motor - drv > backlash/2) drv = motor - backlash/2; if (drv - motor > backlash/2) drv = motor + backlash/2; couple(); open();
    if (cutAt >= 0 && steps >= cutAt) { cutAt = -1; throw PowerCut(); } }
};
extern World W;
inline uint32_t millis() { return W.us/1000; }
inline void delayMicroseconds(uint32_t u) { W.coil(); W.us += u; W.tick(); }
inline void delay(uint32_t m) { uint64_t e = W.us + (uint64_t)m*1000; while (!W.ev.empty() && W.ev.front().t < e) { if (W.ev.front().t > W.us) W.us = W.ev.front().t; W.tick(); } W.us = e; W.tick(); }
inline void pinMode(int, int) {}
inline void digitalWrite(int p, int v) { W.pin[p] = v; }
inline int digitalRead(int p) { if (p == 22) return W.sensor(); return p >= 6 && p <= 8 ? W.pin[p] : 1; }
inline int digitalPinToInterrupt(int p) { return p; }
inline void attachInterrupt(int, void(*f)(), int) { W.isr = f; }
inline void noInterrupts() {} inline void interrupts() {}
inline void tone(int, int) {} inline void noTone(int) {}
