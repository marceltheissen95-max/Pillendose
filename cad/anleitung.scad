// =====================================================================
//  Bilder für die Bauanleitung (Strichzeichnungs-Stil, nachbearbeitet)
//  openscad -D 'STEP="s1"' -o s1.png anleitung.scad
// =====================================================================
include <pillendose.scad>
PART = "none";            // Teileauswahl aus pillendose.scad abschalten
STEP = "s1";

RAW = "/tmp/raw/";   // vorab exportierte Teile (saubere Vorschau ohne CSG-Artefakte)
module ibase()     import(str(RAW, "base.stl"));
module ideck()     import(str(RAW, "deck.stl"));
module icarousel() import(str(RAW, "carousel.stl"));
module ilid()      import(str(RAW, "lid.stl"));

NEW  = [1.0, 0.45, 0.10];  // neu hinzukommendes Teil
OLD  = [0.86, 0.86, 0.86]; // bereits montiert
DARK = [0.12, 0.12, 0.13];
GRN  = [0.55, 0.75, 0.60];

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
    translate([0,0,l]) difference() { cylinder(d = 5.6, h = 2.6, $fn = 24);
        translate([-0.4, -3, 1.4]) cube([0.8, 6, 2]); }
}
module pcb(x, y) { color(GRN) translate([-x/2, -y/2, 0]) cube([x, y, 1.6]); }
module nano()   { color(DARK) translate([-9, -22.5, 0]) cube([18, 45, 1.6]);
                  color([0.8,0.8,0.8]) translate([-4.5, 22.5 - 7, 1.6]) cube([9, 8, 3.2]);
                  color([0.15,0.15,0.15]) translate([-4, -6, 1.6]) cube([8, 8, 1.2]); }
module shield() { pcb(57, 57);
                  color([0.15,0.15,0.15]) for (sx = [-1,1]) translate([sx*7.6 - 1.3, -19, 1.6]) cube([2.6, 38, 8.5]);
                  color([0.15,0.15,0.15]) for (sx = [-1,1]) translate([sx*20 - 3.8, -24, 1.6]) cube([7.6, 48, 2.5]); }
module oled()   { pcb(27, 27); color([0.1,0.1,0.15]) translate([-13, -8, 1.6]) cube([26, 15, 1.4]); }
module encoder(){ pcb(26, 19); color([0.75,0.75,0.75]) translate([-6, -6, 1.6]) cube([12, 12, 6]);
                  color([0.8,0.8,0.8]) translate([0,0,7.6]) cylinder(d = 7, h = 7, $fn = 24);
                  color([0.8,0.8,0.8]) translate([0,0,14.6]) cylinder(d = 6, h = 8, $fn = 24); }
module knob()   { color(DARK) difference() { cylinder(d = 16, h = 14, $fn = 40);
                  translate([0,0,-1]) cylinder(d = 6.2, h = 10, $fn = 20); } }
module rtc()    { pcb(38, 22); color([0.75,0.75,0.78]) translate([6, 0, 1.6]) cylinder(d = 20, h = 3.2, $fn = 40); }
module uln()    { pcb(35, 32); color([0.15,0.15,0.15]) translate([-10, -3, 1.6]) cube([20, 7, 4]);
                  color([1,1,1]) translate([-8, 9, 1.6]) cube([16, 6, 7]); }
module buzz()   { pcb(18, 15); color([0.15,0.15,0.15]) translate([2, 0, 1.6]) cylinder(d = 12, h = 8, $fn = 32); }
module ky003()  { pcb(18, 15); color([0.15,0.15,0.15]) translate([6, -2.4, 1.6]) cube([4, 4.8, 3.6]); }
module glass() { color([0.80, 0.90, 0.96]) difference() {
    cylinder(d1 = 34, d2 = 42, h = 58, $fn = 48);
    translate([0,0,4]) cylinder(d1 = 30, d2 = 39, h = 56, $fn = 48); } }
GLASS_POS = [0, (GL_OUT_Y[0] + GL_OUT_Y[1]) / 2, FLOOR];
module magnet() { color([0.55,0.58,0.62]) cylinder(d = 6, h = 2, $fn = 32); }
module motor()  { motor_dummy(); }
module tape(x, y) { color([1, 0.85, 0.2]) translate([-x/2, -y/2, 0]) cube([x, y, 1]); }

// Positionen im Gehäuse
SH_POS  = [0, W/2 - WALL - 30, FLOOR + 1];
RTC_POS = [-58, 40, FLOOR + 1];
ULN_POS = [ 56, 45, FLOOR + 1];
BZ_POS  = [ 75, 15, FLOOR + 1];

module electronics(n = 9) {
    if (n >= 1) translate(SH_POS) { shield(); translate([0, 0, 10]) nano(); }
    if (n >= 2) { translate(RTC_POS) rtc(); translate(ULN_POS) uln(); translate(BZ_POS) buzz(); }
    if (n >= 3) {
        translate([-UI_X, -W/2 + WALL + 0.2, UI_Z]) rotate([-90,0,0]) rotate([0,0,180]) oled();
        translate([ UI_X, -W/2 + WALL + 6.5, UI_Z]) rotate([90,0,0]) encoder();
        translate([ UI_X, -W/2 - 2, UI_Z]) rotate([90,0,0]) knob();
    }
}

if (STEP == "parts") {
    color(OLD) ibase();
    color(OLD) translate([265, 0, 0]) ideck();
    color(NEW) translate([520, 0, 0]) icarousel();
    color([0.75, 0.88, 0.95]) translate([0, 265, 0]) ilid();
}
else if (STEP == "s1") {               // Magnet ins Karussell
    color(OLD) rotate([180,0,0]) icarousel();
    color(NEW) translate([0, 21, 25]) magnet();
    arrow([0, 21, 60], [0, 21, 30]);
}
else if (STEP == "s2") {               // Hallsensor unter die Bodenplatte (Platte liegt kopfüber)
    color(OLD) rotate([180,0,0]) ideck();
    color(NEW) translate([0, 15, 0.1]) rotate([0,0,90]) ky003();
    arrow([0, 21, 45], [0, 21, 8]);
}
else if (STEP == "s3") {               // Motor + 2 Schrauben (Platte kopfüber)
    color(OLD) rotate([180,0,0]) ideck();
    color(OLD) translate([0, 15, 0.1]) rotate([0,0,90]) ky003();
    translate([0, 0, 45]) rotate([180,0,0]) translate([0, 0, 0]) color(NEW) {
        translate([0, MOT_OFF, -19]) cylinder(d = 28, h = 19);
        for (sx = [-1,1]) translate([sx*MOT_HOLE_DX, MOT_OFF, -1]) cylinder(d = 7, h = 1);
        cylinder(d = 5, h = 10);
        translate([-8, MOT_OFF + 14, -17]) cube([16, 6, 15]);
    }
    arrow([0, -MOT_OFF - 26, 100], [0, -MOT_OFF - 26, 50]);
    for (sx = [-1,1]) {
        color(NEW) translate([sx*MOT_HOLE_DX, -MOT_OFF, 75]) screw(6);
        arrow([sx*MOT_HOLE_DX, -MOT_OFF, 112], [sx*MOT_HOLE_DX, -MOT_OFF, 85]);
    }
}
else if (STEP == "s4") {               // Nano ins Shield, Shield ins Gehäuse
    color(OLD) ibase();
    color(NEW) translate(SH_POS) { tape(40, 40); translate([0,0,30]) shield(); translate([0, 0, 70]) nano(); }
    arrow(SH_POS + [0, 0, 62], SH_POS + [0, 0, 44]);
    arrow(SH_POS + [-40, 0, 30], SH_POS + [-40, 0, 6]);
}
else if (STEP == "s5") {               // weitere Module einkleben
    color(OLD) ibase();
    translate(SH_POS) { shield(); translate([0,0,10]) nano(); }
    color(NEW) for (p = [RTC_POS, ULN_POS, BZ_POS]) translate(p) tape(14, 10);
    translate(RTC_POS + [0,0,28]) rtc();  arrow(RTC_POS + [0,0,58], RTC_POS + [0,0,34]);
    translate(ULN_POS + [0,0,28]) uln();  arrow(ULN_POS + [0,0,58], ULN_POS + [0,0,34]);
    translate(BZ_POS  + [0,0,28]) buzz(); arrow(BZ_POS  + [0,0,58], BZ_POS  + [0,0,34]);
}
else if (STEP == "s6") {               // Display + Drehgeber von innen, Knopf von außen
    color(OLD) ibase();
    electronics(2);
    translate([-UI_X, -W/2 + WALL + 25, UI_Z]) rotate([-90,0,0]) rotate([0,0,180]) oled();
    arrow([-UI_X, -W/2 + 60, UI_Z], [-UI_X, -W/2 + 32, UI_Z]);
    translate([ UI_X, -W/2 + WALL + 30, UI_Z]) rotate([90,0,0]) encoder();
    arrow([ UI_X, -W/2 + 70, UI_Z], [ UI_X, -W/2 + 40, UI_Z]);
}
else if (STEP == "s6b") {              // Knopf aufstecken (Ansicht von vorn)
    color(OLD) ibase();
    color(NEW) translate([ UI_X, -W/2 - 40, UI_Z]) rotate([90,0,0]) knob();
    arrow([UI_X, -W/2 - 75, UI_Z], [UI_X, -W/2 - 58, UI_Z]);
    color(OLD) translate([ UI_X, -W/2 - 2, UI_Z]) rotate([90,0,0]) cylinder(d = 6, h = 6, $fn = 20);
}
else if (STEP == "s9") {               // Bodenplatte aufsetzen, 4 Schrauben
    color(OLD) ibase(); electronics(3);
    color(NEW) translate([0, 0, H - DECK_T + 55]) { ideck(); motor_dummy(); }
    post = W/2 - CR + 7;
    for (sx = [-1,1], sy = [-1,1]) {
        color(NEW) translate([sx*post, sy*post, H + 85]) screw(10);
        arrow([sx*post, sy*post, H + 125], [sx*post, sy*post, H + 100]);
    }
    arrow([0, -60, H + 40], [0, -60, H + 8]);
}
else if (STEP == "s10") {              // Karussell aufstecken
    color(OLD) ibase(); color(OLD) translate([0, 0, H - DECK_T]) ideck();
    color(NEW) translate([0, 0, H + GAP + 60]) icarousel();
    arrow([0, -R_OUT - 20, H + 110], [0, -R_OUT - 20, H + 20]);
}
else if (STEP == "s12") {              // Deckel aufsetzen
    color(OLD) ibase(); color(OLD) translate([0, 0, H - DECK_T]) ideck();
    color(OLD) translate([0, 0, H + GAP]) icarousel();
    color([0.75, 0.88, 0.95]) translate([0, 0, H + 70]) ilid();
    arrow([W/2 + 15, 0, H + 130], [W/2 + 15, 0, H + 40], 3.2);
}
else if (STEP == "s13") {              // Glas in die Nische stellen
    color(OLD) ibase(); color(OLD) translate([0, 0, H - DECK_T]) ideck();
    color(OLD) translate([0, 0, H + GAP]) icarousel();
    color([0.75, 0.88, 0.95]) translate([0, 0, H]) ilid();
    color(DARK) translate([ UI_X, -W/2 - 2, UI_Z]) rotate([90,0,0]) knob();
    translate(GLASS_POS + [0, -70, 14]) color(NEW) glass();
    arrow(GLASS_POS + [0, -95, 30], GLASS_POS + [0, -45, 30], 3.2);
}
else if (STEP == "done") {
    translate(GLASS_POS) glass();
    color(OLD) ibase(); color(OLD) translate([0, 0, H - DECK_T]) ideck();
    color(NEW) translate([0, 0, H + GAP]) icarousel();
    color([0.75, 0.88, 0.95], 0.4) translate([0, 0, H]) ilid();
    color(DARK) translate([ UI_X, -W/2 - 2, UI_Z]) rotate([90,0,0]) knob();
}
