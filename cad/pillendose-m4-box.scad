// =====================================================================
//  Pillendose M4 – Napf + Steuerbox (wird von pillendose-m4.scad eingebunden)
//
//  Die Mitte des Fächerrings ist leer (Ø 113 mm, ca. 25 mm tief). Dort sitzt die Steuerbox,
//  versenkt im Deckel, Oberseite bündig mit dem Deckel:
//   * Napf: dreht mit dem Fächerring. Nabe auf der Welle, 5 Mitnehmer oben (greifen in den
//     Kragen des Fächerrings), unter dem Boxboden ein Kranz mit 29 Schlitzen für den IR-Sensor.
//   * Box: steht still (Kerbe im Deckel), hängt mit einem 45°-Kragen in der Senkung des Deckels
//     und rastet unten mit 3 Nasen ein (nur bei abgenommenem Deckel von unten lösbar).
//     Innen: RP2040-Zero (USB-C oben), DS3231, IR-Sensor TCRT5000 (schaut durch den Boden auf den
//     Schlitzkranz: ein Impuls pro Fach), Summer unter der Bedienplatte.
//   * Bedienplatte: 2,0"-TFT-Modul mit EC11-Drehknopf, klickt in die Box.
//
//  Die Maße des TFT-Moduls (TFT_*) sind geschätzt: vor dem Druck am eigenen Modul nachmessen.
// =====================================================================

/* [Napf] */
NAPF_BORE = SH_TOP - (HUB_Z - Z0);                    // Bohrung endet auf dem Wellenende: Napf sitzt auf der Welle
HUB_TOP4 = HUB_Z + NAPF_BORE + 1.6;   // Nabe oben geschlossen
BOWL_I   = 56.6;              // Innenfläche Napfwand
BOWL_O   = 57.8;              // Außenfläche Napfwand (Trog-Schürze innen: R_IN4 - 3,2 = 58,8)
DRV_A    = [for (k = [0:4]) FRONT + k*5*SECT];   // Mitnehmer auf ganzen Fach-Teilungen
DRV_W    = 8;
/* [Steuerbox] */
BOX_R    = BOWL_I - 1.0;      // Außenradius Box (1 mm Luft zum Napf)
BOX_W    = 1.6;
BOX_Z0   = HUB_TOP4 + 1.0;    // Unterkante Box
BOX_TOP  = Z_WALL + LID_T;    // bündig mit dem Deckel
BH       = BOX_TOP - BOX_Z0;  // Höhe der Box
LID_IR   = BOX_R + 0.3;       // Deckelöffnung unten (oben + LID_T, 45°)
BOX_KEY_A = 90;               // Verdrehsicherung hinten
BOX_SN   = [30, 150, 270];    // Rastnasen Box -> Deckel
COV_T    = 1.6;               // Bedienplatte
CU       = BH - COV_T;        // Unterseite Bedienplatte (lokal, z = 0 Boxboden unten)
COV_HK   = [0, 120, 240];     // Rasthaken Bedienplatte -> Box
HK_L     = 9;                 // Hakenlänge (Simulation 11.12.: 6 mm/0,7 mm Nase = 3,5 % Dehnung, jetzt ca. 1,1 %)
HK_N     = 0.5;               // Nasenüberstand über die Boxwand
/* [IR-Sensor] */
SENS_A   = 180;               // Lage des Sensors (links)
SENS_R   = 49;                // Radius der Sensormitte
FLG_Z    = BOX_Z0 - 1.0;      // Oberkante Schlitzkranz
FLG_R0   = 43;                // Innenradius Schlitzkranz
TCRT_PCB = [32, 14, 1.6];     // TCRT5000-Modul (Platine)
TCRT_HD  = [5.8, 10.2, 7.0];  // Sensorkopf: radial, tangential, Länge
TCRT_FZ  = 0.6;               // Kopf-Stirnfläche über Boxunterkante
/* [Bedienteil 2,0"-TFT + EC11 (geschätzt, nachmessen!)] */
TFT_PCB  = [60.4, 40.4, 1.6]; // Platine + Spiel
TFT_C    = [0, -4];           // Lage der Platinenmitte in der Box
TFT_WIN  = [43, 33];          // Sichtfenster (aktive Fläche 2,0" quer: 40,8 x 30,6)
TFT_WIN_C = [-7, 0];          // Fenstermitte relativ zur Platinenmitte
ENC_C    = [21, 7];           // Drehgeber relativ zur Platinenmitte
ENC_H    = 7.0;               // Drehgeber-Gehäuse: Platinenoberseite bis Bedienplatte
BTN_C    = [21, -12];         // Taster auf dem Modul (leer lassen, wenn keiner da ist)
/* [Weitere Module] */
RP       = [18, 23.5, 1.0];   // RP2040-Zero: Breite, Länge, Dicke (steht, USB-C oben)
RP_Y     = 39;                // Vorderseite der Platine (Stifte zeigen nach vorne)
DS_PCB   = [38.6, 22.6];      // DS3231-Modul (liegt flach, Batterie unten)
DS_C     = [-12, -32];
BUZ_C    = [0, -38];          // aktiver Summer Ø 12 unter der Bedienplatte
BUZ_D    = 12.3;

module tang_box(a, r, w, z, h, dr) rotate(a) translate([r, -w/2, z]) cube([dr, w, h]);

// ---------------------------------------------------------------------
//  NAPF  (Druck: aufrecht, Boden auf dem Bett, ohne Stützen)
// ---------------------------------------------------------------------
module napf() {
    d = BOWL_I - FLG_R0;
    difference() {
        union() {
            translate([0,0,HUB_Z]) cylinder(d = 24, h = HUB_TOP4 - HUB_Z);
            translate([0,0,HUB_Z]) difference() {
                cylinder(r = BOWL_O, h = 1.6, $fn = 256);
                for (k = [0:4]) rotate(KEY_A + 36 + k*72) translate([0,0,-1]) wedge(16, BOWL_I - 4, -26, 26, 4);
            }
            translate([0,0,HUB_Z]) annulus(BOWL_I - EPS, BOWL_O, Z_TOP - 1.6 - HUB_Z);
            // Schlitzkranz: Ring oben + 45°-Schale darunter (stützenfrei)
            rotate_extrude($fn = 256) {
                translate([FLG_R0, FLG_Z - 1.6]) square([BOWL_I - FLG_R0 + EPS, 1.6]);
                polygon([[FLG_R0, FLG_Z - 1.6 + EPS], [BOWL_I + EPS, FLG_Z - 1.6 - d], [BOWL_I + EPS, FLG_Z - 1.6 - d + 1.7], [FLG_R0 + 1.7, FLG_Z - 1.6 + EPS]]);
            }
            // Mitnehmer oben
            for (a = DRV_A) tang_box(a, BOWL_I, DRV_W, Z_TOP - 1.6 - EPS, 1.2 + EPS, BOWL_O - BOWL_I);
        }
        // Bohrung für die Welle mit Nut
        translate([0,0,HUB_Z - EPS]) cylinder(d = SH_D + 2*FIT, h = NAPF_BORE);
        translate([0,0,HUB_Z - EPS]) rotate(KEY_A) translate([0, -KEY_W/2 - FIT, 0]) cube([KEY_R + FIT, KEY_W + 2*FIT, NAPF_BORE]);
        translate([0,0,HUB_Z - EPS]) cylinder(d1 = SH_D + 2, d2 = SH_D + 2*FIT, h = 1);
        // 29 Schlitze: in Ruhestellung steht ein Schlitz unter dem Sensor
        for (k = [0:N-1]) translate([0,0,FLG_Z - d - 5]) linear_extrude(d + 6)
            sector2d(SENS_R + 4, SENS_A + k*SECT - SECT/4, SENS_A + k*SECT + SECT/4, SENS_R - 4);
    }
}

// ---------------------------------------------------------------------
//  STEUERBOX  (Druck: Boden auf dem Bett, ohne Stützen)
// ---------------------------------------------------------------------
module box() translate([0,0,BOX_Z0]) {
    zw = Z_WALL - BOX_Z0;   // Unterseite Deckel, lokal
    difference() {
        union() {
            cylinder(r = BOX_R, h = BH, $fn = 256);
            // Kragen (45°), liegt in der Senkung des Deckels
            rotate_extrude($fn = 256) polygon([[BOX_R - 1, zw - 0.25], [BOX_R, zw - 0.25], [LID_IR + LID_T - 0.05, BH], [BOX_R - 1, BH]]);
            // Verdrehsicherung
            tang_box(BOX_KEY_A, BOX_R - 1, 4, zw + 0.1, BH - zw - 0.1, LID_IR + LID_T + 0.8 - BOX_R + 1);
            // Rastnasen (oben flach, unten Einführschräge)
            for (a = BOX_SN) rotate(a) translate([0, 0, zw - 0.7]) rotate([90,0,0])
                linear_extrude(9, center = true) polygon([[BOX_R - EPS, -2.2], [BOX_R + 0.9, -0.5], [BOX_R + 0.9, 0], [BOX_R - EPS, 0]]);
        }
        translate([0,0,BOX_W]) cylinder(r = BOX_R - BOX_W, h = BH, $fn = 256);
        // Rastzungen freischneiden
        for (a = BOX_SN) rotate(a) {
            for (s = [-1, 1]) translate([BOX_R - 3, s*6 - 0.5, zw - 12]) cube([5, 1, 11.8]);
            translate([BOX_R - 3, -6, zw - 0.7]) cube([5, 12, 0.45]);
        }
        // Fenster für die Rasthaken der Bedienplatte
        for (a = COV_HK) tang_box(a, BOX_R - BOX_W - 1, 9, CU - HK_L - 0.3, 1.9, BOX_W + 2);
        // Fenster im Boden, wo keine Module sitzen (Stege 4 mm)
        for (w = [[-62, 62], [100, 168]]) translate([0,0,-1]) linear_extrude(BOX_W + 2) offset(r = 3) offset(delta = -5)
            sector2d(BOX_R - BOX_W - 1, w[0], w[1], 12);
        // Sensorkopf durch den Boden
        rotate(SENS_A) translate([SENS_R - (TCRT_HD[0] + 0.6)/2, -(TCRT_HD[1] + 0.6)/2, -1]) cube([TCRT_HD[0] + 0.6, TCRT_HD[1] + 0.6, 5]);
    }
    // Auflage für die Bedienplatte (45° darunter), an den Haken unterbrochen
    difference() {
        rotate_extrude($fn = 256) polygon([[BOX_R - BOX_W + EPS, CU - 1.6], [BOX_R - BOX_W + EPS, CU], [BOX_R - BOX_W - 1.4, CU]]);
        for (a = COV_HK) tang_box(a, BOX_R - 10, 12, CU - 3, 4, 12);
    }
    // RP2040-Zero: Fuß mit Schlitz (vorne nur in der Mitte, die Stiftleisten bleiben frei)
    rpb = CU - 1.0 - RP[1] - 0.5;   // Unterkante Platine
    translate([-RP[0]/2 - 1.5, RP_Y + RP[2] + 0.3, BOX_W - EPS]) cube([RP[0] + 3, 1.6, rpb - BOX_W + 3]);
    translate([-5, RP_Y - 1.6 - 0.15, BOX_W - EPS]) cube([10, 1.6, rpb - BOX_W + 3]);
    translate([-RP[0]/2 - 1.5, RP_Y - 1.6 - 0.15, BOX_W - EPS]) cube([RP[0] + 3, RP[2] + 3.6 + 0.3, rpb - BOX_W]);
    for (s = [-1, 1]) translate([s*(RP[0]/2 + 0.3) + (s > 0 ? 0 : -1.6), RP_Y - 1.5, BOX_W - EPS]) cube([1.6, RP[2] + 3.2, rpb - BOX_W + 6]);
    // DS3231: Rahmen
    translate([DS_C[0], DS_C[1], BOX_W - EPS]) linear_extrude(3) difference() {
        square([DS_PCB[0] + 2.4, DS_PCB[1] + 2.4], center = true);
        square(DS_PCB, center = true);
        translate([DS_PCB[0]/2 - 1, 0]) square([6, 12], center = true);   // Stiftleiste
    }
    // TCRT5000: Köcher um den Kopf, Stütze am anderen Ende, Rastleisten
    hz = TCRT_FZ + TCRT_HD[2];   // Unterseite Platine
    rotate(SENS_A) {
        translate([SENS_R, 0, BOX_W - EPS]) linear_extrude(hz - 0.05 - BOX_W) difference() {
            square([TCRT_HD[0] + 0.6 + 2.4, TCRT_HD[1] + 0.6 + 2.4], center = true);
            square([TCRT_HD[0] + 0.6, TCRT_HD[1] + 0.6], center = true);
        }
        x1 = SENS_R + TCRT_HD[0]/2 + 0.5 - TCRT_PCB[0];   // inneres Plattenende
        translate([x1 + 0.5, -3, BOX_W - EPS]) cube([2, 6, hz - 0.05 - BOX_W]);
        for (s = [-1, 1]) mirror([0, s < 0 ? 1 : 0, 0]) translate([x1 + 6, TCRT_PCB[1]/2 + 0.2, BOX_W - EPS]) {
            cube([12, 1.4, hz + TCRT_PCB[2] + 1.6 - BOX_W]);
            translate([0, 0, hz + TCRT_PCB[2] + 0.1 - BOX_W]) rotate([0, 90, 0]) linear_extrude(12)
                polygon([[0, EPS], [-1.4, EPS], [-1.4, -0.7], [-0.2, -0.7]]);
        }
    }
}

// ---------------------------------------------------------------------
//  BEDIENPLATTE  (Druck: Oberseite auf dem Bett)
// ---------------------------------------------------------------------
module boxcover() translate([0,0,BOX_Z0]) {
    bt = CU - ENC_H;                 // Oberseite TFT-Platine
    rx = TFT_PCB[0]/2;
    difference() {
        union() {
            translate([0,0,CU]) cylinder(r = BOX_R - BOX_W - 0.25, h = COV_T, $fn = 256);
            // Rasthaken
            for (a = COV_HK) rotate(a) {
                translate([BOX_R - BOX_W - 0.25 - 1.2, -4, CU - HK_L + EPS]) cube([1.2, 8, HK_L]);
                translate([0, 0, CU - HK_L]) rotate([90,0,0]) linear_extrude(8, center = true)
                    polygon([[BOX_R - BOX_W - 0.25 - EPS, 0], [BOX_R - BOX_W + HK_N, 1.0], [BOX_R - BOX_W + HK_N, 1.5], [BOX_R - BOX_W - 0.25 - EPS, 1.5]]);
            }
            // Halteleisten für die TFT-Platine (links/rechts, Nase hält sie von unten)
            for (s = [-1, 1]) translate([TFT_C[0], TFT_C[1], 0]) mirror([s < 0 ? 1 : 0, 0, 0]) {
                translate([rx + 0.15, -9, bt - TFT_PCB[2] - 2.2]) cube([1.4, 18, CU - bt + TFT_PCB[2] + 2.2 + EPS]);
                translate([rx - 0.8, -9, bt]) cube([0.95 + EPS, 18, CU - bt + EPS]);   // Anschlag oben
                translate([rx + 0.15 + EPS, 9, bt - TFT_PCB[2] - 0.1]) rotate([90,0,0]) linear_extrude(18)
                    polygon([[0, 0], [-0.7, 0], [-0.7, -0.3], [0, -1.6]]);
            }
            // Ring für den Summer
            translate([BUZ_C[0], BUZ_C[1], CU - 5]) annulus(BUZ_D/2, BUZ_D/2 + 1.2, 5 + EPS);
        }
        // Sichtfenster mit Fase
        translate([TFT_C[0] + TFT_WIN_C[0], TFT_C[1] + TFT_WIN_C[1], CU - 0.01])
            hull() { linear_extrude(0.01) square(TFT_WIN, center = true);
                     translate([0,0,COV_T + 0.02]) linear_extrude(0.01) square([TFT_WIN[0] + 2*COV_T, TFT_WIN[1] + 2*COV_T], center = true); }
        // Drehgeber, Taster
        translate([TFT_C[0] + ENC_C[0], TFT_C[1] + ENC_C[1], CU - 1]) cylinder(d = 7.6, h = 5, $fn = 40);
        if (len(BTN_C) == 2) translate([TFT_C[0] + BTN_C[0], TFT_C[1] + BTN_C[1], CU - 1]) cylinder(d = 6, h = 5, $fn = 32);
        // USB-C des RP2040-Zero (Stecker von oben)
        translate([0, RP_Y + RP[2] + 1.6, CU - 1]) linear_extrude(5) offset(r = 1.5) square([13 - 3, 7.5 - 3], center = true);
        // Schalllöcher
        for (p = [[0,0], [3.5,0], [-3.5,0], [0,3.5], [0,-3.5]]) translate([BUZ_C[0] + p[0], BUZ_C[1] + p[1], CU - 1]) cylinder(d = 1.8, h = 5, $fn = 16);
        // Pfeil "vorne" und Fingerkerbe zum Herausheben
        translate([0, -BOX_R + 8, BH - 0.6]) linear_extrude(1) polygon([[-3,0],[3,0],[0,-3]]);
    }
}

// ---------------------------------------------------------------------
//  BLINDKAPPE für die rein mechanische Version (statt Steuerbox)
//  gleicher Kragen und gleiche Rastnasen wie die Box, nur 14 mm tief. Druck: Oberseite auf dem Bett.
// ---------------------------------------------------------------------
CAP_D = 14;
module cap4() {
    zw = Z_WALL;
    difference() {
        union() {
            translate([0,0,BOX_TOP - CAP_D]) cylinder(r = BOX_R, h = CAP_D, $fn = 256);
            rotate_extrude($fn = 256) polygon([[BOX_R - 1, zw - 0.25], [BOX_R, zw - 0.25], [LID_IR + LID_T - 0.05, BOX_TOP], [BOX_R - 1, BOX_TOP]]);
            tang_box(BOX_KEY_A, BOX_R - 1, 4, zw + 0.1, BOX_TOP - zw - 0.1, LID_IR + LID_T + 0.8 - BOX_R + 1);
            for (a = BOX_SN) rotate(a) translate([0, 0, zw - 0.7]) rotate([90,0,0])
                linear_extrude(9, center = true) polygon([[BOX_R - EPS, -2.2], [BOX_R + 0.9, -0.5], [BOX_R + 0.9, 0], [BOX_R - EPS, 0]]);
        }
        translate([0,0,BOX_TOP - CAP_D - 1]) cylinder(r = BOX_R - 1.2, h = CAP_D + 1 - 1.6, $fn = 256);
        for (a = BOX_SN) rotate(a) {
            for (s = [-1, 1]) translate([BOX_R - 3, s*6 - 0.5, zw - 12]) cube([5, 1, 11.8]);
            translate([BOX_R - 3, -6, zw - 0.7]) cube([5, 12, 0.45]);
        }
        // Pfeil "vorne"
        translate([0, -BOX_R + 10, BOX_TOP - 0.6]) linear_extrude(1) polygon([[-5,0],[5,0],[0,-5]]);
    }
}
