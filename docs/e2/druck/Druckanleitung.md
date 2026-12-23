# Pillendose E2 drucken

Stand 23.12.2026, für den Bambu Lab A1 mit 0,4er Düse und PETG. Noch kein Teil dieser Version ist gedruckt worden, deshalb nach Platte 1 und 2 kurz prüfen, bevor die großen Teile laufen.

## Welche Datei?
- **E2_1_Grundgeraet_mit_Ring_1.3mf**: alles für eine Einnahme am Tag, 21 Tage Vorrat. Fünf Platten.
- **E2_2_Erweiterung_Ring_2_und_3.3mf**: nur für zwei oder drei Einnahmen am Tag. Vier Platten.

Datei in Bambu Studio öffnen, eigenes PETG auswählen, Platten der Reihe nach slicen und drucken. Lage und Einstellungen sind je Teil schon gesetzt. Bitte nicht automatisch ausrichten oder anordnen lassen. Es braucht keine Stützen.

![Platten](platten.png)

## Reihenfolge
| Platte | Teile | Zeit | Material | Danach prüfen |
|---|---|---|---|---|
| 1 Kleinteile | Treiberring, Auffangschale, Bedienfeld, 2 Ritzel, 3 Mitnehmer | 1 h 47 | 34 g | Display und Drehknopf passen ins Bedienfeld, Ritzel sitzt fest auf der Motorwelle |
| 2 Sockel | Sockel | 3 h 31 | 94 g | Motor rastet ein, Treiberring dreht frei. Jetzt den Motortest ohne Ringe machen |
| 3 Schale | Schale | 1 h 33 | 67 g | Schale sitzt auf dem Sockel |
| 4 Ring 1 | Fächerring 1 bis 21 | 3 h 10 | 109 g | Ring dreht frei in der Schale |
| 5 Deckel | Deckel | 0 h 45 | 28 g | |
| **Zusammen** | | **10 h 46** | **ca. 335 g** | |

Jeder weitere Ring braucht eine Schale und einen Ring: 4 h 43 und 177 g. Ein Ritzel ist Ersatz. Von den drei Mitnehmern braucht das Gerät je Ring einen, der Rest ist Ersatz oder für die Erweiterung.

## Einstellungen und warum
| Teil | Schichthöhe | Wände | Füllung | Grund |
|---|---|---|---|---|
| Sockel, Treiberring, Bedienfeld, Auffangschale | 0,20 mm | 3 | 15 % | Rasthaken und Motorpfosten werden fester, die Rutsche bleibt glatter |
| Ritzel | 0,20 mm | 3 | 100 % | überträgt die ganze Motorkraft |
| Mitnehmer | 0,20 mm | 3 | 100 %, 4 mm Rand | federt, steht auf schmaler Fläche |
| Deckel | 0,20 mm | 3 | 100 % | dünne Platte ohne Hohlräume, kostet keine Zeit |
| Schale, Ringe | 0,28 mm | 3 | 15 % | hohe glatte Wände, hier bringt die dickere Schicht am meisten |

Überall ist der Wandtyp „Arachne“ eingestellt. Die Wände von Ring und Schale sind so dünn, dass das Standardprofil einen Spalt lässt und ihn langsam nachfüllt.

Verglichen mit dem Standardprofil (0,20 mm, 2 Wände) ist der Satz rund eine halbe Stunde schneller fertig: Ring 21 Minuten und Schale 30 Minuten weniger, Sockel und Kleinteile zusammen 18 Minuten mehr.

**Noch schneller:** Mit PETG HF (Fluss 20 statt 13 mm³/s) wären es beim Ring etwa 33 Minuten weniger. **Sockel in 0,28 mm** spart 43 Minuten, macht die Rutsche aber gröber und ist deshalb nicht voreingestellt.

## Was geprüft ist
Zeiten und Gewichte sind mit PrusaSlicer und den Werten des A1 geschätzt. Bambu Studio zeigt etwas andere Zahlen. Die Projektdateien sind auf vollständigen Inhalt, Lage auf dem Druckbett und Abstände geprüft, in Bambu Studio selbst konnten sie hier nicht geöffnet werden. Festigkeit ist nicht gemessen. Falls eine Datei Ärger macht: Die einzelnen Teile liegen als STL bei, schon in Drucklage.

An der Form der Teile ist gegenüber der Fassung vom 23.12. (neue Rutsche) nichts geändert. Ältere Dateien von `sockel` und `auffang` nicht verwenden.
