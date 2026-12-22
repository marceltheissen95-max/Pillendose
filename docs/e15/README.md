# Prüfung: Motorkraft, Fachgröße, 15 cm Durchmesser (22.12.2026)

![Varianten](varianten.png)

Machbarkeitsprüfung, noch keine Konstruktion.

## Annahmen zur Tagesdosis

| Präparat | Maß in der Rechnung | Herkunft |
|---|---|---|
| Vitamin D3+K2, 1 Kapsel | Größe 0: 21,7 × 7,65 mm | angenommen, Hersteller nennen keine Größe |
| Omega-3 1000 mg, 1 Kapsel | 25 × 9,5 mm | angenommen, passt zu 1,35 g je Kapsel ([Doppelherz, 80 St = 107,8 g](https://www.dm.de/p/d/1336943/)) |
| Alpha Men, 2 Tabletten am Tag | je 22 × 10 × 8 mm | geschätzt aus rund 1,6–1,75 g je Tablette ([210 g / 120 St, 390 g / 240 St](https://www.carethy.co.uk/nutrition-and-supplements/myprotein/alpha-men-multivitamin-unflavored-tablets)); [Portion 2 Tabletten](https://www.tesco.com/shop/en-GB/products/323902695) |
| Candesartan | Ø 9,5 × 3,5 mm (32 mg) | Ø aus [Fachinfo](https://www.fachinfo.de/fi/detail/023658/candesartan-mylan) (8 mg 6,4, 16 mg 7,0), Dicke geschätzt |
| Rosuvastatin | Ø 9 × 4 mm (20 mg) | Ø aus [Fachinfo Viatris](https://docetp.mpa.se/LMF/Rosuvastatin%20Viatris%20Pharma%20film-coated%20tablet%20SmPC_09001bee85164723.pdf) (10 mg 7,0, 40 mg 11,5 × 6,9), Dicke geschätzt |
| Extra Tablette | 19 × 9 × 7 mm | großes Beispiel |

## Fachgröße

Reines Tablettenvolumen 5,5 cm³ (mit Extra 6,2). Durch die Lücken braucht die Dosis ein Mehrfaches davon.
100 zufällig eingefüllte Fächer je Zeile (`cad/sim/e1_massentest.py`, `POCKET=130 HOCH=1`):

| E1, vorhanden 18,2 cm³ | Median Füllhöhe | 95 % | zu hoch für den Deckel (77 mm) | nötig |
|---|---|---|---|---|
| Tagesdosis | 72 mm | 82 mm | 19 % | ca. 21 cm³ |
| mit Extra | 80 mm | 88 mm | 68 % | ca. 22,5 cm³ (Höchstwert 96 mm: 24 cm³) |

## Motor

* Messung am 28BYJ-48 mit ULN2003, 5 V, Halbschritt ([jangeox](http://www.jangeox.be/2013/10/stepper-motor-28byj-48_25.html)):
  300 gcm (29 mN·m) bei 3 ms je Schritt, bei 2 ms schon darunter, Leerlaufgrenze 1,2 ms. Die E1-Firmware läuft mit 1,1 ms, dort ist
  praktisch keine Kraft übrig. Am Fächerring (6:1, 85 %) stehen bei 3 ms rund 150 mN·m bereit.
* Bedarf, 28 volle Fächer mit Tagesdosis (`e1_drehmoment.py`), plus ca. 26 mN·m für den Ring: 145 mN·m bei Reibwert 0,2, 217 bei 0,3,
  rund 550 bei 0,4. Die Tabletten verkeilen sich zwischen Rippe, Kegel und fester Wand. Eine einzelne kleine Tablette trifft die Handrechnung.
* Die frühere Schätzung (100 von 185 mN·m) war falsch: Sie nahm das Datenblatt-Moment bei zu hoher Drehzahl und zu wenig Reibung an.

## 15 cm: Außenwand dreht mit, flacher Boden mit Loch

`cad/sim/e15_konzept.py`, 29 Teilungen, Fach innen R 50, außen R 71,5 mm. Je 88–100 Versuche, Reibwert 0,2–0,5:

| | Füllhöhe 95 % / max | Drehmoment je Fach | Rest im Fach |
|---|---|---|---|
| Tagesdosis | 68 / 75 mm | 1,1–2,3 mN·m | 0 von 88 |
| mit Extra | 74 / 89 mm | 1,2–2,1 mN·m | 0 von 88 |
| halbe Dosis morgens mit Extra | 41 / 48 mm | 0,6–1,3 mN·m | 0 von 100 |
| halbe Dosis abends | 44 / 46 mm | 0,7–1,3 mN·m | 0 von 100 |

Zeilen 1 und 2 mit 90 mm, 3 und 4 mit 50 mm Schacht unter dem Loch (= leeres Fach des unteren Rings, durch das der obere ausgibt).

* **A, ein Ring, Fach 80 mm (21 cm³):** Bedarf ca. 65–95 mN·m, vorhanden ca. 120 (5:1, 3 ms).
* **B, zwei Ringe, Fach je 50 mm (13 cm³):** Bedarf bei geteilter Dosis ca. 80–100 mN·m, Reserve zu klein. Zweite Getriebestufe vorsehen.
* **Kopplung B:** Ein Motor dreht den unteren Ring. Nach einer Umdrehung nimmt ein Mitnehmer den oberen mit (wie beim Zahlenschloss).
  Der untere ist dann leer, der obere gibt durch dessen Fächer aus. Offen: Raste, die den oberen Ring vorher festhält.
* **Füllreihenfolge B:** erst unten 1–28 (grün), dann oben 29–56 (orange), im Uhrzeigersinn. Der obere Ring verdeckt den unteren, deshalb geht es
  nur in dieser Reihenfolge. Das Display nennt zu jedem Fach Ring, Nummer, Tag und Uhrzeit.
* **Reichweite:** A 28 / 14 / 9 Tage, B 56 / 28 / 18 Tage bei 1 / 2 / 3 Einnahmen am Tag. Die volle Tagesdosis passt nicht in ein Fach von B.
* Höhen (13 und 15 cm) sind Schätzungen. Ob Elektronik und Motor in R 44 passen, ist nur überschlagen. Die Schale steht vorne ca. 5 cm über.
