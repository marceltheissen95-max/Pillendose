# Pillendose M2 – mechanische Version, Version 2

Gleiche Mechanik wie [M1](../mechanisch/README.md) (Taste vorne links, Schaltrad mit Rastung, ein Druck = ein Fach),
aber so geändert, dass Montage und Nachrüsten des Erinnerungssatzes einfacher sind.
CAD: `cad/pillendose-m2.scad`, STL: `cad/stl-m2/`.

## Was ist neu gegenüber M1

| Punkt | M1 | M2 |
|---|---|---|
| Vorderseite | Ausbrechfenster (Stege durchtrennen, Bruchkanten sichtbar) | **Steck-Panel**: Blindpanel oder Elektronik-Panel, rastet mit 4 Haken ein |
| Display | innen in das Fenster geklebt | rastet in einen Rahmen hinten am Panel ein |
| Magnet in der Taste | eingeklebt | **eingedrückt** (3 Quetschrippen, Ø 5,8 lichte Weite), kein Kleber |
| Kabel | lose im Gehäuse | **3 Clips** am Boden, Kabel weg von Taste und Schaltrad |
| Rastbolzen bei der Montage | festhalten, während das Schaltrad aufgesetzt wird | **Querloch** für einen Haltestift (Büroklammer oder 2-mm-Bohrer) |
| Eckschrauben | M3 × 10 schneiden ins Plastik | **M3 × 16 in M3-Muttern** (Schlitz in den Eckdomen), beliebig oft lösbar |
| Alarm | nur Ton | Ton **und blinkendes Display** (Firmware, gilt auch für M1) |

Der USB-Ausbruch hinten bleibt (unsichtbar). Wer keine Elektronik will, druckt das Blindpanel.

## Druckteile (alle passen auf den Bambu Lab A1, PETG)

| Teil | Datei | Maße [mm] | Druck |
|---|---|---|---|
| Gehäuse-Unterteil | `base.stl` | 240 × 240 × 117 | mit Panel-Öffnung, Mutternschlitzen, Kabelclips |
| Bodenplatte | `deck.stl` | 235 × 235 × 3,5 | wie M1 |
| Karussell | `carousel.stl` | Ø 228 × 43 | wie M1 |
| Deckel | `lid.stl` | 240 × 240 × 49 | wie M1, transparent |
| Schaltrad | `wheel.stl` | Ø 107 × 24 | wie M1 |
| Schaltwerk-Träger | `plate.stl` | 176 × 167 × 16 | mit Magnetfenster und Querloch für den Haltestift |
| Taste | `slider.stl` | 23 × 127 × 15 | Magnettasche mit Quetschrippen |
| Rastbolzen | `plunger.stl` | 14 × 7 × 4,4 | wie M1 |
| Blindpanel | `blank.stl` | 71 × 40 × 11 | Kragen aufs Bett, keine Stützen |
| Elektronik-Panel | `panel.stl` | 71 × 40 × 11 | nur für den Nachrüstsatz, Kragen aufs Bett |

## Zubehör

Wie M1 (Kugelschreiberfeder, Rastfeder 0,6 × 7 × 30 mm, 3 × M3 × 10 Senkkopf für den Träger), dazu
**4 × M3 × 16 Senkkopf + 4 × Mutter M3** für die Ecken statt der M3 × 10.

## Montage

1. Je eine M3-Mutter seitlich in den Schlitz der 4 Eckdome schieben (Schlitz zeigt zur Gehäusemitte).
2. Feder in das Fenster der Taste legen, Taste zwischen die Schienen des Trägers setzen.
3. Rastfeder in den Rastbolzen, beides in den Kanal (Nase zur Mitte). Bolzen ganz nach außen drücken und den
   **Haltestift quer durch das Loch** im Kanal stecken. Jetzt hält der Stift den Bolzen.
4. Schaltrad auf den Zapfen stecken, Schubklinke dabei kurz nach außen drücken. **Stift ziehen**, der Bolzen rastet ein.
5. Bodenplatte auflegen (Welle durch das Schlüsselloch), Träger mit 3 Schrauben M3 × 10 von oben anschrauben.
6. Blindpanel von außen in die Öffnung vorne drücken, bis es klickt.
7. Einheit von oben einsetzen (Taste in den Schlitz), 4 Schrauben M3 × 16 in die Muttern.
8. Taste ein paarmal drücken: Das Rad geht jedes Mal genau einen Zahn weiter.
9. Karussell aufsetzen (geht nur in einer Lage), Deckel drauf.

## Nachrüstsatz Erinnerung

Teile, Steckplan und Firmware wie bei M1 (`firmware/pillendose-m1-erinnerung`), dazu das Elektronik-Panel.
Bildanleitung: [anleitung-erinnerung/index.html](anleitung-erinnerung/index.html) bzw.
[PDF](anleitung-erinnerung/Pillendose-M2-Nachruestsatz-Anleitung.pdf).
Dupont-Kabel 30 cm, als Streifen lassen und erst am Shield aufteilen.

## Offen

* Nichts davon ist gedruckt oder getestet. Kritisch beim Probedruck: Rasthaken des Panels (PETG, Nase 1 mm,
  ca. 2 % Dehnung beim Einrasten) und die Klemmkraft der Quetschrippen. Beide Maße sind oben im CAD als
  Parameter (`HOOK`, Rippen in `slider_r`).
* Das OLED-Modul gibt es mit leicht unterschiedlichen Maßen. Der Rahmen ist für 27 × 27 mm Platinen
  (`OLED_PCB`, `OLED_GL`).
