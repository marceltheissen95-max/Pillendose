// Bilder für die Bauanleitung der Pillendose E1:  openscad -D 'STEP=3' -o s3.png anleitung-e1.scad
include <pillendose-e1.scad>
E1PART = "none";
STEP = 11;
NEW  = [1.0, 0.45, 0.05];
OLD  = [0.78, 0.78, 0.8];
DARK = [0.35, 0.35, 0.38];
module T(n, ex) { translate([0,0, n == STEP ? ex : 0]) if (n <= STEP) color(n == STEP ? NEW : OLD) children(); }
module tcrt_mod() rotate(SENS_A) translate([SENS_R + TCRT_HD[0]/2 + 0.5 - TCRT_PCB[0], -TCRT_PCB[1]/2, BOX_Z0 + TCRT_FZ + TCRT_HD[2]]) {
    color([0.1, 0.3, 0.75]) cube(TCRT_PCB);
    translate([TCRT_PCB[0] - TCRT_HD[0] - 0.5, (TCRT_PCB[1] - TCRT_HD[1])/2, -TCRT_HD[2]]) color([0.1,0.1,0.1]) cube([TCRT_HD[0], TCRT_HD[1], TCRT_HD[2]]);
    translate([2, 3, TCRT_PCB[2]]) color("white") cube([7, 7, 5]);
}
module ds_mod() translate([DS_C[0] - DS_PCB[0]/2 + 0.3, DS_C[1] - DS_PCB[1]/2 + 0.3, BOX_Z0 + BOX_W]) {
    translate([19, 11, 0]) color("silver") cylinder(d = 20, h = 4);
    translate([0, 0, 4]) color([0.1, 0.3, 0.75]) cube([DS_PCB[0] - 0.6, DS_PCB[1] - 0.6, 1.6]);
}
module tft_mod() translate([TFT_C[0], TFT_C[1], BOX_Z0 + CU - ENC_H]) {
    translate([-TFT_PCB[0]/2 + 0.2, -TFT_PCB[1]/2 + 0.2, -TFT_PCB[2]]) color([0.1, 0.3, 0.75]) cube([TFT_PCB[0] - 0.4, TFT_PCB[1] - 0.4, TFT_PCB[2]]);
    translate([TFT_WIN_C[0] - 23, TFT_WIN_C[1] - 18, 0]) color([0.05,0.05,0.08]) cube([46, 36, 6.8]);
    translate([TFT_WIN_C[0] - 20.4, TFT_WIN_C[1] - 15.3, 6.8]) color([0.1,0.25,0.4]) cube([40.8, 30.6, 0.1]);
    translate([ENC_C[0], ENC_C[1], 0]) { color("silver") cylinder(d = 7, h = ENC_H + 5); color([0.15,0.15,0.15]) translate([0,0,ENC_H + 2.2]) cylinder(d = 14, h = 12); }
}
module buz_mod() translate([BUZ_C[0], BUZ_C[1], BOX_Z0 + CU - 9.5]) color([0.08,0.08,0.08]) cylinder(d = 12, h = 9.5);
module deckel_oben() { color([0.2,0.2,0.22]) boxcover_e(); tft_mod(); buz_mod(); }
if (STEP == 7) { color(OLD) box_e(); translate([0,0,22]) { tcrt_mod(); ds_mod(); rp_e(); } }
else if (STEP == 8) translate([0,0,2*BOX_TOP]) rotate([180,0,0]) { color(DARK) boxcover_e(); translate([0,0,-22]) { tft_mod(); buz_mod(); } }
else {
    color(STEP == 1 ? DARK : OLD) sockel_e();
    translate([0,0,STEP == 1 ? 30 : 0]) motor();
    if (STEP >= 2) { T(2, 14) ritzel(); translate([0,0,STEP == 2 ? 14 : 0]) treiber(); }
    if (STEP >= 3) { T(3, 30) turm(); cable(); }
    T(4, 45) trog();
    T(5, 60) napf_e();
    T(6, 50) carousel4();
    if (STEP >= 9) translate([0,0,STEP == 9 ? 45 : 0]) { color(STEP == 9 ? NEW : DARK) box_e(); deckel_oben(); }
    if (STEP >= 10) color(STEP == 10 ? [0.4, 0.75, 1.0, 0.6] : [0.7, 0.85, 1.0, 0.3]) translate([0,0,STEP == 10 ? 40 : 0]) lid4();
    if (STEP >= 11) color(NEW) tray_inplace();
}
