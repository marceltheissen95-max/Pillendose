# Pillendose – automatischer Tablettenspender (Entwurf v0.1)

Einmal befüllen, bis zu **28 Einnahmen** Ruhe haben. Das Gerät gibt zu eingestellten Uhrzeiten
ein Fach in eine Schublade aus, piept und blinkt, bis die Einnahme per Knopfdruck bestätigt wird.
Es weiß nicht, was in den Fächern liegt, und braucht **keine App, kein WLAN, kein Bluetooth**.

| Einnahmen pro Tag | Reichweite einer Füllung |
|---|---|
| 1× | 28 Tage |
| 2× | 14 Tage |
| 3× | 9 Tage |
| 4× | 7 Tage |

![Zusammenbau](docs/img/zusammenbau.png)

## Funktionsprinzip (Karussell)

![Explosionsansicht](docs/img/explosion.png)

1. **Karussell** (orange) mit 29 Sektoren: 28 Fächer ohne Boden + 1 Blindfach mit Boden (Startposition).
   Die Fächer stehen auf der **Bodenplatte**, die nur an einer Stelle vorne ein Loch hat.
2. Ein **28BYJ-48 Schrittmotor** (unter der Bodenplatte) dreht das Karussell zur Einnahmezeit um genau ein Fach weiter.
   Das Fach über dem Loch leert sich durch einen **Fallschacht** in die **Schublade** vorne.
3. Ein **Magnet** im Karussell und ein **Hallsensor** in der Bodenplatte markieren die Nullposition.
   Nach Stromausfall fährt das Gerät **rückwärts** auf Null und dann zum gespeicherten Fach,
   sodass nur bereits geleerte Fächer über das Loch laufen.
4. Die **Uhr (DS3231 mit Knopfzelle)** läuft auch ohne Strom weiter; Fachzähler und Zeiten liegen im EEPROM.
5. **Deckel** (transparent gedruckt) hält die Tabletten in den Fächern und zeigt den Restbestand.

Fachgröße: ca. 8–9 cm³ (radial 37 mm, außen 14 mm breit, 26 mm hoch), reicht für mehrere Tabletten/Kapseln pro Einnahme.
Außenmaß: 156 × 156 × ca. 105 mm.

## Bedienung (nur ein Drehknopf)

* **Startbildschirm:** Uhrzeit, nächste Einnahme, verbleibende Fächer
* **Drücken** → Menü: *Uhrzeit stellen · Einnahmezeiten (1–4 pro Tag, 5-min-Raster) · Befüllen · Füllplan zeigen · Null justieren*
* **Befüllen:** Karussell fährt auf Null, das Display zeigt den Füllplan („Fach 1 → Mo 08.12. 08:00“ …). Fächer sind auf dem Rand nummeriert.
* **Einnahme fällig:** Fach wird ausgegeben, LED blinkt, Summer piept jede Minute (max. 1 h), Drücken = quittiert.

## Stückliste (Elektronik, typische AliExpress-Preise)

| Teil | Menge | ca. Preis |
|---|---|---|
| Arduino Nano (ATmega328P, USB-C) | 1 | 3,00 € |
| 28BYJ-48 5 V Schrittmotor + ULN2003-Treiberplatine | 1 | 2,00 € |
| DS3231 RTC-Modul (mit CR2032/LIR2032) | 1 | 1,50 € |
| 0,96" OLED SSD1306 I2C, 128×64 | 1 | 2,00 € |
| KY-040 Drehgeber mit Taster + Drehknopf | 1 | 0,80 € |
| A3144 Hallsensor (TO-92) | 1 | 0,10 € |
| Neodym-Magnet 6 × 2 mm | 1 | 0,05 € |
| Aktiver Summer 5 V | 1 | 0,20 € |
| LED 5 mm + 220 Ω | 1 | 0,05 € |
| Dupont-Kabel F-F, Schrumpfschlauch | 1 Satz | 0,80 € |
| Schrauben M3 × 10 (4× Deck), M3 × 6 + Mutter (2× Motor) | 6 | 0,20 € |
| **Summe Elektronik** | | **≈ 11 €** |

Strom: USB-C-Netzteil (5 V, ≥ 1 A) direkt am Nano. Der Motor zieht nur während der Ausgabe ca. 250 mA.

## Verdrahtung

| Modul | Pin | Arduino Nano |
|---|---|---|
| OLED + DS3231 | SDA / SCL | A4 / A5 |
| OLED + DS3231 | VCC / GND | 5V / GND |
| KY-040 | CLK / DT / SW | D2 / D3 / D4 |
| A3144 (Pin 1 VCC, 2 GND, 3 OUT) | OUT | D5 (interner Pull-up) |
| Summer (+) | | D6 |
| LED (über 220 Ω) | | D7 |
| ULN2003 | IN1–IN4 | D8–D11 |
| ULN2003 | + / − | 5V / GND |

## 3D-Druck

Quelle: [`cad/pillendose.scad`](cad/pillendose.scad) (OpenSCAD, alle Maße als Parameter oben in der Datei).
Fertige STL: [`cad/stl/`](cad/stl/).

| Teil | Material | Hinweis | Volumen (massiv) |
|---|---|---|---|
| `base` Gehäuse | PETG/PLA | Boden auf dem Druckbett, keine Stützen | 147 cm³ |
| `deck` Bodenplatte + Fallschacht | PETG | kopfüber drucken (STL ist schon gedreht) | 73 cm³ |
| `carousel` Karussell | **PETG** | Unterseite aufs Bett, 0,2 mm Schichten, Nummern oben | 72 cm³ |
| `lid` Deckel | **PETG transparent** | Decke aufs Bett (STL ist schon gedreht) | 90 cm³ |
| `cup` Schublade | PETG | | 16 cm³ |

Bei 15–20 % Füllung ca. 220–260 g Filament. Bauraum ≥ 160 × 160 mm (z. B. Bambu A1 mini knapp, A1/P1/Prusa MK4 problemlos).

## Zusammenbau (ca. 20 Minuten)

1. Magnet in die Tasche unter dem Karussell kleben. Der A3144 reagiert nur auf einen Pol: vorher mit dem Sensor testen, welche Seite nach unten muss.
2. Hallsensor in die Tasche unter der Bodenplatte kleben, Kabel im Kanal nach hinten.
3. Motor mit 2 Schrauben unter die Bodenplatte schrauben (Welle nach oben durch das Mittelloch).
4. Module ins Gehäuse kleben (doppelseitiges Schaumklebeband, v0.2 bekommt Halter), OLED/Drehgeber/LED von innen in die Front, Nano mit USB-C an die Rückwand.
5. Stecker verbinden (Tabelle oben), Firmware aufspielen.
6. Bodenplatte mit 4 Schrauben aufs Gehäuse, Karussell auf die Welle stecken, Schublade rein, Deckel drauf.
7. Menü → *Null justieren*: Blindfach mittig über das Loch drehen, bestätigen. Fertig.

## Firmware

[`firmware/pillendose/pillendose.ino`](firmware/pillendose/pillendose.ino) – Arduino IDE, Board „Arduino Nano“.
Bibliotheken: **RTClib** (Adafruit) und **U8g2** (olikraus).
Status: Syntax geprüft, auf echter Hardware **noch nicht getestet**.

## Verkauf (Etsy) – was zu klären ist

Dass keine App nötig ist, vermeidet App-Store-Prüfungen und Datenschutz-Themen. Es befreit aber **nicht**
von den Regeln für Elektrogeräte und ggf. Medizinprodukte. Das hängt vom Gerät und der Werbung ab, nicht von der Software:

* **Medizinprodukt (MDR)?** Entscheidend ist die *Zweckbestimmung*. Wird das Gerät als „Medikamentenspender zur Therapietreue“
  beworben, kann es als Medizinprodukt gelten. Neutral als „Tabletten-/Nahrungsergänzungs-Spender mit Zeitschaltuhr“
  ohne medizinische Versprechen ist das Risiko deutlich kleiner. Vor dem Verkauf mit IHK oder Fachanwalt abklären.
* **ElektroG / WEEE:** Wer Elektrogeräte in Deutschland verkauft, braucht vorher eine Registrierung bei der stiftung ear;
  Marktplätze prüfen die WEEE-Nummer.
* **CE-Kennzeichnung** (EMV-Richtlinie, RoHS) und **GPSR** (Produktsicherheit: Herstellerangaben, Risikobewertung, Anleitung).
* **Lebensmittelkontakt:** Tabletten liegen direkt auf dem Kunststoff. Lebensmittelechtes PETG verwenden.
* **Variante zum Start:** Als **Bausatz** (nur Druckteile + Anleitung, Elektronik kauft der Kunde selbst) verkaufst du
  kein Elektrogerät, ElektroG und CE-Elektronikrichtlinien greifen dann nicht. GPSR gilt trotzdem. Das wäre der einfachste Einstieg auf Etsy.

## Nächste Schritte

- [ ] Elektronik bestellen, Maße der realen Module nachmessen (Halter für Nano, ULN2003, RTC in v0.2)
- [ ] Probedruck Karussell + Bodenplatte: Laufverhalten, Spaltmaß (0,8 mm), Hängenbleiben großer Kapseln
- [ ] Fusion-360-Modell aufbauen (dieses OpenSCAD-Modell dient als Maßvorlage)
- [ ] Optional: Deckel abschließbar / Kindersicherung, Batteriebetrieb (Pro Mini + Sleep), Sensor „Schublade entnommen“
