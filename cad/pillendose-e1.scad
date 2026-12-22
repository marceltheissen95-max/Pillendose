// =====================================================================
//  Pillendose E1  –  vollelektrische Version mit Motor (Basis: M4s, 21.12.2026)
//
//  Taste, Schaltrad, Rastbolzen und beide Federn entfallen. Ein Schrittmotor 28BYJ-48 steht im
//  Sockel und dreht den Napf (und damit den Fächerring) über einen innenverzahnten Zahnkranz.
//
//   * Übersetzung 72:12 = 6:1. Der Napf hat keinen Boden und keine Nabe mehr: Er läuft als Ring
//     auf der Laufbahn des Sockels (R 55-56,7) und wird innen von Führungsbögen zentriert.
//   * Dadurch steht die Mitte still: Ein Turm (4 Beine, klickt in den Sockelboden) trägt die Steuerbox.
//     Der Deckel ist nur noch ein Ring um die Box. Beim Befüllen bleiben Box, Motor und Position stehen.
//   * USB-C-Kabel bleibt fest eingebaut: steckt von unten im RP2040-Zero, läuft durch den Turm und
//     hinten aus dem Sockel (Zugentlastung mit 3 Zapfen).
//   * Schlitzkranz: Der Schlitz des Blindfachs fehlt. Der lange Steg ist die Nullmarke.
//   * Unverändert von der M4s: Fächerring, Deckel, Ausgabeschale (gleiche STL). Trog mit höherem Fenster.
//
//  Teile (E1PART): "sockel", "turm", "napf", "ritzel", "box", "boxcover"  (neu)
//                  "trog" (Fenster 40 statt 24 mm hoch), "carousel", "lid", "tray"  (wie M4s)
//  Ansichten:      "assembly", "exploded", "section", "drive"
//  Export:  openscad -D 'E1PART="napf"' -o napf.stl pillendose-e1.scad
// =====================================================================
include <pillendose-m4s.scad>
M4PART = "none";
E1PART = "assembly";

/* [Auswurffenster] */
WIN_H   = 40;         // vorher 24: lange Kapseln verkeilten sich zwischen Innenring und Fenstersturz (cad/sim/e1_massentest.py)

/* [Motor 28BYJ-48] */
MOT_A   = 0;          // Lage des Motors (rechts)
MOT_D   = 28;         // Gehäuse
MOT_H   = 19;         // Gehäusehöhe bis zur Anschraubfläche
MOT_OFF = 8;          // Welle außermittig
MOT_E   = 17.5;       // halber Lochabstand der Ohren (35 mm)
MOT_EW  = 42;         // Gesamtbreite über die Ohren
MOT_ET  = 0.8;        // Blechdicke der Ohren
MOT_SD  = 5;          // Welle Ø 5, abgeflacht auf 3 mm (obere 6 mm)
MOT_SF  = 3;
MOT_SL  = 10;         // Wellenlänge über der Anschraubfläche

/* [Zahnkranz] */
G_M  = 1.5;           // Modul
G_ZR = 72;            // Zähne Napf (innen)
G_ZP = 12;            // Zähne Ritzel
G_X  = 0.3;           // Profilverschiebung (beide gleich, Achsabstand bleibt (72-12)/2*1,5 = 45)
G_BL = 0.14;          // Flankenspiel je Flanke [mm] (Druckzugabe)
G_AX = G_M*(G_ZR - G_ZP)/2;                   // Achsabstand = Radius der Motorwelle
G_RT = G_M*G_ZR/2 - G_M + G_X*G_M;            // Kopfkreis innen (52,95)
G_RR = 56.2;                                  // Fußkreis innen (Napfwand außen 57,8)
P_RT = 10.75;                                 // Kopfkreis Ritzel (leicht gekürzt)
P_RR = G_M*G_ZP/2 - G_M*(1.25 - G_X);         // Fußkreis Ritzel

/* [Höhen] */
M_TOP  = PL_T + MOT_H;       // Anschraubfläche Motor = Laufbahn (z = 22)
NB     = M_TOP + 0.05;       // Unterkante Napf
RG_H   = 9.5;                // Höhe Zahnkranz
RG_T   = NB + RG_H;          // darüber glattes Führungsband
BAND_H = 3.5;
CONE_E = 0.95;               // Schale unter dem Schlitzkranz: 2 Druckbahnen (vorher 1,7: -25 min Druckzeit, trägt nur den Kranz)
PIN_Z  = M_TOP + 1.8;        // Unterkante Ritzel (über dem Wellenbund des Motors)
PIN_H  = 7;

/* [Turm] */
TW_R  = 32;                  // außen
TW_T  = 1.72;                // 4 Druckbahnen
LEG_A = [62, 118, 242, 298]; // Beine
LEG_W = 10;
HK_A  = [45, 135, 300];      // Rasthaken in den Boxboden (unsymmetrisch: Box passt nur in einer Lage)

/* [Kabel] */
CAB_A = 78;                  // Kabelausgang hinten
CAB_D = 5;                   // Schlitzbreite

/* [Box: steht auf dem Turm, berührt den Deckel nicht] */
BOX_R  = 55.2;
LID_IR = 55.9;               // Deckelöffnung wie M4s
RP_Y   = 24;                 // Vorderseite RP2040-Zero (USB-Seite vorne, USB-C nach UNTEN, Stifte nach hinten)
RPB    = 0.8;                // Unterkante Platine über Boxunterseite; Buchse endet bündig unten

// ---------------------------------------------------------------------
//  Verzahnung (Evolvente, 20°)
// ---------------------------------------------------------------------
function inv(a) = tan(a)*180/PI - a;                                  // in Grad
// halber Öffnungswinkel eines Zahns (bzw. einer Lücke innen) am Radius r
function tooth_a(z, r, e) = let(rb = G_M*z/2*cos(20))
    (90 + 2*G_X*tan(20)*180/PI)/z + inv(20) - inv(acos(min(1, rb/max(r, rb)))) + e/r*180/PI;
module tooth2d(z, r0, r1, e) polygon(concat(
    [for (i = [0:10]) let(r = r0 + (r1 - r0)*i/10, a =  tooth_a(z, r, e)) r*[cos(a), sin(a)]],
    [for (i = [10:-1:0]) let(r = r0 + (r1 - r0)*i/10, a = -tooth_a(z, r, e)) r*[cos(a), sin(a)]]));
module ring_cut2d() { circle(r = G_RT, $fn = 288); for (k = [0:G_ZR-1]) rotate(k*360/G_ZR) tooth2d(G_ZR, G_RT - 0.3, G_RR, G_BL); }
module pinion2d()   { circle(r = P_RR, $fn = 72);  for (k = [0:G_ZP-1]) rotate(k*360/G_ZP) tooth2d(G_ZP, P_RR - 0.2, P_RT, -G_BL); }

// ---------------------------------------------------------------------
//  RITZEL (Druck: aufrecht, 100 % Füllung). Unten rund, oben Abflachung der Motorwelle
// ---------------------------------------------------------------------
module ritzel_local() difference() {
    linear_extrude(PIN_H) pinion2d();
    translate([0,0,-1]) cylinder(d = MOT_SD + 0.25, h = PIN_H + 2, $fn = 48);
    translate([0,0,-EPS]) cylinder(d1 = MOT_SD + 1.2, d2 = MOT_SD + 0.25, h = 0.5, $fn = 48);
}
module ritzel_flats() for (s = [-1, 1]) intersection() {        // Stege an den Abflachungen (Welle 3 mm)
    z0 = MOT_SL - 6 - (PIN_Z - M_TOP) + 0.3;
    translate([0,0,z0]) cylinder(d = MOT_SD + 0.5, h = PIN_H - z0, $fn = 48);
    translate([-5, s > 0 ? MOT_SF/2 + 0.06 : -MOT_SF/2 - 0.06 - 5, 0]) cube([10, 5, 20]);
}
module ritzel(rot = 0) rotate(MOT_A) translate([G_AX, 0, PIN_Z]) rotate(rot) { ritzel_local(); ritzel_flats(); }

// ---------------------------------------------------------------------
//  NAPF mit Zahnkranz (Druck: aufrecht, Zähne unten, ohne Stützen)
// ---------------------------------------------------------------------
module napf_e() {
    d = BOWL_I - FLG_R0;
    difference() {
        union() {
            translate([0,0,NB]) annulus(BOWL_I - EPS, BOWL_O, Z_TOP - 1.6 - NB);
            translate([0,0,NB]) linear_extrude(RG_H + EPS) difference() { circle(r = BOWL_I + EPS, $fn = 256); ring_cut2d(); }
            // Führungsband über den Zähnen, nach oben 45° auslaufend
            rotate_extrude($fn = 256) polygon([[G_RT, RG_T], [BOWL_I + EPS, RG_T], [BOWL_I + EPS, RG_T + BAND_H + BOWL_I - G_RT], [G_RT, RG_T + BAND_H]]);
            // Schlitzkranz wie M4s
            rotate_extrude($fn = 256) {
                translate([FLG_R0, FLG_Z - 1.6]) square([BOWL_I - FLG_R0 + EPS, 1.6]);
                polygon([[FLG_R0, FLG_Z - 1.6 + EPS], [BOWL_I + EPS, FLG_Z - 1.6 - d], [BOWL_I + EPS, FLG_Z - 1.6 - d + CONE_E], [FLG_R0 + CONE_E, FLG_Z - 1.6 + EPS]]);
            }
            for (a = DRV_A) tang_box(a, BOWL_I, DRV_W, Z_TOP - 1.6 - EPS, 1.2 + EPS, BOWL_O - BOWL_I);
        }
        // 28 Schlitze: der Schlitz k = 0 (Blindfach vorne) fehlt -> langer Steg = Nullmarke
        for (k = [1:N-1]) translate([0,0,FLG_Z - d - 5]) linear_extrude(d + 6)
            sector2d(SENS_R + 4, SENS_A + k*SECT - SECT/4, SENS_A + k*SECT + SECT/4, SENS_R - 4);
        // Einführfase an der Unterkante der Zähne
        translate([0,0,NB - EPS]) cylinder(r1 = G_RT + 0.8, r2 = G_RT, h = 0.8, $fn = 256);
    }
}

// ---------------------------------------------------------------------
//  SOCKEL mit Motorbett, Laufbahn, Führungsbögen, Treiberplatz, Kabelausgang
// ---------------------------------------------------------------------
GUIDE_A = [[30, 55], [128, 146], [160, 200], [214, 232], [305, 330]];   // frei von Ritzel (0°) und Kabel (78°); schmalere Bögen drucken nicht schneller
ULN     = [-29.5, 0, 33, 42];      // Platz für die ULN2003-Platine: Mitte x, y, Breite x, y (35x32 oder 41x22 mm)
module sockel_e_floor2d() difference() {
    union() {
        difference() { circle(r = R3, $fn = 256); circle(r = R3 - FLOOR_RING4, $fn = 256); }
        for (a = [45, 135, 225, 315]) rotate(a) translate([0, -4]) square([R3 - 2, 8]);
        circle(r = 57.2, $fn = 256);
        sector2d(R3 - 1, CAB_A - 9, CAB_A + 9);
    }
    // Fenster (Material/Druckzeit)
    rotate(MOT_A) translate([G_AX - MOT_OFF, 0]) circle(d = 20);
    translate([ULN[0], 0]) square([20, 22], center = true);
    offset(r = 2) offset(delta = -2) sector2d(50, 254, 286, 12);
}
module sockel_e() {
    difference() {
        union() {
            linear_extrude(PL_T) sockel_e_floor2d();
            annulus(R3 - WALL3, R3, Z0 + RIM_H);
            for (a = KONS_A) rotate(a) hull() {
                translate([R3 - WALL3 - 3, -6, Z0 - 2]) cube([3 + EPS, 12, 2]);
                translate([R3 - WALL3 - EPS, -6, Z0 - 5]) cube([EPS, 12, 1]);
            }
            sockel_chute();
            // Laufbahn für den Napf
            translate([0,0,PL_T - EPS]) annulus(54.98, 56.7, M_TOP - PL_T + EPS);
            // Führungsbögen: unten mit der Laufbahn verbunden, oben innen am Führungsband
            for (g = GUIDE_A) {
                translate([0,0,PL_T - EPS]) linear_extrude(M_TOP - 0.6 - PL_T) sector2d(55.5, g[0], g[1], 51);
                translate([0,0,PL_T - EPS]) linear_extrude(RG_T + BAND_H - 0.8 - PL_T) sector2d(G_RT - 0.3, g[0], g[1], 51);
            }
            motor_bed();
            // Rahmen für die Treiberplatine
            translate([ULN[0], ULN[1], PL_T - EPS]) linear_extrude(2) difference() {
                square([ULN[2] + 2.4, ULN[3] + 2.4], center = true);
                square([ULN[2], ULN[3]], center = true);
                square([ULN[2] + 9, ULN[3] - 12], center = true);
            }
            // Zugentlastung: Kabel in Schlangenlinie um 3 Zapfen
            for (p = [[61.5, 4], [67, -4], [72.5, 4]]) rotate(CAB_A) translate([p[0], p[1], PL_T - EPS]) cylinder(d = 5, h = 9.5, $fn = 32);
        }
        // Aussparung für die Rutsche, Rastzungen (wie M4s)
        translate([0,0,Z0 - 0.3]) linear_extrude(20) intersection() { sector2d(R3 + 1, -90 - SPOUT_A - 0.8, -90 + SPOUT_A + 0.8, R3 - WALL3 - 0.5); circle(r = R3 + 0.01, $fn = 256); }
        for (a = TONGUES) rotate(a) {
            translate([R3 - WALL3 - 1, -6, Z0 + 2]) cube([WALL3 + 2, 12, 2.6]);
            for (s = [-1, 1]) translate([R3 - WALL3 - 1, s*7 - 0.6, Z0 - 6]) cube([WALL3 + 2, 1.2, 20]);
        }
        // Kabel: Durchgang in der Laufbahn (USB-C-Stecker passt flach durch), Schlitz im Rand (oben offen)
        rotate(CAB_A) translate([53, -7.5, PL_T]) cube([6, 15, 9]);
        rotate(CAB_A) translate([R3 - 4, -CAB_D/2, PL_T + 0.5]) cube([6, CAB_D, 40]);
        // Schlitze für die Turmbeine (unten Tasche für die Rastnase)
        for (a = LEG_A) rotate(a) {
            translate([TW_R - TW_T - 0.15, -3.15, -1]) cube([TW_T + 0.35, 6.3, 6]);
            translate([TW_R - TW_T - 0.15, -3.15, -1]) cube([TW_T + 1.35, 6.3, 2.65]);
        }
        // Kabelbinder über die Treiberplatine (Nut an der Unterseite)
        translate([ULN[0], 0, 0]) { for (s = [-1, 1]) translate([-2, s*18 - 1.1, -1]) cube([4, 2.2, 6]);
            translate([-2, -18, -EPS]) cube([4, 36, 1.4]); }
    }
}
module motor_bed() rotate(MOT_A) translate([G_AX - MOT_OFF, 0, 0]) {
    // Schale um das Motorgehäuse, innen offen für die Kabelkappe
    translate([0,0,PL_T - EPS]) linear_extrude(11) difference() {
        circle(d = MOT_D + 3.4, $fn = 96); circle(d = MOT_D + 0.5, $fn = 96);
        translate([-25, -10]) square([25, 20]);
        translate([10, -8]) square([10, 16]);
    }
    for (s = [-1, 1]) scale([1, s, 1]) {
        // Auflage mit Zapfen für das Loch im Motorohr
        translate([0, MOT_E, PL_T - EPS]) cylinder(d = 6.4, h = M_TOP - MOT_ET - 0.05 - PL_T, $fn = 32);
        translate([0, MOT_E, M_TOP - 1]) cylinder(d1 = 3.8, d2 = 3.0, h = 1.6, $fn = 24);
        // Rasthaken über dem Motorohr
        translate([-3.5, MOT_EW/2 + 0.3, PL_T - EPS]) cube([7, 1.8, M_TOP + 0.2 - PL_T]);
        translate([-3.5, 0, 0]) rotate([90,0,90]) linear_extrude(7) polygon([[MOT_EW/2 + 2.1, M_TOP + 0.15], [MOT_EW/2 + 0.3, M_TOP + 0.15], [MOT_EW/2 - 0.6, M_TOP + 0.45], [MOT_EW/2 - 0.6, M_TOP + 0.8], [MOT_EW/2 + 0.8, M_TOP + 2.4], [MOT_EW/2 + 2.1, M_TOP + 2.4]]);
    }
}

// ---------------------------------------------------------------------
//  TURM (Druck: aufrecht, Beine unten, ohne Stützen)
// ---------------------------------------------------------------------
module turm() {
    wq = TW_R*sin(52);  wl = TW_R*sin(18);
    difference() {
        union() {
            translate([0,0,0.4]) annulus(TW_R - TW_T, TW_R, BOX_Z0 - 0.4);
            // Rastnasen unten
            for (a = LEG_A) rotate(a) translate([0, 3, 0]) rotate([90,0,0]) linear_extrude(6)
                polygon([[TW_R - 0.2, 0.4], [TW_R + 0.1, 0.4], [TW_R + 0.7, 1.0], [TW_R + 0.7, 1.3], [TW_R - 0.2, 1.55]]);
            // Rasthaken oben (greifen durch den Boxboden)
            for (a = HK_A) rotate(a) {
                translate([TW_R - TW_T, -4, BOX_Z0 - 1]) cube([1.3, 8, 1 + BOX_W + 2.2]);
                translate([0, 4, BOX_Z0 + BOX_W]) rotate([90,0,0]) linear_extrude(8)
                    polygon([[TW_R - TW_T + 1.2, 0.1], [TW_R - TW_T + 1.95, 0.75], [TW_R - TW_T + 1.95, 0.95], [TW_R - TW_T + 1.2, 2.2]]);
            }
        }
        // große Fenster rechts (Motor) und links (Treiber), kleine vorne/hinten (Kabel); 45°-Spitzbogen
        rotate([90,0,90]) linear_extrude(200, center = true) polygon([[-wq, -1], [wq, -1], [wq, 22], [0, 22 + wq], [-wq, 22]]);
        rotate([90,0,0])  linear_extrude(200, center = true) polygon([[-wl, -1], [wl, -1], [wl, 24], [0, 24 + wl], [-wl, 24]]);
        // Beine unten auf 6 mm verjüngt (Konus = Anschlag im Bodenschlitz)
        for (a = LEG_A) rotate(a) for (s = [-1, 1]) scale([1, s, 1]) translate([TW_R - 8, 0, 0]) rotate([90,0,90]) linear_extrude(12)
            polygon([[3, -1], [14, -1], [14, 2.85 + 11], [3, 2.85]]);
        // Haken oben freischneiden
        for (a = HK_A) rotate(a) for (s = [-1, 1]) translate([TW_R - 5, s*4.5 - 0.5, BOX_Z0 - 13]) cube([8, 1, 20]);
        // Hakenrücken: Rohr am Haken auf 1,3 mm dünner (federt)
        for (a = HK_A) rotate(a) translate([TW_R - TW_T + 1.3, -4.1, BOX_Z0 - 12]) cube([3, 8.2, 12 - EPS]);
    }
}

// ---------------------------------------------------------------------
//  STEUERBOX E1 (Druck: Boden auf dem Bett). Ohne Kragen/Rastnasen zum Deckel, klickt auf den Turm
// ---------------------------------------------------------------------
module box_e() translate([0,0,BOX_Z0]) {
    difference() {
        cylinder(r = BOX_R, h = BH, $fn = 256);
        translate([0,0,BOX_W]) cylinder(r = BOX_R - BOX_W, h = BH, $fn = 256);
        for (a = COV_HK) tang_box(a, BOX_R - BOX_W - 1, 9, CU - HK_L - 0.3, 1.9, BOX_W + 2);
        // Bodenfenster rechts: Motorkabel (6 Dupont) nach unten
        translate([0,0,-1]) linear_extrude(BOX_W + 2) offset(r = 3) offset(delta = -3) sector2d(27.5, -42, 34, 8);
        rotate(SENS_A) translate([SENS_R - (TCRT_HD[0] + 0.6)/2, -(TCRT_HD[1] + 0.6)/2, -1]) cube([TCRT_HD[0] + 0.6, TCRT_HD[1] + 0.6, 5]);
        // Schlitze für die Turmhaken
        for (a = HK_A) rotate(a) translate([TW_R - TW_T - 0.9, -4.3, -1]) cube([0.9 + 1.3 + 0.2, 8.6, 5]);
        // RP2040-Zero: Buchse schaut durch den Boden, Platinenkante liegt in einer 0,5 mm tiefen Nut
        translate([-5, RP_Y - 3.6, -1]) cube([10, 4.8, 5]);
        translate([-RP[0]/2 - 0.3, RP_Y - 0.15, RPB]) cube([RP[0] + 0.6, RP[2] + 0.3, 5]);
    }
    difference() {
        rotate_extrude($fn = 256) polygon([[BOX_R - BOX_W + EPS, CU - 1.6], [BOX_R - BOX_W + EPS, CU], [BOX_R - BOX_W - 1.4, CU]]);
        for (a = COV_HK) tang_box(a, BOX_R - 10, 12, CU - 3, 4, 12);
    }
    // RP2040-Zero-Halter: Rückwand zwischen den Stiftreihen, 2 schmale Stege vorne, Seitenanschläge
    translate([-5, RP_Y + RP[2] + 0.15, BOX_W - EPS]) cube([10, 1.6, 17]);
    for (s = [-1, 1]) {
        translate([s*5.8 - 0.65, RP_Y - 0.15 - 1.6, BOX_W - EPS]) cube([1.3, 1.6, 7]);
        translate([s*(RP[0]/2 + 0.3) + (s > 0 ? 0 : -1.6), RP_Y - 1.5, BOX_W - EPS]) cube([1.6, 4, 9]);
    }
    // DS3231: Rahmen wie M4s
    translate([DS_C[0], DS_C[1], BOX_W - EPS]) linear_extrude(3) difference() {
        square([DS_PCB[0] + 2.4, DS_PCB[1] + 2.4], center = true);
        square(DS_PCB, center = true);
        translate([DS_PCB[0]/2 - 1, 0]) square([6, 12], center = true);
    }
    // TCRT5000: Köcher wie M4s
    hz = TCRT_FZ + TCRT_HD[2];
    rotate(SENS_A) {
        translate([SENS_R, 0, BOX_W - EPS]) linear_extrude(hz - 0.05 - BOX_W) difference() {
            square([TCRT_HD[0] + 0.6 + 2.4, TCRT_HD[1] + 0.6 + 2.4], center = true);
            square([TCRT_HD[0] + 0.6, TCRT_HD[1] + 0.6], center = true);
        }
        x1 = SENS_R + TCRT_HD[0]/2 + 0.5 - TCRT_PCB[0];
        translate([x1 + 0.5, -3, BOX_W - EPS]) cube([2, 6, hz - 0.05 - BOX_W]);
        for (s = [-1, 1]) mirror([0, s < 0 ? 1 : 0, 0]) translate([x1 + 6, TCRT_PCB[1]/2 + 0.2, BOX_W - EPS]) {
            cube([12, 1.4, hz + TCRT_PCB[2] + 1.6 - BOX_W]);
            translate([0, 0, hz + TCRT_PCB[2] + 0.1 - BOX_W]) rotate([0, 90, 0]) linear_extrude(12)
                polygon([[0, EPS], [-1.4, EPS], [-1.4, -0.7], [-0.2, -0.7]]);
        }
    }
}

// ---------------------------------------------------------------------
//  BEDIENPLATTE E1: wie M4s, ohne USB-Öffnung, mit Niederhalter für den RP2040-Zero
// ---------------------------------------------------------------------
module boxcover_e() translate([0,0,BOX_Z0]) {
    bt = CU - ENC_H;
    rx = TFT_PCB[0]/2;
    difference() {
        union() {
            translate([0,0,CU]) cylinder(r = BOX_R - BOX_W - 0.25, h = COV_T, $fn = 256);
            for (a = COV_HK) rotate(a) {
                translate([BOX_R - BOX_W - 0.25 - 1.2, -4, CU - HK_L + EPS]) cube([1.2, 8, HK_L]);
                translate([0, 0, CU - HK_L]) rotate([90,0,0]) linear_extrude(8, center = true)
                    polygon([[BOX_R - BOX_W - 0.25 - EPS, 0], [BOX_R - BOX_W + HK_N, 1.0], [BOX_R - BOX_W + HK_N, 1.5], [BOX_R - BOX_W - 0.25 - EPS, 1.5]]);
            }
            for (s = [-1, 1]) translate([TFT_C[0], TFT_C[1], 0]) mirror([s < 0 ? 1 : 0, 0, 0]) {
                translate([rx + 0.15, -9, bt - TFT_PCB[2] - 2.2]) cube([1.4, 18, CU - bt + TFT_PCB[2] + 2.2 + EPS]);
                translate([rx - 0.8, -9, bt]) cube([0.95 + EPS, 18, CU - bt + EPS]);
                translate([rx + 0.15 + EPS, 9, bt - TFT_PCB[2] - 0.1]) rotate([90,0,0]) linear_extrude(18)
                    polygon([[0, 0], [-0.7, 0], [-0.7, -0.3], [0, -1.6]]);
            }
            translate([BUZ_C[0], BUZ_C[1], CU - 5]) annulus(BUZ_D/2, BUZ_D/2 + 1.2, 5 + EPS);
            // Niederhalter über der Platinenkante (nimmt die Einsteckkraft des USB-Kabels auf)
            translate([-5, RP_Y - 1, RPB + RP[1] + 0.2]) cube([10, RP[2] + 2, CU - RPB - RP[1] - 0.2 + EPS]);
        }
        translate([TFT_C[0] + TFT_WIN_C[0], TFT_C[1] + TFT_WIN_C[1], CU - 0.01])
            hull() { linear_extrude(0.01) square(TFT_WIN, center = true);
                     translate([0,0,COV_T + 0.02]) linear_extrude(0.01) square([TFT_WIN[0] + 2*COV_T, TFT_WIN[1] + 2*COV_T], center = true); }
        translate([TFT_C[0] + ENC_C[0], TFT_C[1] + ENC_C[1], CU - 1]) cylinder(d = 7.6, h = 5, $fn = 40);
        if (len(BTN_C) == 2) translate([TFT_C[0] + BTN_C[0], TFT_C[1] + BTN_C[1], CU - 1]) cylinder(d = 6, h = 5, $fn = 32);
        for (p = [[0,0], [3.5,0], [-3.5,0], [0,3.5], [0,-3.5]]) translate([BUZ_C[0] + p[0], BUZ_C[1] + p[1], CU - 1]) cylinder(d = 1.8, h = 5, $fn = 16);
        translate([0, -BOX_R + 8, BH - 0.6]) linear_extrude(1) polygon([[-3,0],[3,0],[0,-3]]);
    }
}

// ---------------------------------------------------------------------
//  Platzhalter der Zukaufteile (Ansicht und Kollisionsprüfung)
// ---------------------------------------------------------------------
module motor() rotate(MOT_A) translate([G_AX - MOT_OFF, 0, PL_T]) {
    color("silver") cylinder(d = MOT_D, h = MOT_H, $fn = 96);
    color("silver") translate([0,0,MOT_H - MOT_ET]) linear_extrude(MOT_ET) difference() {
        hull() for (s = [-1, 1]) translate([0, s*MOT_E]) circle(d = 7, $fn = 32);
        for (s = [-1, 1]) translate([0, s*MOT_E]) circle(d = 4.2, $fn = 32);
    }
    color([0.2, 0.4, 0.8]) translate([-17, -7.3, 1.5]) cube([8, 14.6, MOT_H - 3]);
    color("silver") translate([MOT_OFF, 0, MOT_H - EPS]) cylinder(d = 9, h = 1.5, $fn = 40);
    color("gold") translate([MOT_OFF, 0, MOT_H]) { cylinder(d = MOT_SD, h = MOT_SL - 6, $fn = 40);
        intersection() { cylinder(d = MOT_SD, h = MOT_SL, $fn = 40); translate([-5, -MOT_SF/2, 0]) cube([10, MOT_SF, 20]); } }
}
module treiber() translate([ULN[0] - 16, -17.5, PL_T]) { color([0.1, 0.45, 0.25]) translate([0,0,2]) cube([32, 35, 1.6]);
    color("white") translate([20, 10, 3.6]) cube([6, 15, 7]); color("black") translate([4, 12, 3.6]) cube([2.5, 10, 16]); }
module usb_plug() translate([-6.2, RP_Y - 1.6 - 3.5, BOX_Z0 - 28]) color([0.15,0.15,0.15]) cube([12.4, 7, 27.8]);
module rp_e() translate([-RP[0]/2, RP_Y, BOX_Z0 + RPB]) {
    color([0.1, 0.15, 0.1]) cube([RP[0], RP[2], RP[1]]);
    color("silver") translate([RP[0]/2 - 4.5, -3.2, -0.8]) cube([9, 3.2, 7.4]);
    for (x = [0.1, RP[0] - 2.64]) translate([x, RP[2], 1]) color("black") cube([2.54, 17, RP[1] - 1.5]);
}
module cable() color([0.15,0.15,0.15]) {
    P = [[0, RP_Y - 1.6, BOX_Z0 - 28], [0, 23, 30], [2, 26, 8], for (q = [[52, 0], [61.5, -0.6], [67, 0.6], [72.5, -0.6], [79, 0], [95, 0]]) concat([for (v = [q[0]*[cos(CAB_A), sin(CAB_A)] + q[1]*[-sin(CAB_A), cos(CAB_A)]]) each v], [6])];
    for (i = [0:len(P)-2]) hull() { translate(P[i]) sphere(d = 4, $fn = 16); translate(P[i+1]) sphere(d = 4, $fn = 16); }
}

module e1_assembly(ex = 0, open = false, elec = true) {
    color([0.3, 0.3, 0.33]) sockel_e();
    translate([0,0,ex*0.7]) motor();
    if (elec) translate([0,0,ex*0.5]) treiber();
    color([0.95, 0.75, 0.15]) translate([0,0,ex*1.0]) ritzel();
    color([0.45, 0.45, 0.5]) translate([0,0,ex*1.4]) turm();
    color("lightgrey") translate([0,0,ex*3.0]) trog();
    color([0.95, 0.62, 0.25]) translate([0,0,ex*4.2]) napf_e();
    color([0.95, 0.5, 0.15]) translate([0,0,ex*5.4]) carousel4();
    color([0.25, 0.25, 0.28]) translate([0,0,ex*6.2]) box_e();
    color([0.15, 0.15, 0.17]) translate([0,0,ex*6.9]) boxcover_e();
    if (!open) color("lightblue", 0.35) translate([0,0,ex*7.9]) lid4();
    color("white") translate([0, -ex*0.8, 0]) tray_inplace();
    if (ex == 0) cable();
}

if (E1PART == "sockel")         sockel_e();
else if (E1PART == "turm")      translate([0,0,-0.4]) turm();
else if (E1PART == "napf")      translate([0,0,-NB]) napf_e();
else if (E1PART == "ritzel")    translate([0,0,0]) { ritzel_local(); ritzel_flats(); }
else if (E1PART == "box")       translate([0,0,-BOX_Z0]) box_e();
else if (E1PART == "boxcover")  translate([0,0,BOX_TOP]) rotate([180,0,0]) boxcover_e();
else if (E1PART == "trog")      translate([0,0,-Z0]) trog();
else if (E1PART == "carousel")  translate([0,0,Z_TOP]) rotate([180,0,0]) carousel4();
else if (E1PART == "lid")       translate([0,0,Z_WALL + LID_T]) rotate([180,0,0]) lid4();
else if (E1PART == "tray")      tray_local();
else if (E1PART == "assembly")  e1_assembly(0);
else if (E1PART == "exploded")  e1_assembly(45);
else if (E1PART == "drive")     { color([0.3, 0.3, 0.33]) sockel_e(); motor(); treiber(); color([0.95, 0.75, 0.15]) ritzel(); color([0.45, 0.45, 0.5]) turm();
                                  color([0.95, 0.62, 0.25]) intersection() { napf_e(); cylinder(r = 100, h = NB + 7); } cable(); }
else if (E1PART == "section")   difference() { union() { e1_assembly(0); usb_plug(); rp_e(); } translate([-300, -300, -1]) cube([600, 300, 200]); }
