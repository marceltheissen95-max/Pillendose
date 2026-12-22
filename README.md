# Pillendose – automatischer Tablettenspender (Entwurf v0.6)

> **Neu (12/2026): Pillendose E1** – vollelektrisch mit Motor, Basis M4s: [docs/e1](docs/e1/README.md)

Einmal befüllen, bis zu **28 Einnahmen** Ruhe haben. Das Gerät gibt zu eingestellten Uhrzeiten
ein Fach über einen Trichter in ein Schnapsglas aus und piept, bis die Einnahme per Knopfdruck bestätigt wird.
Es weiß nicht, was in den Fächern liegt, und braucht **keine App, kein WLAN, kein Bluetooth**.

| Einnahmen pro Tag | Reichweite einer Füllung |
|---|---|
| 1× | 28 Tage |
| 2× | 14 Tage |
| 3× | 9 Tage |
| 4× | 7 Tage |

![Zusammenbau](docs/img/zusammenbau.png)

> **Neu: rein mechanische Version M1** ohne Strom und Elektronik: Tastendruck = ein Fach weiter. Siehe [docs/mechanisch](docs/mechanisch/README.md).
> **Version 2 (M2):** Steck-Panel statt Ausbrechfenster, Magnet ohne Kleber, Kabelclips, Eckschrauben in Muttern. Siehe [docs/m2](docs/m2/README.md).

## Funktionsprinzip (Karussell)

![Explosionsansicht](docs/img/explosion.png)

1. **Karussell** (orange) mit 29 Sektoren: 28 Fächer ohne Boden + 1 Blindfach mit Boden (Startposition).
   Die Fächer stehen auf der **Bodenplatte**, die nur an einer Stelle vorne ein Loch hat.
2. Ein **28BYJ-48 Schrittmotor** (unter der Bodenplatte) dreht das Karussell zur Einnahmezeit um genau ein Fach weiter.
   Das Fach über dem Loch leert sich über einen **Trichter** in ein **Schnapsglas** (2 cl oder 4 cl), das in einer Nische
   vorne steht. Man nimmt alle Tabletten auf einmal und tauscht das Glas einfach aus. Steht kein Glas da, fängt eine
   **Auffangschale** mit 12 mm hohem, innen angeschrägtem Rand die Tabletten auf. Keine Schublade, nichts kann verhaken.
3. Ein **Magnet** im Karussell und ein **Hallsensor** in der Bodenplatte markieren die Nullposition.
   Nach Stromausfall fährt das Gerät **rückwärts** auf Null und dann zum gespeicherten Fach,
   sodass nur bereits geleerte Fächer über das Loch laufen.
4. Die **Uhr (DS3231 mit Knopfzelle)** läuft auch ohne Strom weiter; Fachzähler und Zeiten liegen im EEPROM.
5. **Deckel** (transparent gedruckt) hält die Tabletten in den Fächern und zeigt den Restbestand.

Außenmaß: 240 × 240 × ca. 165 mm.

## Schnapsglas: welche Gläser passen, wie viel passt hinein?

| | Maß |
|---|---|
| Glas-Nische | 60 mm breit, Gläser bis **Ø 56 mm** und **72 mm Höhe** |
| Standfläche hinter dem Rand | Glasboden bis Ø 40 mm |
| Trichterauslass | 20 × 30 mm, 92 mm über dem Boden |

Ein 2-cl-Pinnchen fasst randvoll meist 25 bis 35 ml, ein volles Fach hat aber 35 cm³. Deshalb:

* **2-cl-Glas:** Fach nur bis zur **Rille** füllen. Jedes Fach hat innen am Außenrand eine Markierung bei 20 ml.
  Das reicht für eine typische Tagesdosis, z. B. 5 große Kapseln (00) + 5 normale Tabletten (geschätzt ca. 14 ml Schüttvolumen).
* **4-cl-Glas** (randvoll ca. 50 ml): das ganze Fach passt hinein.

## Welche Tabletten passen? (Auslegung: mindestens 5 Stück pro Fach)

Jedes Fach: **35 cm³** (v0.4: 13 cm³), 54 mm lang (radial), 10,5 mm breit innen bis 22 mm außen, 40 mm hoch.
Das Auswurfloch ist 50 mm lang und 10–19 mm breit, also so groß wie möglich, ohne dass das Nachbarfach mit aufgeht.

| Tablettenart | Typische Größe | passt? |
|---|---|---|
| Kleine runde Tablette | Ø 6–8 mm | ja, 10+ Stück |
| Normale Tablette / Vitamin D, Zink | Ø 8–10 mm | ja |
| Oblong-Tablette (Multivitamin, Magnesium) | 20 × 9 mm | ja, liegt längs |
| Kapsel Größe 0 | 21,7 × 7,6 mm | ja |
| **Kapsel Größe 00** (typisch für NEM) | 23,3 × 8,5 mm | **ja, liegt längs im Fach** |
| Fischöl-Softgel 1000 mg | ca. 25 × 10 mm | ja, liegt längs |
| Kapsel Größe 000 | 26,1 × 9,9 mm | passt, fällt aber nur gut, wenn sie längs liegt → Grenzfall |

**Faustregel pro Fach (geschätzt, noch nicht mit echten Tabletten getestet):** etwa 8–10 große Kapseln (00 / Softgel)
oder 30+ normale Tabletten, gemischt z. B. 5 große Kapseln + 10 kleine Tabletten.

*v0.1 war mit 8,7 cm³ und nur 5 mm Breite innen zu klein für Kapseln Größe 00; deshalb wurde in v0.2 der Fächerring
nach außen verlegt (Radius 54–84 mm statt 29–66 mm). v0.5 nutzt das A1-Druckbett fast voll aus: Fächerring bis Radius 108 mm, 40 mm hoch.*

## Bedienung (nur ein Drehknopf)

* **Startbildschirm:** Uhrzeit, nächste Einnahme, verbleibende Fächer
* **Drücken** → Menü: *Uhrzeit stellen · Einnahmezeiten (1–4 pro Tag, 5-min-Raster) · Befüllen · Füllplan zeigen · Null justieren*
* **Befüllen:** Karussell fährt auf Null, das Display zeigt den Füllplan („Fach 1 → Mo 08.12. 08:00“ …). Fächer sind auf dem Rand nummeriert.
* **Einnahme fällig:** Fach wird ausgegeben, das Display zeigt „EINNAHME!“, der Piezo piept 15 min lang alle 30 s und danach alle 5 min, **bis der Drehknopf gedrückt wird**.

## Stückliste (Elektronik, typische AliExpress-Preise)

| Teil | Menge | ca. Preis |
|---|---|---|
| Arduino Nano (ATmega328P, USB-C), **Stiftleisten bereits gelötet** | 1 | 3,00 € |
| Nano I/O-Shield / Expansion Board (Nano wird eingesteckt, jeder Pin mit V/G daneben) | 1 | 1,50 € |
| 28BYJ-48 5 V Schrittmotor + ULN2003-Treiberplatine | 1 | 2,00 € |
| DS3231 RTC-Modul (mit CR2032/LIR2032) | 1 | 1,50 € |
| 0,96" OLED SSD1306 I2C, 128×64, **Stiftleiste gelötet** | 1 | 2,00 € |
| KY-040 Drehgeber mit Taster + Drehknopf | 1 | 0,80 € |
| KY-003 Hallsensor-Modul (A3144 auf Platine, Stifte gelötet) | 1 | 0,30 € |
| Neodym-Magnet 6 × 2 mm | 1 | 0,05 € |
| KY-006 Passiv-Summer-Modul | 1 | 0,30 € |
| Dupont-Kabel Buchse-Buchse, 20 cm (40er-Streifen) | 1 Satz | 0,80 € |
| Schrauben M3 × 10 (4× Deck), M3 × 6 + Mutter (2× Motor) | 6 | 0,20 € |
| **Summe Elektronik** | | **≈ 12,80 €** |

**Kein Löten nötig.** Alle Module gibt es mit fertig eingelöteten Stiften. Beim Bestellen auf „soldered“ bzw. „with pins“ achten. Der Motor wird per Stecker an die Treiberplatine gesteckt, alles andere mit Dupont-Kabeln.

Strom: USB-C-Netzteil (5 V, ≥ 1 A) direkt am Nano. Der Motor zieht nur während der Ausgabe ca. 250 mA.

## Steckplan (nur Dupont-Kabel, kein Löten)

Das I/O-Shield hat an jedem Pin eine Dreierreihe **S / V / G** (Signal, 5 V, Masse).
Jedes Modul bekommt seine eigenen Pins, so muss kein Kabel geteilt oder gespleißt werden.
Den Spannungs-Jumper des Shields (falls vorhanden) auf **5 V** stellen.

| Modul | Modul-Pin | Shield-Pin |
|---|---|---|
| DS3231 (Uhr) | SDA / SCL | A4 (S) / A5 (S) |
| DS3231 | VCC / GND | V / G an A4 |
| OLED | SCL / SDA | A0 (S) / A1 (S) |
| OLED | VCC / GND | V / G an A0 |
| KY-040 Drehgeber | CLK / DT / SW | D2 / D3 / D4 (S) |
| KY-040 | + / GND | V / G an D2 |
| KY-003 Hallsensor | S / + / − | D5: S / V / G |
| KY-006 Summer | S / − | D6: S / G |
| ULN2003 Treiber | IN1–IN4 | D8–D11 (S) |
| ULN2003 | + / − | V / G an D8 |
| 28BYJ-48 Motor | 5-pol. Stecker | in die Buchse auf der ULN2003-Platine |

## Optional: Home-Assistant-Variante (ESP32 + ESPHome)

Die **Standardversion bleibt offline** (Arduino Nano, kein Funk). Für Home Assistant gibt es eine optionale Variante,
bei der nur die Steuerplatine getauscht wird. Gehäuse, Druckteile und die übrigen Module bleiben gleich, und es wird weiterhin nur gesteckt.
Fällt WLAN oder Home Assistant aus, arbeitet die Pillendose normal weiter: Die Uhr läuft im DS3231, die Einnahmezeiten liegen im Flash.

**Was in Home Assistant erscheint:** Einnahme 1–4 (Uhrzeiten einstellen), Einnahmen pro Tag, *Einnahme offen*,
verbleibende Fächer, letzte Ausgabe, letzte Bestätigung, Status sowie die Tasten *Jetzt ausgeben*, *Einnahme bestätigen*,
*Befüllt* und *Referenzfahrt*. Bei jeder Ausgabe, Bestätigung, leerem Gerät oder einem Fehler sendet das Gerät ein
Ereignis `esphome.pillendose`. Fertige Automationen für Handy-Benachrichtigungen (mit Knopf „Genommen“, Erinnerung nach
30 min, Hinweis „bald leer“): [`firmware/esphome/homeassistant-automationen.yaml`](firmware/esphome/homeassistant-automationen.yaml).

**Andere Teile als in der Standardversion:**

| statt | jetzt | ca. Preis |
|---|---|---|
| Arduino Nano + Nano-Shield | ESP32 DevKit V1 (30 Pins, **Stifte gelötet**) + ESP32-Erweiterungsplatine 30 Pin (S/V/G je Pin) | 5,50 € |
| KY-003 Hallsensor | **KY-021 Reed-Modul**. Der A3144 braucht 4,5 V, der ESP32 verträgt an den Pins nur 3,3 V. | 0,30 € |

Mehrkosten: etwa 1,50 €. Display, Uhr, Drehknopf, Summer, Motor und Treiber bleiben gleich (alle laufen an 3,3-V-Logik).
Der Motortreiber bekommt seine 5 V vom 5-V-Pin des Shields, der Rest 3,3 V.

| Modul | Modul-Pin | ESP32-Shield |
|---|---|---|
| DS3231 (Uhr) | SDA / SCL / VCC / GND | GPIO21 / GPIO22 / 3V3 / G |
| OLED | SDA / SCL / VCC / GND | GPIO18 / GPIO19 / 3V3 / G (eigener I2C-Bus, kein Kabel teilen) |
| KY-040 Drehgeber | CLK / DT / SW / + / GND | GPIO32 / GPIO33 / GPIO13 / 3V3 / G |
| KY-021 Reed | S / + / − | GPIO16 / 3V3 / G |
| KY-006 Summer | S / − | GPIO23 / G |
| ULN2003 | IN1–IN4 / + / − | GPIO25, 26, 27, 14 / **5V** / G |

**Einrichten:**
1. In Home Assistant das Add-on **ESPHome Device Builder** installieren.
2. `firmware/esphome/pillendose.yaml` als neues Gerät anlegen, `secrets.yaml` nach dem Muster `secrets.yaml.example` ausfüllen.
3. Erstes Aufspielen per USB-C am PC (im Browser über ESPHome Web), danach Updates per WLAN.
4. Gerät in Home Assistant übernehmen. Unter *Einstellungen → Geräte & Dienste → ESPHome → Pillendose → Optionen* die
   Option **„Allow the device to perform Home Assistant actions“** aktivieren, sonst kommen keine Ereignisse an.
5. Automationen aus `homeassistant-automationen.yaml` einfügen, `notify.mobile_app_…` anpassen.

Am Gerät: Knopf kurz drücken bestätigt die Einnahme, 3 s halten bedeutet „befüllt“ (Referenzfahrt und Zähler zurücksetzen).

Status: Die Konfiguration ist mit ESPHome 2026.11 geprüft („Configuration is valid“) und der Code wurde erzeugt.
Komplett kompiliert und auf echter Hardware getestet ist sie noch nicht.

### Funkanlagenrichtlinie (RED): wichtig für den Verkauf

Sobald WLAN im Gerät ist, gilt in der EU die **Funkanlagenrichtlinie 2014/53/EU (RED)** statt nur EMV- und Niederspannungsrichtlinie.
Seit **1. August 2025** schreibt die RED außerdem für internetfähige Funkgeräte Cybersicherheit vor (delegierte Verordnung 2022/30,
Normenreihe EN 18031: z. B. keine Standardpasswörter, sichere Updates, Schutz gespeicherter Daten).
Ein ESP32-Modul mit eigener CE-Kennzeichnung hilft beim Funkteil, ersetzt aber nicht die Konformitätsbewertung
des fertigen Geräts. Die macht, wer es in Verkehr bringt.

Empfehlung: Auf Etsy nur die **Offline-Standardversion** als Gerät verkaufen. Die Home-Assistant-Variante entweder
gar nicht oder nur als **Bauanleitung/Druckteile** anbieten, ohne Funkelektronik. Vor einem Verkauf mit Funk
eine Prüfstelle oder die IHK fragen.

## 3D-Druck

Quelle: [`cad/pillendose.scad`](cad/pillendose.scad) (OpenSCAD, alle Maße als Parameter oben in der Datei).
Fertige STL: [`cad/stl/`](cad/stl/).

| Teil | Material | Hinweis | Volumen (massiv) |
|---|---|---|---|
| `base` Gehäuse mit Glas-Nische, Trichter und Auffangschale | PETG/PLA | Boden auf dem Druckbett, keine Stützen (alle Schrägen 45°) | 503 cm³ |
| `deck` Bodenplatte mit Gleitring | PETG | Oberseite nach oben | 163 cm³ |
| `carousel` Karussell (Ø 228 mm) | **PETG** | Unterseite aufs Bett, 0,2 mm Schichten, Nummern oben | 161 cm³ |
| `lid` Deckel | **PETG transparent** | Decke aufs Bett (STL ist schon gedreht) | 212 cm³ |

Bei 15–20 % Füllung ca. 550–650 g Filament (eine 1-kg-Rolle reicht).

**Zieldrucker Bambu Lab A1** (256 × 256 × 256 mm): Das größte Teil ist 240 × 240 × 117 mm, alle Teile passen einzeln
mit 8 mm Rand. Das SCAD-Modell bricht mit einer Fehlermeldung ab, falls Parameteränderungen das A1-Bett überschreiten.
Empfehlung für Bambu Studio: Profil „Bambu PETG HF“ auf der texturierten PEI-Platte, 0,4-mm-Düse, 0,20 mm Schichthöhe,
3 Wände, 15 % Gyroid. Den Deckel in transparentem PETG mit 100 % Füllung drucken, das gibt die klarste Optik.
Der A1 mini (180 mm) ist zu klein.

## Zusammenbau (ca. 30 Minuten)

Bildanleitung zum Ausdrucken: [`docs/anleitung/Pillendose-Bauanleitung.pdf`](docs/anleitung/Pillendose-Bauanleitung.pdf) (Quelle: `docs/anleitung/index.html`, Bilder aus `cad/anleitung.scad`).


1. Magnet in die Tasche unter dem Karussell kleben. Der A3144 reagiert nur auf einen Pol: vorher mit dem Sensor testen, welche Seite nach unten muss.
2. KY-003-Modul unter die Bodenplatte kleben: die Beinchen des Sensors von Hand um 90° biegen (kein Löten), sodass der Sensorkopf flach in der Tasche über dem Magneten liegt.
3. Motor mit 2 Schrauben unter die Bodenplatte schrauben (Welle nach oben durch das Mittelloch).
4. Nano ins I/O-Shield stecken, das Shield mit doppelseitigem Schaumklebeband auf den Boden kleben, USB-C zum Langloch in der Rückwand. Die übrigen Module ebenfalls kleben. Drehgeber mit seiner Mutter in der Front verschrauben, OLED von innen ins Fenster kleben. Feste Halter folgen, sobald die echten Module zum Nachmessen da sind.
5. Kabel nach Steckplan stecken, Firmware per USB aufspielen.
6. Bodenplatte mit 4 Schrauben aufs Gehäuse, Karussell auf die Welle stecken, Deckel drauf.
7. Menü → *Null justieren*: Blindfach mittig über das Loch drehen, bestätigen. Fertig.

## Firmware

[`firmware/pillendose/pillendose.ino`](firmware/pillendose/pillendose.ino) – Arduino IDE, Board „Arduino Nano“.
Bibliotheken: **RTClib** (Adafruit) und **U8g2** (olikraus).
Status: Syntax geprüft, auf echter Hardware **noch nicht getestet**.

## Verkauf (Etsy) – was zu klären ist

Dass keine App nötig ist, vermeidet App-Store-Prüfungen und Datenschutz-Themen. Es befreit aber **nicht**
von den Regeln für Elektrogeräte und ggf. Medizinprodukte. Das hängt vom Gerät und der Werbung ab, nicht von der Software:

* **Medizinprodukt (MDR)?** Entscheidend ist die *Zweckbestimmung*. Wird das Gerät als „Medikamentenspender zur Therapietreue“
  beworben, kann es als Medizinprodukt gelten. Neutral als „Tabletten-/Nahrungsergänzungs-Spender mit Zeitschaltuhr“
  ohne medizinische Versprechen ist das Risiko deutlich kleiner. Vor dem Verkauf mit IHK oder Fachanwalt abklären.
* **ElektroG / WEEE:** Wer Elektrogeräte in Deutschland verkauft, braucht vorher eine Registrierung bei der stiftung ear;
  Marktplätze prüfen die WEEE-Nummer.
* **CE-Kennzeichnung** (EMV-Richtlinie, RoHS) und **GPSR** (Produktsicherheit: Herstellerangaben, Risikobewertung, Anleitung).
* **Lebensmittelkontakt:** Tabletten liegen direkt auf dem Kunststoff. Lebensmittelechtes PETG verwenden.
* **Variante zum Start:** Als **Bausatz** (nur Druckteile + Anleitung, Elektronik kauft der Kunde selbst) verkaufst du
  kein Elektrogerät, ElektroG und CE-Elektronikrichtlinien greifen dann nicht. GPSR gilt trotzdem. Das wäre der einfachste Einstieg auf Etsy.

## Nächste Schritte

- [ ] Elektronik bestellen, Maße der realen Module nachmessen (Halter für Nano, ULN2003, RTC in v0.2)
- [ ] Probedruck Karussell + Bodenplatte: Laufverhalten, Spaltmaß (0,8 mm), Kippen des großen Karussells (Gleitring), Hängenbleiben großer Kapseln
- [ ] Probe Glas-Ausgabe: landen alle Tabletten im Glas (auch flache, die am 45°-Trichter liegen bleiben könnten), springt ohne Glas nichts über den Rand?
- [ ] Fusion-360-Modell aufbauen (dieses OpenSCAD-Modell dient als Maßvorlage)
- [ ] Optional: Deckel abschließbar / Kindersicherung, Batteriebetrieb (Pro Mini + Sleep)

**Signal:** Bewusst nur ein Summer und keine LED, weil das die günstigste Lösung ist.
Bestätigt wird mit dem Drehknopf, der ohnehin verbaut ist, und nicht über einen Schubladensensor.
Wer lieber ein stilles Signal möchte, steckt statt des Summer-Moduls ein LED-Modul (z. B. KY-011) an D6.
Der Code muss dafür nicht geändert werden, die LED flackert dann im Takt der Pieptöne.
