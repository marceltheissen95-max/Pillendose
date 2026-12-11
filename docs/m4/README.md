# Pillendose M4 – flach, Ø 206 mm, gesteckt, Steuerbox im Deckel

Gleiche Bedienung wie M3: Taste vorne links, ein Druck = ein Fach weiter, 28 Fächer + Blindfach.
CAD: `cad/pillendose-m4.scad` + `cad/pillendose-m4-box.scad` (bauen auf M3/M2 auf), STL: `cad/stl-m4/`,
Firmware: `firmware/pillendose-m4-steuerbox/`.

![Zusammenbau](zusammenbau.png)

## Was sich gegenüber M3 ändert

| Punkt | M3 | M4 |
|---|---|---|
| Größe | Ø 243 mm, ca. 166 mm hoch | **Ø 206 mm, 69 mm hoch**, nichts steht über |
| Fachgröße | 35 cm³ | **17,8 cm³** (gut 50 %) |
| Auswurf | Loch im Boden → Trichter → Schnapsglas | **Fenster in der Außenwand → kurze Rutsche → Ausgabeschale vorne** |
| Fachboden | Bodenplatte unter dem Karussell | **feststehender 45°-Kegel**, Tabletten rutschen von selbst an die Außenwand |
| Schrauben | 4 × M3 × 16 + Muttern, 3 × M3 × 10 direkt in PETG | **keine** |
| Elektronik | Steck-Panel in der Gehäusewand | **runde Steuerbox mittig im Deckel versenkt**, Bedienplatte bündig mit dem Deckel |
| Steuerung | Arduino Nano, OLED 0,96", KY-040, Reed + Magnet | **RP2040-Zero, 2,0"-TFT mit Drehknopf, IR-Sensor zählt die Fächer** (kein Kabel nach unten) |
| Deckel | Haube | **klarer Ring, mit Lasche und Öse für Vorhängeschloss oder Plombe** |
| Druck (PrusaSlicer, 0,20 mm, 2 Wände, 15 %) | ca. 21 h, 700 g | **ca. 19 h, 500 g** inkl. Steuerbox |

## So funktioniert der Auswurf

![Schnitt](schnitt.png)

Der Fächerring hat nur Trennrippen, keinen Boden. Darunter steht ein Kegel mit 45° Gefälle nach außen, die
Tabletten liegen deshalb immer außen an der Wand. Vorne ist in der Wand ein Fenster, gerade so breit wie ein Fach.
Dreht die Taste ein Fach vor das Fenster, rutschen die Tabletten hinaus, über die Rutsche in die Schale.
Die Nachbarfächer bleiben zu. In der Startstellung steht das Blindfach vor dem Fenster: Es hat eine eigene
Außenwand, die das Fenster verschließt.

## Steuerbox in der Mitte

![Steuerbox](steuerbox.png)

Die Mitte des Fächerrings war leer. Dort sitzt jetzt die Steuerbox (Ø 111 mm, 30 mm tief), versenkt im Deckel:

* **Napf** (neues Teil, orange): steckt auf der Welle und dreht den Fächerring über 5 Mitnehmer. Er trägt unten
  einen Kranz mit 29 Schlitzen. Bisher war die Nabe Teil des Fächerrads, jetzt ist das Rad zweiteilig, damit die
  Mitte frei wird und beide Teile ohne Stützen druckbar sind.
* **Steuerbox** (schwarz): steht still. Ein 45°-Kragen liegt in der Senkung des Deckels, 3 Rastnasen klicken unter
  den Deckel. Herausnehmen geht nur bei abgenommenem Deckel (Nasen von unten eindrücken), ein Schloss am Deckel
  sichert also auch die Box. Eine Kerbe hinten richtet sie aus (Display zeigt nach vorne).
* **IR-Sensor TCRT5000** schaut durch den Boxboden auf den Schlitzkranz. In Ruhestellung steht ein Schlitz unter dem
  Sensor, beim Weiterschalten läuft genau ein Steg durch: ein Impuls pro Fach. Damit braucht es keinen Reed-Kontakt,
  keinen Magneten und kein Kabel in den Sockel.
* **Bedienplatte** mit dem 2,0"-TFT-Modul (Drehknopf und Taster auf dem Modul) klickt von oben in die Box.
  USB-C des RP2040-Zero ist oben hinten an der Bedienplatte: Netzteil-Kabel einstecken, fertig.

**Bitte vor dem Druck nachmessen:** Die Maße des TFT-Moduls sind geschätzt (Platine 60 × 40 mm, Sichtfenster
43 × 33 mm, Drehknopf 21 mm rechts der Mitte). Wenn sie abweichen, in `pillendose-m4-box.scad` die Werte `TFT_PCB`,
`TFT_WIN`, `TFT_WIN_C`, `ENC_C`, `ENC_H` und `BTN_C` anpassen, dann nur die Bedienplatte neu drucken (45 min).

## Verbindungen (alle ohne Schrauben)

| Verbindung | Art | Lösen |
|---|---|---|
| Fachboden (Trog) → Sockel | 4 Rastzungen im Sockelrand klicken über Nasen am Trog; die Rutsche passt nur in einer Lage | Zungen nach außen drücken, Trog abheben |
| Schaltwerk → Sockel | Lagerzapfen, Schienen, Rastbolzen-Kanal sind Teil des Sockels; ein Steg am Trog hält die Taste | Trog abnehmen |
| Napf → Welle | gesteckt (Welle mit Passfeder) | abheben |
| Fächerring → Napf | liegt auf der Napfwand, 5 Mitnehmer greifen in Nuten (in jeder Lage richtig) | abheben |
| Deckel → Trog | Schürze klickt über 4 Wulste; Öse am Trog durch den Schlitz der Lasche | abziehen |
| Steuerbox → Deckel | Kragen + 3 Rastnasen | nur von unten |
| Bedienplatte → Box | 3 Rasthaken | bei ausgebauter Box Haken durch die Fenster drücken |
| Module in der Box | TFT zwischen 2 Halteleisten, RP2040 steht in einem Fuß, DS3231 im Rahmen, TCRT5000 im Köcher unter 2 Rastleisten, Summer im Ring | – |
| Ausgabeschale → Sockel | Schwalbenschwanz, von oben einschieben | nach oben ziehen |

## Abschließen

Vorne links neben der Taste sitzt am Trog eine Öse (Loch Ø 5 mm). Sie geht durch den Schlitz der Deckellasche.
Ein kleines Vorhängeschloss (Bügel bis Ø 5 mm) oder eine Plombe durch die Öse, und weder Deckel noch Steuerbox
lassen sich abheben. Ohne Loch: im CAD `LOCK_HOLE = false`, später reicht ein 5-mm-Bohrer.
Abschließen stört die Erinnerung nicht: Der Alarm hört auf, sobald die Taste gedrückt wird.

## Druckteile (Bambu Lab A1, PETG, keine Stützen, 0,20 mm Standard, 2 Wände, 15 %)

| Nr | Teil | Datei | Maße [mm] | Farbe | Zeit / Filament | Lage |
|---|---|---|---|---|---|---|
| 01 | Sockel | `sockel.stl` | 206 × 214 × 23 | schwarz | 3 h 10 / 81 g | |
| 02 | Fachboden (Trog) | `trog.stl` | Ø 203 × 52 | schwarz | 3 h 50 / 154 g | Deckplatte unten |
| 03 | Fächerring | `carousel.stl` | Ø 199 × 45 | orange | 3 h 30 / 57 g | kopfüber (Nummern unten) |
| 11 | Napf | `napf.stl` | Ø 116 × 48 | orange | 2 h 50 / 47 g | Boden unten |
| 04 | Deckel (Ring) | `lid.stl` | Ø 206 × 22 | klar | 1 h 20 / 43 g | Oberseite unten |
| 09 | Steuerbox | `box.stl` | Ø 114 × 30 | schwarz | 1 h 25 / 41 g | Boden unten |
| 10 | Bedienplatte | `boxcover.stl` | Ø 108 × 12 | schwarz | 45 min / 17 g | Oberseite unten |
| 05 | Schaltrad mit Welle | `wheel.stl` | Ø 107 × 34 | schwarz | 1 h 50 / 36 g | Zahnseite unten |
| 06 | Rastbolzen | `plunger.stl` | 14 × 7 × 4,4 | schwarz | 2 min | |
| 07 | Taste | `slider.stl` | 23 × 101 × 14 | orange | 20 min / 6 g | |
| 08 | Ausgabeschale | `tray.stl` | 70 × 50 × 18 | orange | 25 min / 14 g | |

Fertige Bambu-Studio-Projekte (Platten belegt): `Pillendose_M4_1_schwarz.3mf` (Sockel; Trog; Steuerbox + Schaltrad
+ Rastbolzen; Bedienplatte), `_2_orange.3mf` (Fächerring; Napf + Taste + Schale), `_3_transparent.3mf` (Deckel).
Beim Öffnen „Projekt laden“ wählen. Schneller: Sockel, Trog und Fächerring mit 0,28 mm (spart ca. 1,5 h).

## Zukaufteile

Mechanik:
* Kugelschreiberfeder für die Taste (Ø außen ≤ 6,5 mm, ca. 30 mm lang)
* Druckfeder für den Rastbolzen: Draht 0,5 mm, außen 4,5 mm, 30 mm lang
* keine Schrauben, keine Muttern, kein Kleber; optional kleines Vorhängeschloss (Bügel ≤ 5 mm) oder Plombe

Steuerbox (alles gesteckt, kein Löten):
* Waveshare **RP2040-Zero mit Stiftleisten** (Variante „RP2040-Zero-M“ oder mit angelöteten Leisten)
* **2,0"-TFT-Modul ST7789 240 × 320 (SPI) mit EC11-Drehgeber** (dein Modul)
* DS3231-RTC-Modul mit CR2032
* TCRT5000-IR-Modul (blaue Platine 32 × 14 mm, 3 oder 4 Pins, mit Poti)
* aktives Summer-Modul, 3-polig, mit Transistor (Low-Level-Trigger)
* Dupont-Kabel Buchse–Buchse, 10 cm
* USB-C-Kabel + 5-V-Netzteil

| RP2040-Zero | an |
|---|---|
| GP2 / GP3 | TFT SCL (SCK) / SDA (MOSI) |
| GP4 / GP5 / GP6 / GP7 | TFT DC / CS / RES / BLK |
| GP0 / GP1 | DS3231 SDA / SCL |
| GP8 / GP9 / GP10 | Drehgeber A / B / Drücken |
| GP11 | Taster am Modul (Zurück) |
| GP12 | TCRT5000 DO |
| GP13 | Summer I/O |
| 3V3 / GND | VCC / GND aller Module |

## Zusammenbau

![Explosionsansicht](explosion.png)

1. **Sockel:** Rastbolzen mit Feder in den Kanal legen, Bolzen nach außen drücken und einen Stift (Büroklammer)
   quer durch das kleine Loch stecken. Schaltrad auf den Lagerzapfen setzen, Stift ziehen.
   Taste mit Feder von innen zwischen die Schienen legen, die Kappe schaut vorne links durch den Schlitz.
2. **Fachboden:** von oben aufsetzen, Rutsche vorne in die Aussparung, Welle durch das Loch in der Mitte.
   Herunterdrücken, bis die 4 Rastzungen klicken.
3. **Napf** auf die Welle stecken (Passfeder hinten), dann den **Fächerring** auflegen, bis die Mitnehmer einrasten.
   Den Ring so drehen, dass das Blindfach vor dem Fenster steht.
4. **Steuerbox bestücken:** TCRT5000 mit dem Sensorkopf nach unten in den Köcher drücken (rastet unter den
   Leisten), DS3231 mit der Batterie nach unten in den Rahmen, RP2040-Zero mit USB-C nach oben und den Stiften nach
   vorne in den Fuß hinten. Summer in den Ring der Bedienplatte, TFT-Modul zwischen die Halteleisten klicken.
   Verkabeln (Tabelle oben), Bedienplatte in die Box klicken.
5. Fächer befüllen, **Deckel** aufdrücken (Lasche über die Öse). **Steuerbox** von oben in den Deckel drücken, bis
   die Nasen klicken (Kerbe hinten).
6. **Ausgabeschale** von oben auf den Schwalbenschwanz unter der Rutsche schieben.
7. **Firmware** aufspielen (Arduino IDE, Board „Waveshare RP2040 Zero“, siehe Kopf der .ino-Datei). Im Menü
   „Sensor testen“ das Poti am TCRT5000 so einstellen, dass „Steg“ und „Schlitz“ beim Weiterschalten wechseln.

## Offen / beim Probedruck prüfen

* Nichts davon ist gedruckt. Erster Test: Trog, Napf und Fächerring (ca. 10 h) und mit den echten Tabletten
  probieren, ob alles über den 45°-Kegel rutscht. Klebrige Weichkapseln (Fischöl) könnten hängen bleiben.
* TFT-Modul nachmessen (siehe oben). Die Firmware ist kompiliert, aber noch nicht auf echter Hardware getestet;
  die Pin-Namen am Modul können anders heißen (z. B. CLK/DT statt A/B).
* Der TCRT5000 ist ca. 1,6 mm über dem Schlitzkranz. Wechselt die Anzeige nicht sauber, das Poti nachstellen.
* Kollisionsprüfung im CAD: keine Überschneidung zwischen allen Teilen, in Ruhe und mit voll gedrückter Taste.
* Der Reed-Rahmen im Sockel wird nicht mehr gebraucht und kann leer bleiben.
