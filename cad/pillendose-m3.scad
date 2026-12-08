// =====================================================================
//  Pillendose M3  –  runde Sparversion der mechanischen Pillendose (Basis: M2)
//
//  Ziel: deutlich weniger Material und Druckzeit, gleiche Funktion.
//   * Rundes Gehäuse Ø 240 statt 240 x 240 Quader, Wand 1,6 mm (4 Linien) statt 2,4 mm.
//   * Glas-Nische hohl: dünne Schale (1,6 mm) statt massivem Block (der Block allein
//     war fast die Hälfte des alten Unterteils).
//   * Bodenplatte rund, Deckel = flache Scheibe (1,6 mm), die auf dem Karussell liegt
//     und sich mitdreht (statt Haube mit 100 % Infill).
//   * Unverändert aus M2 (dürfen weiterverwendet werden): Karussell, Schaltrad,
//     Rastbolzen, Blindpanel, Elektronik-Panel, Firmware.
//   * Angepasst: Schaltwerk-Träger (an die runde Wand gekürzt, 3. Schraube und
//     Reed-Ablage nach innen verlegt) und Taste (Kappe folgt der Rundung,
//     Magnet auf der Innenseite).
//   * Steck-Panel sitzt in einer flachen Fase vorne rechts der runden Wand.
//
//  Teile (Auswahl über MPART):
//    "base", "deck", "lid", "plate", "slider"      neu bzw. angepasst
//    "carousel", "wheel", "plunger", "panel", "blank"   wie M2
//    "assembly" / "exploded"   Ansichten
//
//  Export:  openscad -D 'MPART="base"' -o base.stl pillendose-m3.scad
// =====================================================================
// Neue Maße VOR dem include, damit die Überschreibungen unten sie schon kennen
/* [Rundes Gehäuse] */
R3      = 120;     // Außenradius Gehäuse (Ø 240, passt auf den A1)
WALL3   = 1.2;     // Wandstärke rund (3 Linien bei 0,4-mm-Düse; runde Wand ist von sich aus steif)
FLOOR3  = 1.2;     // Bodenstärke
BAY_T   = 1.2;     // Wandstärke der hohlen Glas-Nische und des Trichters
FACE_A  = -50;     // Fase für das Steck-Panel: Richtung der Außennormalen [°]
FACE_D  = 113.8;   // Abstand der Fase von der Mitte (Sehne ca. 76 mm)
include <pillendose-m2.scad>
MPART  = "none";          // Teileauswahl von M2 abschalten
M3PART = "exploded";


FACE_C  = mid(PAN_X[0], PAN_X[1]);   // Panelmitte in den M2-Koordinaten (x)
POST_R  = R3 - WALL3 - 4.6;          // Schraubdome, an die Wand angeformt
POSTS   = [60, 120, 200, 340];       // Winkel der Schraubdome (frei von Nano, Träger, Panel)
assert(2*R3 <= BED, "Gehäuse zu groß für das A1-Druckbett");

// Schaltwerk an die runde Wand anpassen (Koordinaten wie M2, ungespiegelt)
RAIL_Y  = [-R3, -44];                // Schienen laufen bis an die Wand (werden rund beschnitten)
PLATE_R = R3 - WALL3 - 0.5;          // Träger endet 0,5 mm vor der Wand
SCREWS  = [[-58, 44], [70, -36], [70, -88]];   // 3. Schraube nach innen (alt 70/-104)
REED_C  = [35.5, -89];               // Reed-Modul jetzt INNEN neben der Taste (alt 71/-89)
// Taste: Kappenrückseite folgt der Wand im Abstand STROKE
function wall_y(x) = -sqrt(R3*R3 - x*x);
SL_FRONT = wall_y(SL_X[0]) - STROKE - 0.01;   // Schieber reicht bis in die Kappe

// =====================================================================
//  2D-Umrisse
// =====================================================================
module face_cut(d) {    // Halbebene "innerhalb der Fase"
    rotate(FACE_A) translate([d - 400, -200]) square([400, 400]);
}
module outer_2d() intersection() { circle(r = R3, $fn = 256); face_cut(FACE_D); }
module inner_2d() intersection() { circle(r = R3 - WALL3, $fn = 256); face_cut(FACE_D - WALL); }

// Fase-Koordinaten: M2-Panelkoordinaten (x global, y = 0 Außenfläche, z global) auf die Fase legen
module on_face() rotate(FACE_A + 90) translate([-FACE_C, -FACE_D, 0]) children();

// =====================================================================
//  GLAS-NISCHE + TRICHTER als dünne Schale (o = Aufmaß nach außen)
// =====================================================================
module bay_void(o = 0) {
    hull() {
        translate([-GL_W/2 - o, -R3 - 5, FLOOR3 - (o > 0 ? 5 : 0)]) cube([GL_W + 2*o, GL_BACK + R3 + 5 + o, GL_C - FLOOR3 + (o > 0 ? 5 : 0)]);
        translate([-GL_OUT_X - o, -R3 - 5, GL_OUT_Z + o*0.4]) cube([2*GL_OUT_X + 2*o, GL_OUT_Y[1] + R3 + 5 + o, EPS]);
        translate([-GL_OUT_X - o, GL_OUT_Y[0] - o, GL_OUT_Z + o*0.4]) cube([2*GL_OUT_X + 2*o, GL_OUT_Y[1] - GL_OUT_Y[0] + 2*o, EPS]);
    }
    hull() {
        translate([-GL_OUT_X - o, GL_OUT_Y[0] - o, GL_OUT_Z - 1]) cube([2*GL_OUT_X + 2*o, GL_OUT_Y[1] - GL_OUT_Y[0] + 2*o, 1]);
        translate([-GL_OUT_X - 1.5 - o, -(HOLE_R2 + 2) - o, Z0 - EPS + (o > 0 ? 0 : 1)]) cube([2*GL_OUT_X + 3 + 2*o, HOLE_R2 - HOLE_R1 + 4 + 2*o, 1]);
    }
}
module bay_shell() {
    difference() {
        intersection() {
            bay_void(BAY_T);
            translate([0,0,0]) linear_extrude(Z0) outer_2d();
        }
        bay_void(0);
    }
}
// Auffangrand vorne (wie v0.6), an die Rundung angepasst
module catch_lip3() {
    intersection() {
        translate([-GL_W/2 - EPS, wall_y(GL_W/2) + 0.8, 0]) rotate([90,0,90]) linear_extrude(GL_W + 2*EPS)
            polygon([[-6, 0], [6, 0], [6, FLOOR3], [-6, LIP_H]]);
        linear_extrude(LIP_H) outer_2d();
    }
}

// =====================================================================
//  GEHÄUSE-UNTERTEIL M3
// =====================================================================
module m3_base() {
    catch_lip3();
    difference() {
        union() {
            // Boden + runde Wand + verstärkte Fase (2,4 mm, passend zum M2-Panel)
            linear_extrude(FLOOR3) floor_2d();
            linear_extrude(H) difference() { outer_2d(); inner_2d(); }
            // Schraubdome an der Wand
            // Schraubdome hängen an der Wand: 20 mm hoch, darunter 40°-Konsole (stützenfrei)
            for (a = POSTS) rotate(a) hull() {
                translate([POST_R, 0, Z0 - 20]) cylinder(d = 10, h = 20);
                translate([POST_R, -5, Z0 - 20]) cube([R3 - POST_R - 0.5, 10, 20]);
                translate([R3 - 1.5, -5, Z0 - 20 - 13]) cube([1, 10, 1]);
            }
            bay_shell();
            cable_clips3();
        }
        // Schraubdome: Durchgang M3 + Mutternschlitz zur Mitte hin
        for (a = POSTS) rotate(a) translate([POST_R, 0, 0]) {
            translate([0, 0, Z0 - 30]) cylinder(d = 3.4, h = 40, $fn = 20);
            rotate(180) translate([0, -NUT_AF/2, NUT_Z]) cube([10, NUT_AF, NUT_T]);
            translate([0, 0, NUT_Z]) rotate(30) cylinder(d = NUT_AF/cos(30), h = NUT_T, $fn = 6);
        }
        bay_void(0);
        // Steck-Panel-Öffnung in der Fase
        on_face() translate([0, WALL + 1, 0]) rotate([90,0,0]) linear_extrude(WALL + 3) pan_shape();
        // hinten: USB-Ausbruch wie M2
        translate([0, 1.5, 0]) knockouts();
        // Schallschlitze für den Summer (rechts)
        for (a = [-8:4:8]) rotate(a + 12) translate([R3 - WALL3 - 1, -1.5, 20]) cube([WALL3 + 2, 3, 22]);
        // Tastenschlitz (nach oben offen, die Bodenplatte füllt ihn oben mit einer Lasche)
        mirror([1,0,0]) translate([SL_X[0] - 0.6, -R3 - 1, Z0 + SL_Z[0] - 0.4]) cube([SL_X[1] - SL_X[0] + 1.2, 20, 20]);
    }
}

// Boden nur wo nötig: Randring, unter der Glas-Nische, Ablage für den Nano hinten, Kabelclips.
// Der Rest bleibt offen (spart ca. 1 h Druckzeit); die Dose steht auf dem Randring.
FLOOR_RING = 8;
module floor_2d() {
    intersection() {
        outer_2d();
        union() {
            difference() { outer_2d(); offset(delta = -FLOOR_RING) outer_2d(); }
            translate([-GL_W/2 - BAY_T - 6, -R3]) square([GL_W + 2*BAY_T + 12, GL_BACK + R3 + BAY_T + 6]);
            translate([-36, 50]) square([72, 80]);                       // Nano + Shield, Uhr, Summer
            for (c = CLIPS3) translate([c[0], c[1]]) rotate(c[2]) square([18, 14], center = true);
            // jede Clip-Insel mit einem Steg radial an den Randring anbinden
            for (c = CLIPS3) rotate(atan2(c[1], c[0])) translate([norm([c[0], c[1]]), -4]) square([R3, 8]);
            for (a = [0, 90, 180, 270]) rotate(a + 45) translate([0, -4]) square([R3, 8]);   // 4 Speichen
        }
    }
}

// Kabelclips: Panel vorne rechts -> Nano hinten Mitte, Reed vorne links -> Nano
CLIPS3 = [[78, -30, 0], [70, 40, 0], [-62, -40, 0], [-60, 40, 0]];
module cable_clips3() {
    for (c = CLIPS3) translate([c[0], c[1], FLOOR3 - EPS]) rotate(c[2]) difference() {
        translate([-6, -4, 0]) cube([12, 8, 8]);
        translate([-4.5, -5, -1]) cube([9, 10, 7]);
        translate([-1, -5, 6]) cube([2, 10, 3]);
    }
}

// =====================================================================
//  BODENPLATTE M3 (rund, Lasche schließt den Tastenschlitz oben)
// =====================================================================
module m3_deck() {
    difference() {
        union() {
            linear_extrude(DECK_T) offset(delta = -0.3) inner_2d();
            // Lasche im Tastenschlitz
            linear_extrude(DECK_T) intersection() {
                mirror([1,0,0]) translate([SL_X[0] - 0.4, -R3 - 1]) square([SL_X[1] - SL_X[0] + 0.8, 30]);
                circle(r = R3 - 0.2, $fn = 256);
            }
            translate([0,0,DECK_T]) ring(R_OUT - 0.4, R_OUT + 2, GAP - 0.3);
        }
        for (a = POSTS) rotate(a) translate([POST_R, 0, -EPS]) countersink();
        mirror([1,0,0]) for (s = SCREWS) translate(s) translate([0,0,-EPS]) countersink();
        translate([0,0,-1]) cylinder(d = SH_D + 0.8, h = 10);
        translate([0,0,-1]) rotate(KEY_A) translate([0, -KEY_W/2 - 0.4, 0]) cube([KEY_R + 0.6, KEY_W + 0.8, 10]);
        translate([0,0,-1]) drop_hole(10);
        translate([0, -R_FLANGE - 0.5, DECK_T - 0.6]) linear_extrude(1) polygon([[-3,0],[3,0],[0,-3]]);
        // Erleichterungen unter der Karussellnabe (nicht sichtbar, Fächer beginnen erst bei R 54)
        for (k = [0:4]) rotate(KEY_A + 36 + k*72) translate([0,0,-1]) wedge(15, R_IN - 8, -26, 26, DECK_T + 2);
    }
}

// =====================================================================
//  DECKEL M3: transparente Haube über dem Karussell. Sitzt fest auf dem Gehäuserand,
//  Schürze greift 3 mm außen über die Wand; die Panel-Fase richtet die Haube aus
//  (verdreht sich nicht -> später Verriegelung möglich). Druck: Oberseite aufs Bett.
// =====================================================================
HOOD_T   = 1.2;                         // Wand und Decke
HOOD_SK  = 3;                           // Schürze über die Gehäusewand (endet über der Tastenkappe)
HOOD_IN  = GAP + POCKET_H + 3 + 1.2;    // lichte Höhe über dem Gehäuserand (Karussellgriff + Luft)
module hood() {
    h = HOOD_IN + HOOD_T;
    difference() {
        union() {
            // Schürze außen über der Gehäusewand
            translate([0,0,-HOOD_SK]) linear_extrude(HOOD_SK + EPS) difference() {
                offset(delta = 0.3 + HOOD_T) outer_2d();
                offset(delta = 0.3) outer_2d();
            }
            // Haubenwand außen bündig mit der Schürze
            linear_extrude(h) difference() {
                offset(delta = 0.3 + HOOD_T) outer_2d();
                offset(delta = 0.3) outer_2d();
            }
            // Auflagering innen: liegt auf der Gehäusewand (1,3 mm Überhang, druckt ohne Stützen)
            linear_extrude(2) difference() {
                offset(delta = 0.3) outer_2d();
                offset(delta = -WALL3 + 0.2) outer_2d();
            }
            translate([0,0,h - HOOD_T]) linear_extrude(HOOD_T) offset(delta = 0.3 + HOOD_T) outer_2d();
        }
    }
}
module m3_lid() translate([0, 0, HOOD_IN + HOOD_T]) rotate([180,0,0]) hood();   // Druckorientierung
assert(2*(R3 + 0.3 + HOOD_T) <= BED, "Haube zu groß für das A1-Druckbett");

// =====================================================================
//  SCHALTWERK-TRÄGER M3: wie M2, an der Wand rund beschnitten,
//  Reed-Ablage innen neben der Taste, Magnetfenster in der inneren Schiene
// =====================================================================
module plate_outline() {
    union() {
        circle(r = 50, $fn = 96);
        hull() { translate([-40, 0]) circle(r = 10); translate([-62, 26]) square([14, 24]); translate(SCREWS[0]) circle(d = 12); }
        hull() { translate(P(48, DET_A)) circle(r = 8); translate(P(80, DET_A)) circle(r = 8); }
        hull() { circle(r = 12); translate([40, -48]) square([36, 20]); }
        translate([40, RAIL_Y[0]]) square([36, RAIL_Y[1] - RAIL_Y[0] + 16]);
        translate([REED_C[0] - 11.5, REED_C[1] - 11]) square([22, 22]);    // Ablage Reed-Modul (innen)
        hull() { translate([REED_C[0] - 11.5, REED_C[1] + 11 - 1]) square([22, 1]); translate([40, -48]) square([1, 20]); }
        for (s = SCREWS) translate(s) circle(d = 12);
    }
}
module plate_r_body() {
    intersection() {
        difference() {
            union() {
                translate([0,0,PL_TOP - PL_T]) linear_extrude(PL_T) plate_outline();
                translate([0,0,PL_TOP - EPS]) cylinder(d = 6, h = 5.2);
                for (s = SCREWS) translate(s) translate([0,0,PL_TOP - EPS]) cylinder(d = 8, h = -PL_TOP + EPS);
                for (x = [[SL_X[0] - 2.0 - FIT, SL_X[0] - FIT], [SL_X[1] + FIT, SL_X[1] + 2.0 + FIT]])
                    translate([x[0], RAIL_Y[0], PL_TOP - EPS]) cube([x[1] - x[0], RAIL_Y[1] - RAIL_Y[0], -PL_TOP - 1.5]);
                // Rahmen für das Reed-Modul KY-021, offene Seite zur Taste (+x)
                translate([REED_C[0], REED_C[1], PL_TOP - EPS]) linear_extrude(1.6) difference() {
                    square([16 + 3, 20 + 3], center = true);
                    square([16, 20], center = true);
                    translate([10, 0]) square([6, 12], center = true);
                }
                translate([WIN_X[0] + 0.6, POST_Y[0], PL_TOP - EPS]) cube([WIN_X[1] - WIN_X[0] - 1.2, POST_Y[1] - POST_Y[0], -PL_TOP - 1.5]);
            }
            for (s = SCREWS) translate(s) translate([0,0,PL_TOP - PL_T - 1]) cylinder(d = 2.6, h = 20);
            // Fenster in der inneren Schiene (Magnet bei eingebauter Taste erreichbar)
            translate([SL_X[0] - 2.3 - FIT, MAG_Y - 4.5, PL_TOP]) cube([3.3, 9, 20]);
        }
        translate([0, 0, -50]) cylinder(r = PLATE_R, h = 100, $fn = 256);
    }
    rotate(DET_A) translate([0, 0, PL_TOP - EPS]) {
        for (sy = [-1, 1]) translate([DET_RP + 1.4, sy*(PL_W/2 + 1) - 1, 0]) cube([DSPR_L + 8 + 6 - 1.4 + 2, 2, CH_H]);
        translate([DET_RV + 6 + DSPR_L, -PL_W/2 - 2, 0]) cube([3, PL_W + 4, CH_H]);
        translate([DET_RV + PL_L, -PL_W/2 - 2, CH_H - 1.6]) cube([DSPR_L - 8 + 6, PL_W + 4, 1.6]);
    }
}

// =====================================================================
//  TASTE M3: Kappe folgt der runden Wand, Magnettasche auf der Innenseite
// =====================================================================
module cap_arc_2d(t) {      // Bogenstreifen: Rückseite = Wand - STROKE, Dicke t
    x0 = mid(SL_X[0], SL_X[1]) - CAP[0]/2; x1 = x0 + CAP[0];
    polygon(concat(
        [for (i = [0:20]) let(x = x0 + (x1 - x0)*i/20) [x, wall_y(x) - STROKE]],
        [for (i = [20:-1:0]) let(x = x0 + (x1 - x0)*i/20) [x, wall_y(x) - STROKE - t]]));
}
module slider_r() {
    h = SL_Z[1] - SL_Z[0];
    translate([0,0,SL_Z[0]]) difference() {
        union() {
            linear_extrude(h) {
                translate([SL_X[0], SL_FRONT - EPS]) square([SL_X[1] - SL_X[0], SL_REAR - SL_FRONT + EPS]);
                translate(P_ANCHOR) translate([-1.2, -3]) square([3, 3]);
            }
            translate([0, 0, WH_Z + DET_H + 0.3 - SL_Z[0]]) linear_extrude(SL_Z[1] - (WH_Z + DET_H + 0.3)) push_pawl_2d();
        }
        translate([WIN_X[0], POST_Y[0] - SPR_L, -1]) cube([WIN_X[1] - WIN_X[0], SPR_L + POST_Y[1] - POST_Y[0], h + 2]);
        // Magnettasche (6 x 2 mm) innen, 3 Quetschrippen (lichte Weite 5,8 mm)
        translate([SL_X[0] + 2.2, MAG_Y, h/2]) rotate([0, -90, 0]) difference() {
            cylinder(d = 6.4, h = 3, $fn = 40);
            for (a = [0, 120, 240]) rotate(a) translate([2.9, -0.4, -1]) cube([1, 0.8, 5]);
        }
        translate([mid(WIN_X[0], WIN_X[1]), POST_Y[0] - SPR_L + EPS, h/2]) rotate([90,0,0]) cylinder(d = 5, h = 3);
    }
    // Tastenkappe (Bogen), Griffmulde vorne
    difference() {
        translate([0, 0, CAP[2]]) linear_extrude(SL_Z[1] - CAP[2]) cap_arc_2d(CAP[1]);
        translate([mid(SL_X[0], SL_X[1]), wall_y(mid(SL_X[0], SL_X[1])) - STROKE - CAP[1] - EPS, mid(CAP[2], SL_Z[1])])
            rotate([-90,0,0]) cylinder(d = 10, h = 0.8);
    }
}

// =====================================================================
//  Ansichten
// =====================================================================
module m3_assembly(ex = 0) {
    color("lightgrey") m3_base();
    color([0.95, 0.5, 0.15]) on_face() panel(PANEL_E);
    translate([0,0,ex*0.25]) mechanism(0);
    color("white") translate([0, 0, Z0 + ex*0.6]) m3_deck();
    color("orange", 0.95) translate([0, 0, H + GAP + ex*1.3]) m_carousel();
    color("lightblue", 0.4) translate([0, 0, H + ex*2.3]) hood();
}

if (M3PART == "base")           m3_base();
else if (M3PART == "deck")      m3_deck();
else if (M3PART == "lid")       m3_lid();
else if (M3PART == "plate")     translate([0,0,-(PL_TOP - PL_T)]) plate();
else if (M3PART == "slider")    translate([0,0,SL_Z[1]]) rotate([180,0,0]) slider();
else if (M3PART == "carousel")  m_carousel();
else if (M3PART == "wheel")     wheel();
else if (M3PART == "plunger")   translate([0,0,-(PL_TOP + 0.2)]) plunger();
else if (M3PART == "panel")     rotate([90,0,0]) translate([0, PAN_FT, 0]) panel(true);
else if (M3PART == "blank")     rotate([90,0,0]) translate([0, PAN_FT, 0]) panel(false);
else if (M3PART == "assembly")  m3_assembly(0);
else if (M3PART == "exploded")  m3_assembly(40);
else if (M3PART == "pressed")   { m3_base(); translate([0,0,Z0]) mirror([1,0,0]) translate([0, STROKE, 0]) slider_r(); }
