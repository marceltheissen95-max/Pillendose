# Pillendose E2: modulares Gerät, Ø 15 cm

Stand 23.12.2026. **Entwurf, noch nicht gedruckt.** Drucken: [Druckanleitung.md](druck/Druckanleitung.md). Programm ist geschrieben und am Computer getestet, siehe [Anschluss.md](Anschluss.md). Modell: `cad/pillendose-e2.scad`, Teile: `cad/stl-e2/`.

![Übersicht](uebersicht.png)

## Aufbau
Ein Grundgerät enthält Motor, Display und die ganze Elektronik. Darauf kommen ein bis drei gleiche Ringmodule. Jedes Modul hat 21 Fächer, also je Einnahme und Tag ein Ring und immer 21 Tage Vorrat.

| Einnahmen am Tag | Ringe | Fächer | Höhe | Druckzeit | Material |
|---|---|---|---|---|---|
| 1 | 1 | 21 | 12,4 cm | ca. 10 h 50 | ca. 335 g |
| 2 | 2 | 42 | 19,4 cm | ca. 15 h 30 | ca. 510 g |
| 3 | 3 | 63 | 26,4 cm | ca. 20 h 15 | ca. 690 g |

Flache Module (45 mm Fachhöhe, `*-flach.stl`) reichen, wenn die Tagesdosis auf mehrere Einnahmen verteilt ist: 15,2 cm bei zwei, 20,0 cm bei drei Ringen. Druckzeiten mit PrusaSlicer und A1-Werten geschätzt, Einstellungen je Teil in der Druckanleitung.

## So arbeiten die Ringe zusammen
1. Der Motor dreht zuerst nur Ring 1. Die Tabletten fallen vorne durch ein Loch im Boden auf die Rutsche.
2. Der rote Mitnehmer auf Ring 1 schleift dabei in Ring 2. Nach genau 21 Fächern fällt er in eine Nut, ab dann dreht Ring 2 mit (wie beim Zahlenschloss).
3. Die Tabletten aus Ring 2 fallen durch die schon leeren Fächer von Ring 1. Ring 3 genauso.

## Befüllen
Module abheben, jeden Ring auf R1, R2 oder R3 nach vorne stellen (rastet ein), Fächer nach Nummern füllen: Ring 1 mit 1 bis 21, Ring 2 mit 22 bis 42, Ring 3 mit 43 bis 63. Die Felder R und X bleiben leer. Bei zwei Einnahmen also 1 = Tag 1 morgens, 2 = Tag 1 abends, 3 = Tag 2 morgens. Die Module passen nur richtig herum aufeinander, die Reihenfolge der Module ist aber nur durch die Nummern (und gern durch die Farbe) gesichert.

## Elektronik (für 1 bis 3 Ringe gleich, ein Motor)
Preise, Links und Händlervergleich: [Stückliste und Einkaufsliste](https://claude.ai/artifact/4QZkqKjiUa8epUnvv9zTFo). Kurzfassung, Stand 22.12.2026, alles von Roboter-Bausatz.de:

| Teil | Preis |
|---|---|
| Raspberry Pi Pico mit Stiftleisten | 7,45 € |
| 28BYJ-48 + ULN2003 | 2,74 € |
| OLED 0,96" I²C SSD1306 | 5,28 € |
| DS3231 für Raspberry | 5,49 € |
| KY-040 Drehknopf | 2,23 € |
| TCRT5000 | 1,69 € |
| Summer-Modul mit 9012-Transistor | 0,88 € |
| Steckkabel 3 x 40, 20 cm | 3,95 € |

Summe 29,71 €, mit Versand 34,16 €. Dazu eine WAGO 221-415 sowie Micro-USB-Kabel und USB-Netzteil (5 V, 1 A), falls nicht vorhanden.

## Geprüft (nur gerechnet)
- **Fachgröße:** 23 Teilungen, R 51 bis 71,7 mm, 66 mm hoch; Simulation mit der angenommenen Tagesdosis (`e15_konzept.py`): Füllhöhe Median 52, 95 % 61 mm, höchstens 67 mm; mit einer Extratablette 95 % 65 mm, höchstens 69 mm. In seltenen Fällen muss man also kurz nachrütteln. (Die dort genannten 2 Hänger in 320 Ausgaben galten nur für Fach und Loch, nicht für die Rutsche.)
- **Kopplung:** greift zwischen Schritt 20,5 und 20,95, danach formschlüssig.
- **Kollision:** `cad/sim/e2_kollision.py`, in Startstellung keine außer den gewollten (Schleifen des Mitnehmers, Stifte, Abflachung der Motorwelle).
- **Motorkraft:** `cad/sim/e2_moment.py`, Übersetzung 9:1, verfügbar ca. 222 mN·m. Bedarf (95 %) bei 1 Ring 108, 2 Ringen 155, 3 Ringen 169 (geteilte Dosis) bzw. 204 (ganze Tagesdosis je Fach, dann in 1 % der Fälle zu schwach). Reibwerte sind Annahmen.

- **Ausgabe ohne Hänger:** siehe nächster Abschnitt.

## Ausgabe ohne Hänger (23.12.2026)
![Auslauf vorher und jetzt](auslauf.png)

`cad/sim/e2_massentest.py` rechnet den ganzen Weg: Fach, Loch, leere Fächer der unteren Ringe, Rutsche, Auslauf, Schale. Reibwert zufällig 0,2 bis 0,5.

| Stand | Ausgaben | mit Hänger |
|---|---|---|
| Alte Rutsche, ganze Tagesdosis | 79 | 42 |
| Alte Rutsche, halbe Tagesdosis | 80 | 33 |
| Neue Rutsche, 4 Rucke je Durchgang | 493 | 2 |
| **Neue Rutsche, 20 Rucke je Durchgang** | **1.826** | **0** |

Die letzte Zeile umfasst 14 Füllungen (Tagesdosis mit einer oder zwei Alpha Men, mit Extratablette, geteilte Dosis, kleine und große Tabletten, Kapseln bis 28 mm, gemischte Füllungen), davon 80 Ausgaben aus Ring 2 und 160 aus Ring 3. In einem Fall lag eine Tablette auf dem Haufen im offenen Auslauf und rutschte nach, sobald die Schale geleert war.

**Geändert:** `sockel` und `auffang` (Rutsche 44 statt 17 mm breit, tiefer, Auslauf nach oben offen, vorne eine Zunge weniger) und das Programm. Alle anderen Druckteile sind gleich geblieben.

**Was das nicht beweist:** 0 von 1.826 heißt statistisch, dass die Rate in der Simulation mit 95 % Sicherheit unter etwa 1 zu 600 liegt, nicht dass sie null ist. Reibung, Maße der Präparate und die Schnelligkeit des Motors bei den Rucken sind Annahmen. Klebrige oder verformte Kapseln sind nicht enthalten. In 3 der 1.826 Fälle war beim Rütteln kurz mehr Kraft nötig, als der Motor hat, dort könnte er Schritte verlieren. Deshalb vor dem Einsatz mit echten Tabletten testen und **bei jeder Einnahme die Zahl der Tabletten prüfen**: Eine hängende Tablette könnte sonst mit einer späteren Dosis herausfallen.

## Offen
- Programm mit echter Elektronik erproben.
- Rasterung der Module (OLED, KY-040, TCRT5000) mit echten Teilen nachmessen.
- Probedruck in der Reihenfolge der Druckanleitung.
