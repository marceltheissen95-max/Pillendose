# Pillendose M4 – flach, gesteckt, Auswurf zur Seite

Gleiche Bedienung wie M3: Taste vorne links, ein Druck = ein Fach weiter, 28 Fächer + Blindfach.
Neu ist alles um die Fächer herum. CAD: `cad/pillendose-m4.scad` (baut auf M3/M2 auf), STL: `cad/stl-m4/`.

![Zusammenbau](zusammenbau.png)

## Was sich gegenüber M3 ändert

| Punkt | M3 | M4 |
|---|---|---|
| Höhe | ca. 166 mm (Unterteil 117 + Karussell + Haube) | **ca. 65 mm** |
| Fachgröße | 35 cm³ | **18 cm³** (gut 50 %) |
| Auswurf | Loch im Boden → Trichter → Schnapsglas in der Nische | **Fenster in der Außenwand → kurze Rutsche → Ausgabeschale vorne** |
| Fachboden | Bodenplatte unter dem Karussell | **feststehender 45°-Kegel**, Tabletten rutschen von selbst an die Außenwand |
| Schrauben | 4 × M3 × 16 + Muttern, 3 × M3 × 10 direkt in PETG | **keine** |
| Verbindungen | geschraubt | **geklickt oder gesteckt** (Tabelle unten) |
| Elektronik | Steck-Panel in der Gehäusewand | **eigenes Modul**, steckt außen vorne rechts (optional) |
| Druck (PrusaSlicer, Einstellungen wie Bambu 0,20 mm Standard) | ca. 21 h, 700 g | **ca. 17,5 h, 490 g** (+ Elektronik-Modul 2 h 10 min, 58 g) |

## So funktioniert der Auswurf

![Schnitt](schnitt.png)

Das Fächerrad hat nur Trennrippen, keinen Boden. Darunter steht ein Kegel mit 45° Gefälle nach außen, die
Tabletten liegen deshalb immer außen an der Wand. Vorne ist in der Wand ein Fenster, gerade so breit wie ein Fach.
Dreht die Taste ein Fach vor das Fenster, rutschen die Tabletten hinaus, über die Rutsche in die Schale.
Die Nachbarfächer bleiben zu. In der Startstellung steht das Blindfach vor dem Fenster: Es hat eine eigene
Außenwand, die das Fenster verschließt.

45° ist derselbe Winkel wie beim alten Trichter. Platz für das Schaltwerk bleibt unter der Deckplatte (16 mm wie bisher).

## Verbindungen (alle ohne Schrauben)

| Verbindung | Art | Lösen |
|---|---|---|
| Fachboden (Trog) → Sockel | 4 Rastzungen im Sockelrand klicken über Nasen am Trog; die Rutsche vorne passt nur in einer Lage in die Aussparung | Zungen mit dem Fingernagel nach außen drücken, Trog abheben |
| Schaltwerk → Sockel | Lagerzapfen, Schienen, Rastbolzen-Kanal und Stützen sind Teil des Sockels; der Trog hält alles von oben | Trog abnehmen |
| Fächerrad → Welle | gesteckt (Welle mit Passfeder, wie bisher) | abheben |
| Deckel → Trog | Schürze mit Schlitzen klickt über 4 Wulste | abziehen |
| Ausgabeschale → Sockel | Schwalbenschwanz, von oben einschieben | nach oben ziehen |
| Elektronik-Modul → Sockel | Schwalbenschwanz vorne rechts, von oben einschieben | nach oben ziehen |
| Moduldeckel → Modul | 2 Rastzungen | seitlich eindrücken, abheben |
| Platinen im Modul | Nano-I/O-Shield rastet zwischen 2 Leisten ein, DS3231 steckt in Nuten, OLED rastet hinter 2 Nasen, Drehgeber mit seiner Mutter | – |

## Druckteile (Bambu Lab A1, PETG, keine Stützen, 0,20 mm Standard, 2 Wände, 15 %)

| Nr | Teil | Datei | Maße [mm] | Farbe | Zeit / Filament | Lage |
|---|---|---|---|---|---|---|
| 01 | Sockel | `sockel.stl` | 248 × 243 × 23 | schwarz | 3 h 45 / 96 g | liegt schon schräg (diagonal aufs Bett) |
| 02 | Fachboden (Trog) | `trog.stl` | Ø 240 × 47 | schwarz | 4 h 35 / 187 g | Deckplatte unten |
| 03 | Fächerrad | `carousel.stl` | Ø 236 × 44 | orange | 4 h 20 / 74 g | kopfüber (Nummern unten) |
| 04 | Deckel | `lid.stl` | Ø 243 × 8 | transparent | 2 h 10 / 78 g | Oberseite unten |
| 05 | Schaltrad mit Welle | `wheel.stl` | Ø 107 × 34 | schwarz | 1 h 50 / 36 g | Zahnseite unten (Welle 13 mm länger als M3) |
| 06 | Rastbolzen | `plunger.stl` | 14 × 7 × 4,4 | schwarz | 2 min | zusammen mit 05 |
| 07 | Taste | `slider.stl` | 23 × 121 × 14 | orange | 25 min / 8 g | Kappe an den neuen Radius angepasst |
| 08 | Ausgabeschale | `tray.stl` | 70 × 50 × 18 | orange | 25 min / 14 g | |
| 09 | Elektronik-Modul (optional) | `pod.stl` | 74 × 66 × 60 | schwarz | 1 h 50 / 48 g | |
| 10 | Moduldeckel (optional) | `podlid.stl` | 74 × 66 × 9 | schwarz | 20 min / 10 g | Oberseite unten |

Fertige Bambu-Studio-Projekte (Platten belegt, Profil gesetzt): `Pillendose_M4_1_schwarz.3mf`, `_2_orange.3mf`,
`_3_transparent.3mf`. Beim Öffnen „Projekt laden“ wählen.

Aus M3 passt nur noch der Rastbolzen. Schaltrad (längere Welle), Taste, Fächerrad und alle Gehäuseteile sind neu.

## Zukaufteile

* Kugelschreiberfeder für die Taste (Ø außen ≤ 6,5 mm, ca. 30 mm lang)
* Druckfeder für den Rastbolzen: Draht 0,5 mm, außen 4,5 mm, 30 mm lang (die alte Angabe 0,6 × 7 × 30 passt nicht in den Kanal)
* keine Schrauben, keine Muttern, kein Kleber

Erinnerung (optional), wie bisher: Arduino Nano mit I/O-Shield, DS3231, OLED 0,96" (I²C), Drehgeber KY-040,
Summer, Reed-Modul KY-021, Magnet 6 × 2 mm, Dupont-Kabel 30 cm. Firmware und Steckplan unverändert (M1/M2).

## Zusammenbau

![Explosionsansicht](explosion.png)

1. **Sockel:** Rastbolzen mit Feder in den Kanal legen, Bolzen nach außen drücken und einen Stift (Büroklammer)
   quer durch das kleine Loch stecken. Schaltrad auf den Lagerzapfen setzen, Stift ziehen.
   Taste mit Feder von innen zwischen die Schienen legen, die Kappe schaut vorne links durch den Schlitz.
2. *(optional)* Reed-Modul in den Rahmen neben der Taste legen, Magnet in die Tasche der Taste drücken,
   Kabel durch die Clips am Rand nach vorne rechts und durch das Loch im Sockelrand führen.
3. **Fachboden:** von oben aufsetzen, die Rutsche vorne in die Aussparung des Sockelrands, die Welle durch das
   Loch in der Mitte (Nut für die Passfeder). Herunterdrücken, bis die 4 Rastzungen klicken.
4. **Fächerrad** auf die Welle stecken (Passfeder hinten). Das Blindfach (geschlossene Außenwand) steht dann vor dem Fenster.
5. Fächer befüllen, **Deckel** aufdrücken, bis er rundum klickt.
6. **Ausgabeschale** von oben auf den Schwalbenschwanz unter der Rutsche schieben.
7. *(optional)* **Elektronik-Modul:** Shield mit Nano zwischen die Leisten drücken, DS3231 von oben in die Nuten
   an der linken Wand schieben, OLED in den Rahmen an der Front drücken, Drehgeber von innen durch das Loch
   und mit seiner Mutter festziehen, Summer innen an die Schlitze links. Modul von oben auf den Schwalbenschwanz
   vorne rechts schieben, Deckel aufklicken.

## Offen / beim Probedruck prüfen

* Nichts davon ist gedruckt. Erster Test: nur Trog und Fächerrad drucken (ca. 9 h) und mit den echten Tabletten
  probieren, ob alles über den 45°-Kegel rutscht. Glatte Tabletten und Hartkapseln sind unkritisch; klebrige
  Weichkapseln (Fischöl) könnten hängen bleiben.
* Rastzungen Sockel → Trog: 0,7 mm Überdeckung. Klickt es zu schwer, die Nasen am Trog kleiner machen
  (Parameter im CAD), klemmt es zu wenig, größer.
* Elektronik-Modul ist für ein Nano-I/O-Shield mit 57 × 55 mm ausgelegt. Bei anderen Shields die Breite `SHIELD` im CAD anpassen.
* Kollisionsprüfung im CAD: keine Überschneidung zwischen allen Teilen, in Ruhe und mit voll gedrückter Taste.
