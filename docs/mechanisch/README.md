# Pillendose M1 – rein mechanische Version (Entwurf)

Gleiches Karussell, gleiche Glas-Nische wie v0.6, aber **ohne Strom, ohne Elektronik, ohne Uhr**.
Ein Druck auf die **Taste vorne links** dreht das Karussell um **genau ein Fach** weiter.
Das Fach über dem Loch leert sich über den Trichter ins Schnapsglas.

![Zusammenbau](zusammenbau.png)

## Funktionsprinzip

![Funktionsprinzip](funktionsprinzip.png)

1. **Taste mit Schubstange** (rot): läuft in einer Führung auf dem Schaltwerk-Träger, Hub 11,6 mm.
   Der Hub endet, wenn die Tastenkappe an der Gehäusewand anliegt. Diese feste Endlage bestimmt, wie weit das Rad dreht.
2. **Schubklinke**: eine federnde Zunge (PETG, 1,3 mm), an die Schubstange angedruckt. Sie schiebt einen Zahn des
   **Schaltrads** (29 Sägezähne, also ein Zahn pro Fach) um eine Teilung weiter. Beim Loslassen rutscht sie über den Zahnrücken zurück.
3. **Sperrklinke**: zweite federnde Zunge am Träger. Sie fällt hinter dem nächsten Zahn ein, verhindert das Zurückdrehen und
   legt die Raststellung fest. Beim Loslassen zieht die zurücklaufende Schubklinke das Rad leicht zurück, bis es an der
   Sperrklinke anliegt. Das Rad steht also immer an derselben Stelle, egal wie schnell oder fest gedrückt wird.
4. **Feder**: eine Druckfeder aus einem Kugelschreiber (Ø ≤ 6,5 mm, ca. 30 mm lang) drückt die Taste zurück.
5. **Welle mit Passfeder**: Das Schaltrad hat eine angedruckte Welle, die durch die Bodenplatte ins Karussell greift.
   Die Passfeder lässt das Karussell nur in **einer** Lage aufsetzen, sodass Fach und Loch immer zueinander passen.

Nachgerechnet mit einer 2D-Kinematik-Simulation (`cad/schaltwerk_simulation.py`):

| Größe | Wert |
|---|---|
| 1 Fach | 12,41° |
| Schaltrad dreht bei vollem Hub | 14,2° (1,8° Überhub, damit die Sperrklinke sicher einfällt) |
| Sperrklinke fällt ein ab | 10,4 mm Hub |
| sicher bis | 13 mm Hub (erst darüber könnte ein zweiter Zahn mitgehen, das verhindert der Anschlag) |
| Rastfehler danach | 0,15° (das Auswurfloch hat ca. 1,7° Reserve, bevor das Nachbarfach aufgeht) |

Eine Kollisionsprüfung aller Teile in Ruhe und bei gedrückter Taste im CAD ergab keine Überschneidung.

## Bedienung

* **Befüllen:** Deckel ab. Das Blindfach (Punkt am Rand) steht vorne über dem Loch. Fach 1 bis 28 füllen, Deckel drauf.
* **Einnahme:** Glas in die Nische stellen, Taste einmal ganz durchdrücken. Fach 1 fällt ins Glas, beim nächsten Mal Fach 2 usw.
  Die Fachnummer vorne ist durch den transparenten Deckel zu sehen.
* **Nach Fach 28:** noch einmal drücken, dann steht wieder das Blindfach vorne und man kann neu befüllen.
  Von Hand vorwärts drehen geht auch (Deckel ab, Karussell im Uhrzeigersinn drehen); rückwärts sperrt die Klinke.
* Es gibt **keine Erinnerung und keine Sperre**: Wer zweimal drückt, bekommt das nächste Fach. Ein Füllplan
  (Fach → Tag/Uhrzeit) als Aufkleber auf dem Deckel hilft.

## Druckteile (alle passen auf den Bambu Lab A1)

| Teil | Datei | Maße [mm] | Druck |
|---|---|---|---|
| Gehäuse-Unterteil | `base.stl` | 240 × 240 × 117 | wie v0.6, ohne Ausbrüche für Display/Drehknopf/USB, mit Tastenschlitz |
| Bodenplatte | `deck.stl` | 235 × 235 × 3,5 | wie v0.6 |
| Karussell | `carousel.stl` | Ø 228 × 43 | wie v0.6, Nabe Ø 24 mit Bohrung + Nut |
| Deckel | `lid.stl` | 240 × 240 × 49 | unverändert, transparent |
| Schaltrad mit Welle | `wheel.stl` | Ø 92 × 21 | Zähne unten, Welle oben, keine Stützen |
| Schaltwerk-Träger | `plate.stl` | 140 × 167 × 13 | Platte unten, keine Stützen |
| Taste mit Schubstange | `slider.stl` | 23 × 127 × 15 | flach, keine Stützen |

Material: **PETG** (die Federzungen brauchen ein zähes Material; PLA bricht dort mit der Zeit).
Für Schaltrad, Träger und Taste 4 Wandlinien, damit die Zungen massiv gedruckt werden.

## Zubehör

| Teil | Menge | ca. Preis |
|---|---|---|
| Druckfeder aus einem Kugelschreiber (oder Sortiment 0,5 × 6 × 30 mm) | 1 | 0 € |
| Senkkopfschraube M3 × 10, selbstschneidend in Kunststoff (wie v0.6) | 7 (4 Deck, 3 Träger) | ca. 0,30 € |

Keine Elektronik, kein Netzteil, kein Löten.

## Montage

1. Feder in das Fenster der Taste legen, Taste zwischen die Schienen des Trägers setzen (Federende an den Anschlag).
2. Schaltrad auf den Zapfen des Trägers stecken. Dabei die Schubklinke und die Sperrklinke kurz nach außen drücken,
   damit sie in die Zahnlücken fallen.
3. Bodenplatte so auflegen, dass die Welle mit der Passfeder durch das Schlüsselloch geht. Träger mit 3 Schrauben von oben an die Bodenplatte schrauben.
4. Diese Einheit von oben ins Gehäuse setzen; die Taste rutscht dabei in den oben offenen Schlitz der Vorderwand.
   Bodenplatte mit 4 Schrauben an den Ecken festschrauben.
5. Taste ein paarmal drücken und schauen, dass das Rad jedes Mal einen Zahn weitergeht.
6. Karussell aufsetzen (geht nur in einer Lage), Deckel drauf.

## Offene Punkte

* **Nicht real getestet.** Die Federzungen sind auf PETG ausgelegt (ca. 1,5 % Dehnung beim Überspringen eines Zahns).
  Bei schwergängigem Karussell (sehr volle Fächer) kann ein Probedruck von Schaltrad, Träger und Taste allein zeigen, ob der Tastendruck angenehm ist.
* Passung von Welle und Karussell (0,2 mm Spiel) eventuell an den Drucker anpassen (`FIT` im CAD).

CAD: `cad/pillendose-mechanisch.scad` (bindet `pillendose.scad` ein und übernimmt Fächer, Trichter, Glas-Nische und Deckel).
