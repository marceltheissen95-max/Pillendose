# Pillendose E1 – vollelektrisch mit Motor

![Pillendose E1](bilder/s11.png)

Die E1 gibt zur eingestellten Uhrzeit von allein ein Fach aus. Ein Schrittmotor dreht den Fächerring, die Tabletten
rutschen in die Schale, und das Gerät piept, bis du die Einnahme am Drehknopf bestätigst. Taste, Schaltrad,
Rastbolzen und beide Federn der M4s gibt es nicht mehr.

| | |
|---|---|
| Größe | Ø 166 mm, 99 mm hoch (wie M4s), Schale davor |
| Fächer | 28 + Blindfach, je 18 cm³ |
| Reichweite | 28 Tage bei 1 Einnahme pro Tag, 14 Tage bei 2, 7 Tage bei 4 |
| Antrieb | 28BYJ-48 (5 V) im Sockel, Ritzel 12 Zähne auf Zahnkranz 72 Zähne (6:1) |
| Strom | USB-C-Kabel hinten, 5-V-Netzteil mit mindestens 1 A |
| Montage | gesteckt und geklickt, ohne Schrauben, Kleber und Löten |

**Stand:** Konstruktion und Firmware sind am Rechner geprüft. Gedruckt und mit echter Hardware getestet ist noch nichts.

## So funktioniert es

![Explosionsansicht](explosion.png)

* Der **Napf** hat unten einen Zahnkranz. Er läuft auf einer Bahn im Sockel und nimmt den Fächerring mit.
* In der Mitte steht ein fester **Turm**. Er trägt die Steuerbox mit Display. Zum Befüllen nimmst du nur den klaren
  Deckelring ab. Box, Motor und Position bleiben stehen.
* Ein **IR-Sensor** zählt die Fächer am Schlitzkranz. Beim Blindfach fehlt ein Schlitz, daran findet das Gerät seine
  Nullstellung.
* Nach jeder Ausgabe **rüttelt** der Motor das Fach fünfmal kurz zurück und vor. Das löst hängende Tabletten.
* Das **Auswurffenster** ist 40 mm hoch (M4s: 24 mm). Lange Kapseln können sich dadurch nicht mehr am Fensterrand verkeilen.

## Stückliste

### Druckteile

Alle Teile liegen in `Pillendose_E1_alle_Teile.3mf` (4 Platten, Bambu Lab A1), schon in der richtigen Lage und ohne Stützen.

| Nr | Teil | Platte | Schicht | Zeit | Gewicht | neu gegenüber M4s |
|---|---|---|---|---|---|---|
| 01 | Sockel | 1 | 0,28 | 2 h 48 | 88 g | ja |
| 10 | Ausgabeschale | 1 | 0,28 | 0 h 24 | 14 g | nein |
| 06 | Ritzel (100 % Füllung) | 1 | 0,20 | 0 h 09 | 2 g | ja |
| 02 | Trog | 2 | 0,28 | 1 h 56 | 95 g | ja, höheres Fenster |
| 07 | Bedienplatte | 2 (Mitte) | 0,20 | 0 h 44 | 17 g | ja |
| 03 | Fächerring | 3 | 0,28 | 2 h 31 | 75 g | nein |
| 05 | Turm | 3 (Mitte) | 0,28 | 0 h 56 | 17 g | ja |
| 04 | Napf mit Zahnkranz | 3 | 0,28 | 2 h 15 | 62 g | ja |
| 09 | Deckel, klares PETG | 4 | 0,20 | 0 h 46 | 24 g | nein |
| 08 | Steuerbox | 4 | 0,20 | 1 h 08 | 32 g | ja |

Zusammen **ca. 13 h 40 und 425 g PETG**. Gerechnet mit PrusaSlicer und den Geschwindigkeiten des A1-Profils, Bambu Studio
kann etwas abweichen. Alles mit 0,20 mm dauert ca. 16 h. Vom M4s kannst du Fächerring, Deckel und Schale
weiterverwenden, den Trog nicht.

Einstellungen: PETG, 2 Wände, 15 % Gyroid, keine Stützen. Schichthöhe und Füllung sind je Teil in der Datei gespeichert.
Bitte vor dem Druck kurz prüfen, ob Bambu Studio bei den großen Teilen 0,28 mm anzeigt. Beim Napf ist 0,28 mm in Ordnung,
weil die Zahnflanken senkrecht stehen.

### Elektronik

| Anzahl | Teil | Hinweis |
|---|---|---|
| 1 | Schrittmotor **28BYJ-48, 5 V**, mit **ULN2003**-Treiberplatine | als Set, z. B. [BerryBase](https://www.berrybase.de/28byj-48-schrittmotor-5v-dc-uln2003a-treiberplatine) für 2,20 €. Nicht die 12-V-Version |
| 1 | RP2040-Zero mit Stiftleisten | wie M4s |
| 1 | 2,0"-TFT ST7789 mit EC11-Drehgeber | wie M4s, dein Modul |
| 1 | DS3231-Uhrmodul + CR2032 | wie M4s |
| 1 | TCRT5000-IR-Modul mit Poti | wie M4s |
| 1 | **KY-006** (passiver Piezo-Summer) | ersetzt das Summer-Modul der M4s |
| 3 | Hebelklemme WAGO 221-415 | 1 × 3V3, 2 × GND |
| 6 | Dupont-Kabel Buchse–Buchse, 30 cm | Motortreiber zur Box |
| ca. 20 | Dupont-Kabel Buchse–Buchse, 10–20 cm | 7 davon werden halbiert |
| 1 | USB-C-Kabel mit geradem Stecker, Kabel bis Ø 4,5 mm | bleibt fest eingebaut, 1,5–2 m |
| 1 | USB-Netzteil 5 V, mindestens 1 A | |
| 1 | Kabelbinder, bis 3,6 mm breit | hält die Treiberplatine |

Vor dem Druck der Bedienplatte das TFT-Modul nachmessen (die Maße im CAD sind geschätzt), siehe `TFT_*`, `ENC_*` und
`BTN_C` in `cad/pillendose-m4-box.scad`.

## Schritt 0 – Firmware aufspielen und auf dem Tisch testen

1. BOOT-Taste am RP2040-Zero halten, USB einstecken, loslassen. Am PC erscheint ein Laufwerk.
2. Die Datei `pillendose-e1.uf2` auf das Laufwerk ziehen. Fertig.
   Alternativ mit der Arduino IDE: `firmware/pillendose-e1/pillendose-e1.ino`, Board „Waveshare RP2040 Zero“.
3. Alles lose auf dem Tisch verkabeln und einschalten. Uhrzeit und Menü müssen erscheinen.

### Verkabelung

![Verkabelung](bilder/verkabelung.png)

| RP2040-Zero | an |
|---|---|
| 5V | ULN2003 **+** |
| GP5, GP7, GP26, GP29 | ULN2003 IN1, IN2, IN3, IN4 |
| GP0, GP1 | DS3231 SDA, SCL |
| GP2, GP3, GP4, GP6 | TFT SCL/SCK, SDA/MOSI, DC, RES/RST |
| GP8, GP14, GP15 | Drehgeber A, B, PUSH |
| GP27 | TCRT5000 DO |
| GP28 | KY-006 S |
| 3V3 | Klemme 1: TFT VCC, TFT BL, DS3231 VCC, TCRT5000 VCC |
| GND | Klemmen 2 + 3 (mit einem Drahtstück verbunden): TFT GND, TFT CS, DS3231, TCRT5000, KY-006 −, ULN2003 − |

* Für die Klemmen Dupont-Kabel halbieren und 10 mm abisolieren.
* **Nur der Motortreiber kommt an 5V.** Alles andere läuft mit 3,3 V.
* Der Taster am TFT-Modul (KEY) bleibt frei. „Zurück“ ist langes Drücken des Drehknopfs.

## Zusammenbau

### Schritt 1 – Motor einklicken

![Motor](bilder/s1.png)

Den Motor von oben in das Bett rechts im Sockel drücken, die blaue Kabelkappe zeigt zur Mitte. Die beiden Ohren sitzen
auf den Zapfen, die zwei Haken rasten darüber ein.

### Schritt 2 – Ritzel und Treiber

![Ritzel und Treiber](bilder/s2.png)

1. Das Ritzel auf die Motorwelle drücken. Die Stege im Loch gehören auf die flachen Seiten der Welle.
2. Die Treiberplatine links in den Rahmen legen und mit dem Kabelbinder durch die zwei Schlitze festziehen.
3. Den Motorstecker einstecken und die 6 langen Kabel an IN1–IN4, + und − stecken.
4. Etwas Silikonfett auf die Laufbahn und die Zähne geben (empfohlen).

### Schritt 3 – USB-Kabel und Turm

![Turm](bilder/s3.png)

1. Den USB-C-Stecker flach durch die Öffnung in der Laufbahn hinten zur Mitte schieben. Das Kabel in Schlangenlinie um
   die 3 Zapfen legen und durch den Schlitz im Rand nach hinten führen. Innen ca. 15 cm Kabel übrig lassen.
2. USB-Stecker und Motorkabel von unten durch den Turm führen.
3. Den Turm mit den 4 Beinen in die Bodenschlitze drücken, bis er klickt.

### Schritt 4 – Trog aufsetzen

![Trog](bilder/s4.png)

Die Rutsche vorne passt nur in einer Lage. Rundum drücken, bis alle 4 Rastzungen klicken.

### Schritt 5 – Napf einsetzen

![Napf](bilder/s5.png)

Den Napf mit den Zähnen nach unten über den Turm senken. Leicht hin und her drehen, bis die Zähne in das Ritzel greifen
und der Napf auf der Laufbahn aufliegt.

### Schritt 6 – Fächerring auflegen

![Fächerring](bilder/s6.png)

Der Ring passt nur in einer Lage auf die 5 Mitnehmer des Napfs. Noch nicht befüllen.

### Schritt 7 – Steuerbox bestücken

![Steuerbox](bilder/s7.png)

1. TCRT5000 links mit dem Sensorkopf nach unten in den Köcher drücken, DS3231 vorne mit der Batterie nach unten in den Rahmen.
2. RP2040-Zero hinten in den Halter stecken: **USB-C nach unten**, Stifte nach hinten.
3. Die Klemmen liegen lose rechts in der Box.

### Schritt 8 – Bedienplatte bestücken

![Bedienplatte von unten](bilder/s8.png)

TFT-Modul zwischen die Halteleisten drücken, den Summer in den Ring. Alles nach Plan verkabeln, die 6 Motorkabel laufen
durch das Fenster im Boxboden. Dann die Bedienplatte auf die Box klicken.

### Schritt 9 – Box auf den Turm klicken

![Box aufsetzen](bilder/s9.png)

1. USB-C-Stecker von unten in den RP2040-Zero stecken.
2. Die Kabel in den Turm schieben, sie dürfen nicht nach außen zum Napf hängen.
3. Die Box aufsetzen, das Display zeigt nach vorne. Sie passt nur in einer Lage. Drücken, bis die 3 Haken klicken.

### Schritt 10 – Einstellen, bevor Tabletten hineinkommen

Beim ersten Start zeigt das Display „Neu: einrichten“. Drehknopf drücken, dann führt das Gerät durch drei Punkte:

1. **Uhr:** Zeit, Tag, Monat und Jahr drehen, jeweils mit Druck bestätigen.
2. **Einnahmezeiten:** 1 bis 4 Zeiten pro Tag.
3. **Motor:** Der Ring dreht sich. Von oben gesehen muss er **rechts herum** laufen, dann drücken. Läuft er links herum, den
   Knopf einmal drehen, das Gerät merkt sich die Richtung. Danach fährt es eine volle Runde und meldet „28 von 28 erkannt“.
   Findet es weniger, folgt der Sensortest: „Schlitz“ und „Steg“ müssen sich beim Drehen abwechseln, sonst das Poti am
   TCRT5000 nachstellen.

Alle drei Punkte stehen später auch im Menü.

### Schritt 11 – Befüllen, Deckel, Schale

![Deckel](bilder/s10.png)

1. Im Menü **Nachfüllen** wählen. Das Blindfach fährt zum Fenster.
2. Fach 1 bis 28 füllen, den Deckelring aufsetzen und mit dem Drehknopf bestätigen. Der Füllplan zeigt für jedes Fach
   Tag und Uhrzeit.
3. Die Ausgabeschale von oben einschieben.

Den Ring nie von Hand drehen, solange Tabletten darin sind: Jedes volle Fach vor dem Fenster fällt heraus.
Wie viel in ein Fach darf, steht unter [Füllmengen](#füllmengen).

## Füllmengen

Aus 5.610 simulierten Ausgaben, 110 je Zeile und Menge, mit Reibwerten von 0,3 bis 0,6. „Rest“ heißt: Mindestens eine
Tablette blieb nach dem Rütteln im Fach.

| Größe | Empfohlen je Fach | Rest dabei | Anmerkung |
|---|---|---|---|
| Tablette Ø 5–9 mm | bis 8 | 0–1 von 110 | 12 kleine (Ø 5): 0 |
| Tablette Ø 11 mm | bis 5 | 0 | nicht geprüft |
| Tablette Ø 13 mm | bis 3 | 0 | 5 Stück: 4 von 110 |
| Dragee Ø 7 mm | bis 8 | 0 | nicht geprüft |
| Oblong 16 × 7 und 19 × 9 mm | bis 5 | 0 | nicht geprüft |
| Oblong 22 × 10 mm | bis 3 | 0 | nicht geprüft |
| Kapsel Gr. 3 | bis 5 | 0–2 von 110 | einzeln selten quer verklemmt (sie ist so lang wie das Fach breit) |
| Kapsel Gr. 1 | bis 2 | 0 | 3 oder 5 Stück: je 2 von 110 |
| Kapsel Gr. 0 | bis 2 | 0 | 3 Stück: 1 von 110, 5 Stück: 9 von 110 |
| Kapsel Gr. 00 | bis 3 | 0 | 4 Stück: 1 von 110 |
| Weichkapsel 14 × 9,5 mm | bis 5 | 0 | nicht geprüft |
| Weichkapsel 25 × 9,5 mm | bis 3 | 0 | nicht geprüft |
| Gemischt, höchstens 1 sehr großes Teil | bis 8 | 0 | nicht geprüft |

Bitte beim Einnehmen immer kurz nachsehen, ob alles in der Schale liegt. Das Gerät merkt nicht, ob etwas hängen blieb.
Klebrige oder beschädigte Kapseln sind nicht simuliert.

## Im Alltag

* Zur Einnahmezeit gibt das Gerät aus, piept und blinkt. Tabletten nehmen, Drehknopf drücken, fertig.
* **Nie zwei Dosen auf einmal:** Ist die letzte Dosis noch nicht bestätigt, gibt das Gerät nichts Neues aus. Nach dem
  Bestätigen fragt es, ob die nächste fällige Dosis kommen soll.
* **Stromausfall zur Einnahmezeit:** Bis 60 Minuten danach fragt das Gerät nach, später zeigt es „Verpasst!“. Es holt
  nie von allein etwas nach. Das Fach bleibt voll, und alle folgenden Termine rücken um ein Fach nach hinten.
* **Fast leer:** Ab 3 vollen Fächern wird die Anzeige rot.
* **Menü vergessen zu schließen:** Es schließt sich nach 3 Minuten von selbst, damit keine Einnahme ausfällt.
* **Jetzt ausgeben** im Menü gibt das nächste Fach sofort aus, zum Beispiel vor einer Reise.
* Abschließen geht wie bei der M4s mit einem kleinen Schloss durch die Öse vorne links. Das sichert den Deckelring; die
  Box in der Mitte lässt sich weiterhin abziehen.

## Wenn etwas hakt

| Problem | Abhilfe |
|---|---|
| „Stoerung!“ | Der Ring kam nicht weiter, oder der Strom fiel während der Fahrt aus. Deckel ab, nachsehen, dann drücken. Eine angefangene Ausgabe führt das Gerät danach zu Ende. |
| Motor brummt, dreht aber nicht | Reihenfolge IN1–IN4 prüfen: GP5, GP7, GP26, GP29. |
| Motor zu schwach | Laufbahn und Zähne entgraten und fetten, `STEP_US` in der Firmware von 1100 auf 1500 erhöhen. |
| Display dunkel | BL an die 3V3-Klemme, CS an GND prüfen. |
| Tabletten bleiben hängen | Weniger je Fach einfüllen (siehe Füllmengen), klebrige Kapseln nicht mischen. |

## Geprüft

* **Teile:** Alle 10 STL sind wasserdicht und bestehen aus einem Körper. Keine Überschneidung in Einbaulage und in
  Zwischenstellung, alle Montagewege von oben sind frei bis auf die gewollten Rastungen (`cad/sim/e1_pruefung.py`).
* **Verzahnung:** über eine ganze Teilung frei, ca. 0,6° Spiel am Fächerring.
* **Kraft:** Der Motor liefert laut [Datenblatt](https://cdn.shopify.com/s/files/1/0015/7571/4865/files/datasheet_28BYJ-48.pdf)
  mindestens 34 mN·m, am Fächerring also rund 185 mN·m. Geschätzter Bedarf bei vollem Ring: ca. 100 mN·m. Die Reibung
  zeigt erst der Druck.
* **Drehung und Einstellungen (Massentest):** Die echte Firmware lief am PC in 20.000 zufälligen Geräten mit
  unterschiedlichem Sensorabgleich, Spiel, Schrittverlust und vertauschter Motorrichtung (`firmware/test-e1/run.sh`). Jedes wurde
  über den Drehknopf eingestellt und gab alle 28 Fächer aus: 150.000 Einstellungen, 1,68 Mio. Fachwechsel, 560.000 Dosen, 177.000
  Stromausfälle, 144.000 offen gelassene Menüs. Ergebnis: 0 Fehler, größter Stellungsfehler 0,7°. Frühere Stände hatten
  Fehler, die dabei gefunden und behoben wurden (falsche Nullstellung bei verstelltem Sensor, seltene Doppelausgabe nach
  zwei Stromausfällen, blockierendes Menü).
* **Tablettenausgabe:** 5.610 simulierte Ausgaben mit 15 Pillengrößen und 20.460 Tabletten (MuJoCo, `cad/sim/e1_massentest.py`). In
  22 Fächern (0,4 %) blieb etwas hängen, davon 9 bei 5 Kapseln Größe 0. Aus dem Nachbarfach fiel nichts zu früh heraus. Mit
  dem alten 24-mm-Fenster und altem Rütteln waren es bei gleicher Mischung der Größen 8 % statt 0,2 %.
* **Stabilität (gerechnet):** Am Zahn wirken höchstens rund 4 N, das sind unter 1 MPa. PETG hält etwa das 40-Fache aus. Das Fenster
  nimmt 17 mm vom 510 mm langen Trogumfang weg, die Wand darüber bleibt 37 mm hoch geschlossen.
