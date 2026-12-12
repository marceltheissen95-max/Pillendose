# Pillendose M4s – schmale, höhere Variante (12.12.2026)

![Vergleich M4 / M4s](vergleich.png)

Marcels Wunsch: Durchmesser so klein wie möglich, dafür höher. Gleiches Fachvolumen wie M4 (17,8 cm³,
28 Fächer + Blindfach), gleiche Mechanik, gleiche Steuerbox, gleiche Anleitungen (docs/m4).

| | M4 | M4s |
|---|---|---|
| Durchmesser | 206 mm | **166 mm** |
| Höhe mit Deckel | 69 mm | **99 mm** |
| Fach außen / innen breit | 20,5 / 12,2 mm | 16,1 / 12,0 mm |
| Fachhöhe über dem Kegel | 45 mm | 74,5 mm |
| Auswurffenster | 18,4 mm | 16,1 mm (volle Fachbreite) |
| Druck 0,20 mm (PrusaSlicer, alle Teile mit Box) | 17 h 40 / 445 g | 18 h 15 / 441 g |

Die Skizze vorab rechnete mit 93 mm Höhe. Real sind es 99 mm, weil der Fächerring innen
Abstand zum Napf braucht (R 61 statt 58).

## CAD

`cad/pillendose-m4s.scad` bindet `pillendose-m4.scad` ein und überschreibt nur Parameter:

* `R3 = 83,2`, `R_W = 80`, `R_TW = 81,4`, `R_IN4 = 61`, `POCKET4 = 74,5`
* `WIN_A = SECT/2 − Rippe/2`: Fenster so breit wie das Fach (in der Simulation klemmten bei 14,5 mm
  Kapsel und Dragee nebeneinander).
* Tastenfeder **hinter** dem Schieber: Pfosten mit Dorn Ø 3,6 im Sockel bei y = −14 … −10 (x 53,5 … 57,5),
  die Feder liegt zwischen Schieber-Rückseite (Sitz Ø 5) und Pfosten. Gleiche Kugelschreiberfeder,
  26 → 14,4 mm. Vor dem Schieber ist bis zur Wand kein Platz mehr.
* Stützen im Sockel nach innen versetzt (`SCREWS`), Konsole 222° → 245° (sonst an der Taste),
  Rastfeder-Kanal am Sockelrand abgeschnitten, keine Reed-Ablage.
* Steuerbox bleibt 29,9 mm hoch und hängt bündig im Deckel (`BOX_Z0`). Der Napf wird dadurch 77 mm
  hoch, sein Schlitzkranz sitzt direkt unter dem Boxboden.

Export: `openscad -D 'M4PART="trog"' -o trog.stl pillendose-m4s.scad`; STL in `cad/stl-m4s/`, alle
Teile in `Pillendose_M4s_alle_Teile.3mf` (6 Platten wie M4, `M4VAR=m4s python3 cad/m4_bambu_3mf.py`).

## Druckzeiten 0,20 mm

| Teil | Zeit | Gewicht |
|---|---|---|
| Sockel | 2 h 34 | 57 g |
| Trog | 2 h 16 | 100 g |
| Fächerring | 5 h 19 | 91 g |
| Napf | 2 h 44 | 66 g |
| Deckel | 0 h 50 | 24 g |
| Steuerbox | 1 h 14 | 34 g |
| Bedienplatte | 0 h 47 | 17 g |
| Blindkappe (statt Box) | 0 h 49 | 27 g |
| Ausgabeschale | 0 h 26 | 14 g |
| Schaltrad | 1 h 48 | 34 g |
| Taste + Rastbolzen | 0 h 18 | 5 g |

## Geprüft (Skripte in `cad/sim/`)

* Kollisionen in Ruhe und mit gedrückter Taste: keine. Alle STL wasserdicht.
* Montagewege: alles frei von oben, nur die Rastungen federn (wie M4, 0,3–0,8 mm).
* Schaltwerk: unverändert, Freiraum für die federnde Klinke im neuen Sockel geprüft.
* Tablettenausgabe (MuJoCo, 3 × 6 Fächer je Zeile, Anteil der Pillen in der Schale):

| Füllung, Reibwert | M4 Ø 206 | M4s Ø 166 | Zwischengröße Ø 186 |
|---|---|---|---|
| 1 Kapsel 00 + 2 Tabletten + 2 Dragees, 0,4 | 100 % | 100 % | 100 % |
| dto., 0,6 (eher klebrig) | 97 % | 76 % | 86 % |
| 8 Tabletten, 0,4 | 94 % | 94 % | 97 % |
| 8 Tabletten, 0,6 | 100 % | 93 % | 93 % |

Bewertung: Bei normaler Füllung und glatten Tabletten gleich gut wie M4. Mit klebrigen
Kapseln/Dragees bleibt in der schmalen Variante öfter etwas im Fach, weil Fenster und Fach schmaler
sind. Höchstens 1 Kapsel Größe 00 je Fach, wie bei M4.

## Für Fusion 360

Maßgebend sind die Parameter oben; alles Übrige (Schaltwerk, Box, Bedienplatte, Rastungen, Schale)
ist identisch mit M4 und in `cad/pillendose-m4.scad` / `pillendose-m4-box.scad` beschrieben.
