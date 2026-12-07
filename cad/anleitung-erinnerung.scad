// =====================================================================
//  Bilder für die Einbauanleitung "Nachrüstsatz Erinnerung" (Pillendose M1)
//  Vorher Teile exportieren nach RAW:
//    openscad -D 'MPART="base"'  -o $RAW/base.stl  pillendose-mechanisch.scad
//    openscad -D 'MPART="base"' -D KO_OPEN=true -o $RAW/base_open.stl pillendose-mechanisch.scad
//    ... deck, mechanism (als mech.stl), unit, carousel, lid
//  Bilder: python3 anleitung_erinnerung_render.py ../docs/mechanisch/anleitung-erinnerung/img s1 s2 ...
//  (einzeln: openscad -D 'STEP="s1"' -o s1.png anleitung-erinnerung.scad)
// =====================================================================
include <pillendose-mechanisch.scad>
MPART = "none";
STEP  = "s1";

RAW = "/tmp/raw_m1/";
module ibase()     import(str(RAW, "base.stl"));
module ibase_open()import(str(RAW, "base_open.stl"));
module ideck()     import(str(RAW, "deck.stl"));
module imech()     import(str(RAW, "mech.stl"));
module iunit()     import(str(RAW, "unit.stl"));
module icarousel() import(str(RAW, "carousel.stl"));
module ilid()      import(str(RAW, "lid.stl"));
// Einheit Bodenplatte + Schaltwerk, Teile in unterschiedlichen Grautönen (für klare Kanten)
module unit_c(deck = true) {
    if (deck) color(OLD) translate([0,0,Z0]) ideck();
    translate([0,0,Z0]) mirror([1,0,0]) {
        color([0.74,0.74,0.76]) plate_r();
        color([0.93,0.93,0.93]) translate([0,0,WH_Z]) wheel_r();
        color([0.93,0.93,0.93]) plunger_r(0);
        color([0.62,0.62,0.66]) slider_r();
    }
}

NEW  = [1.0, 0.45, 0.10];
OLD  = [0.86, 0.86, 0.86];
DARK = [0.12, 0.12, 0.13];
GRN  = [0.55, 0.75, 0.60];
BLU  = [0.30, 0.45, 0.80];
LID  = [0.75, 0.88, 0.95];

module arrow(p1, p2, d = 2.6) {
    v = p2 - p1; L = norm(v);
    b = atan2(sqrt(v[0]*v[0] + v[1]*v[1]), v[2]); c = atan2(v[1], v[0]);
    color([0.04, 0.04, 0.05]) translate(p1) rotate([0, b, c]) {
        cylinder(d = d, h = L - 3*d, $fn = 16);
        translate([0,0,L - 3*d]) cylinder(d1 = 2.6*d, d2 = 0, h = 3*d, $fn = 24);
    }
}
module screw(l = 10) {
    cylinder(d = 3, h = l, $fn = 16);
    translate([0,0,l]) difference() { cylinder(d1 = 3, d2 = 5.6, h = 2.6, $fn = 24);
        translate([-0.4, -3, 1.4]) cube([0.8, 6, 2]); }
}
module pcb(x, y, c = GRN) { color(c) translate([-x/2, -y/2, 0]) cube([x, y, 1.6]); }
module pins(n, pitch = 2.54) { color([0.15,0.15,0.15]) for (i = [0:n-1]) translate([(i - (n-1)/2)*pitch - 1.1, 0, 0]) cube([2.2, 2.4, 2.4]); }
module nano()   { pcb(18, 45, DARK);
                  color([0.8,0.8,0.8]) translate([-4, 22.5 - 6, 1.6]) cube([8, 9, 4]);     // Mini-USB
                  color([0.15,0.15,0.15]) translate([-4, -6, 1.6]) cube([8, 8, 1.2]); }
module shield() { pcb(57, 57);
                  color([0.15,0.15,0.15]) for (sx = [-1,1]) translate([sx*7.6 - 1.3, -19, 1.6]) cube([2.6, 38, 8.5]);
                  color([0.15,0.15,0.15]) for (sx = [-1,1]) translate([sx*20 - 3.8, -24, 1.6]) cube([7.6, 48, 2.5]); }
module oled()   { pcb(27, 27, BLU); color([0.1,0.1,0.15]) translate([-13, -8, 1.6]) cube([26, 15, 1.4]); }
module encoder(){ pcb(26, 19); color([0.75,0.75,0.75]) translate([-6, -6, 1.6]) cube([12, 12, 6]);
                  color([0.8,0.8,0.8]) translate([0,0,7.6]) cylinder(d = 7, h = 7, $fn = 24);
                  color([0.8,0.8,0.8]) translate([0,0,14.6]) cylinder(d = 6, h = 8, $fn = 24); }
module nut7()   { color([0.8,0.8,0.8]) difference() { cylinder(d = 11, h = 2, $fn = 6); translate([0,0,-1]) cylinder(d = 7, h = 4, $fn = 24); } }
module knob()   { color(DARK) difference() { cylinder(d = 16, h = 14, $fn = 40);
                  translate([0,0,-1]) cylinder(d = 6.2, h = 10, $fn = 20); } }
module rtc()    { pcb(38, 22, BLU); color([0.75,0.75,0.78]) translate([6, 0, 1.6]) cylinder(d = 20, h = 3.2, $fn = 40); }
module buzz()   { pcb(18, 15); color([0.15,0.15,0.15]) translate([2, 0, 1.6]) cylinder(d = 12, h = 7, $fn = 32); }
// KY-021: Reed-Glasröhrchen an der Stirnseite (+x), Stiftleiste hinten (-x)
module ky021()  { pcb(15, 19);
                  color([0.80, 0.90, 0.96]) translate([5.5, 0, 3]) rotate([90,0,0]) cylinder(d = 2.6, h = 14, center = true, $fn = 20);
                  color([0.7,0.6,0.3]) translate([5.5, 0, 3]) rotate([90,0,0]) cylinder(d = 1, h = 18, center = true, $fn = 8);
                  translate([-6.5, 0, 1.6]) rotate([0,0,90]) pins(3); }
module magnet() { color([0.55,0.58,0.62]) cylinder(d = 6, h = 2, $fn = 32); }
module tape(x, y) { color([1, 0.85, 0.2]) translate([-x/2, -y/2, 0]) cube([x, y, 1]); }
module cell()   { color([0.75,0.75,0.78]) cylinder(d = 20, h = 3.2, $fn = 40); }
module dupont(l = 60) { color(NEW) for (i = [0:2]) translate([i*3, 0, 0]) {
                  color(DARK) cube([2.5, 2.5, 14]); translate([1.25, 1.25, 14]) cylinder(d = 1.4, h = l, $fn = 8);
                  color(DARK) translate([0,0,14 + l]) cube([2.5, 2.5, 14]); } }

// ---------- Lagen im Gehäuse (Gehäusekoordinaten, Taste vorne links) ----------
SH_POS   = [0, W/2 - WALL - 30, FLOOR + 1];       // Shield hinten mittig, USB zur Rückwand
RTC_POS  = [-62, 50, FLOOR + 1];
BZ_POS   = [W/2 - WALL - 14, 20, FLOOR + 1];      // Summer an den Schallschlitzen rechts
DISP_POS = [KO_DISP_X, -W/2 + WALL + 0.2, UI_Z];
ENC_POS  = [KO_ENC_X,  -W/2 + WALL + 6.5, UI_Z];
REED_POS = [-REED_C[0], REED_C[1], Z0 + PL_TOP + 0.2];   // auf dem Träger (gespiegelt)
MAG_POS  = [-SL_X[1], MAG_Y, Z0 + mid(SL_Z[0], SL_Z[1])]; // Tasche außen an der Taste (Ruhelage)
POST     = W/2 - CR + 7;

module reed_in_place() translate(REED_POS) ky021();    // Reed-Röhrchen zur Taste (+x)
module disp_in_place() translate(DISP_POS) rotate([-90,0,0]) rotate([0,0,180]) oled();
module enc_in_place()  { translate(ENC_POS) rotate([90,0,0]) encoder();
                         translate([KO_ENC_X, -W/2 - 2, UI_Z]) rotate([90,0,0]) nut7(); }
module knob_in_place() translate([KO_ENC_X, -W/2 - 4, UI_Z]) rotate([90,0,0]) knob();
module electronics(n = 9) {
    if (n >= 1) translate(SH_POS) { shield(); translate([0, 0, 10]) nano(); }
    if (n >= 2) { translate(RTC_POS) rtc(); translate(BZ_POS) rotate([0,0,90]) buzz(); }
    if (n >= 3) { disp_in_place(); enc_in_place(); }
    if (n >= 4) knob_in_place();
}

// ---------------------------------------------------------------------
if (STEP == "parts") {                // Kleinteile des Nachrüstsatzes
    translate([0, 0, 0]) { shield(); translate([0,0,10]) nano(); }
    translate([60, 10, 0]) rtc();
    translate([60, -22, 0]) oled();
    translate([100, 12, 0]) encoder();
    translate([100, -20, 0]) knob();
    translate([130, 12, 0]) buzz();
    translate([130, -18, 0]) ky021();
    translate([155, 12, 0]) magnet();
    translate([155, -14, 0]) cell();
}
else if (STEP == "s1") {              // Deckel und Karussell abnehmen
    color(OLD) ibase(); color(OLD) iunit();
    color(NEW) translate([0, 0, H + GAP + 45]) icarousel();
    color(LID) translate([0, 0, H + 110]) ilid();
    arrow([W/2 + 18, 0, H + 20], [W/2 + 18, 0, H + 150], 3.2);
}
else if (STEP == "s2") {              // 4 Schrauben raus, Einheit herausheben
    color(OLD) ibase();
    color(NEW) translate([0, 0, 95]) iunit();
    for (sx = [-1,1], sy = [-1,1]) {
        color(DARK) translate([sx*POST, sy*POST, H + 150]) screw(10);
        arrow([sx*POST, sy*POST, H + 128], [sx*POST, sy*POST, H + 175]);
    }
    arrow([-W/2 - 14, 0, H - 20], [-W/2 - 14, 0, H + 80], 3.2);
}
else if (STEP == "s3") {              // Fenster vorne ausbrechen
    color(OLD) ibase_open();
    color(NEW) translate([KO_DISP_X, -W/2 - 22, UI_Z]) rotate([90,0,0]) linear_extrude(WALL, center = true) square([25, 14], center = true);
    color(NEW) translate([KO_ENC_X,  -W/2 - 22, UI_Z]) rotate([90,0,0]) cylinder(d = 7.5, h = WALL, center = true, $fn = 32);
    arrow([KO_DISP_X, -W/2 + 2, UI_Z - 12], [KO_DISP_X, -W/2 - 14, UI_Z - 12]);
    arrow([KO_ENC_X,  -W/2 + 2, UI_Z - 12], [KO_ENC_X,  -W/2 - 14, UI_Z - 12]);
}
else if (STEP == "s3b") {             // USB-Fenster hinten ausbrechen (Blick auf die Rückwand)
    color(OLD) ibase_open();
    color(NEW) translate([0, W/2 + 22, 19]) rotate([90,0,0]) cube([14, 18, WALL], center = true);
    arrow([0, W/2 - 2, 19 - 14], [0, W/2 + 14, 19 - 14]);
}
else if (STEP == "s4") {              // Magnet von der Seite durch das Schienenfenster (Bodenplatte ausgeblendet)
    unit_c(false);
    color(NEW) translate(MAG_POS + [-30, 0, 0]) rotate([0, 90, 0]) magnet();
    arrow(MAG_POS + [-62, 0, 0], MAG_POS + [-36, 0, 0]);
}
else if (STEP == "s5") {              // Reed-Modul von der Seite in den Rahmen schieben (Bodenplatte ausgeblendet)
    unit_c(false);
    color(NEW) magnet_pl();
    translate([-36, 0, 0]) reed_in_place();
    arrow(REED_POS + [-70, 0, 4], REED_POS + [-46, 0, 4]);
}
else if (STEP == "s6") {              // Nano ins Shield, Shield hinten auf den Boden
    color(OLD) ibase_open();
    color(NEW) translate(SH_POS) { tape(40, 40); translate([0,0,30]) shield(); translate([0, 0, 70]) nano(); }
    arrow(SH_POS + [0, -30, 92], SH_POS + [0, -30, 50]);
    arrow(SH_POS + [-42, 0, 40], SH_POS + [-42, 0, 6]);
}
else if (STEP == "s7") {              // Uhr und Summer aufkleben
    color(OLD) ibase_open();
    translate(SH_POS) { shield(); translate([0,0,10]) nano(); }
    color(NEW) for (p = [RTC_POS, BZ_POS]) translate(p) tape(14, 10);
    translate(RTC_POS + [0,0,28]) rtc();  arrow(RTC_POS + [0,0,62], RTC_POS + [0,0,36]);
    translate(BZ_POS  + [0,0,28]) rotate([0,0,90]) buzz(); arrow(BZ_POS + [0,0,62], BZ_POS + [0,0,38]);
}
else if (STEP == "s8") {              // Display und Drehgeber von innen
    color(OLD) ibase_open();
    electronics(2);
    translate([0, 30, 0]) disp_in_place();
    arrow([KO_DISP_X, -W/2 + 75, UI_Z + 22], [KO_DISP_X, -W/2 + 45, UI_Z + 22]);
    translate([0, 30, 0]) translate(ENC_POS) rotate([90,0,0]) encoder();
    arrow([KO_ENC_X, -W/2 + 80, UI_Z + 22], [KO_ENC_X, -W/2 + 50, UI_Z + 22]);
}
else if (STEP == "s8b") {             // Mutter + Knopf von außen
    color(OLD) ibase_open();
    color(OLD) translate([KO_ENC_X, -W/2 + 0.5, UI_Z]) rotate([90,0,0]) cylinder(d = 6, h = 8, $fn = 20);
    color(NEW) translate([KO_ENC_X, -W/2 - 16, UI_Z]) rotate([90,0,0]) nut7();
    color(NEW) translate([KO_ENC_X, -W/2 - 40, UI_Z]) rotate([90,0,0]) knob();
    arrow([KO_ENC_X, -W/2 - 78, UI_Z], [KO_ENC_X, -W/2 - 58, UI_Z]);
}
else if (STEP == "s10") {             // Einheit wieder einsetzen, 4 Schrauben
    color(OLD) ibase_open(); electronics(4);
    color(NEW) translate([0, 0, 70]) { iunit(); magnet_pl(); reed_in_place(); }
    for (sx = [-1,1], sy = [-1,1]) {
        color(NEW) translate([sx*POST, sy*POST, H + 110]) screw(10);
        arrow([sx*POST, sy*POST, H + 160], [sx*POST, sy*POST, H + 128]);
    }
    arrow([-W/2 - 14, 0, H + 70], [-W/2 - 14, 0, H + 10], 3.2);
}
else if (STEP == "s12") {             // Test: Taste drücken
    color(OLD) ibase_open(); color(OLD) iunit(); knob_in_place();
    arrow([-mid(SL_X[0], SL_X[1]), -W/2 - 70, Z0 - 8], [-mid(SL_X[0], SL_X[1]), -W/2 - 22, Z0 - 8], 3.2);
}
else if (STEP == "s13") {             // Karussell + Deckel
    color(OLD) ibase_open(); color(OLD) iunit(); knob_in_place();
    color(NEW) translate([0, 0, H + GAP + 45]) icarousel();
    color(LID) translate([0, 0, H + 110]) ilid();
    arrow([W/2 + 18, 0, H + 150], [W/2 + 18, 0, H + 20], 3.2);
}
else if (STEP == "done") {
    color(OLD) ibase_open(); color(OLD) iunit();
    color(NEW) knob_in_place();
    color(OLD) translate([0, 0, H + GAP]) icarousel();
    color(LID, 0.4) translate([0, 0, H]) ilid();
    color(NEW) disp_in_place();
}
module magnet_pl() translate(MAG_POS + [-0.2, 0, 0]) rotate([0, 90, 0]) magnet();
