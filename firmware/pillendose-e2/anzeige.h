/*
  Anzeige der Pillendose E2: OLED 0,96" SSD1306, 128 x 64, I2C.
  NUR diese Datei kennt das Display. Für ein anderes Display hier die Funktionen "anz..." neu füllen,
  das Hauptprogramm bleibt unverändert. Texte kommen als UTF-8 (Umlaute erlaubt), höchstens 21 Zeichen je Zeile,
  große Texte (size 2) höchstens 10 Zeichen.
*/
#pragma once
#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>

const uint8_t PIN_OLED_SDA = 0, PIN_OLED_SCL = 1;      // I2C0, Pico-Pins 1 und 2
const uint8_t OLED_ADR = 0x3C;
Adafruit_SSD1306 oled(128, 64, &Wire, -1);

// Was der Startbildschirm zeigt. gross/klein = Meldung (leer = keine, dann erscheint die nächste Einnahme)
struct StartBild { const char *uhr, *naechste, *vorrat, *gross, *klein; bool wenig; };

static void anzText(int16_t x, int16_t y, uint8_t size, const char *s, bool inv = false) {
  char b[32]; uint8_t n = 0;                                                             // UTF-8 -> Zeichensatz des Displays (CP437)
  for (; *s && n < sizeof b - 1; s++) {
    if ((uint8_t)*s == 0xC3 && s[1]) { switch ((uint8_t)*++s) { case 0xA4: b[n++] = 0x84; break; case 0xB6: b[n++] = 0x94; break; case 0xBC: b[n++] = 0x81; break;
      case 0x84: b[n++] = 0x8E; break; case 0x96: b[n++] = 0x99; break; case 0x9C: b[n++] = 0x9A; break; case 0x9F: b[n++] = 0xE1; break; default: b[n++] = '?'; } }
    else b[n++] = *s;
  }
  b[n] = 0; oled.setTextSize(size);
  if (inv) oled.fillRect(0, y - 1, 128, 8 * size + 1, SSD1306_WHITE);
  oled.setTextColor(inv ? SSD1306_BLACK : SSD1306_WHITE); oled.setCursor(x, y); oled.print(b);
}
bool anzBegin() {
  Wire.setSDA(PIN_OLED_SDA); Wire.setSCL(PIN_OLED_SCL);
  bool ok = oled.begin(SSD1306_SWITCHCAPVCC, OLED_ADR);
  oled.cp437(true); oled.setTextWrap(false); oled.clearDisplay(); oled.display(); return ok;
}
void anzHell(bool hell) { oled.dim(!hell); }                                            // im Ruhezustand dunkler: schont das OLED
void anzBlinken(bool inv) { oled.invertDisplay(inv); }
void anzStart(const StartBild &s, uint8_t schieb) {                                     // schieb 0..3: Bild wandert minütlich, damit nichts einbrennt
  oled.clearDisplay(); anzText(19 + schieb, schieb, 3, s.uhr);
  if (s.gross[0]) { anzText(schieb, 28, 2, s.gross); anzText(schieb, 50, 1, s.klein); }
  else { anzText(schieb, 32, 1, s.naechste); anzText(schieb, 48, 1, s.vorrat, s.wenig); }
  oled.display();
}
void anzFrage(const char *titel, const char *a, const char *b, const char *c, const char *fuss) {
  oled.clearDisplay(); anzText(1, 1, 1, titel, true); anzText(0, 15, 1, a); anzText(0, 26, 1, b); anzText(0, 37, 1, c); anzText(0, 55, 1, fuss); oled.display();
}
void anzWert(const char *titel, const char *wert, const char *fuss) {
  oled.clearDisplay(); anzText(1, 1, 1, titel, true); anzText(64 - 9 * (int)strlen(wert), 20, 3, wert); anzText(0, 55, 1, fuss); oled.display();
}
void anzListe(const char *titel, const char *const *zeile, uint8_t n, int8_t sel) {     // höchstens 6 Zeilen
  oled.clearDisplay(); anzText(1, 1, 1, titel);
  for (uint8_t i = 0; i < n; i++) anzText(1, 11 + 9 * i, 1, zeile[i], i == sel);
  oled.display();
}
void anzMeldung(const char *t) { oled.clearDisplay(); anzText(0, 28, 1, t); oled.display(); }
