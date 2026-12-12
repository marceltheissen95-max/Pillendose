# Pillendose M4s – Anleitung 1: Zusammenbau der mechanischen Version

Die M4s ist die schmale Pillendose: Ø 166 mm, 99 mm hoch, 28 Fächer + Blindfach mit je 18 cm³.
Sie funktioniert ganz ohne Strom. Ein Druck auf die Taste vorne links dreht das Fächerrad um ein Fach weiter, und
die Tabletten rutschen in die Ausgabeschale. Die Steuerbox (Anleitung 2) lässt sich später jederzeit nachrüsten,
ohne etwas neu zu drucken. Bis dahin verschließt die Blindkappe die Deckelmitte.

* Zeitbedarf: ca. 15 Minuten.
* Werkzeug: keins. Du brauchst nur eine aufgebogene Büroklammer als Haltestift.
* Schrauben und Kleber: keine.

## Stückliste

### Druckteile

Alle Druckteile sind in **einer** Datei: `Pillendose_M4s_alle_Teile.3mf`. Öffne sie in Bambu Studio. Sie enthält 6
Druckplatten für den Bambu Lab A1 (256 × 256 mm). Jede Platte druckst du einzeln mit *Platte slicen* und *Drucken*.

| Nr | Teil | Datei (einzeln) | Platte | Druckzeit 0,20 mm | Gewicht |
|---|---|---|---|---|---|
| 01 | Sockel | `sockel.stl` | 1 | 2 h 34 | 57 g |
| 02 | Trog (Fachboden mit Rutsche) | `trog.stl` | 2 | 2 h 12 | 96 g |
| 06 | Rastbolzen | `plunger.stl` | 2 (Mitte) | 0 h 02 | 1 g |
| 03 | Fächerring | `carousel.stl` | 3 | 3 h 32 | 76 g |
| 07 | Taste | `slider.stl` | 3 (Mitte) | 0 h 15 | 5 g |
| 04 | Deckel (klar) | `lid.stl` | 4 | 0 h 50 | 24 g |
| 08 | Ausgabeschale | `tray.stl` | 4 (Mitte) | 0 h 25 | 14 g |
| 11 | Napf | `napf.stl` | 5 | 2 h 44 | 66 g |
| 05 | Schaltrad mit Welle | `wheel.stl` | 5 | 1 h 47 | 34 g |
| 09 | Steuerbox | `box.stl` | 5 | 1 h 02 | 28 g |
| 10 | Bedienplatte | `boxcover.stl` | 5 | 0 h 46 | 17 g |
| 12 | Blindkappe | `cap.stl` | 6 | 0 h 49 | 27 g |

* **Nur Mechanik:** Auf Platte 5 die Steuerbox und die Bedienplatte löschen, Platte 6 drucken. Das sind ca. 15 h und 400 g.
* **Mit Steuerung:** Platte 6 weglassen. Das sind ca. 16 h und 415 g.
* Eine 1-kg-Rolle PETG reicht für beide Varianten.

Die Zeiten sind Schätzungen von PrusaSlicer mit 15 % Füllung. Der Deckel braucht mit 100 % Füllung etwas länger.

### Zukaufteile

| Anzahl | Teil | Maße | Wofür |
|---|---|---|---|
| 1 | Druckfeder (Kugelschreiberfeder) | außen höchstens 6,5 mm, innen mindestens 4 mm, ca. 30 mm lang | Rückstellung der Taste |
| 1 | Druckfeder | Draht 0,5 mm, außen 4,5 mm, 30 mm lang (ca. 0,5 N/mm) | Rastbolzen, Rastung des Schaltrads |
| 1 | Büroklammer | | Haltestift, nur während der Montage |
| 1 | kleines Vorhängeschloss oder Plombe (optional) | Bügel bis 5 mm | Abschließen |

Die Taste ist mit einer Kugelschreiberfeder schon richtig abgestimmt. Ein Federsortiment aus dem Baumarkt passt auch.

## Druckeinstellungen (Bambu Studio)

| Einstellung | Wert |
|---|---|
| Drucker | Bambu Lab A1, Düse 0,4 mm, Texturplatte oder glatte PEI-Platte |
| Filament | PETG (z. B. Bambu PETG HF oder Generic PETG). Für den Deckel transparentes PETG |
| Schichthöhe | 0,20 mm. Schneller geht es mit 0,28 mm für Platte 1, 2, 3 und 5: insgesamt ca. 13 h 45 |
| Wände | 2 |
| Füllung | 15 % Gyroid. Der Deckel ist in der Datei schon auf 100 % gestellt, dann wird er klar. Den Deckel immer mit 0,20 mm drucken |
| Stützen | aus. Alle Teile liegen so, dass sie ohne Stützen druckbar sind |
| Brim | aus. Bei Napf und Fächerring (77 mm hoch) hilft ein Brim, wenn sie sich ablösen |

Alle Teile liegen in der Datei schon in der richtigen Lage. Bitte nicht drehen.

## Vor dem Zusammenbau

* Alle Teile entgraten, vor allem die Rastnasen und die Gleitflächen der Taste.
* Probelauf ohne Federn: Das Schaltrad auf den Zapfen setzen. Es muss sich leicht drehen lassen.
* Die Taste ohne Feder zwischen die Schienen legen. Sie muss leicht gleiten.

## Schritt 1 – Sockel bereitlegen

![Sockel](bilder/m1.png)

Lege den Sockel mit der offenen Seite nach oben hin. So findest du dich zurecht:

* Vorne ist der Block mit dem Schwalbenschwanz für die Ausgabeschale.
* Vorne links ist der Schlitz für die Taste.
* In der Mitte steht der Lagerzapfen für das Schaltrad.
* Rechts neben der Mitte liegt der Kanal für den Rastbolzen.
* Hinter dem Tastenschlitz steht ein Pfosten mit einem waagrechten Dorn. Auf ihn kommt die Tastenfeder.

## Schritt 2 – Rastbolzen mit Feder einlegen

![Rastbolzen](bilder/m2.png)

1. Die Druckfeder (0,5 × 4,5 × 30) in den Kanal rechts legen.
2. Den Rastbolzen davor legen, mit der Spitze zur Mitte.
3. Den Bolzen gegen die Feder nach außen drücken. Dann eine aufgebogene Büroklammer quer durch das kleine Loch im
   Kanal stecken. Sie hält den Bolzen zurück, bis das Schaltrad sitzt.

## Schritt 3 – Schaltrad aufsetzen

![Schaltrad](bilder/m3.png)

1. Das Schaltrad mit der Welle nach oben auf den Lagerzapfen setzen. Die Passfeder an der Welle zeigt nach hinten.
2. Die Büroklammer herausziehen. Der Rastbolzen springt in eine Mulde des Rastkranzes.

Das Rad dreht sich jetzt nur noch in spürbaren Schritten.

## Schritt 4 – Tastenfeder und Taste einsetzen

![Taste und Feder](bilder/m4.png)

1. Die Kugelschreiberfeder (blau im Bild) hinten auf den Dorn am Pfosten stecken.
2. Die Taste von oben zwischen die beiden Schienen legen. Die Kappe schaut vorne links durch den Schlitz.
3. Die Taste dabei nach vorne schieben, bis der kleine Zapfen an ihrer Rückseite in der Feder steckt.
4. Probedrücken: Ein voller Druck dreht das Schaltrad um genau einen Schritt weiter, und die Taste federt zurück.
   Bis die Feder hält, die Taste mit einem Finger von oben in den Schienen halten.

## Schritt 5 – Trog aufsetzen

![Trog](bilder/m5.png)

1. Den Trog von oben aufsetzen. Die Rutsche vorne passt nur in einer Lage in die Aussparung des Sockels.
2. Rundum herunterdrücken, bis alle 4 Rastzungen hörbar klicken.

Zum Lösen die 4 Zungen am Sockelrand mit dem Fingernagel nach außen drücken und den Trog abheben.

## Schritt 6 – Napf auf die Welle stecken

![Napf](bilder/m6.png)

Den Napf mit dem Boden nach unten auf die Welle stecken. Die Nut in der Nabe gleitet über die Passfeder.
Der Napf liegt auf dem Wellenende auf und dreht sich mit dem Schaltrad.

## Schritt 7 – Fächerring auflegen

![Fächerring](bilder/m7.png)

1. Den Fächerring so auflegen, dass sein innerer Kragen auf der Napfwand liegt. Die 5 Mitnehmer des Napfs müssen in
   die Nuten rasten. Der Ring passt in jeder der 5 Stellungen.
2. Den Ring zusammen mit dem Napf so drehen, dass das Blindfach vorne vor dem Auswurffenster steht. Dazu ein paarmal
   die Taste drücken, bis es passt.

Das Blindfach erkennst du an der geschlossenen Außenwand und an einem Punkt statt einer Nummer auf dem Rand. In
dieser Startstellung verschließt es das Fenster.

## Schritt 8 – Befüllen und Deckel aufsetzen

![Deckel](bilder/m8.png)

1. Fach 1 bis 28 befüllen. Die Nummern stehen auf dem Rand. Fach 1 kommt beim ersten Tastendruck vor das Fenster.
2. Den klaren Deckel aufsetzen. Die Lasche kommt vorne links über die Öse am Trog, damit ist die Lage festgelegt.
3. Rundum andrücken, bis die Schürze über die Wulste klickt.

**So viel passt in ein Fach:**

* Tabletten und kleine Kapseln: bis zu 8 Stück.
* **Große Kapseln (Größe 00, ca. 23 mm lang): höchstens 1 je Fach.** Zwei große Kapseln können sich quer
  zwischen den Trennrippen verkeilen.
* Längliche Kapseln möglichst längs zur Wand einlegen, also von der Mitte nach außen.
* Klebrige Weichkapseln rutschen in der schmalen M4s schlechter als in der breiten M4. Fächer trocken und sauber halten.

## Schritt 9 – Blindkappe einsetzen

![Blindkappe](bilder/m9.png)

1. Die Blindkappe von oben in die Öffnung des Deckels drücken. Der Pfeil zeigt nach vorne, die Nase hinten passt in
   die Kerbe des Deckels.
2. Drücken, bis die 3 Rastnasen unter dem Deckel einrasten.

Von oben lässt sich die Kappe nicht mehr herausziehen. Zum Lösen den Deckel abnehmen und die Nasen von unten
eindrücken.

## Schritt 10 – Ausgabeschale einschieben

![Ausgabeschale](bilder/m10.png)

Die Ausgabeschale von oben auf den Schwalbenschwanz unter der Rutsche schieben, bis sie unten aufsteht.
Zum Leeren nach oben abziehen.

## Fertig – Bedienung

![Fertig](bilder/m11.png)

* **Einnehmen:** Die Taste einmal ganz durchdrücken. Das nächste Fach kommt vor das Fenster, und die Tabletten
  rutschen in die Schale.
* **Nachfüllen:** Den Deckel abnehmen, die Blindkappe bleibt dabei im Deckel. Die Fächer füllen, den Fächerring
  wieder auf das Blindfach stellen und den Deckel aufsetzen.
* **Abschließen:** Ein kleines Vorhängeschloss oder eine Plombe durch die Öse vorne links hängen. Dann lassen sich
  weder Deckel noch Blindkappe abnehmen. Die Taste funktioniert weiter.

## Wenn etwas hakt

| Problem | Ursache / Abhilfe |
|---|---|
| Taste schaltet nur ein halbes Fach | Die Taste wurde nicht ganz durchgedrückt, und der Rastbolzen holt das Rad zurück. Ganz durchdrücken. |
| Rad dreht zwei Fächer | Die Rastbolzenfeder fehlt oder ist zu weich. |
| Taste kommt nicht zurück | Die Feder sitzt nicht auf Dorn und Zapfen, oder sie ist zu kurz. Ca. 30 mm lang verwenden. |
| Taste klemmt | Gleitflächen und Schienen entgraten. Die Feder darf außen höchstens 6,5 mm haben. |
| Tabletten bleiben liegen | Klebrige Kapseln rutschen schlecht über 45°. Das Fach sauber halten und einmal leicht klopfen. |
| Große Kapsel klemmt im Fenster | Es lag mehr als eine Kapsel der Größe 00 im Fach. Deckel ab, Kapsel lösen und künftig nur eine große Kapsel je Fach einlegen. |
| Deckel klickt schwer | Die Wulste am Trog leicht anschleifen. |
| Trog sitzt nicht | Die Rutsche ist nicht in der Aussparung. Den Trog drehen, bis er einrastet. |
