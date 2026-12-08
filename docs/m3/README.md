# Pillendose M3 – runde Sparversion

Gleiche Funktion wie [M2](../m2/README.md) (Taste vorne links, ein Druck = ein Fach, 28 Fächer à 35 cm³,
Schnapsglas unter dem Trichter, Steck-Panel für den Nachrüstsatz), aber mit rundem, dünnwandigem Gehäuse.
CAD: `cad/pillendose-m3.scad` (baut auf `pillendose-m2.scad` auf), STL: `cad/stl-m3/`.

![Zusammenbau](zusammenbau.png)

## Was spart Material und Zeit

| Punkt | M2 | M3 |
|---|---|---|
| Gehäuse | Quader 240 × 240, Wand 2,4 mm | **rund Ø 240**, Wand 1,2 mm (an der Panel-Fase 2,4 mm) |
| Glas-Nische | **massiver Block** (fast die Hälfte des Unterteils) | hohle Schale 1,2 mm, gleiche Innenform |
| Boden | ganz geschlossen, 2 mm | Randring, Speichen, nur unter Nische/Nano/Clips voll (Clips über Stege an den Ring angebunden) |
| Schraubdome | 4 × volle Höhe | 20 mm hoch, hängen an der Wand (40°-Konsole) |
| Deckel | eckige Haube 240 × 240 × 49 | **runde Haube** Ø 243 × 49, Wand 1,2 mm; sitzt fest auf dem Gehäuse, Fase richtet sie aus (später abschließbar) |
| Bodenplatte | eckig | rund, Erleichterungen unter der Karussellnabe |

## Vergleich (PrusaSlicer, Einstellungen wie Bambu „0,20 mm Standard“: 2 Wände, 15 % Gyroid, PETG max. 12 mm³/s)

| Teil | M2 Zeit | M2 Filament | M3 Zeit | M3 Filament |
|---|---|---|---|---|
| Gehäuse-Unterteil | 13 h 31 min | 481 g | **6 h 01 min** | **195 g** |
| Deckel / Haube | 5 h 55 min | 230 g | **2 h 48 min** | **126 g** |
| Bodenplatte | 3 h 46 min | 132 g | 2 h 50 min | 96 g |
| Karussell | 6 h 28 min | 191 g | unverändert | unverändert |
| Träger, Schaltrad, Taste, Panel | ≈ 3 h 15 min | ≈ 90 g | gleich | gleich |
| **Summe** | **≈ 33 h** | **≈ 1 125 g** | **≈ 21 h** | **≈ 700 g** |

Die Bambu-Studio-Zeiten auf dem A1 liegen meist in derselben Größenordnung. Wenn das alte Unterteil bei
dir mehrere Tage braucht, lohnt ein Blick auf die Profil-Einstellungen (Schichthöhe 0,08/0,12 mm, 100 % Infill
oder „Stärke“-Profile mit vielen Wänden vervielfachen die Zeit).

## Druckeinstellungen (Bambu Studio)

Am einfachsten die fertigen Projekte öffnen: `Pillendose_M3_1_schwarz.3mf`, `_2_orange.3mf`, `_3_transparent.3mf`
(Platten schon belegt, Profil gesetzt). Beim Öffnen „Projekt laden“ wählen, nicht „nur Geometrie“.
Wer die STL selbst lädt, stellt ein:

| Einstellung | Wert |
|---|---|
| Drucker | Bambu Lab A1, Düse **0,4 mm** |
| Prozessprofil | **0.20mm Standard @BBL A1** (nicht 0.08/0.12 „Fine“, nicht „Strength“) |
| Filament | Bambu PETG Basic (oder Generic PETG) |
| Wandschleifen | 2 |
| Füllung | 15 % (auch beim Deckel, die Scheibe ist ohnehin massiv) |
| Stützen | **aus** (alle Teile sind stützenfrei konstruiert) |
| Ausrichtung | **nicht** automatisch ausrichten, Teile liegen schon richtig |

Erwartete Zeiten mit diesen Werten: Gehäuse ca. 6 h, Karussell ca. 6 h, Bodenplatte ca. 2,5 h, Haube ca. 3 h,
Kleinteile zusammen ca. 3 h.

## Druckteile (alle passen auf den Bambu Lab A1, PETG, keine Stützen)

| Teil | Datei | Maße [mm] | gegenüber M2 |
|---|---|---|---|
| Gehäuse-Unterteil | `base.stl` | Ø 240 × 117 | **neu** |
| Bodenplatte | `deck.stl` | Ø 236 × 3,5 | **neu** |
| Haube (Deckel) | `lid.stl` | Ø 243 × 49 | **neu** (transparent, liegt mit der Oberseite auf dem Bett) |
| Schaltwerk-Träger | `plate.stl` | 170 × 161 × 16 | **angepasst** (rund beschnitten, 3. Schraube und Reed-Ablage innen) |
| Taste | `slider.stl` | 23 × 119 × 15 | **angepasst** (Kappe folgt der Rundung, Magnet innen) |
| Karussell | `carousel.stl` | Ø 228 × 43 | gleich |
| Schaltrad | `wheel.stl` | Ø 107 × 24 | gleich |
| Rastbolzen | `plunger.stl` | 14 × 7 × 4,4 | gleich |
| Blindpanel / Elektronik-Panel | `blank.stl` / `panel.stl` | 71 × 40 × 11 | gleich |

Schon gedruckte M2-Teile (Karussell, Schaltrad, Rastbolzen, Panels) passen weiter.

## Zubehör

Wie M2: Kugelschreiberfeder, Rastfeder 0,6 × 7 × 30 mm, 3 × M3 × 10 Senkkopf (Träger),
4 × M3 × 16 Senkkopf + 4 × Mutter M3 (Bodenplatte an die Dome).

## Montage

Wie M2, mit zwei Unterschieden:

* Die Muttern werden von innen in die Schlitze der 4 Dome oben an der Wand geschoben.
* Die transparente Haube wird von oben aufgesetzt: Die Schürze greift 3 mm außen über die Gehäusewand,
  die flache Fase vorne rechts passt nur in einer Lage. Die Haube steht still, das Karussell dreht darunter.
  Zum Befüllen Haube abheben. An Schürze und Wand ist Platz für eine spätere Verriegelung (z. B. Riegel
  oder kleines Vorhängeschloss an der Fase).

Die Bodenplatte hat vorne links eine Lasche, die den Tastenschlitz oben verschließt: beim Einsetzen der Einheit
muss die Lasche über der Taste liegen.

## Nachrüstsatz Erinnerung

Elektronik, Firmware und Panels wie M2. Unterschiede:

* Das Panel sitzt in der flachen Fase vorne rechts.
* Reed-Modul KY-021 liegt jetzt **innen** neben der Taste (zwischen Taste und Trichter), offene Seite zur Taste;
  der Magnet (6 × 2 mm) wird in die Tasche auf der **Innenseite** der Taste gedrückt.
* Kabelclips: 2 rechts (Panel → Nano), 2 links (Reed → Nano). Nano mit Shield hinten mittig wie bisher.

## Offen

* Nichts davon ist gedruckt. Kritisch beim Probedruck: Steifigkeit der 1,2-mm-Wand (falls zu weich:
  `WALL3 = 1.6` setzen, kostet ca. 1 h mehr) und der Sitz der Haube (0,3 mm Spiel an der Schürze).
* Kollisionsprüfung im CAD: Unterteil frei gegen Träger, Schaltrad, Taste (Ruhe und voll gedrückt),
  Bodenplatte und Panel.
