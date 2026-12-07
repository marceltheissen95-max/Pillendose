// =====================================================================
//  Pillendose v0.6  –  automatischer Tablettenspender (Karussell-Prinzip)
//  Parametrisch, für FDM-3D-Druck (PETG empfohlen, Deckel transparent)
//
//  Teile (Auswahl über PART):
//    "base"     Gehäuseunterteil mit Elektronikraum und offener Ausgabemulde
//    "deck"     Bodenplatte mit Auswurfloch, Gleitring, Motor- und Sensorhalter
//    "carousel" Drehteller mit N Fächern (1 Blindfach = Startposition)
//    "lid"      Deckel (transparent drucken -> Restbestand sichtbar)
//    "assembly" Zusammenbau (nur Ansicht)
//    "exploded" Explosionsansicht (nur Ansicht)
//
//  Export:  openscad -D 'PART="base"' -o base.stl pillendose.scad
// =====================================================================

PART = "exploded";

/* [Hauptmaße] */
N        = 29;    // Sektoren gesamt (28 Fächer + 1 Blindfach)
W        = 240;   // Außenmaß Gehäuse (quadratisch) [mm]
CR       = 18;    // Eckradius
H        = 117;   // Höhe Unterteil (v0.5: 70; Platz für ein Schnapsglas unter dem Trichter)
WALL     = 2.4;   // Wandstärke
FLOOR    = 2;     // Bodenstärke
DECK_T   = 3;     // Stärke Bodenplatte

/* [Karussell] */
R_IN     = 54;    // Innenradius Fächerring (v0.1: 28)
R_OUT    = 108;   // Außenradius Fächerring (v0.2: 84)
R_FLANGE = 114;    // Außenradius Nummernkranz
POCKET_H = 40;    // Fachhöhe (v0.2: 32)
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
// Glas-Nische vorne: Trichter über einem Schnapsglas (2 cl / 4 cl), Auffangschale ohne Glas
GL_W      = 60;    // lichte Breite der Nische (Gläser bis Ø 56 mm)
GL_BACK   = -58;   // Rückwand der Nische (y)
GL_C      = 72;    // Deckenhöhe an den Seitenwänden = max. Glashöhe
GL_OUT_Y  = [-104, -74];   // Trichterauslass (y), mittig über dem Glas
GL_OUT_X  = 10;    // halbe Breite des Auslasses
GL_OUT_Z  = GL_C + 20;     // Auslass-Höhe (45°-Dach, stützenfrei)
LIP_H     = 12;    // Rand der Auffangschale vorne (Glas wird darübergehoben)
UI_Z      = H - 24;        // Höhe Display/Drehknopf
assert(GL_OUT_Z + 22 <= H - DECK_T, "Trichter passt nicht unter die Bodenplatte");
UI_X     = 75;    // Abstand Display/Drehknopf von der Mitte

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


// =====================================================================
//  GLAS-NISCHE MIT TRICHTER UND AUFFANGSCHALE
// =====================================================================
FRONT_IN = -W/2 + WALL;
module glass_bay_solid() {
    // massiver Block von Wand zu Wand der Nische, bis unter die Bodenplatte
    translate([-GL_W/2 - 1.6, -W/2 + 1, 0]) cube([GL_W + 3.2, GL_BACK + W/2 - 1 + 1.6, H - DECK_T]);
}
module glass_bay_void() {
    // Nische für das Glas: senkrecht bis GL_C, dann 45° zum Auslass (stützenfrei)
    hull() {
        translate([-GL_W/2, -W/2 - 1, FLOOR]) cube([GL_W, GL_BACK + W/2 + 1, GL_C - FLOOR]);
        translate([-GL_OUT_X, -W/2 - 1, GL_OUT_Z - EPS]) cube([2*GL_OUT_X, GL_OUT_Y[1] + W/2 + 1, EPS]);
        translate([-GL_OUT_X, GL_OUT_Y[0], GL_OUT_Z - EPS]) cube([2*GL_OUT_X, GL_OUT_Y[1] - GL_OUT_Y[0], EPS]);
    }
    // Trichter: Lochform oben -> Auslass unten, Rückwand 45°
    hull() {
        translate([-GL_OUT_X, GL_OUT_Y[0], GL_OUT_Z - 1]) cube([2*GL_OUT_X, GL_OUT_Y[1] - GL_OUT_Y[0], 1]);
        translate([-GL_OUT_X - 1.5, -(HOLE_R2 + 2), H - DECK_T - EPS]) cube([2*GL_OUT_X + 3, HOLE_R2 - HOLE_R1 + 4, 1]);
    }
}
// Auffangrand vorne (bleibt stehen, wenn kein Glas da ist), innen 45° angeschrägt
module catch_lip() {
    translate([-GL_W/2 - EPS, FRONT_IN, 0]) rotate([90,0,90]) linear_extrude(GL_W + 2*EPS)
        polygon([[0, 0], [6, 0], [6, FLOOR], [0, LIP_H], [-WALL, LIP_H], [-WALL, 0]]);
}

// =====================================================================
//  GEHÄUSE-UNTERTEIL
// =====================================================================
module base() {
    post_xy = W/2 - CR + 7;      // Dome innerhalb der Eckrundung
    catch_lip();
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
            // Glas-Nische: Block mit Trichter, Seitenwände, Rückwand, Auffangrand
            glass_bay_solid();
        }
        // Schraubenlöcher in den Domen
        for (sx = [-1,1], sy = [-1,1])
            translate([sx*post_xy, sy*post_xy, H - 16]) cylinder(d = 2.6, h = 20);
        // Glas-Nische + Trichter ausschneiden
        glass_bay_void();
        // Display-Fenster (0,96" OLED, sichtbarer Bereich ca. 25 x 14 mm)
        translate([-UI_X - 12.5, -W/2 - 1, UI_Z - 7]) cube([25, WALL + 2, 14]);
        // Drehgeber KY-040 (Gewindehals M7)
        translate([UI_X, -W/2 - 1, UI_Z]) rotate([-90,0,0]) cylinder(d = 7.5, h = WALL + 2);
        // USB-C-Durchführung hinten: Nano steckt im I/O-Shield, die Buchsenhöhe
        // hängt vom Shield ab -> Langloch z = 10..28 mm, Stecker passt überall durch
        translate([0, W/2 - WALL - 1, 19]) rotate([-90,0,0])
            linear_extrude(WALL + 2) offset(2) square([10, 14], center = true);
        // Schallschlitze für den Piezo (seitlich)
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
            // Gleitring unter dem Karussellrand (stützt das große Karussell gegen Kippen)
            translate([0,0,DECK_T]) ring(R_OUT - 0.4, R_OUT + 2, GAP - 0.3);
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
        // Auswurfloch (Tabletten fallen direkt in die Ausgabemulde)
        translate([0,0,-1]) drop_hole(10);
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
        // Füllmarke 20 ml (2-cl-Glas) innen am Außenring: Rille pro Fach
        fill_z = 20000 / (PI*(R_OUT*R_OUT - R_IN*R_IN)/N - (R_OUT - R_IN)*RIB) - GAP;
        translate([0, 0, fill_z]) ring(R_OUT - 0.1, R_OUT + 0.6, 1);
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
else if (PART == "deck")     deck();
else if (PART == "carousel") carousel();
else if (PART == "lid")      translate([0,0,LID_IN_H + 2]) rotate([180,0,0]) lid();   // Druckorientierung
else if (PART == "assembly") assembly(0);
else if (PART == "exploded") assembly(40);
else if (PART == "fitcheck") fitcheck();
