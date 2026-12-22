# Pillendose E2: Anschluss und Programm

Nichts wird gelötet. Vor dem ersten Einschalten jede Verbindung mit dieser Tabelle vergleichen. Stand 22.12.2026: am Computer getestet, **noch nicht mit echter Elektronik**.

## Kabel (Raspberry Pi Pico, USB-Buchse oben; Pin 1 bis 20 links von oben nach unten, Pin 21 bis 40 rechts von unten nach oben)

| Bauteil | Anschluss am Bauteil | Pico |
|---|---|---|
| Display 0,96" | SDA | Pin 1 (GP0) |
| | SCL | Pin 2 (GP1) |
| | GND | Pin 3 |
| | VCC | 3,3-V-Klemme |
| Motortreiber ULN2003 | IN1, IN2, IN3, IN4 | Pin 4, 5, 6, 7 (GP2 bis GP5) |
| | − | Pin 8 (GND) |
| | + (5 V) | Pin 40 (VBUS) |
| Drehknopf KY-040 | CLK, DT, SW, +, GND | Pin 9, 10, 11, 12, 13 (genau in dieser Reihenfolge nebeneinander) |
| Summer KY-006 | S | Pin 20 (GP15) |
| | − | Pin 18 (GND) |
| Uhr DS3231 | VCC | Pin 22 (GP17) |
| | GND | Pin 23 |
| | SDA | Pin 24 (GP18) |
| | SCL | Pin 25 (GP19) |
| Sensor TCRT5000 | DO | Pin 29 (GP22) |
| | GND | Pin 28 |
| | VCC | 3,3-V-Klemme |
| 3,3-V-Klemme (WAGO 221-413) | | Pin 36 (3V3 OUT) |

Den Sensor nie an 5 V anschließen, sonst kann der Pico Schaden nehmen. Der Motor steckt mit seinem weißen Stecker im Treiber. In die Uhr gehört eine Knopfzelle CR2032.

## Programm aufspielen
1. BOOTSEL-Taste am Pico halten und dabei das USB-Kabel anstecken. Am PC erscheint ein Laufwerk.
2. `firmware/pillendose-e2/pillendose-e2.uf2` darauf kopieren. Der Pico startet neu.

Alternativ in der Arduino IDE `pillendose-e2.ino` öffnen, Hinweise stehen am Anfang der Datei.

## Erster Start (ohne Ringe, dauert höchstens etwa 5 Minuten)
Das Display führt durch Uhr, Einnahmezeiten und Motortest. Beim Motortest fragt es, ob sich der Treiberring rechts herum dreht. Falls nicht, am Knopf drehen, das kehrt die Richtung um. Danach zählt es alle Schlitze. Erkennt es sie nicht, die kleine Schraube auf dem TCRT5000 drehen, bis die Anzeige sauber zwischen OFFEN und STEG wechselt.

## Nachfüllen
1. Im Menü „Nachfüllen“ wählen und **erst alle Ringe abnehmen**. Dann fährt der Motor in die Startstellung. Mit aufgesetzten Ringen fielen dabei Tabletten heraus.
2. Zahl der Ringe wählen. Ringe auf R1, R2, R3 nach vorn stellen, nach Nummern füllen, in der Reihenfolge R1, R2, R3 aufsetzen, drücken.
3. Der Motor ruckelt kurz, damit der Mitnehmer einrastet. Danach zeigt das Display, welches Fach zu welchem Termin gehört.

## Verhalten
- Eine neue Dosis kommt erst, wenn die vorige bestätigt ist.
- War der Strom zur Einnahmezeit weg, fragt das Gerät bis 60 Minuten danach nach. Später zeigt es nur „Verpasst!“ und gibt nichts nachträglich aus.
- Fällt der Strom während der Fahrt aus oder klemmt etwas, meldet es „Störung!“ und bringt das angefangene Fach nach einem Knopfdruck zu Ende. Nach mehreren vergeblichen Versuchen führt es zum Neufüllen.
- Ist die Zeit der Uhr verloren (Batterie leer), gibt es nichts aus, bis sie gestellt ist.
- Eine Ausgabe mit Rütteln dauert etwa 30 Sekunden.
- Das Gerät merkt nicht, ob ein Fach leer war oder ob wirklich alle Ringe aufgesetzt sind.

## Anderes Display
Nur `anzeige.h` kennt das Display. Für ein anderes Display werden die wenigen Funktionen `anz...` in dieser Datei neu geschrieben, der Rest bleibt. Die Displaypins stehen ebenfalls dort. Ein größeres Display braucht außerdem ein anderes Bedienfeld (`platte` im CAD).

## Test
`firmware/test-e2/run.sh 3000 10000` baut Geräte mit zufälligen Toleranzen (Spiel, Sensorschwelle, Flackern, Schrittverluste, vertauschte Motorrichtung) nach.
