// =====================================================================
//  Pillendose E2 – modular, Ø 150 mm (Marcel, 22.12.2026)
//
//  Grundgerät (Motor + ganze Elektronik) und 1 bis 3 gleiche, stapelbare Ringmodule. Ein Motor für alle Ringe.
//   * Modul = Schale (feste Wand + Boden mit Loch vorne) + Ring (21 Fächer + 2 leere Blindfächer, Außenwand dreht mit).
//   * Die Tabletten fallen durch das Loch im Boden, beim oberen Modul durch die schon leeren Fächer darunter.
//   * Kopplung wie beim Zahlenschloss: Jeder Ring trägt oben einen federnden Mitnehmer (eigenes Teil "clip"). Er schleift innen an der
//     Schürze des nächsten Rings und fällt nach 21 Fächern in dessen Nut. Ab dann drehen beide gemeinsam, auch rückwärts (Rütteln).
//   * Trennen: Modul nach oben abheben. 4 Zungen am Rand greifen in Schlitze des nächsten Moduls (eine ist breiter: passt nur richtig herum).
//  Teile (P): "sockel" "platte" "treiber" "ritzel" "schale" "ring" "clip" "deckel" "auffang" (ring: RING_NR = 1, 2, 3 für die Beschriftung)     Ansichten: "zusammen" "schnitt" "explosion"
//  Modulhöhe: FH = 66 (ganze Tagesdosis) oder 45 (geteilte Dosis)
// =====================================================================
P = "zusammen";
RING_NR = 1;             // Beschriftung: 1 = Fach 1-21, 2 = 22-42, 3 = 43-63
MODULE = 2;              // Anzahl Module in der Ansicht
FH   = 66;               // lichte Fachhöhe
N    = 23;               // Teilungen: 21 Fächer + 2 Blindfächer
SECT = 360/N;
EPS  = 0.01;
FRONT = -90;

/* [Radien] */
RO   = 75;               // Gerät außen
WD   = 1.29;             // feste Wand (3 Bahnen)
R_O  = 71.7;             // Fach außen
W_O  = 1.2;              // mitdrehende Außenwand -> 72,9; Luft zur festen Wand 0,8
R_I  = 51;               // Fach innen
W_I  = 1.2;              // Innenwand -> 49,8
RIB  = 0.86;
SK_O = 48.6;             // Schürze des Rings außen (zentriert im Boden, Boden innen 48,9)
SK_I = 46.0;             // Schürze innen (Lauffläche des Mitnehmers)
FL_I = 48.9;             // Boden innen

/* [Höhen im Modul, 0 = Unterseite Boden] */
FT   = 2;                // Bodendicke
GAP  = 0.6;              // Luft Rippe/Boden
RT   = FT + GAP + FH;    // Oberkante Ring
J    = 5;                // Höhe der Zungen am Rand
MH   = RT + 1;           // Modulhöhe (Teilung der Stapelung); die Zungen stehen J darüber
ZU   = [[45, 16], [135, 10], [225, 10], [285, 10]];      // Zungen: Winkel, Breite
ZU_C = 0.2;              // Luft je Flanke

/* [Kopplung] */
CL_W = 8;                // Mitnehmerbreite
CL_T = 1.0;              // Federdicke
CL_D = 16;               // Tiefe im Ring (unter Oberkante)
CL_U = 1 + 0.4 + 3.4;    // Überstand über die Ringoberkante (bis kurz unter die Oberkante der Schürze)
NOTCH_R = 47.5;          // Nutgrund (Schürze außen 48,6)
CL_CL = 0.35;            // halbe Luft in der Nut (liegt ganz auf der Rückseite)
CL_A = FRONT + 180;      // Lage der Nut am Ring und des Mitnehmers am Treiberring (gegenüber dem Blindfach b1)
CL_R = CL_A - 2*SECT;    // Mitnehmer am Ring: in Startstellung 2 Teilungen hinter der Nut, trifft sie also nach genau 21

/* [Grundgerät] */
BH   = 48.5;              // Höhe Grundgerät bis Unterkante Modul 1
BT   = 2;                // Bodenplatte
MOT_Z = BT + 19;         // Anschraubfläche Motor
G_M  = 1; G_ZR = 90; G_ZP = 10; G_X = 0.35; G_BL = 0.12;
AX   = G_M*(G_ZR - G_ZP)/2;      // 40
MOT_A = 125;             // Motor hinten links
TR_Z = MOT_Z + 1.2;      // Unterkante Treiberring = Laufbahn
TR_O = 49.6; TR_I = 48.2;// Wand Treiberring
GH   = 8;                // Zahnkranzhöhe
TR_T = BH - 1;           // Oberkante Treiberring
GR   = 50.3;             // Führungsrohr innen (steht fest), 1,2 dick
SL_Z = [TR_Z + GH + 1.5, TR_T - 2.2];     // Schlitze für den Sensor
SENS_A = 90;             // Sensor hinten: In Startstellung steht der lange Steg (Mitnehmer) davor, das ist die Nullmarke der Firmware
HO_A = SECT/2 - (RIB/2)/(PI*R_O/180);      // halbe Lochöffnung
PAN_A = -38;             // Bedienfeld vorne rechts
PAN_W = 57; PAN_X = 67.6; PAN_T = 1.6;

module ann(r1, r2, h, f = 200) linear_extrude(h, convexity = 10) difference() { circle(r = r2, $fn = f); circle(r = r1, $fn = f); }
module sec(r, a1, a2, r0 = 0) polygon(concat([for (i = [0:24]) let(a = a1 + (a2 - a1)*i/24) r*[cos(a), sin(a)]], r0 > 0 ? [for (i = [24:-1:0]) let(a = a1 + (a2 - a1)*i/24) r0*[cos(a), sin(a)]] : [[0, 0]]));
module rp(p, f = 200) rotate_extrude($fn = f, convexity = 10) polygon(p);

// --- Verzahnung (Evolvente 20°, wie E1) ---
function inv(a) = tan(a)*180/PI - a;
function ta(z, r, e) = let(rb = G_M*z/2*cos(20)) (90 + 2*G_X*tan(20)*180/PI)/z + inv(20) - inv(acos(min(1, rb/max(r, rb)))) + e/r*180/PI;
module tooth(z, r0, r1, e) polygon(concat([for (i = [0:8]) let(r = r0 + (r1 - r0)*i/8, a = ta(z, r, e)) r*[cos(a), sin(a)]], [for (i = [8:-1:0]) let(r = r0 + (r1 - r0)*i/8, a = -ta(z, r, e)) r*[cos(a), sin(a)]]));
G_RT = G_M*G_ZR/2 - G_M + G_X*G_M; G_RR = G_M*G_ZR/2 + 0.95 + G_X*G_M;
P_RT = G_M*G_ZP/2 + 0.92*G_M + G_X*G_M; P_RR = G_M*G_ZP/2 - G_M*(1.25 - G_X);

module ritzel() difference() {
    union() { difference() { linear_extrude(7.3, convexity = 10) { circle(r = P_RR, $fn = 60); for (k = [0:G_ZP-1]) rotate(k*360/G_ZP) tooth(G_ZP, P_RR - 0.2, P_RT, -G_BL); }
        translate([0,0,-1]) cylinder(d = 5.25, h = 20, $fn = 48); }
        for (s = [-1, 1]) intersection() { translate([0,0,2.6]) cylinder(d = 5.5, h = 4.7, $fn = 48); translate([-5, s > 0 ? 1.56 : -6.56, 0]) cube([10, 5, 20]); } }
    translate([0,0,-EPS]) cylinder(d1 = 6.2, d2 = 5.25, h = 0.5, $fn = 48);
}

// --- Halter für den Mitnehmer: Nut innen an einer Ringwand (r = Wandinnenseite). z = 0: Oberkante, nach unten offen gezählt ---
module clip_channel(r, back = 0.3, keil = true) {      // Boden, zwei Wangen mit Lippen; oben offen, damit die Feder nach innen kann
    b = CL_W + 3.5; zb = -CL_D - 1.2;
    translate([r - EPS, -b/2, zb]) cube([back + EPS, b, 1.2 + 7]);                                                   // Rücken
    for (s = [-1, 1]) scale([1, s, 1]) {
        translate([r - 2.0, CL_W/2 + 0.15, -CL_D - EPS]) cube([2.0 + back, 1.6, 5.5]);
        translate([0, CL_W/2 + 1.75, -CL_D - EPS]) rotate([90, 0, 0]) linear_extrude(2.6, convexity = 10) polygon([[r - 3.0, 0], [r - 1.75, 0], [r - 1.75, 5.5], [r - 1.95, 5.5], [r - 3.0, 4.4]]);
    }
    translate([r - 3.0, -b/2, zb]) cube([3 + back, b, 1.2]);                                                         // Anschlag unten
    if (keil) for (s = [-1, 1]) scale([1, s, 1]) translate([0, CL_W/2 + 1.75, 0]) rotate([90, 0, 0]) linear_extrude(1.6, convexity = 10) polygon([[r - 2, -CL_D + 5.4], [r + back, -CL_D + 5.4], [r + back, -CL_D + 7.5 + back]]);   // Ring wird kopfüber gedruckt
    if (keil) rotate([90, 0, 0]) linear_extrude(b, center = true, convexity = 10) polygon([[r - 3.0, zb + EPS], [r + back, zb + EPS], [r + back, zb - 3 - back]]);
}
// Mitnehmer im Profil (x = Radius, y = Höhe über der Ringoberkante). Druck: flach auf der Seite. Ein Teil für Ring und Treiberring
module clip2d() {
    r = TR_I; ft = r - 0.2; tip = NOTCH_R - 0.25;                     // Fußrückseite, Spitze außen
    polygon([[ft, -CL_D + 0.1], [ft, -CL_D + 6.2], [tip - 0.9, -2.0], [tip - 0.9, 1.6], [tip, 2.1], [tip, CL_U - 0.9], [tip - 0.9, CL_U],
             [tip - 0.9 - CL_T - 0.3, CL_U], [tip - 0.9 - CL_T, -2.2], [ft - 1.5, -CL_D + 5.8], [ft - 1.5, -CL_D + 0.1]]);
}
module clip(a) rotate(a) rotate([90, 0, 0]) linear_extrude(CL_W, center = true, convexity = 10) clip2d();

// --- RING: 21 Fächer + 2 Blindfächer. Fach k steht nach k Teilungen im Uhrzeigersinn vor dem Loch, Start = Blindfach vorne ---
module txt(s, r, g) translate([0, r, 0]) text(s, size = g, halign = "center", valign = "center", font = "DejaVu Sans:style=Bold");
module ring($nr = RING_NR) {
    zb = FT + GAP; NI = 38.5;
    difference() {
        union() {
            translate([0,0,zb]) ann(R_O, R_O + W_O, FH);
            // Innenwand, innen 45° zur Schürze, die durch den Boden greift und die Nut trägt
            rp([[R_I - W_I, RT], [R_I, RT], [R_I, FT + 0.05], [SK_O, FT + 0.05], [SK_O, 0.3], [SK_I + 0.8, 0.3], [SK_I, 1.1], [SK_I, 4.6], [R_I - W_I, 4.6 + R_I - W_I - SK_I]]);
            for (k = [0:N-1]) rotate(FRONT + (k + 0.5)*SECT) translate([R_I - 0.3, -RIB/2, zb]) cube([R_O - R_I + 0.6, RIB, FH]);
            translate([0,0,RT - 1.2]) ann(NI, R_I - W_I + 0.2, 1.2);                                                  // Nummernkranz
        }
        // Freiraum für den Mitnehmer im Nummernkranz
        rotate(CL_R) translate([NI + 3, -CL_W/2 - 0.5, RT - 2]) cube([R_I - W_I - NI - 3, CL_W + 1, 3]);
        // Nut für den Mitnehmer darunter
        rotate(CL_A) translate([0, -CL_W/2 - 0.05, -1]) cube([NOTCH_R, CL_W + 0.05 + 2*CL_CL, 7.5]);     // Luft nur hinten: Anlage genau bei Schritt 21
        // Delle für die Startstellung
        rotate(90) translate([R_O + W_O + 1.35, 0, zb + 20]) sphere(r = 1.8, $fn = 32);
        // Nummern, 0,6 tief
translate([0,0,RT - 0.6]) linear_extrude(1, convexity = 10) for (k = [0:N-1]) rotate(k*SECT)          // vom Sitzplatz vor dem Gerät aus lesbar
            let(d = ((((FRONT + k*SECT - CL_R) % 360) + 540) % 360 - 180), eng = abs(d) < 12)       // neben dem Mitnehmer: kleiner und zur Seite gerückt
            rotate(eng ? sign(d)*4 : 0) txt(k == 0 ? str("R", $nr) : k == N - 1 ? "X" : str(k + ($nr - 1)*(N - 2)), -44.2, eng ? 3.8 : k == 0 || $nr == 1 ? 5.2 : 4.6);
    }
    translate([0,0,RT]) rotate(CL_R) clip_channel(TR_I, R_I - W_I - TR_I + 0.3);
}
// --- Zungen oben, Schlitze unten ---
module zungen(z, zu = ZU) for (a = zu) rotate(a[0]) intersection() { translate([0,0,z - 3]) ann(RO - WD, RO, J + 3); translate([RO - 5, 0, 0]) rotate([90,0,90]) linear_extrude(10, convexity = 10) polygon([[-a[1]/2, z - 3], [a[1]/2, z - 3], [a[1]/2, z + J - 1.2], [a[1]/2 - 1.2, z + J], [-a[1]/2 + 1.2, z + J], [-a[1]/2, z + J - 1.2]]); }
module schlitze() for (a = ZU) rotate(a[0]) translate([RO - WD - 0.8, -a[1]/2 - ZU_C, -1]) cube([5, a[1] + 2*ZU_C, J + 1.3]);
// --- SCHALE: Boden mit Loch vorne, Wand, Zungen ---
module schale() {
    difference() {
        union() {
            linear_extrude(FT, convexity = 10) difference() { circle(r = RO, $fn = 200); circle(r = FL_I, $fn = 200); }
            ann(RO - WD, RO, MH);
            zungen(MH);
        }
        schlitze();
        translate([0,0,-1]) linear_extrude(FT + 2, convexity = 10) sec(R_O + 0.4, FRONT - HO_A, FRONT + HO_A, R_I - 0.1);
        rotate(90) for (s = [-1, 1]) translate([RO - WD - 1, s*4.5 - 0.5, FT + GAP + 2]) cube([WD + 2, 1, 28]);
        rotate(90) translate([RO - WD - 1, -5, FT + GAP + 29]) cube([WD + 2, 10, 1]);
    }
    rotate(90) translate([RO - WD + 0.35, 0, FT + GAP + 20]) sphere(r = 1.45, $fn = 32);                              // Rastnase der Startstellung
}
// --- DECKEL (Druck: Oberseite auf dem Bett) ---
module deckel() difference() { union() { translate([0,0,J]) cylinder(r = RO, h = 1.2, $fn = 200); ann(RO - WD, RO, J + EPS); } schlitze(); }
// --- TREIBERRING: Zahnkranz, Sensorschlitze, Mitnehmer oben ---
module treiber() {
    difference() {
        union() {
            translate([0,0,TR_Z]) ann(TR_I, TR_O, TR_T - TR_Z);
            translate([0,0,TR_Z]) linear_extrude(GH, convexity = 10) difference() { circle(r = TR_I + EPS, $fn = 200); circle(r = G_RT, $fn = 270); for (k = [0:G_ZR-1]) rotate(k*360/G_ZR) tooth(G_ZR, G_RT - 0.3, G_RR, G_BL); }
            translate([0,0,TR_T]) rotate(CL_A) clip_channel(TR_I, 0.3, false);
        }
        for (k = [1:N-1]) rotate(CL_A + k*SECT) translate([TR_I - 1, -SECT/4*PI*TR_O/180, SL_Z[0]]) cube([4, SECT/2*PI*TR_O/180, SL_Z[1] - SL_Z[0]]);
    }
}
// --- SOCKEL ---
// Rutsche: ebene Fläche (40°) bis auf den Boden der Auffangschale, viel breiter und tiefer als das Loch. Mit der ersten, lochbreiten Rutsche
// (45°, 24 mm hoher Auslauf) verkeilten sich in der Simulation große Kapseln in mehr als der Hälfte der Ausgaben (sim/e2_massentest.py)
CH_W = 22;                               // halbe Breite innen
CH_Z = 8; CH_S = 0.84;                   // Höhe am Gehäuserand, Gefälle
CH_E = RO + (CH_Z - BT)/CH_S;            // vorderes Ende (Höhe BT, 0,4 über dem Boden der Schale)
CH_T = 1.2;                              // Wangen
CH_H = 2.3;                              // Haken links und rechts, halten die Schale
module ch_plan(c = 0) { w = CH_W + CH_T + c; polygon([[-w, -40], [w, -40], [w, -RO - 2.0 + c], [w + CH_H, -RO - 4.3 + c], [w + CH_H, -CH_E - c], [-w - CH_H, -CH_E - c], [-w - CH_H, -RO - 4.3 + c], [-w, -RO - 2.0 + c]]); }
module ch_unter() rotate([90, 0, -90]) linear_extrude(80, center = true, convexity = 10) polygon([[40, 0], [CH_E, 0], [CH_E, BT], [40, CH_Z + (RO - 40)*CH_S]]);      // alles unter der Rutschfläche
module motorbett() rotate(MOT_A) translate([AX - 8, 0, 0]) {
    translate([0,0,BT - EPS]) linear_extrude(9, convexity = 10) difference() { circle(d = 31.4, $fn = 80); circle(d = 28.5, $fn = 80); translate([-25, -10]) square([25, 20]); }
    for (s = [-1, 1]) scale([1, s, 1]) {
        translate([0, 17.5, BT - EPS]) cylinder(d = 6.4, h = MOT_Z - 0.85 - BT, $fn = 32);
        translate([0, 17.5, MOT_Z - 1]) cylinder(d1 = 3.8, d2 = 3, h = 1.6, $fn = 24);
        translate([-3.5, 21.3, BT - EPS]) cube([7, 1.8, MOT_Z + 0.2 - BT]);
        translate([-3.5, 0, 0]) rotate([90,0,90]) linear_extrude(7, convexity = 10) polygon([[23.1, MOT_Z + 0.15], [21.3, MOT_Z + 0.15], [20.4, MOT_Z + 0.45], [20.4, MOT_Z + 0.8], [21.8, MOT_Z + 2.4], [23.1, MOT_Z + 2.4]]);
    }
}
TRK = [[20, 60], [150, 215], [242, 298], [318, 345]];  // [2] = Rückwand der Rutsche
     // Laufbahn/Führung: Bögen, frei von Motor/Ritzel und Kabelwegen
module sockel() {
    difference() {
        union() {
            linear_extrude(BT, convexity = 10) difference() { circle(r = RO, $fn = 200); for (a = [20, 200, 250]) rotate(a) translate([18, 0]) circle(d = 20, $fn = 40); }
            difference() { union() { ann(RO - WD, RO, BH); zungen(BH, [ZU[0], ZU[1], ZU[2]]); }      // vorne keine Zunge: dort ist der Auslauf bis oben offen
                 rotate(PAN_A) translate([60, -PAN_W/2 - 1, BT]) cube([30, PAN_W + 2, 100]); }
            // Führungsnuten für das Bedienfeld (von oben einschieben)
            intersection() { translate([0,0,BT - EPS]) cylinder(r = RO, h = BH - BT, $fn = 200); rotate(PAN_A) for (s = [-1, 1]) scale([1, s, 1]) difference() { translate([PAN_X - 2, PAN_W/2 - 2, 0]) cube([8, 5, BH]); translate([PAN_X - 0.2, 0, BT]) cube([PAN_T + 0.4, PAN_W/2 + 0.2, BH]); } }
            // Auflage für Modul 1 (Konsolen, 45°)
            for (a = [15, 60, 110, 150, 190, 235]) rotate(a) hull() { translate([RO - WD - 2.6, -5, BH - 1.2]) cube([2.7, 10, 1.2]); translate([RO - WD, -5, BH - 4]) cube([0.1, 10, 1]); }
            // Laufbahn und Führung des Treiberrings
            for (g = TRK) { translate([0,0,BT - EPS]) linear_extrude(TR_Z - BT, convexity = 10) sec(GR + 1.2, g[0], g[1], TR_I - 0.2);
                            translate([0,0,BT - EPS]) linear_extrude((g == TRK[2] ? BH - 0.4 : BH - 8) - BT, convexity = 10) sec(GR + (g == TRK[2] ? 0.9 : 1.2), g[0], g[1], GR); }
            motorbett();
            // Rutsche und Wangen
            difference() { intersection() { ch_unter(); linear_extrude(60) ch_plan(); } translate([0,0,-1]) cylinder(r = GR, h = 60, $fn = 200); }
            for (s = [-1, 1]) intersection() { ann(GR, RO, BH - 0.4); translate([s*(CH_W + CH_T/2) - CH_T/2, -RO, 0]) cube([CH_T, 40, BH]); }
            // Sensorhalter außen am Treiberring (TCRT5000 waagerecht, Kopf zeigt nach innen)
            rotate(SENS_A) difference() { translate([52.0, -9, BT - EPS]) cube([5.5, 18, TR_T - BT - 1]); translate([51, -5.4, SL_Z[0] - 1.5]) cube([8, 10.8, 40]); }
            // Rahmen: ULN2003 (35 x 32) rechts in der Mitte, DS3231 + RP2040 hinten rechts
            translate([14, -14, BT - EPS]) rotate(0) linear_extrude(3, convexity = 10) difference() { square([35.2, 38.2], center = true); square([32.8, 35.8], center = true); square([50, 20], center = true); }
        }
        // Auslauf: Wand vorne zwischen den Wangen ganz offen
        difference() { translate([-CH_W, -RO - 1, BT + 0.1]) cube([2*CH_W, 12, BH]); ch_unter(); translate([0,0,-1]) cylinder(r = RO - WD - 0.5, h = 60, $fn = 200); }
        // USB-C-Kabel hinten (Zugentlastung über Kabelbinder an der Konsole)
        rotate(74) translate([RO - 4, -3, BT + 1]) cube([8, 6, 6]);
    }
}
// --- BEDIENFELD: ebene Platte vorne rechts, von oben in den Sockel geschoben. OLED 0,96" (27,3 x 27,8) und KY-040 (18,5 x 26) in Schienen.
//     Maße der Module nach Datenblatt/üblichen Angaben, vor dem Druck nachmessen
module schiene(y, w, d, t, z0, h) {      // PCB-Breite w, Vorderseite PCB Abstand d hinter der Platte, PCB-Dicke t
    for (s = [-1, 1]) translate([0, y + s*(w/2 + 0.2), z0]) scale([1, s, 1]) { translate([-d - t - 1.4, 0, 0]) cube([d + t + 1.4 + EPS, 1.2, h]);
        translate([-d + 0.0, -1.4, 0]) cube([d + EPS, 1.4 + EPS, h]); translate([-d - t - 1.4, -1.4, 0]) cube([1.2, 1.4 + EPS, h]); }
    translate([-d - t - 1.4, y - w/2, z0 - 1.2]) cube([d + t + 1.4 + EPS, w, 1.2]);
}
OL_Y = -11.3; KY_Y = 13.9;
module platte() rotate(PAN_A) translate([PAN_X, 0, 0]) {
    difference() {
        translate([0, -PAN_W/2, BT + 0.1]) cube([PAN_T, PAN_W, BH - BT - 0.3]);
        translate([-1, OL_Y - 12, 20]) cube([4, 24, 14]);                               // Sichtfenster (aktiv 21,7 x 10,9)
        translate([-1, KY_Y, 19]) rotate([0, 90, 0]) cylinder(d = 7.4, h = 4, $fn = 40);   // Drehgeber
    }
    schiene(OL_Y, 27.3, 1.7, 1.3, 11, 24);
    schiene(KY_Y, 18.7, 6.9, 1.8, 7, 20);
}
module auffang() rotate(FRONT + 90) difference() {      // hinten U-förmig um das Ende der Rutsche, wird von oben aufgesteckt
    translate([-30, -RO - 46.4, 0]) cube([60, 53, 17]);
    translate([-28.6, -RO - 45, 1.6]) cube([57.2, 45 - (CH_E - RO), 30]);               // hinten zur Rutsche offen
    translate([-40, -RO - 8.8, 14]) cube([80, 40, 10]);
    translate([0,0,-1]) linear_extrude(30, convexity = 10) ch_plan(0.4);
    translate([0,0,-1]) cylinder(r = RO + 0.4, h = 30, $fn = 200);
}
// --- Platzhalter ---
module motor() rotate(MOT_A) translate([AX - 8, 0, BT]) { color("silver") cylinder(d = 28, h = 19, $fn = 80);
    color("silver") translate([0,0,18.2]) linear_extrude(0.8, convexity = 10) hull() for (s = [-1, 1]) translate([0, s*17.5]) circle(d = 7, $fn = 32);
    color([0.2,0.4,0.8]) translate([-17, -7.3, 1.5]) cube([8, 14.6, 16]); color("gold") translate([8, 0, 19]) cylinder(d = 5, h = 10, $fn = 32); color("silver") translate([8,0,19-EPS]) cylinder(d = 9, h = 1.5, $fn = 32); }
module ritzel_i() rotate(MOT_A) translate([AX, 0, MOT_Z + 1.8]) rotate(-9) ritzel();
// Ringstellung: Schritte s (0 = Start). Ring i dreht erst, wenn der darunter 21 Schritte voraus ist
function st(i, s) = max(0, s - 21*(i - 1));
module rot(s) rotate(-s*SECT) children();
FARBE = [[0.5, 0.78, 0.66], [0.97, 0.7, 0.4], [0.55, 0.7, 0.9]];
module geraet(n = MODULE, s = 0, ex = 0) {
    color([0.3,0.3,0.33]) sockel(); motor(); color("gold") ritzel_i(); color([0.9,0.9,0.92]) translate([0,0,ex*0.6]) platte(); color("white") translate([0,-ex*0.5,0]) auffang();
    translate([0,0,ex*0.8]) { color([0.6,0.6,0.65]) treiber(); color([0.8,0.15,0.1]) translate([0,0,TR_T]) clip(CL_A); }
    for (i = [1:n]) translate([0,0,BH + (i-1)*MH + ex*(0.6 + 1.7*(i - 0.5) + 0.75)]) { color(FARBE[i-1]) rot(st(i, s)) ring($nr = i); color([0.8,0.15,0.1]) rot(st(i, s)) translate([0,0,RT]) clip(CL_R); }
    for (i = [1:n]) translate([0,0,BH + (i-1)*MH + ex*(0.6 + 1.7*(i - 0.5))]) color([0.6,0.65,0.72], 0.35) schale();
    color([0.6,0.75,0.9], 0.3) translate([0,0,BH + n*MH + ex*(1.6 + 1.7*n)]) deckel();
}
if (P == "sockel") sockel(); else if (P == "platte") translate([0,0,PAN_X + PAN_T]) rotate([0, 90, 0]) rotate(-PAN_A) platte(); else if (P == "treiber") translate([0,0,-TR_Z]) treiber(); else if (P == "ritzel") ritzel();
else if (P == "schale") schale(); else if (P == "ring") translate([0,0,RT]) rotate([180,0,0]) ring(); else if (P == "clip") linear_extrude(CL_W, convexity = 10) clip2d();
else if (P == "deckel") translate([0,0,J + 1.2]) rotate([180,0,0]) deckel(); else if (P == "auffang") rotate(-FRONT) auffang();
else if (P == "zusammen") geraet(); else if (P == "explosion") geraet(ex = 60);
else if (P == "schnitt") difference() { geraet(); translate([0,-300,-1]) cube([300,600,600]); }
