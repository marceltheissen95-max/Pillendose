# Pillendose M4 – flach, Ø 206 mm, gesteckt, Auswurf zur Seite

Gleiche Bedienung wie M3: Taste vorne links, ein Druck = ein Fach weiter, 28 Fächer + Blindfach.
CAD: `cad/pillendose-m4.scad` (baut auf M3/M2 auf), STL: `cad/stl-m4/`.

![Zusammenbau](zusammenbau.png)

## Was sich gegenüber M3 ändert

| Punkt | M3 | M4 |
|---|---|---|
| Größe | Ø 243 mm, ca. 166 mm hoch | **Ø 206 mm, ca. 68 mm hoch** (Erker vorne rechts +40 mm) |
| Mittelraum (leer) | Ø 160 mm | **Ø 118 mm** |
| Fachgröße | 35 cm³ | **17,8 cm³** (gut 50 %) |
| Auswurf | Loch im Boden → Trichter → Schnapsglas | **Fenster in der Außenwand → kurze Rutsche → Ausgabeschale vorne** |
| Fachboden | Bodenplatte unter dem Karussell | **feststehender 45°-Kegel**, Tabletten rutschen von selbst an die Außenwand |
| Schrauben | 4 × M3 × 16 + Muttern, 3 × M3 × 10 direkt in PETG | **keine** |
| Elektronik | Steck-Panel in der Gehäusewand | **Erker vorne rechts, mit dem Sockel gedruckt**, Klickdeckel |
| Deckel | Haube | **klar, mit Lasche und Öse für Vorhängeschloss oder Plombe** |
| Druck (PrusaSlicer, 0,20 mm, 2 Wände, 15 %) | ca. 21 h, 700 g | **ca. 17 h, 460 g** inkl. Erker; mit 0,28 mm für Sockel, Trog, Fächerrad ca. 15,5 h |

## So funktioniert der Auswurf

![Schnitt](schnitt.png)

Das Fächerrad hat nur Trennrippen, keinen Boden. Darunter steht ein Kegel mit 45° Gefälle nach außen, die
Tabletten liegen deshalb immer außen an der Wand. Vorne ist in der Wand ein Fenster, gerade so breit wie ein Fach.
Dreht die Taste ein Fach vor das Fenster, rutschen die Tabletten hinaus, über die Rutsche in die Schale.
Die Nachbarfächer bleiben zu. In der Startstellung steht das Blindfach vor dem Fenster: Es hat eine eigene
Außenwand, die das Fenster verschließt. 45° ist derselbe Winkel wie beim alten Trichter.

## Verbindungen (alle ohne Schrauben)

| Verbindung | Art | Lösen |
|---|---|---|
| Fachboden (Trog) → Sockel | 4 Rastzungen im Sockelrand klicken über Nasen am Trog; die Rutsche vorne passt nur in einer Lage in die Aussparung | Zungen mit dem Fingernagel nach außen drücken, Trog abheben |
| Schaltwerk → Sockel | Lagerzapfen, Schienen, Rastbolzen-Kanal sind Teil des Sockels; ein Steg am Trog hält die Taste von oben | Trog abnehmen |
| Fächerrad → Welle | gesteckt (Welle mit Passfeder, wie bisher) | abheben |
| Deckel → Trog | Schürze mit Schlitzen klickt über 4 Wulste; die Öse am Trog greift durch den Schlitz der Deckellasche, der Deckel kann sich nicht verdrehen | abziehen |
| Ausgabeschale → Sockel | Schwalbenschwanz, von oben einschieben | nach oben ziehen |
| Erkerdeckel → Erker | 2 Rastzungen | seitlich eindrücken, abheben |
| Elektronik im Erker | Nano steckt im Mini-Steckbrett, das Brett klemmt in einer Mulde; DS3231 steckt in Nuten; OLED rastet hinter 2 Nasen; Drehgeber mit seiner Mutter | – |

## Abschließen

Vorne links neben der Taste sitzt am Trog eine Öse (Loch Ø 5 mm). Sie geht durch den Schlitz der Deckellasche.
Ein kleines Vorhängeschloss (Bügel bis Ø 5 mm) oder eine Plombe durch die Öse, und der Deckel lässt sich nicht
mehr abheben. Wer das Loch noch nicht will: im CAD `LOCK_HOLE = false`, dann ist die Öse geschlossen und dient nur
als Verdrehsicherung; später reicht ein 5-mm-Bohrer.

Abschließen stört die Erinnerung nicht: Der Alarm hört auf, sobald die Taste gedrückt wird. Den Drehknopf braucht
man nur zum Einstellen, und der sitzt außen am Erker.

## Druckteile (Bambu Lab A1, PETG, keine Stützen, 0,20 mm Standard, 2 Wände, 15 %)

| Nr | Teil | Datei | Maße [mm] | Farbe | Zeit / Filament | Lage |
|---|---|---|---|---|---|---|
| 01 | Sockel mit Erker | `sockel.stl` | 235 × 234 × 56 | schwarz | 4 h 20 / 115 g | liegt schon schräg, damit es aufs Bett passt |
| 02 | Fachboden (Trog) | `trog.stl` | Ø 203 × 51 | schwarz | 3 h 50 / 153 g | Deckplatte unten |
| 03 | Fächerrad | `carousel.stl` | Ø 199 × 48 | orange | 4 h 15 / 72 g | kopfüber (Nummern unten) |
| 04 | Deckel | `lid.stl` | Ø 206 × 22 | klar | 1 h 40 / 58 g | Oberseite unten |
| 05 | Schaltrad mit Welle | `wheel.stl` | Ø 107 × 34 | schwarz | 1 h 50 / 36 g | Zahnseite unten |
| 06 | Rastbolzen | `plunger.stl` | 14 × 7 × 4,4 | schwarz | 2 min | zusammen mit 05 |
| 07 | Taste | `slider.stl` | 23 × 101 × 14 | orange | 20 min / 6 g | |
| 08 | Ausgabeschale | `tray.stl` | 70 × 50 × 18 | orange | 25 min / 14 g | |
| 09 | Erkerdeckel | `erkerlid.stl` | 84 × 50 × 9 | schwarz | 17 min / 8 g | Oberseite unten |

Fertige Bambu-Studio-Projekte (Platten belegt, Profil gesetzt): `Pillendose_M4_1_schwarz.3mf`, `_2_orange.3mf`,
`_3_transparent.3mf`. Beim Öffnen „Projekt laden“ wählen.

Schneller: Sockel, Trog und Fächerrad mit „0.28mm Extra Draft @BBL A1“ drucken (spart ca. 1,5 h). Den Deckel
für gute Durchsicht mit 0,20 mm und 100 % Füllung drucken.

Aus M3 passt nur noch der Rastbolzen; alle anderen Teile sind neu.

## Zukaufteile

* Kugelschreiberfeder für die Taste (Ø außen ≤ 6,5 mm, ca. 30 mm lang)
* Druckfeder für den Rastbolzen: Draht 0,5 mm, außen 4,5 mm, 30 mm lang
* keine Schrauben, keine Muttern, kein Kleber
* optional: kleines Vorhängeschloss (Bügel ≤ 5 mm) oder Plombe

Erinnerung (optional): Arduino Nano mit angelöteten Stiftleisten, **Mini-Steckbrett 170 Kontakte (47 × 35 mm)**
statt I/O-Shield, DS3231, OLED 0,96" (I²C), Drehgeber KY-040, aktiver Summer, Reed-Modul KY-021, Magnet 6 × 2 mm,
Dupont-Kabel (Stecker–Buchse, 30 cm für den Reed). Firmware und Pinbelegung unverändert (M1/M2); 5 V und GND
werden über eine Reihe des Steckbretts verteilt.

## Zusammenbau

![Explosionsansicht](explosion.png)

1. **Sockel:** Rastbolzen mit Feder in den Kanal legen, Bolzen nach außen drücken und einen Stift (Büroklammer)
   quer durch das kleine Loch stecken. Schaltrad auf den Lagerzapfen setzen, Stift ziehen.
   Taste mit Feder von innen zwischen die Schienen legen, die Kappe schaut vorne links durch den Schlitz.
2. *(optional)* Reed-Modul in den Rahmen neben der Taste legen, Magnet in die Tasche der Taste drücken,
   Kabel durch die Clips am Rand nach vorne rechts und durch das Loch in den Erker führen.
3. **Fachboden:** von oben aufsetzen, die Rutsche vorne in die Aussparung des Sockelrands, die Welle durch das
   Loch in der Mitte (Nut für die Passfeder). Herunterdrücken, bis die 4 Rastzungen klicken.
4. **Fächerrad** auf die Welle stecken (Passfeder hinten). Das Blindfach steht dann vor dem Fenster.
5. Fächer befüllen, **Deckel** aufdrücken, bis er rundum klickt (Lasche über die Öse).
6. **Ausgabeschale** von oben auf den Schwalbenschwanz unter der Rutsche schieben.
7. *(optional)* **Erker:** Steckbrett in die Mulde drücken, Nano einstecken (USB zur linken Seite), DS3231 von oben
   in die Nuten an der rechten Wand schieben, OLED in den Rahmen an der Front drücken, Drehgeber von innen durch
   das Loch und mit seiner Mutter festziehen, Summer an die Schlitze links. Verkabeln, Deckel aufklicken.

## Offen / beim Probedruck prüfen

* Nichts davon ist gedruckt. Erster Test: nur Trog und Fächerrad drucken (ca. 8 h) und mit den echten Tabletten
  probieren, ob alles über den 45°-Kegel rutscht. Glatte Tabletten und Hartkapseln sind unkritisch; klebrige
  Weichkapseln (Fischöl) könnten hängen bleiben.
* Innen ist ein Fach jetzt ca. 12 mm breit (außen 22 mm). Kapseln Gr. 00 (8,5 mm) passen, liegen aber eher längs.
* Rastzungen Sockel → Trog: 0,7 mm Überdeckung. Klickt es zu schwer, die Nasen am Trog kleiner machen.
* Kollisionsprüfung im CAD: keine Überschneidung zwischen allen Teilen, in Ruhe und mit voll gedrückter Taste.
