// =====================================================================
//  Pillendose v0.2  –  automatischer Tablettenspender (Karussell-Prinzip)
//  Parametrisch, für FDM-3D-Druck (PETG empfohlen, Deckel transparent)
//
//  Teile (Auswahl über PART):
//    "base"     Gehäuseunterteil mit Elektronikraum, Fallschacht, Schublade
//    "deck"     Bodenplatte mit Auswurfloch, Motor- und Sensorhalter
//    "carousel" Drehteller mit N Fächern (1 Blindfach = Startposition)
//    "lid"      Deckel (transparent drucken -> Restbestand sichtbar)
//    "cup"      Auffangschublade
//    "assembly" Zusammenbau (nur Ansicht)
//    "exploded" Explosionsansicht (nur Ansicht)
//
//  Export:  openscad -D 'PART="base"' -o base.stl pillendose.scad
// =====================================================================

PART = "exploded";

/* [Hauptmaße] */
N        = 29;    // Sektoren gesamt (28 Fächer + 1 Blindfach)
W        = 190;   // Außenmaß Gehäuse (quadratisch) [mm]
CR       = 18;    // Eckradius
H        = 70;    // Höhe Unterteil
WALL     = 2.4;   // Wandstärke
FLOOR    = 2;     // Bodenstärke
DECK_T   = 3;     // Stärke Bodenplatte

/* [Karussell] */
R_IN     = 54;    // Innenradius Fächerring (v0.1: 28)
R_OUT    = 84;    // Außenradius Fächerring (v0.1: 66)
R_FLANGE = 90;    // Außenradius Nummernkranz
POCKET_H = 32;    // Fachhöhe (v0.1: 26)
RIB      = 1.2;   // Trennwandstärke
GAP      = 0.8;   // Luft Karussell <-> Bodenplatte

/* [28BYJ-48 Schrittmotor] */
MOT_OFF     = 8;     // Versatz Welle -> Gehäusemitte
MOT_HOLE_DX = 17.5;  // halber Lochabstand (35 mm)
SHAFT_D     = 5.1;   // Wellendurchmesser + Spiel
SHAFT_FLAT  = 3.1;   // Schlüsselweite der Abflachung + Spiel
SHAFT_LEN   = 7;     // Bohrungstiefe im Karussell

/* [Sonstiges] */
MAG_D    = 6.3;   // Neodym-Magnet 6x2 mm
MAG_H    = 2.2;
MAG_R    = 21;    // Radius Magnet / Hallsensor
CUP_W    = 48;
CUP_D    = 48;
CUP_H    = 30;
UI_X     = 55;    // Abstand Display/Drehknopf von der Mitte

$fn = 64;

// Zieldrucker Bambu Lab A1: Bauraum 256 x 256 x 256 mm (5 mm Rand zur Sicherheit)
BED = 256 - 10;
assert(W <= BED, str("Gehäuse ", W, " mm passt nicht auf das A1-Druckbett"));
assert(2*R_FLANGE <= BED, "Karussell zu groß für das A1-Druckbett");
EPS = 0.01;
SECT = 360 / N;
FRONT = -90;          // Auswurf vorne (-Y)

// ---------------------------------------------------------------------
module rbox(w, d, h, r) {            // abgerundeter Quader, zentriert in XY
    linear_extrude(h)
        offset(r) square([w - 2*r, d - 2*r], center = true);
}

module wedge(r1, r2, a1, a2, h) {    // Ringsegment
    pts = concat(
        [for (a = [a1 : (a2-a1)/16 : a2+EPS]) [r2*cos(a), r2*sin(a)]],
        [for (a = [a2 : -(a2-a1)/16 : a1-EPS]) [r1*cos(a), r1*sin(a)]]);
    linear_extrude(h) polygon(pts);
}

module ring(r1, r2, h) {
    difference() { cylinder(r = r2, h = h, $fn = 128);
                   translate([0,0,-EPS]) cylinder(r = r1, h = h + 2*EPS, $fn = 128); }
}

// Auswurföffnung (etwas kleiner als ein Fach)
// so groß wie möglich: Nachbarfächer bleiben in Ruhe trotzdem geschlossen
HOLE_R1 = R_IN + 2;
HOLE_R2 = R_OUT - 2;
HOLE_A  = SECT/2 - (RIB/2) / (PI*HOLE_R1/180) - 0.5;   // halbe Rippe + 0,5° Rand
module drop_hole(h) {
    wedge(HOLE_R1, HOLE_R2, FRONT - HOLE_A, FRONT + HOLE_A, h);
}

// Fallschacht-Querschnitt (umschließt das Loch)
DUCT_X  = 13;
DUCT_Y1 = -(HOLE_R2 + 2);
DUCT_Y2 = -(HOLE_R1 - 2);

// =====================================================================
//  GEHÄUSE-UNTERTEIL
// =====================================================================
module base() {
    post_xy = W/2 - CR + 7;      // Dome innerhalb der Eckrundung
    difference() {
        union() {
            difference() {
                rbox(W, W, H, CR);
                translate([0,0,FLOOR]) rbox(W - 2*WALL, W - 2*WALL, H, CR - WALL);
                // Falz oben aussen für den Deckel
                translate([0,0,H-4]) difference() {
                    rbox(W + 2, W + 2, 5, CR);
                    translate([0,0,-1]) rbox(W - WALL, W - WALL, 7, CR - WALL/2);
                }
            }
            // Eck-Dome für Deck-Schrauben (M3 x 10, selbstschneidend)
            for (sx = [-1,1], sy = [-1,1])
                translate([sx*post_xy, sy*post_xy, 0]) cylinder(d = 9, h = H - DECK_T);
            // Führungsschienen Schublade
            for (sx = [-1,1])
                translate([sx*(CUP_W/2 + 1.6) - 0.8, -W/2, 0]) cube([1.6, CUP_D + 6, FLOOR + 4]);
        }
        // Schraubenlöcher in den Domen
        for (sx = [-1,1], sy = [-1,1])
            translate([sx*post_xy, sy*post_xy, H - 16]) cylinder(d = 2.6, h = 20);
        // Schubladenöffnung vorne
        translate([-(CUP_W/2 + 1), -W/2 - 1, FLOOR]) cube([CUP_W + 2, WALL + 2, CUP_H + 1.5]);
        // Display-Fenster (0,96" OLED, sichtbarer Bereich ca. 25 x 14 mm)
        translate([-UI_X - 12.5, -W/2 - 1, 52 - 7]) cube([25, WALL + 2, 14]);
        // Drehgeber KY-040 (Gewindehals M7)
        translate([UI_X, -W/2 - 1, 52]) rotate([-90,0,0]) cylinder(d = 7.5, h = WALL + 2);
        // Status-LED 5 mm
        translate([-UI_X, -W/2 - 1, 38]) rotate([-90,0,0]) cylinder(d = 5.2, h = WALL + 2);
        // USB-C-Durchführung hinten (Arduino Nano USB-C)
        translate([0, W/2 - WALL - 1, 14]) rotate([-90,0,0])
            linear_extrude(WALL + 2) offset(1.5) square([11, 5], center = true);
        // Lautsprecher-/Lüftungsschlitze seitlich
        for (i = [-2:2]) translate([W/2 - WALL - 1, i*7 + 20, 20])
            cube([WALL + 2, 3, 22]);
    }
}

// =====================================================================
//  BODENPLATTE (Deck)
// =====================================================================
module deck() {
    post_xy = W/2 - CR + 7;      // Dome innerhalb der Eckrundung
    difference() {
        union() {
            rbox(W - 2*WALL - 0.6, W - 2*WALL - 0.6, DECK_T, CR - WALL);
            // Fallschacht nach unten (Deck wird kopfüber gedruckt, Schacht wächst nach oben)
            duct_h = H - DECK_T - CUP_H - 5;
            translate([-DUCT_X - 1.6, DUCT_Y1 - 1.6, -duct_h])
                cube([2*DUCT_X + 3.2, DUCT_Y2 - DUCT_Y1 + 3.2, duct_h + EPS]);
        }
        // Eckschrauben, gesenkt
        for (sx = [-1,1], sy = [-1,1]) translate([sx*post_xy, sy*post_xy, -EPS]) {
            cylinder(d = 3.4, h = 10);
            translate([0,0,DECK_T - 1.7]) cylinder(d1 = 3.4, d2 = 6.6, h = 1.7 + EPS);
        }
        // Wellendurchgang (inkl. Lagerbund des Motors)
        translate([0,0,-EPS]) cylinder(d = 10, h = 10);
        // Motor-Befestigung (Laschen auf der Unterseite)
        for (sx = [-1,1]) translate([sx*MOT_HOLE_DX, MOT_OFF, -EPS]) cylinder(d = 3.4, h = 10);
        // Auswurfloch + Schachtinnenraum
        translate([0,0,-1]) drop_hole(10);
        translate([-DUCT_X, DUCT_Y1, -H]) cube([2*DUCT_X, DUCT_Y2 - DUCT_Y1, H - 1 + EPS]);
        // Trichter: Schacht oben auf Lochform verjüngen
        hull() {
            translate([0,0,-1]) drop_hole(EPS + 1);
            translate([-DUCT_X, DUCT_Y1, -8]) cube([2*DUCT_X, DUCT_Y2 - DUCT_Y1, EPS]);
        }
        // Tasche für Hallsensor A3144 (TO-92) auf der Unterseite, 1 mm Restwand
        translate([0, -MAG_R, -EPS]) translate([-2.6, -2, 0]) cube([5.2, 4, DECK_T - 1]);
        // Kabelkanal vom Sensor nach hinten
        translate([-1.2, -MAG_R, -EPS]) cube([2.4, MAG_R - 10, 1.2]);
        // Pfeil-Markierung "vorne" oben
        translate([0, -R_FLANGE - 0.5, DECK_T - 0.6])
            linear_extrude(1) polygon([[-3,0],[3,0],[0,-3]]);
    }
}

// =====================================================================
//  KARUSSELL
// =====================================================================
module carousel() {
    hub_h = SHAFT_LEN + 3;
    difference() {
        union() {
            // Nabenscheibe (mit Aussparungen, spart Material)
            difference() {
                cylinder(r = R_IN + RIB, h = 3, $fn = 128);
                for (k = [1:5]) rotate(FRONT + k * 60)
                    translate([0,0,-1]) wedge(14, R_IN - 5, -22, 22, 5);
            }
            // Nabe
            cylinder(d = 14, h = hub_h);
            // Griff zum Abnehmen
            translate([0,0,hub_h - EPS]) cylinder(d1 = 14, d2 = 10, h = POCKET_H - hub_h);
            translate([0,0,POCKET_H - EPS]) cylinder(d = 16, h = 3);
            // Ringe
            ring(R_IN, R_IN + RIB, POCKET_H);
            ring(R_OUT, R_OUT + 1.6, POCKET_H);
            // Nummernkranz oben
            translate([0,0,POCKET_H - 2]) ring(R_OUT, R_FLANGE, 2);
            // Trennwände
            for (i = [0:N-1]) rotate(FRONT + (i + 0.5) * SECT)
                translate([R_IN, -RIB/2, 0]) cube([R_OUT - R_IN + 0.5, RIB, POCKET_H]);
            // Blindfach (Position 0 / Start): geschlossener Boden
            wedge(R_IN, R_OUT + 0.5, FRONT - SECT/2, FRONT + SECT/2, 2);
        }
        // D-Bohrung für 28BYJ-48 Welle (2 Abflachungen)
        translate([0,0,-EPS]) intersection() {
            cylinder(d = SHAFT_D, h = SHAFT_LEN, $fn = 48);
            translate([-SHAFT_FLAT/2, -5, 0]) cube([SHAFT_FLAT, 10, SHAFT_LEN]);
        }
        // Fase unten zur leichteren Montage
        translate([0,0,-EPS]) cylinder(d1 = SHAFT_D + 1.2, d2 = SHAFT_D, h = 0.8, $fn = 48);
        // Magnettasche (Unterseite, unter Blindfach-Position)
        rotate(FRONT) translate([MAG_R, 0, -EPS]) cylinder(d = MAG_D, h = MAG_H);
        // Fachnummern eingraviert
        for (i = [1:N-1]) rotate(FRONT + i * SECT)
            translate([(R_OUT + R_FLANGE)/2 + 0.8, 0, POCKET_H - 0.6])
                rotate(90) linear_extrude(1)
                    text(str(i), size = 4, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold");
        // Startmarke am Blindfach
        rotate(FRONT) translate([(R_OUT + R_FLANGE)/2 + 0.8, 0, POCKET_H - 0.6])
            cylinder(d = 3, h = 1);
    }
}

// =====================================================================
//  DECKEL
// =====================================================================
LID_IN_H = GAP + POCKET_H + 1.2 + 0.5;     // lichte Höhe über Deck
module lid() {
    lid_h = LID_IN_H + 2;                    // + Deckenstärke
    difference() {
        union() {
            translate([0,0,-4]) difference() {   // Schürze über den Falz
                rbox(W, W, 4 + EPS, CR);
                translate([0,0,-1]) rbox(W - WALL + 0.4, W - WALL + 0.4, 6, CR - WALL/2);
            }
            difference() {
                rbox(W, W, lid_h, CR);
                translate([0,0,-EPS]) rbox(W - 2*WALL, W - 2*WALL, LID_IN_H, CR - WALL);
            }
        }
        // Griffmulde
        translate([0, 0, lid_h - 1.2]) linear_extrude(2) offset(4) square([40, 4], center = true);
    }
}

// =====================================================================
//  SCHUBLADE
// =====================================================================
module cup() {
    difference() {
        union() {
            translate([-CUP_W/2, 0, 0]) cube([CUP_W, CUP_D, CUP_H]);
            // Frontblende
            translate([-CUP_W/2, 0, 0]) cube([CUP_W, WALL, CUP_H + 1]);
        }
        // Innenraum mit abgerundetem Boden (Tabletten leicht greifbar)
        hull() {
            translate([-CUP_W/2 + 1.6 + 6, WALL + 6, 1.6 + 6]) rotate([-90,0,0])
                cylinder(r = 6, h = CUP_D - WALL - 1.6 - 12);
            translate([ CUP_W/2 - 1.6 - 6, WALL + 6, 1.6 + 6]) rotate([-90,0,0])
                cylinder(r = 6, h = CUP_D - WALL - 1.6 - 12);
            translate([-CUP_W/2 + 1.6, WALL, CUP_H - 1]) cube([CUP_W - 3.2, CUP_D - WALL - 1.6, 2]);
            translate([-CUP_W/2 + 1.6 + 6, WALL + 6, 1.6]) sphere(r = 6);
        }
        // Griffmulde
        translate([0, -1, CUP_H + 1]) rotate([-90,0,0]) cylinder(r = 9, h = WALL + 2);
    }
}

// =====================================================================
//  Platzhalter Motor (nur Ansicht)
// =====================================================================
module motor_dummy() {
    color("silver") translate([0, MOT_OFF, -19]) cylinder(d = 28, h = 19);
    color("silver") for (sx = [-1,1]) translate([sx*MOT_HOLE_DX, MOT_OFF, -1])
        cylinder(d = 7, h = 1);
    color("gold") cylinder(d = 5, h = 10);
    color("blue") translate([-8, MOT_OFF + 14, -17]) cube([16, 6, 15]);
}

module assembly(ex = 0) {
    color("lightgrey") base();
    color("white") translate([0, 0, H - DECK_T + ex*0.6]) { deck(); motor_dummy(); }
    color("orange", 0.95) translate([0, 0, H + GAP + ex*1.3]) carousel();
    color("lightblue", 0.35) translate([0, 0, H + ex*2.3]) lid();
    color("dimgray") translate([0, -W/2 - ex*0.8, FLOOR]) cup();
}

// =====================================================================
//  Passprobe: 1 Fach mit 2x Kapsel Gr. 00, 1x Fischöl-Softgel, 2x Tablette
// =====================================================================
module capsule(d, l) { hull() { for (s = [-1,1]) translate([s*(l/2 - d/2), 0, 0]) sphere(d = d, $fn = 24); } }
module fitcheck() {
    a = FRONT + SECT;                             // Fach 1
    color("orange", 0.45) intersection() {        // nur Fach 0..2 zeigen
        carousel();
        translate([0,0,-1]) wedge(R_IN - 2, R_FLANGE + 1, a - 1.5*SECT, a + 1.5*SECT, POCKET_H + 5);
    }
    color("red")    rotate(a + 1.5) translate([R_IN + 3 + 23.3/2, 0, 4.3]) capsule(8.5, 23.3);
    color("red")    rotate(a - 1.0) translate([R_OUT - 2 - 23.3/2, 0, 13]) rotate([0,8,0]) capsule(8.5, 23.3);
    color("yellow") rotate(a + 0.5) translate([R_IN + 3 + 12.5, 0, 22]) rotate([0,-10,0]) scale([1,0.4/0.4,1]) capsule(9.5, 25);
    color("white")  rotate(a - 2) translate([R_OUT - 9, 0, 28]) cylinder(d = 10, h = 4, $fn = 32);
    color("white")  rotate(a + 2.5) translate([R_IN + 6, 0, 28]) cylinder(d = 8, h = 3.5, $fn = 32);
}

// ---------------------------------------------------------------------
if (PART == "base")          base();
else if (PART == "deck")     translate([0,0,DECK_T]) rotate([180,0,0]) deck();   // Druckorientierung
else if (PART == "carousel") carousel();
else if (PART == "lid")      translate([0,0,LID_IN_H + 2]) rotate([180,0,0]) lid();   // Druckorientierung
else if (PART == "cup")      cup();
else if (PART == "assembly") assembly(0);
else if (PART == "exploded") assembly(40);
else if (PART == "fitcheck") fitcheck();
