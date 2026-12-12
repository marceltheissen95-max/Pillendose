// Bilder für die Zusammenbau-Anleitungen der Pillendose M4s (schmal), Module wie anleitung-m4s.scad
//   openscad -D 'STEP="m1"' -o m1.png anleitung-m4s.scad
// "m1".."m9": rein mechanische Version, "e1".."e6": Ergänzung Steuerbox
include <pillendose-m4s.scad>
M4PART = "none";
STEP = "m9";

NEW  = [1.0, 0.45, 0.05];      // das Teil dieses Schritts
OLD  = [0.78, 0.78, 0.8];      // schon eingebaut
DARK = [0.35, 0.35, 0.38];

module mech(n, ex = 0) {      // Teile 1..n, Teil n hervorgehoben und um ex angehoben
    function c(i) = i == n ? NEW : OLD;
    function e(i) = i == n ? ex : 0;
    color(c(1)) sockel();
    if (n >= 2) color(c(2)) translate([0,0,Z0 + e(2)]) mirror([1,0,0]) plunger_r(0);
    if (n >= 3) color(c(3)) translate([0,0,Z0 + e(3)]) mirror([1,0,0]) translate([0,0,WH_Z]) wheel_r();
    if (n >= 4) color(c(4)) translate([0,0,Z0 + e(4)]) mirror([1,0,0]) slider_r();
    if (n >= 4) color(n == 4 ? [0.2, 0.45, 1.0] : DARK) translate([0,0,e(4)]) key_spring(0);   // Tastenfeder auf dem Dorn
    if (n >= 5) color(n == 5 ? NEW : [0.6,0.6,0.62]) translate([0,0,e(5)]) trog();
    if (n >= 6) color(c(6)) translate([0,0,e(6)]) napf();
    if (n >= 7) color(c(7)) translate([0,0,e(7)]) carousel4();
    if (n >= 8) color(n == 8 ? [0.55, 0.8, 1.0, 0.6] : [0.7, 0.85, 1.0, 0.45]) translate([0,0,e(8)]) lid4();
    if (n >= 9) color(c(9)) translate([0,0,e(9)]) cap4();
    if (n >= 10) color(c(10)) translate([0, -e(10), 0]) tray_inplace();
}

// --- Platzhalter für die Elektronik-Module (nur zur Orientierung, Maße ungefähr) ---
module pcb(s, col) color(col) cube(s);
module tcrt_mod() rotate(SENS_A) translate([SENS_R + TCRT_HD[0]/2 + 0.5 - TCRT_PCB[0], -TCRT_PCB[1]/2, BOX_Z0 + TCRT_FZ + TCRT_HD[2]]) {
    pcb(TCRT_PCB, [0.1, 0.3, 0.75]);
    translate([TCRT_PCB[0] - TCRT_HD[0] - 0.5, (TCRT_PCB[1] - TCRT_HD[1])/2, -TCRT_HD[2]]) color([0.1,0.1,0.1]) cube([TCRT_HD[0], TCRT_HD[1], TCRT_HD[2]]);
    translate([2, 3, TCRT_PCB[2]]) color("white") cube([7, 7, 5]);           // Poti
    translate([-8, 2, 0.5]) color("black") cube([8, 10, 2.5]);              // Stiftleiste
}
module ds_mod() translate([DS_C[0] - DS_PCB[0]/2 + 0.3, DS_C[1] - DS_PCB[1]/2 + 0.3, BOX_Z0 + BOX_W]) {
    translate([8, 3, 0]) color("silver") cylinder(d = 20, h = 4);
    translate([0, 0, 4]) pcb([DS_PCB[0] - 0.6, DS_PCB[1] - 0.6, 1.6], [0.1, 0.3, 0.75]);
    translate([10, 5, 5.6]) color("black") cube([10, 8, 2]);
}
module rp_mod() translate([-RP[0]/2, RP_Y, BOX_Z0 + CU - 1.0 - RP[1] - 0.5]) {
    pcb([RP[0], RP[2], RP[1]], [0.1, 0.15, 0.1]);
    translate([RP[0]/2 - 4.5, RP[2], RP[1] - 7.3]) color("silver") cube([9, 3.2, 7.8]);      // USB-C
    for (x = [0, RP[0] - 2.54]) translate([x, -2.5, 1]) color("black") cube([2.54, 2.5, RP[1] - 2]);
}
module tft_mod() translate([TFT_C[0], TFT_C[1], BOX_Z0 + CU - ENC_H]) {
    translate([-TFT_PCB[0]/2 + 0.2, -TFT_PCB[1]/2 + 0.2, -TFT_PCB[2]]) pcb([TFT_PCB[0] - 0.4, TFT_PCB[1] - 0.4, TFT_PCB[2]], [0.1, 0.3, 0.75]);
    translate([TFT_WIN_C[0] - 23, TFT_WIN_C[1] - 18, 0]) color([0.05,0.05,0.08]) cube([46, 36, 3.4]);
    translate([ENC_C[0], ENC_C[1], 0]) { color("silver") translate([-6, -6, 0]) cube([12, 12, ENC_H - 0.3]); color("silver") cylinder(d = 7, h = ENC_H + 5); color("black") translate([0,0,ENC_H + 1.6]) cylinder(d = 14, h = 12); }
    if (len(BTN_C) == 2) translate([BTN_C[0], BTN_C[1], 0]) color("black") cylinder(d = 5.5, h = ENC_H + 1.5);
}
module buz_mod() translate([BUZ_C[0], BUZ_C[1], BOX_Z0 + CU - 9.5]) color([0.08,0.08,0.08]) cylinder(d = 12, h = 9.5);

module elec(n, ex = 0) {
    if (n == 1) { color(DARK) box(); color(NEW) translate([0,0,ex]) tcrt_mod(); }
    if (n == 2) { color(DARK) box(); tcrt_mod(); translate([0,0,ex]) ds_mod(); translate([0,0,ex]) rp_mod(); }
    if (n == 3) translate([0,0,2*BOX_TOP]) rotate([180,0,0]) { color(DARK) boxcover(); translate([0,0,-ex]) tft_mod(); translate([0,0,-ex]) buz_mod(); }
    if (n == 4) { color(DARK) box(); tcrt_mod(); ds_mod(); rp_mod(); translate([0,0,ex]) { color([0.2,0.2,0.22]) boxcover(); tft_mod(); buz_mod(); } }
    if (n == 5) { mech(8); mech_rest(); color(NEW) translate([0,0,ex*2]) cap4(); }
    if (n == 6) { mech(8); mech_rest(); translate([0,0,ex]) { color(DARK) box(); color([0.2,0.2,0.22]) boxcover(); tft_mod(); } }
}
module mech_rest() color(OLD) tray_inplace();

if (STEP == "m1") mech(1);
if (STEP == "m2") mech(2, 10);
if (STEP == "m3") mech(3, 30);
if (STEP == "m4") mech(4, 25);
if (STEP == "m5") mech(5, 45);
if (STEP == "m6") mech(6, 50);
if (STEP == "m7") mech(7, 50);
if (STEP == "m8") mech(8, 35);
if (STEP == "m9") mech(9, 30);
if (STEP == "m10") mech(10, 35);
if (STEP == "m11") mech(11);
if (STEP == "e1") elec(1, 25);
if (STEP == "e2") elec(2, 25);
if (STEP == "e3") elec(3, 20);
if (STEP == "e4") elec(4, 30);
if (STEP == "e5") elec(5, 30);
if (STEP == "e6") elec(6, 40);
