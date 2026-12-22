# Pillendose E2: modulares Gerät, Ø 15 cm

Stand 22.12.2026. **Entwurf, noch nicht gedruckt.** Programm ist geschrieben und am Computer getestet, siehe [Anschluss.md](Anschluss.md). Modell: `cad/pillendose-e2.scad`, Teile: `cad/stl-e2/`.

![Übersicht](uebersicht.png)

## Aufbau
Ein Grundgerät enthält Motor, Display und die ganze Elektronik. Darauf kommen ein bis drei gleiche Ringmodule. Jedes Modul hat 21 Fächer, also je Einnahme und Tag ein Ring und immer 21 Tage Vorrat.

| Einnahmen am Tag | Ringe | Fächer | Höhe | Druckzeit | Material |
|---|---|---|---|---|---|
| 1 | 1 | 21 | 12,4 cm | ca. 11 h | ca. 360 g |
| 2 | 2 | 42 | 19,4 cm | ca. 15,5 h | ca. 550 g |
| 3 | 3 | 63 | 26,4 cm | ca. 20,5 h | ca. 740 g |

Flache Module (45 mm Fachhöhe, `*-flach.stl`) reichen, wenn die Tagesdosis auf mehrere Einnahmen verteilt ist: 15,2 cm bei zwei, 20,0 cm bei drei Ringen. Druckzeiten mit PrusaSlicer und A1-Werten geschätzt (0,28 mm für große Teile).

## So arbeiten die Ringe zusammen
1. Der Motor dreht zuerst nur Ring 1. Die Tabletten fallen vorne durch ein Loch im Boden auf die Rutsche.
2. Der rote Mitnehmer auf Ring 1 schleift dabei in Ring 2. Nach genau 21 Fächern fällt er in eine Nut, ab dann dreht Ring 2 mit (wie beim Zahlenschloss).
3. Die Tabletten aus Ring 2 fallen durch die schon leeren Fächer von Ring 1. Ring 3 genauso.

## Befüllen
Module abheben, jeden Ring auf R1, R2 oder R3 nach vorne stellen (rastet ein), Fächer nach Nummern füllen: Ring 1 mit 1 bis 21, Ring 2 mit 22 bis 42, Ring 3 mit 43 bis 63. Die Felder R und X bleiben leer. Bei zwei Einnahmen also 1 = Tag 1 morgens, 2 = Tag 1 abends, 3 = Tag 2 morgens. Die Module passen nur richtig herum aufeinander, die Reihenfolge der Module ist aber nur durch die Nummern (und gern durch die Farbe) gesichert.

## Elektronik (für 1 bis 3 Ringe gleich, ein Motor)
| Teil | günstigster gefundener Preis | Händler |
|---|---|---|
| Raspberry Pi Pico mit Stiftleisten | 5,50 € | BerryBase |
| 28BYJ-48 + ULN2003 | 2,20 € | BerryBase |
| OLED 0,96" I²C | 6,01 € | Roboter-Bausatz |
| DS3231 | 3,90 € (zurzeit nicht lieferbar), sonst 6,45 € | BerryBase / Roboter-Bausatz |
| KY-040 Drehknopf | 2,23 € | Roboter-Bausatz |
| TCRT5000 | 1,69 € | Roboter-Bausatz |
| KY-006 Summer | 1,10 € (zurzeit nicht lieferbar) | BerryBase |
| WAGO 221-413 (3,3 V für Display und Sensor) | Preis nicht nachgesehen | Baumarkt |
| Steckkabel | 1,05 € (zurzeit nicht lieferbar) | Roboter-Bausatz |

Summe 23,68 €, mit der lieferbaren Uhr 26,23 €. Ohne Versand, Knopfzelle und USB-Netzteil/-Kabel. Preise vom Dezember 2026.

## Geprüft (nur gerechnet)
- **Fachgröße:** 23 Teilungen, R 51 bis 71,7 mm, 66 mm hoch; Simulation mit der angenommenen Tagesdosis (`e15_konzept.py`): Füllhöhe Median 52, 95 % 61 mm, höchstens 67 mm; mit einer Extratablette 95 % 65 mm, höchstens 69 mm. In seltenen Fällen muss man also kurz nachrütteln. 320 Ausgaben, 2 mit einer hängenden Tablette.
- **Kopplung:** greift zwischen Schritt 20,5 und 20,95, danach formschlüssig.
- **Kollision:** `cad/sim/e2_kollision.py`, in Startstellung keine außer den gewollten (Schleifen des Mitnehmers, Stifte, Abflachung der Motorwelle).
- **Motorkraft:** `cad/sim/e2_moment.py`, Übersetzung 9:1, verfügbar ca. 222 mN·m. Bedarf (95 %) bei 1 Ring 108, 2 Ringen 155, 3 Ringen 169 (geteilte Dosis) bzw. 204 (ganze Tagesdosis je Fach, dann in 1 % der Fälle zu schwach). Reibwerte sind Annahmen.

## Offen
- Programm mit echter Elektronik erproben.
- Rasterung der Module (OLED, KY-040, TCRT5000) mit echten Teilen nachmessen.
- Probedruck: zuerst Ring und Schale flach, Mitnehmer (PETG) und Treiberring.
