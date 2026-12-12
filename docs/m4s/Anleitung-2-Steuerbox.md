# Pillendose M4s – Anleitung 2: Elektrische Steuerung nachrüsten

Die Steuerbox erinnert zur eingestellten Uhrzeit mit Summer und blinkendem Display, bis die Taste gedrückt wird.
Ein IR-Sensor schaut von oben auf den Schlitzkranz des Napfs und zählt jedes Fach mit. Es gibt kein Kabel in den
Sockel, nur ein USB-C-Kabel oben an der Bedienplatte. Die Box ersetzt die Blindkappe aus Anleitung 1. Die Mechanik
bleibt unverändert.

Voraussetzung: Die mechanische Version ist nach Anleitung 1 aufgebaut. Box und Bedienplatte sind dieselben wie
bei der großen M4, nur die Wand der Box ist für kürzere Druckzeit 1,29 mm statt 1,2 mm stark.
Zeitbedarf: ca. 45 Minuten, davon 15 Minuten Firmware. Werkzeug: Seitenschneider oder Schere und Abisolierzange
(für 2 Dupont-Kabel), PC mit Arduino IDE.

## Teile

Druckteile (Platte 5 in `Pillendose_M4s_alle_Teile.3mf`, zusammen ca. 1 h 50 und 45 g PETG, Einstellungen wie in Anleitung 1):

| Nr | Teil | Datei |
|---|---|---|
| 09 | Steuerbox | `box.stl` |
| 10 | Bedienplatte | `boxcover.stl` |

**Vor dem Druck der Bedienplatte das TFT-Modul nachmessen.** Die Maße im CAD sind geschätzt (Platine 60 × 40 mm,
Sichtfenster 43 × 33 mm, Drehknopf 21 mm rechts und 7 mm über der Mitte, Taster 21 mm rechts und 12 mm unter der
Mitte). Weichen sie ab, in `cad/pillendose-m4-box.scad` die Werte `TFT_PCB`, `TFT_WIN`, `TFT_WIN_C`, `ENC_C`,
`ENC_H` und `BTN_C` anpassen und nur die Bedienplatte neu exportieren (`openscad -D 'M4PART="boxcover"' -o boxcover.stl pillendose-m4s.scad`).

Elektronik (alles gesteckt, nichts löten):

| Anzahl | Teil | Hinweis |
|---|---|---|
| 1 | Waveshare RP2040-Zero mit Stiftleisten | Variante „RP2040-Zero-M“ oder mit fertig gelöteten Leisten |
| 1 | 2,0"-TFT-Modul ST7789, 240 × 320, SPI, mit EC11-Drehgeber und Taster | dein Modul |
| 1 | DS3231-RTC-Modul + Knopfzelle CR2032 | hält die Uhrzeit ohne Strom |
| 1 | TCRT5000-IR-Modul (Platine ca. 32 × 14 mm, mit Poti) | Digitalausgang „DO“ |
| 1 | aktives Summer-Modul, 3-polig, mit Transistor (Low-Level-Trigger) | |
| 2 | Hebelklemme WAGO 221-415 (5 Anschlüsse) | verteilt 3V3 und GND |
| ca. 25 | Dupont-Kabel Buchse–Buchse, 10–20 cm | 10 davon werden halbiert |
| 1 | USB-C-Kabel + 5-V-Netzteil (≥ 0,5 A) | |

## Schritt 1 – Firmware aufspielen (vor dem Einbau)

1. Arduino IDE öffnen, unter *Datei → Einstellungen → Zusätzliche Boardverwalter-URLs* eintragen:
   `https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json`
2. *Werkzeuge → Board → Boardverwalter*: „Raspberry Pi Pico/RP2040“ installieren, dann Board
   **„Waveshare RP2040 Zero“** wählen.
3. *Bibliotheksverwalter*: **Adafruit ST7735 and ST7789 Library**, **Adafruit GFX Library** und **RTClib** installieren.
4. `firmware/pillendose-m4-steuerbox/pillendose-m4-steuerbox.ino` öffnen.
5. Beim ersten Mal: BOOT-Taste am RP2040-Zero halten, USB einstecken, loslassen. Dann *Hochladen*.

Tipp: Die Module zuerst lose auf dem Tisch verkabeln (Schritt 5) und testen, erst dann einbauen.

## Schritt 2 – IR-Sensor einsetzen

![IR-Sensor](bilder/e1.png)

Den TCRT5000 mit dem schwarzen Sensorkopf nach unten in den Köcher links im Boxboden drücken. Der Kopf schaut durch
das Loch im Boden, die Platine rastet unter den beiden Leisten ein. Die Stiftleiste zeigt zur Mitte.

## Schritt 3 – Uhr und Controller einsetzen

![DS3231 und RP2040](bilder/e2.png)

1. Knopfzelle in das DS3231-Modul setzen. Das Modul mit der Batterie nach unten in den Rahmen vorne links legen,
   die Stiftleiste zeigt nach rechts (Aussparung im Rahmen).
2. Den RP2040-Zero hinten senkrecht in den Fuß stellen: USB-C oben, die Stifte zeigen nach vorne zur Mitte.
   Oben hält ihn später die Bedienplatte.

## Schritt 4 – Bedienplatte bestücken

![Bedienplatte von unten](bilder/e3.png)

1. Die Bedienplatte mit der Oberseite nach unten hinlegen.
2. Den Summer (rund, Ø 12 mm) in den Ring vorne drücken, die Öffnung zeigt zu den Schalllöchern.
3. Das TFT-Modul mit dem Display nach unten zwischen die beiden Halteleisten drücken, bis die Nasen hinter der
   Platine einrasten. Der Drehknopf-Schaft geht durch das große Loch, der Taster sitzt unter dem kleinen Loch.
   Hat der Drehgeber eine Mutter, kann sie von oben zusätzlich aufgeschraubt werden.
4. Den Drehknopf erst ganz am Ende aufstecken.

## Schritt 5 – Verkabeln

![Verkabelung](bilder/verkabelung.png)

**Strom verteilen:** Der RP2040-Zero hat 3V3 und GND nur je einmal. Deshalb:

1. 10 Dupont-Kabel in der Mitte durchschneiden und an der Schnittseite 10 mm abisolieren. So entstehen Kabel mit
   einer Buchse und einem blanken Ende.
2. Klemme 1 (3V3): je ein Kabel zum Pin 3V3 des RP2040, zu VCC des TFT, des DS3231, des TCRT5000 und des Summers.
3. Klemme 2 (GND): genauso mit GND.
4. Die beiden Klemmen liegen lose im Boden der Box (rechte Hälfte).

**Signale** (Dupont Buchse–Buchse):

| RP2040-Zero | an | Modul |
|---|---|---|
| GP0 | SDA | DS3231 |
| GP1 | SCL | DS3231 |
| GP2 | SCL / SCK | TFT |
| GP3 | SDA / MOSI | TFT |
| GP4 | DC | TFT |
| GP5 | CS | TFT |
| GP6 | RES / RST | TFT |
| GP7 | BLK / BL | TFT |
| GP8 | A / CLK / S1 | Drehgeber am TFT-Modul |
| GP14 | B / DT / S2 | Drehgeber |
| GP15 | PUSH / SW | Drehgeber drücken |
| GP26 | KEY | Taster am Modul (Zurück) |
| GP27 | DO | TCRT5000 |
| GP28 | I/O | Summer |

Achtung: GP9 bis GP13 liegen beim RP2040-Zero nur als Lötpunkte an der Unterkante und werden nicht benutzt.
Alle Module laufen mit 3,3 V, nicht an 5 V anschließen.

## Schritt 6 – Bedienplatte aufklicken

![Bedienplatte aufsetzen](bilder/e4.png)

Kabel ordentlich in die Box legen, nichts darf unten aus den Bodenfenstern hängen. Die Bedienplatte so aufsetzen,
dass die USB-C-Öffnung über dem RP2040 steht (hinten), und andrücken, bis die 3 Haken in den Fenstern der Boxwand
einrasten. Der USB-C-Stecker muss sich von oben einstecken lassen.

## Schritt 7 – Blindkappe gegen Steuerbox tauschen

![Blindkappe heraus](bilder/e5.png)

1. Den Deckel abnehmen (bei Schloss: erst aufschließen).
2. Die 3 Rastnasen der Blindkappe von unten eindrücken und die Kappe nach oben herausnehmen.

![Steuerbox einsetzen](bilder/e6.png)

3. Den Deckel wieder aufsetzen.
4. Die Steuerbox von oben in die Öffnung drücken: Das Display zeigt nach vorne, die Nase hinten passt in die Kerbe.
   Drücken, bis die Rastnasen unter dem Deckel klicken. Die Box hängt jetzt im Deckel und berührt den Napf nicht.
5. Drehknopf aufstecken, USB-C-Kabel einstecken.

## Schritt 8 – Einstellen

Drehknopf drücken öffnet das Menü, der Taster am Modul geht zurück.

1. **Sensor testen:** Taste der Pillendose langsam drücken. Die Anzeige muss zwischen „Schlitz“ und „Steg“ wechseln
   und bei jedem Tastendruck um 1 weiterzählen. Sonst das Poti am TCRT5000 mit einem kleinen Schraubendreher
   verstellen (dafür die Box kurz herausnehmen).
2. **Uhrzeit stellen:** Uhrzeit, Tag, Monat, Jahr.
3. **Einnahmezeiten:** Anzahl pro Tag (1 bis 4), dann die Zeiten in 5-Minuten-Schritten.
4. **Neu befüllt:** nach jedem Befüllen wählen (das Blindfach steht vorne). Der Füllplan zeigt, welches Fach an
   welchem Tag zu welcher Uhrzeit dran ist.

Falls der Zähler einmal nicht stimmt: **Fach korrigieren** im Menü.

## Bedienung im Alltag

* Zur Einnahmezeit piept der Summer (die ersten 15 Minuten alle 30 s, danach alle 5 min) und das Display blinkt.
* Taste der Pillendose drücken: Die Tabletten fallen in die Schale, der Sensor erkennt das Weiterschalten, der
  Alarm endet („Danke!“).
* Bis zu 60 Minuten vor der Zeit gedrückt zählt als diese Einnahme, dann kommt kein Alarm.
* Drehknopf drücken während des Alarms: nur stumm schalten, ohne Ausgabe.
* Abschließen geht wie vorher: Schloss durch die Öse, dann lassen sich weder Deckel noch Steuerbox abnehmen.

## Wenn etwas hakt

| Problem | Ursache / Abhilfe |
|---|---|
| Display bleibt dunkel | VCC/GND an den Klemmen prüfen, BLK an GP7. Bei manchen Modulen heißt der Pin „BL“ oder „LED“. |
| Display zeigt Muster oder ist gespiegelt | In der Firmware `tft.setRotation(1)` auf 3 ändern. |
| Drehknopf zählt falsch herum | Kabel an GP8 und GP14 tauschen. |
| „RTC fehlt!“ | SDA/SCL am DS3231 vertauscht oder Knopfzelle fehlt. |
| Zählt nicht beim Drücken | Menü „Sensor testen“, Poti am TCRT5000 nachstellen. |
| Summer piept dauernd | Summer-Modul mit High-Level-Trigger: in der Firmware `BUZ_ACTIVE_LOW = false`. |
