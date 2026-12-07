# Pillendose M1 – rein mechanische Version (Entwurf)

Gleiches Karussell, gleiche Glas-Nische wie v0.6, aber **ohne Strom, ohne Elektronik, ohne Uhr**.
Ein Druck auf die **Taste vorne links** dreht das Karussell um **genau ein Fach** weiter.
Das Fach über dem Loch leert sich über den Trichter ins Schnapsglas.

![Zusammenbau](zusammenbau.png)

## Funktionsprinzip

![Funktionsprinzip](funktionsprinzip.png)

1. **Taste mit Schubstange** (rot): läuft in einer Führung auf dem Schaltwerk-Träger, Hub 11,6 mm.
   Der Hub endet, wenn die Tastenkappe an der Gehäusewand anliegt.
2. **Schubklinke**: eine federnde Zunge (PETG, 1,3 mm) an der Schubstange schiebt einen Zahn des
   **Schaltrads** (29 Sägezähne = 1 Zahn pro Fach) weiter. Beim Loslassen rutscht sie über den Zahnrücken zurück.
3. **Rastung** (grün): Unter dem Sägezahnkranz hat das Schaltrad einen **Rastkranz** (Zickzack-Profil mit 29 Mulden).
   Ein **Rastbolzen** wird von einer Stahlfeder hineingedrückt. Er zieht das Rad aus jeder Zwischenstellung in die
   nächste Mulde: **weniger als halb gedrückt → zurück ins alte Fach, mehr als halb → ganz ins nächste Fach.**
   Das Karussell kann also nie halb zwischen zwei Fächern stehen bleiben. Die Rastung legt auch die genaue
   Fachstellung fest und verhindert das Zurückdrehen.
4. **Feder** in der Taste: Druckfeder aus einem Kugelschreiber (Ø ≤ 6,5 mm, ca. 30 mm) drückt die Taste zurück.
5. **Welle mit Passfeder**: Das Schaltrad hat eine angedruckte Welle, die durch die Bodenplatte ins Karussell greift.
   Das Karussell lässt sich nur in **einer** Lage aufsetzen.

### Was simuliert wurde

| Prüfung | Ergebnis |
|---|---|
| Schubklinke, volle Umdrehung (29 Drücke), ideale Teile | jeder Druck genau 1 Fach |
| 400 zufällige Drucke mit Toleranzen (Zahnlage ±0,05 mm, Hub ±0,3 mm, Spiel an Zapfen, Führung, Passfeder), 11.600 Drücke | 0 Fehlschaltungen (ohne Rastung, d. h. mit Sperrklinke gerechnet) |
| Rastung: Rückstellung aus jeder Zwischenstellung, Karussell-Reibung 0,03 bis 0,12 Nm (geschätzt: Tabletten + Karussellgewicht) | bis 0,06 Nm exakt in die Mulde; bei 0,09 Nm bleibt höchstens ±1,2°, bei 0,12 Nm ±1,8° Rest (der Nachbarfach-Spalt öffnet erst ab 1,44°, auch dann nur ≤ 0,7 mm) |
| Tastenkraft | ca. **1,6 bis 1,9 kg** (Rastung, Tastenfeder und Reibung zusammen) |
| Kollisionen im CAD (Ruhe, 3 mm, 5,5 mm, 8 mm, voll gedrückt) | keine |
| Hubsperre (Taste muss ganz durch) | verworfen: bei druckbarer Zahngröße 9,5 mm Totweg, in dem das Karussell trotzdem mitläuft |

Nicht simuliert: Ermüdung der Federzunge, Kriechen von PETG, echte Reibwerte. Das zeigt nur ein Probedruck.
Skripte: `cad/schaltwerk_simulation.py`, `cad/schaltwerk_montecarlo.py`, `cad/schaltwerk_rastung.py`.

## Bedienung

* **Befüllen:** Deckel ab. Das Blindfach (Punkt am Rand) steht vorne über dem Loch. Fach 1 bis 28 füllen, Deckel drauf.
* **Einnahme:** Glas in die Nische stellen, Taste einmal ganz durchdrücken. Fach 1 fällt ins Glas, beim nächsten Mal Fach 2 usw.
  Die Fachnummer vorne ist durch den transparenten Deckel zu sehen.
* **Nach Fach 28:** noch einmal drücken, dann steht wieder das Blindfach vorne und man kann neu befüllen.
  Von Hand vorwärts drehen geht auch (Deckel ab, Karussell im Uhrzeigersinn drehen, es rastet in jedem Fach).
* Es gibt **keine Erinnerung und keine Sperre**: Wer zweimal drückt, bekommt das nächste Fach. Ein Füllplan
  (Fach → Tag/Uhrzeit) als Aufkleber auf dem Deckel hilft.

## Druckteile (alle passen auf den Bambu Lab A1)

| Teil | Datei | Maße [mm] | Druck |
|---|---|---|---|
| Gehäuse-Unterteil | `base.stl` | 240 × 240 × 117 | wie v0.6, ohne Ausbrüche für Display/Drehknopf/USB, mit Tastenschlitz |
| Bodenplatte | `deck.stl` | 235 × 235 × 3,5 | wie v0.6 |
| Karussell | `carousel.stl` | Ø 228 × 43 | wie v0.6, Nabe Ø 24 mit Bohrung + Nut |
| Deckel | `lid.stl` | 240 × 240 × 49 | unverändert, transparent |
| Schaltrad mit Rastkranz und Welle | `wheel.stl` | Ø 107 × 24 | Rastkranz unten, Welle oben, keine Stützen |
| Schaltwerk-Träger | `plate.stl` | 176 × 167 × 16 | Platte unten, keine Stützen |
| Taste mit Schubstange | `slider.stl` | 23 × 127 × 15 | flach, keine Stützen |
| Rastbolzen | `plunger.stl` | 14 × 7 × 4,4 | flach, 100 % Füllung |

Material: **PETG** (die Federzungen brauchen ein zähes Material; PLA bricht dort mit der Zeit).
Für Schaltrad, Träger und Taste 4 Wandlinien, damit die Zungen massiv gedruckt werden.

## Zubehör

| Teil | Menge | ca. Preis |
|---|---|---|
| Druckfeder aus einem Kugelschreiber (oder Sortiment 0,5 × 6 × 30 mm) für die Taste | 1 | 0 € |
| Druckfeder **0,6 × 7 × 30 mm** (Draht × Ø × Länge, ca. 0,5 N/mm, aus einem Federsortiment) für den Rastbolzen | 1 | ca. 0,05 € |
| Senkkopfschraube M3 × 10, selbstschneidend in Kunststoff (wie v0.6) | 7 (4 Deck, 3 Träger) | ca. 0,30 € |

Keine Elektronik, kein Netzteil, kein Löten.

## Montage

1. Feder in das Fenster der Taste legen, Taste zwischen die Schienen des Trägers setzen (Federende an den Anschlag).
2. Rastfeder in den Rastbolzen stecken, beides in den Kanal schieben (Nase zur Mitte), Bolzen nach außen drücken
   und halten.
3. Schaltrad auf den Zapfen des Trägers stecken, Bolzen loslassen, er rastet in eine Mulde. Die Schubklinke dabei
   kurz nach außen drücken, damit sie in eine Zahnlücke fällt.
4. Bodenplatte so auflegen, dass die Welle mit der Passfeder durch das Schlüsselloch geht. Träger mit 3 Schrauben von oben an die Bodenplatte schrauben.
5. Diese Einheit von oben ins Gehäuse setzen; die Taste rutscht dabei in den oben offenen Schlitz der Vorderwand.
   Bodenplatte mit 4 Schrauben an den Ecken festschrauben.
6. Taste ein paarmal drücken und schauen, dass das Rad jedes Mal einen Zahn weitergeht.
7. Karussell aufsetzen (geht nur in einer Lage), Deckel drauf.

## Nachrüstsatz „Erinnerung“ (optional)

Wie die erste Version, aber **ohne Motor**: Display, Drehknopf, Uhr und Summer. Zur eingestellten Uhrzeit piept es
(15 min alle 30 s, danach alle 5 min), **bis die Taste gedrückt wird**. Das erkennt ein Reed-Kontakt über einen
Magneten in der Taste. Bis 60 min vor der Zeit gedrückt zählt als diese Einnahme; zu einer anderen Zeit gedrückt
gibt einen Doppelton und „Ausser Plan!“. Das Gehäuse muss **nicht neu gedruckt** werden: Display-, Drehknopf- und
USB-Fenster sind als **Ausbrechteile** vorgesehen (Stege mit dem Seitenschneider durchtrennen), Magnettasche in der
Taste und Ablage für das Reed-Modul auf dem Träger sind schon da. Die äußere Führungsschiene des Trägers hat ein
Fenster, durch das der Magnet bei eingebauter Taste eingeklebt wird (Träger vor dem 07.12.2026 gedruckt: Magnet vor
dem Zusammenbau in die Taste kleben oder den Träger neu drucken).

**Einbauanleitung mit Bildern:** [anleitung-erinnerung/index.html](anleitung-erinnerung/index.html)
bzw. [PDF](anleitung-erinnerung/Pillendose-M1-Nachruestsatz-Anleitung.pdf). Dupont-Kabel **30 cm** nehmen, 20 cm reichen
von der Vorderwand und vom Schaltwerk nicht bis zum Shield an der Rückwand.

| Teil | ca. Preis |
|---|---|
| Arduino Nano (USB-C oder Mini-USB, Stifte gelötet) + Nano I/O-Shield | 4,50 € |
| DS3231 Uhrmodul mit Knopfzelle | 1,50 € |
| 0,96" OLED SSD1306 I2C (Stifte gelötet) | 2,00 € |
| KY-040 Drehgeber mit Knopf | 0,80 € |
| KY-006 Passiv-Summer | 0,30 € |
| KY-021 Reed-Modul + Neodym-Magnet 6 × 2 mm | 0,40 € |
| Dupont-Kabel Buchse-Buchse 30 cm (18 Stück) | 0,80 € |
| **Summe** | **≈ 10,30 €** + USB-Netzteil und Kabel passend zum Nano |

Steckplan wie v0.6 (OLED A0/A1, Uhr A4/A5, Drehgeber D2/D3/D4, Summer D6), **Reed-Modul an D5** (S/V/G).
Firmware: `firmware/pillendose-m1-erinnerung/` (RTClib, U8g2), kompiliert für den Nano: 21 KB Flash, 1 KB RAM.
Menü: Uhrzeit, Einnahmezeiten (1–4/Tag), Neu befüllt, Fach korrigieren, Füllplan.

Hinweis: Der Reed-Kontakt schaltet erst bei fast ganz gedrückter Taste (ab ca. 8–9 mm). Wer die Taste nur etwas mehr
als halb drückt, schaltet dank Rastung trotzdem ein Fach weiter, das wird dann aber nicht gezählt. Dafür gibt es
„Fach korrigieren“.

## Offene Punkte

* **Nicht real getestet.** Die Schubklinke ist auf PETG ausgelegt (ca. 1,3 % Dehnung beim Überspringen eines Zahns).
* **Tastenkraft ca. 1,6–1,9 kg** (Schätzung). Ist sie zu schwer, eine weichere Rastfeder nehmen (z. B. 0,5 mm Draht);
  ist die Rückstellung zu schwach (Karussell bleibt neben der Mulde), eine härtere.
* Probedruck zuerst nur Schaltrad, Träger, Taste und Rastbolzen, Gehäuse erst danach.
* Passung von Welle und Karussell (0,2 mm Spiel) eventuell an den Drucker anpassen (`FIT` im CAD).

CAD: `cad/pillendose-mechanisch.scad` (bindet `pillendose.scad` ein und übernimmt Fächer, Trichter, Glas-Nische und Deckel).
