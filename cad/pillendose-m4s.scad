// =====================================================================
//  Pillendose M4s  –  schmale, höhere Variante der M4 (Marcel, 12.12.2026)
//
//  Gleiches Fachvolumen (17,8 cm³), Durchmesser 166 statt 206 mm, dafür ca. 99 statt 69 mm hoch.
//  Alles andere wie M4: Schaltwerk, Steuerbox, Bedienplatte, Blindkappe, Klickverbindungen.
//
//  Änderungen gegenüber M4:
//   * Fächer: Außenwand R 80 (statt 100), Innenring R 61 (statt 62), Fachhöhe 74,5 (statt 45).
//     Fachbreite außen 16,1 mm, innen 12 mm. Höchstens 1 Kapsel Gr. 00 je Fach (längs).
//   * Tastenfeder sitzt HINTER dem Schieber (zwischen Schieber-Rückseite und einem Pfosten mit
//     Führungsdorn im Sockel): vor dem Schieber ist bis zur Wand kein Platz mehr. Gleiche Feder,
//     gleiche Einbaulänge (26 -> 14,4 mm bei vollem Hub).
//   * Auswurffenster so breit wie das Fach (16,1 mm, M4: 0,6° Rand je Seite), sonst klemmen
//     Kapsel + Dragee nebeneinander (MuJoCo-Simulation 12.12.).
//   * Druckzeit: Wandstärken auf ganze Druckbahnen (0,43 mm) abgestimmt: Rippen 0,86, Trogwand und
//     Boxwand 1,29 (vermeidet langsame Lückenfüllung).
//   * Stützen im Sockel nach innen versetzt, Reed-Ablage entfällt (M4 zählt mit dem IR-Sensor).
//   * Steuerbox bleibt 29,9 mm hoch und hängt bündig im Deckel; der Napf ist entsprechend höher,
//     sein Schlitzkranz sitzt direkt unter dem Boxboden.
//
//  Export:  openscad -D 'M4PART="trog"' -o trog.stl pillendose-m4s.scad
//  Teile und Ansichten wie pillendose-m4.scad.
// =====================================================================
include <pillendose-m4.scad>

/* [M4s: schmal und hoch] (nach dem include, überschreibt die M4-Werte) */
R3      = 83.2;            // Außenradius Sockel (Ø 166,4)
R_W     = 80;              // Innenfläche der Außenwand
R_TW    = R_W + 1.31;       // Außenfläche der Trogwand: 3 Druckbahnen ohne Lückenfüllung (Druckzeit)
R_IN4   = 61;              // Innenring der Fächer (Napfwand 57,8 + Luft)
POCKET4 = 74.5;            // Fachhöhe über der Kegelkante außen -> 17,8 cm³
WIN_A   = SECT/2 - (RIB/2) / (PI*R_W/180);   // Fenster volle Fachbreite (16,1 mm): schmaleres verklemmt öfter (Simulation)
SCREWS  = [[-58, 44], [66, -26], [22, -66]];   // Stützen (ungespiegelt), innerhalb R 81
REED_C  = [0, -300];       // keine Reed-Ablage
POST_Y  = [-14, -10];       // Federpfosten HINTER dem Schieber (Schieber-Rückseite y = -40)
RIB     = 0.86;            // Trennrippen: 2 Druckbahnen (Fächerring 5 h 19 -> 3 h 32). Radial nur 19 mm lang,
                           // dadurch trotzdem ca. 3x steifer als die 1,2-mm-Rippen der M4 (38 mm lang)
BOX_W   = 1.29;            // Boxwand: 3 Druckbahnen ohne Lückenfüllung (-13 min)
BOX_Z0  = Z_WALL + LID_T - 29.9;   // Box so hoch wie bei M4
KONS_A  = [-60, -20, 30, 60, 120, 145, 190, 245];   // 222 -> 245: Taste liegt jetzt näher an der Wand
SPR_C   = 56;              // Federachse (x, ungespiegelt): Feder Ø 6,5 bleibt ≥ 0,9 mm vom Rastkranz R 53,6
SPR_X   = [54, 58];        // Federpfosten
SPR_PIN = 11;              // Dorn am Pfosten (Spitze 1,4 mm vor dem Schieberzapfen bei vollem Hub)
TONGUES = [18, 90, 170, 215];   // 10 -> 18°: bei R3 83,2 lag die Zunge auf dem Ende des Rastfeder-Kanals (6,2°) und war mit ihm verschmolzen

// Boden wie M4, zusätzlich Bodenstück unter dem Federpfosten (sonst hängt er frei neben dem Schienenblock)
module sockel_floor_2d() intersection() { circle(r = R3, $fn = 256); union() {
    mirror([1,0,0]) plate_outline();
    mirror([1,0,0]) translate([SPR_X[0] - 1, RAIL_Y[1] + 14]) square([SPR_X[1] - SPR_X[0] + 2, POST_Y[1] - RAIL_Y[1] - 14]);
    difference() { circle(r = R3, $fn = 256); circle(r = R3 - FLOOR_RING4, $fn = 256); }
    for (a = [45, 135, 225, 315]) rotate(a) translate([0, -4]) square([R3 - 2, 8]);   // Speichen
    for (s = SCREWS) translate([-s[0], s[1]]) circle(d = 12);
} }

// Schaltwerk-Funktionsteile im Sockel (wie M4, Federpfosten mit Dorn, ohne Reed-Ablage)
module sockel_mech_r() {
    difference() {
        union() {
            translate([0,0,PL_TOP - EPS]) cylinder(d = 6, h = 5.2);                         // Lagerzapfen Schaltrad
            for (s = SCREWS) translate(s) translate([0,0,PL_TOP - EPS]) cylinder(d = 8, h = -PL_TOP - 0.2 + EPS);  // Stützen
            intersection() {
                for (x = [[SL_X[0] - 2.0 - FIT, SL_X[0] - FIT], [SL_X[1] + FIT, SL_X[1] + 2.0 + FIT]])
                    translate([x[0], RAIL_Y[0], PL_TOP - EPS]) cube([x[1] - x[0], RAIL_Y[1] - RAIL_Y[0], -PL_TOP - 1.5]);
                translate([0,0,-50]) cylinder(r = R3 - WALL3 + EPS, h = 100, $fn = 256);
            }
            // Federpfosten hinter dem Schieber + Dorn in die Feder (Ø 3,6, 10 mm)
            translate([SPR_X[0], POST_Y[0], PL_TOP - EPS]) cube([SPR_X[1] - SPR_X[0], POST_Y[1] - POST_Y[0], -PL_TOP - 1.5]);
            translate([SPR_C, POST_Y[0] + EPS, mid(SL_Z[0], SL_Z[1])]) rotate([90,0,0]) cylinder(d = 3.6, h = SPR_PIN, $fn = 24);
        }
    }
    intersection() {   // Kanal am Sockelrand abschneiden
    translate([0,0,-50]) cylinder(r = R3 - WALL3 + EPS, h = 100, $fn = 256);
    rotate(DET_A) translate([0, 0, PL_TOP - EPS]) difference() {
        union() {
            for (sy = [-1, 1]) translate([DET_RP + 1.4, sy*(PL_W/2 + 1) - 1, 0]) cube([DSPR_L + 8 + 6 - 1.4 + 2, 2, CH_H]);
            translate([DET_RV + 6 + DSPR_L, -PL_W/2 - 2, 0]) cube([R3 - (DET_RV + 6 + DSPR_L), PL_W + 4, CH_H]);   // Kanalende bis an den Rand (sonst geschlossener Hohlraum)
            translate([DET_RV + PL_L, -PL_W/2 - 2, CH_H - 1.6]) cube([DSPR_L - 8 + 6, PL_W + 4, 1.6]);
        }
        translate([PIN_R, 0, 0.2 + (DET_H - 0.4)/2]) rotate([90,0,0]) cylinder(d = 2.3, h = PL_W + 10, center = true, $fn = 20);
    }
    }
}
// Taste: wie M3, aber ohne Federfenster/Magnettasche, mit Federzapfen hinten
module slider_r() {
    h = SL_Z[1] - SL_Z[0];
    translate([0,0,SL_Z[0]]) difference() {
        union() {
            linear_extrude(h) {
                translate([SL_X[0], SL_FRONT - EPS]) square([SL_X[1] - SL_X[0], SL_REAR - SL_FRONT + EPS]);
                translate(P_ANCHOR) translate([-1.2, -3]) square([3, 3]);
            }
            translate([0, 0, WH_Z + DET_H + 0.3 - SL_Z[0]]) linear_extrude(SL_Z[1] - (WH_Z + DET_H + 0.3)) push_pawl_2d();
            // M4s: Zapfen für die Tastenfeder an der Rückseite (Ø 3,6, 2 mm)
            translate([SPR_C, SL_REAR - EPS, h/2]) rotate([-90,0,0]) cylinder(d = 3.6, h = 2 + EPS, $fn = 24);
        }
    }
    // Tastenkappe (Bogen), Griffmulde vorne
    difference() {
        translate([0, 0, CAP[2]]) linear_extrude(SL_Z[1] - CAP[2]) cap_arc_2d(CAP[1]);
        translate([mid(SL_X[0], SL_X[1]), wall_y(mid(SL_X[0], SL_X[1])) - STROKE - CAP[1] - EPS, mid(CAP[2], SL_Z[1])])
            rotate([-90,0,0]) cylinder(d = 10, h = 0.8);
    }
}

// Feder (nur Ansicht/Prüfung): zwischen Schieber-Rückseite und Pfosten
module key_spring(press = 0) translate([0,0,Z0]) mirror([1,0,0]) translate([SPR_C, SL_REAR + press + 0.2, mid(SL_Z[0], SL_Z[1])]) rotate([-90,0,0]) difference() { cylinder(d = 6.6, h = POST_Y[0] - SL_REAR - press - 0.4, $fn = 24); translate([0,0,-1]) cylinder(d = 5.4, h = 40, $fn = 24); }
if (M4PART == "spring") key_spring(0);
if (M4PART == "spring_p") key_spring(STROKE);
assert(DET_RV + 6 + DSPR_L + 3 < R3 - WALL3, "Rastfeder-Kanal stößt an den Sockelrand");
