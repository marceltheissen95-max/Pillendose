# Pillendose M4s – schmale, höhere Variante (12.12.2026)

![Vergleich M4 / M4s](vergleich.png)

Marcels Wunsch: Durchmesser so klein wie möglich, dafür höher. Gleiches Fachvolumen wie M4 (17,8 cm³,
28 Fächer + Blindfach), gleiche Mechanik, gleiche Steuerbox. Eigene Anleitungen: `Anleitung-1-Mechanik` (mit Stückliste und Druckeinstellungen) und `Anleitung-2-Steuerbox` (je .md und .pdf).

| | M4 | M4s |
|---|---|---|
| Durchmesser | 206 mm | **166 mm** |
| Höhe mit Deckel | 69 mm | **99 mm** |
| Fachvolumen | 17,8 cm³ | 18,2 cm³ |
| Fach außen / innen breit | 20,5 / 12,2 mm | 16,5 / 12,4 mm |
| Fachhöhe über dem Kegel | 45 mm | 74,5 mm |
| Auswurffenster | 18,4 mm | 16,5 mm (volle Fachbreite) |
| Druck 0,20 mm (PrusaSlicer, alle Teile mit Box) | 17 h 40 / 445 g | **16 h 13 / 415 g** |
| Druck 0,28 mm (Deckel 0,20) | ca. 15 h | **13 h 44** |

Die Skizze vorab rechnete mit 93 mm Höhe. Real sind es 99 mm, weil der Fächerring innen
Abstand zum Napf braucht (R 61 statt 58).

## CAD

`cad/pillendose-m4s.scad` bindet `pillendose-m4.scad` ein und überschreibt nur Parameter:

* `R3 = 83,2`, `R_W = 80`, `R_TW = 81,31`, `R_IN4 = 61`, `POCKET4 = 74,5`
* Druckzeit (12.12.): Wandstärken auf ganze Druckbahnen abgestimmt, damit der Slicer keine langsame
  Lückenfüllung braucht: Rippen `RIB = 0,86` (2 Bahnen), Trogwand 1,31 und Boxwand `BOX_W = 1,29`
  (3 Bahnen). Die Rippen sind radial nur 19 mm lang und damit trotz 0,86 mm etwa 3× steifer als die
  1,2-mm-Rippen der M4 (38 mm lang). Napfwand bewusst bei 1,2 gelassen (hoch, dreht sich, wird angefasst).
* `WIN_A = SECT/2 − Rippe/2`: Fenster so breit wie das Fach (in der Simulation klemmten bei 14,5 mm
  Kapsel und Dragee nebeneinander).
* Tastenfeder **hinter** dem Schieber: Pfosten im Sockel bei y = −14 … −10 (x 54 … 58) mit Dorn Ø 3,6 × 11,
  am Schieber hinten ein Zapfen Ø 3,6 × 2. Federachse x = 56: die Feder (Ø 6,5) bleibt ≥ 1 mm vom
  Rastkranz des Schaltrads. Gleiche Kugelschreiberfeder, 26 → 14,4 mm, bei vollem Hub 1,4 mm Luft
  zwischen Dorn und Zapfen. Vor dem Schieber ist bis zur Wand kein Platz mehr. Der Pfosten steht auf
  einem eigenen Bodenstück, das an den Schienenblock anschließt.
* Rastzunge 1 sitzt bei 18° statt 10°: bei Ø 166 lag sie sonst auf dem Ende des Rastfeder-Kanals.
  Das Kanalende reicht jetzt bis an den Rand (kein geschlossener Hohlraum). Alle STL bestehen aus genau
  einem Körper.
* Stützen im Sockel nach innen versetzt (`SCREWS`), Konsole 222° → 245° (sonst an der Taste),
  Rastfeder-Kanal am Sockelrand abgeschnitten, keine Reed-Ablage.
* Steuerbox bleibt 29,9 mm hoch und hängt bündig im Deckel (`BOX_Z0`). Der Napf wird dadurch 77 mm
  hoch, sein Schlitzkranz sitzt direkt unter dem Boxboden.

Export: `openscad -D 'M4PART="trog"' -o trog.stl pillendose-m4s.scad`; STL in `cad/stl-m4s/`, alle
Teile in `Pillendose_M4s_alle_Teile.3mf` (6 Platten wie M4, `M4VAR=m4s python3 cad/m4_bambu_3mf.py`).

## Druckzeiten (PrusaSlicer, 2 Wände, 15 % Gyroid)

| Teil | 0,20 mm | 0,28 mm | Gewicht |
|---|---|---|---|
| Sockel | 2 h 34 | 2 h 16 | 57 g |
| Trog | 2 h 12 | 2 h 05 | 96 g |
| Fächerring | 3 h 32 | 2 h 43 | 76 g |
| Napf | 2 h 44 | 2 h 11 | 66 g |
| Deckel (klar: 0,20) | 0 h 50 | – | 24 g |
| Steuerbox | 1 h 02 | 0 h 53 | 28 g |
| Bedienplatte | 0 h 46 | 0 h 38 | 17 g |
| Blindkappe (statt Box) | 0 h 49 | 0 h 44 | 27 g |
| Ausgabeschale | 0 h 25 | 0 h 22 | 14 g |
| Schaltrad | 1 h 47 | 1 h 28 | 34 g |
| Taste + Rastbolzen | 0 h 17 | 0 h 13 | 5 g |
| **Summe mit Steuerbox** | **16 h 13** | **13 h 44** | 415 g |

Versuche ohne Gewinn (nicht übernommen): Sockelwand 1,29/1,72 (gleich schnell), Trogwand 1,72 (langsamer),
Napfwand 0,86 (−14 min, aber zu dünn für ein 77 mm hohes Drehteil).

## Geprüft (Skripte in `cad/sim/`, Stand 12.12. abends)

* Kollisionen in Ruhe und mit gedrückter Taste, inkl. Tastenfeder in Ruhe und zusammengedrückt: keine.
  Alle STL wasserdicht.
* Montagewege: alles frei von oben, nur die Rastungen federn (0,3–0,8 mm, Dehnung ≤ 1,4 %).
* Schaltwerk: Monte-Carlo mit 100 Toleranz-Varianten im M4s-Sockel: Rad bei Hubende 13,1–14,9°
  (nötig 6,2–18,6°), Rastspitze ab 5,3–6,5 mm Hub überschritten, 0 Fehlschaltungen; die federnde
  Klinke (2,9–4,6 mm Auslenkung) stößt nirgends an Sockel oder Trog. 30 Drücke hintereinander = 30 Fächer.
* Tablettenausgabe (MuJoCo, Fenster volle Fachbreite, je Zeile 15–18 Fächer):

| Füllung je Fach | Reibwert 0,3 | 0,4 | 0,5 | 0,6 |
|---|---|---|---|---|
| 1 Kapsel 00 + 2 Tabletten + 2 Dragees | 99 % | 100 % | 85 % | 76 % |
| 8 Tabletten | 97 % | 94 % | 88 % | 93 % |

Vergleich gleiche Läufe M4 (Ø 206): Mischfüllung 0,4 100 %, 0,6 97 %; 8 Tabletten 0,4 94 %, 0,6 100 %.
Zwischengröße Ø 186: Mischfüllung 0,6 86 %, 8 Tabletten 93–97 %.
(Gerechnet mit 1,2-mm-Rippen; die 0,86-mm-Rippen machen das Fach 0,4 mm breiter.)

Bewertung: Bei normaler Füllung und glatten Tabletten gleich gut wie M4. Mit klebrigen
Kapseln/Dragees bleibt in der schmalen Variante öfter etwas im Fach, weil Fenster und Fach schmaler
sind. Höchstens 1 Kapsel Größe 00 je Fach, wie bei M4.

## Für Fusion 360

Maßgebend sind die Parameter oben; alles Übrige (Schaltwerk, Box, Bedienplatte, Rastungen, Schale)
ist identisch mit M4 und in `cad/pillendose-m4.scad` / `pillendose-m4-box.scad` beschrieben.
