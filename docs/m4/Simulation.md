# Pillendose M4 – Simulation von Zusammenbau, Drücker und Ausgabe (11.12.2026)

Skripte in `cad/sim/` (Teile in Einbaulage: `teile_einbaulage.sh`, benötigt OpenSCAD, trimesh, manifold3d,
shapely, mujoco).

## 1. Zusammenbau (`montage_wege.py`)

Jedes Teil wird in der Reihenfolge der Anleitungen auf seinem Einbauweg (von oben) in 0,5-mm-Schritten
gegen die schon montierten Teile geprüft.

| Schritt | Ergebnis | nötige Auslenkung | Dehnung (PETG) |
|---|---|---|---|
| Rastbolzen (mit Büroklammer zurückgehalten) | frei | – | – |
| Schaltrad auf Zapfen | frei | – | – |
| Taste in die Schienen | frei | – | – |
| Trog auf Sockel | nur die 4 Rastzungen | 0,8 mm über 3,5 mm Weg | ca. 1,3 % ✓ |
| Napf auf Welle | frei (liegt auf Wellenende) | – | – |
| Fächerring | frei | – | – |
| Deckel | nur Rastwulst | 0,3 mm | ca. 1,3 % ✓ |
| Blindkappe bzw. Box | nur 3 Rastzungen | 0,8 mm | ca. 1,4 % ✓ |
| Ausgabeschale | frei | – | – |
| Bedienplatte auf Box | 3 Rasthaken, schleifen 6 mm an der Boxwand | 0,7–0,8 mm | **ca. 3,5 % ✗** |

Bewertung: Reihenfolge und Wege sind gut, nichts muss verkantet oder schräg eingefädelt werden. Einzige
Schwachstelle sind die Rasthaken der Bedienplatte (6 mm kurz, 1,2 mm dick, quer zu den Druckschichten belastet):
Bruchgefahr beim ersten Aufklicken. Abhilfe (umgesetzt 12.12.): Haken 9 mm lang und Nase 0,5 mm → ca. 1,1 %. Nachsimuliert: Weg frei, keine Kollision.

## 2. Drücker (`schaltwerk_m4*.py`)

2D-Kinematik aus den CAD-Parametern: Klinke schiebt das Rad, Rastbolzen (Feder 0,5 N/mm, 3 N Vorspannung) zieht
in die nächste Mulde, Federzunge der Klinke gleitet beim Rückhub über den nächsten Zahn.

* Leerweg 0,9 mm, ab 5,9 mm Hub ist die Rastspitze überschritten, bei vollem Hub (11,6 mm) steht das Rad auf
  14,2° (1 Fach = 12,41°, erlaubt 6,2–18,6°). Nach dem Loslassen rastet es genau auf 12,41°.
* 30 volle Drücke hintereinander: Fach 1 … 30 ohne Abweichung.
* Halber Druck: unter 5,9 mm springt das Rad zurück, darüber ein Fach weiter. Es bleibt nie dazwischen stehen.
* Rückhub: Zunge biegt 3,3 mm aus (Dehnung 0,9 %), Freiraum dafür in Sockel und Trog geprüft. Rückdrehmoment
  51 Nmm gegen 299 Nmm Rastmoment (Sicherheit 5,9).
* Tastenkraft max. ca. 11 N (1,1 kg) mit voll befülltem Karussell.
* Monte-Carlo, 60 Varianten mit Drucktoleranzen (Klinke ±0,25 mm, Zahnteilung ±0,15°, Kopfkreis −0,25/+0,15 mm,
  Hub −0,3 mm): Radstellung 12,9–15,0°, keine Fehlschaltung.

## 3. Tablettenausgabe (`ausgabe_mujoco.py`, MuJoCo 3)

Physiksimulation mit der Geometrie aus dem CAD (45°-Kegel, Fenster, Rutsche, Rippen, Ausgabeschale), das
Fächerrad dreht mit dem Bewegungsablauf aus Teil 2. Füllung einzeln von oben eingeworfen, Schale nach jedem
Druck geleert. Pillen: Kapsel Gr. 00 (23,3 × 8,5 mm, 0,9 g), Tablette Ø 9 × 3,5 mm, Dragee 7 × 5,6 mm.

| Füllung je Fach | Reibwert | Fächer vollständig geleert |
|---|---|---|
| 1 Kapsel 00 + 2 Tabletten + 2 Dragees | 0,25 / 0,4 / 0,6 | 89 von 90 |
| dto. | 0,8 (klebrig, feucht) | ca. 75 % |
| 8 Tabletten | 0,4 | 126 von 128 Tabletten |
| 2 Kapseln 00 + 5 kleine | 0,4 | 24 von 28 Pillen |
| 2 Kapseln 00 | 0,4 | ca. 3 von 4 Fächern |
| 3 Kapseln 00 | 0,4 | ca. 1 von 2 Fächern |

Kein Fach gibt vor seinem Druck etwas aus (Blindfach und Nachbarfächer bleiben dicht).

Schwachstelle: Die Kapsel Gr. 00 ist mit 23,3 mm länger als das Fach an der Wand breit ist (21,7 mm) und als das
Fenster (18,4 mm). Liegen zwei große Kapseln im Fach, verkeilt sich die obere quer zwischen den Rippen und hält
die untere im Fenster fest.

Konsequenz (12.12., Marcels Wahl): Füllhinweis in Anleitung 1, höchstens 1 Kapsel Gr. 00 je Fach; Kegel bleibt 45°.

Getestete Änderungen (2 Kapseln 00, 24 Fächer):

| Variante | geleert |
|---|---|
| wie gebaut (45°) | 38 von 48 Kapseln |
| Fenster 1 mm breiter je Seite | 38 von 48 (hilft nicht) |
| Kegel 50° | 46 von 48 (Fach −12 % oder Gerät +3,4 mm höher) |

Grenzen der Simulation: Reibwerte und Stoßdämpfung sind geschätzt, Pillen sind ideale Formen, keine Feuchte,
kein Staub, kein Abrieb. Ersetzt keinen Probedruck mit echten Tabletten.
