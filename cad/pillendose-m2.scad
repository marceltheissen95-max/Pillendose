// =====================================================================
//  Pillendose M2  –  mechanische Version, Version 2 (Basis: M1, pillendose-mechanisch.scad)
//
//  Änderungen gegenüber M1 (für einfaches Nachrüsten des Erinnerungssatzes):
//   * Steck-Panel vorne statt Ausbrechfenstern: Blindpanel (ohne Elektronik) oder
//     Elektronik-Panel mit Display-Rahmen (OLED rastet ein) und Loch für den Drehgeber.
//     Panel wird von außen eingesteckt und rastet mit 4 Haken an der Wand ein.
//   * Magnettasche in der Taste mit Quetschrippen: Magnet wird eingedrückt, kein Kleber.
//   * 3 Kabelclips auf dem Gehäuseboden (Kabel weg von Taste und Schaltrad).
//   * Montagehilfe: Querloch im Rastbolzen-Kanal; ein Stift (Büroklammer, 2-mm-Bohrer)
//     hält den Bolzen beim Aufsetzen des Schaltrads zurück.
//   * Eckschrauben in M3-Muttern (Mutternschlitz in den Domen) statt Gewinde in Kunststoff:
//     beliebig oft zu öffnen. Schrauben M3 x 16 Senkkopf.
//
//  ---- Beschreibung M1 ----
//  Pillendose M1  –  rein mechanische Version (ohne Strom, ohne Elektronik)
//
//  Ein Druck auf die Taste vorne links dreht das Karussell um genau ein Fach
//  weiter. Prinzip: Schubstange mit federnder Schubklinke -> Schaltrad mit
//  29 Sägezähnen unter der Bodenplatte -> Welle mit Passfeder -> Karussell.
//  Unter dem Sägezahnkranz sitzt ein Rastkranz (Dreieckwelle); ein Rastbolzen mit
//  Stahlfeder zieht das Rad aus jeder Zwischenstellung in die nächste Fachstellung
//  (weniger als halb gedrückt -> zurück, mehr als halb -> ganz weiter).
//  Rückstellung der Taste: Kugelschreiberfeder.
//
//  Übernommen aus v0.6 (pillendose.scad): Karussell-Fächer, Glas-Nische mit
//  Trichter, Auffangschale, Deckel. Neu: base, deck, carousel (Bohrung),
//  Schaltrad, Schaltwerk-Träger, Schieber.
//
//  Teile (Auswahl über MPART):
//    "base"      Gehäuseunterteil (ohne Elektronik-Ausbrüche, mit Tastenschlitz)
//    "deck"      Bodenplatte (Wellenloch mit Nut, 3 Senkschrauben für den Träger)
//    "carousel"  Karussell mit Bohrung für die Welle (Passfeder)
//    "lid"       Deckel (unverändert aus v0.6)
//    "wheel"     Schaltrad mit Welle
//    "plate"     Schaltwerk-Träger mit Führung, Rastbolzen-Kanal, Federanschlag
//    "slider"    Taste mit Schubstange und Schubklinke
//    "plunger"   Rastbolzen (mit Druckfeder 0,7 x 7 x 30 mm)
//    "panel"     Elektronik-Panel (Display + Drehgeber), "blank" Blindpanel
//    "assembly" / "exploded" / "mechanism"   Ansichten
//
//  Export:  openscad -D 'MPART="wheel"' -o wheel.stl pillendose-m2.scad
// =====================================================================
include <pillendose.scad>
PART  = "none";          // Teileauswahl der Elektronik-Version abschalten
MPART = "exploded";

/* [Schaltwerk] */
TR_T    = 46;     // Kopfkreisradius Schaltrad
TR_R    = 40;     // Fußkreisradius Schaltrad (Zahnhöhe 6 mm)
TR_H    = 6.2;    // Dicke Sägezahnkranz
DET_H   = 4.8;    // Dicke Rastkranz (unter dem Sägezahnkranz)
DET_RV  = 48;     // Rastkranz: Radius in der Mulde (Fachstellung)
DET_RP  = 53.6;   // Rastkranz: Radius auf der Spitze (halbes Fach), Flanken ca. 45°
DET_A   = 14*360/29;   // Lage des Rastbolzens (links hinten, ungespiegelt)
PL_W    = 6.4;    // Rastbolzen: Breite (Kanal +0,4)
PL_L    = 14;     // Rastbolzen: Länge
DSPR_L  = 24;     // Rastfeder eingebaut (Druckfeder 0,6 x 7 x 30 mm, ca. 0,5 N/mm -> 3..5,7 N)
STROKE  = 11.6;   // Tastenhub = Weg von der Ruhelage bis die Taste an der Wand anliegt
                  // (Simulation: 1 Fach = 12,41°, Klinke fällt ab 10,4 mm ein, Rast bis 13 mm sicher)
MRG     = 1.6;    // Abstand Schubklinke -> Zahnflanke in Ruhe [°] (ca. 1 mm Leerweg)
FING_T  = 1.3;    // Dicke der Federzungen (PETG)
SH_D    = 10;     // Wellendurchmesser
KEY_W   = 3;      // Passfeder Breite
KEY_R   = 8;      // Passfeder Außenradius
KEY_A   = 90;     // Lage der Passfeder (hinten) = Einbaulage Karussell
FIT     = 0.2;    // Passungsspiel

// Höhen im Deck-Bezug: z = 0 ist die Unterseite der Bodenplatte
Z0      = H - DECK_T;         // Lage im Gehäuse
PL_T    = 3;                  // Trägerplatte
PL_TOP  = -13;                // Oberseite Trägerplatte
WH_Z    = PL_TOP + 0.3;       // Unterseite Schaltrad (0,3 mm Anlaufbund)
SL_Z    = [PL_TOP + 0.2, -0.8];          // Schieber unten/oben
SL_X    = [48, 60];                       // Schieber seitlich
WIN_X   = [50.5, 57.5];                   // Federfenster im Schieber
POST_Y  = [-56, -50];                     // Federanschlag am Träger
SPR_L   = 26;                             // Federlänge in Ruhe (Kugelschreiberfeder ca. 30 mm lang, Ø ≤ 6,5)
SL_REAR = -40;                            // Ende Schieberkörper (Ruhe)
CAP     = [20, 6, -16];                   // Tastenkappe: Breite, Dicke, Unterkante (z)
SCREWS  = [[-58, 44], [70, -36], [70, -104]];   // Träger an Bodenplatte (M3x10 Senkkopf)

/* [Nachrüstsatz Erinnerung] */
REED_C  = [71, -89];   // Mitte Reed-Modul KY-021 (liegt flach auf dem Träger, ungespiegelt)
MAG_Y   = REED_C[1] - STROKE;   // Magnet in der Taste: steht bei voll gedrückter Taste neben dem Reed
KO_DISP_X = 52;    // Display (Mitte), rechts neben der Glas-Nische
KO_ENC_X  = 86;    // Drehgeber (Mitte Welle)
/* [Steck-Panel] */
PAN_X     = [34, 100];   // Wandöffnung x (von vorn gesehen rechts der Nische)
PAN_Z     = [75, 110.5];   // Wandöffnung z
PAN_R     = 3;           // Eckradius Öffnung
PAN_FL    = 2.3;         // Kragen außen rundum
PAN_FT    = 1.6;         // Kragendicke (liegt außen auf der Wand)
PAN_CL    = 0.25;        // Spiel Stopfen <-> Öffnung
OLED_PCB  = 27.6;        // Rahmen innen für OLED-Platine 27 x 27 (+0,6 Spiel)
OLED_GL   = 3.0;         // Glas + Platine (Platine sitzt so tief hinter dem Panel)
NUT_AF    = 5.7;         // M3-Mutter Schlüsselweite (+Spiel)
NUT_T     = 2.6;         // M3-Mutter Dicke (+Spiel)
NUT_Z     = H - DECK_T - 10;   // Unterkante Mutternschlitz in den Eckdomen
KO_GAP    = 0.5;   // Trennfuge rund um die Ausbrechteile
KO_TAB    = 1.6;   // Breite der Haltestege (mit Seitenschneider/Cutter durchtrennen)
KO_OPEN   = false;
PANEL_E   = true;  // Ansicht: Elektronik-Panel (true) oder Blindpanel (false) // true = Fenster ausgebrochen (nur für Bilder der Anleitung)

function P(r, a)  = [r*cos(a), r*sin(a)];
function mid(a, b) = (a + b) / 2;

// ---------------------------------------------------------------------
//  Schaltrad-Profil: Sägezähne, Brustflanke radial bei k*SECT, Rücken fällt
//  zum nächsten Zahn ab. Die Geometrie unten ist für Taste rechts / Drehung gegen
//  den Uhrzeigersinn konstruiert und wird an der YZ-Ebene gespiegelt eingebaut:
//  Taste vorne LINKS, Karussell dreht im Uhrzeigersinn, so kommt nach dem Blindfach
//  Fach 1, dann 2 ... (gleiche Nummerierung wie v0.6).
// ---------------------------------------------------------------------
module wheel_profile() {
    polygon([for (k = [0:N-1], i = [0:1]) P(i == 0 ? TR_R : TR_T, k*SECT)]);
}

// Klinken-Nase: Kontaktkante + Rampe, passend in die Zahnlücke
// Schubklinke (Ruhelage, Koordinaten des Gehäuses unter der Bodenplatte)
PU  = [cos(-SECT/2), sin(-SECT/2)];
PC  = P(43, -SECT - MRG);
PA  = PC - 0.9*PU;
PB  = PC + 4.8*PU;
PCC = P(46.6, -SECT - MRG - 0.45*SECT);
P_ANCHOR = [SL_X[0] + 1.2, SL_REAR];

module beam(p1, p2, t = FING_T) {
    hull() { translate(p1) circle(d = t, $fn = 16); translate(p2) circle(d = t, $fn = 16); }
}
module push_pawl_2d() {
    polygon([PA, PB, PCC]);
    beam(mid(PB, PCC), P_ANCHOR);
}
// Rastkranz: Dreieckwelle, Mulden bei k*SECT (Fachstellungen), Spitzen dazwischen.
// Der Rastbolzen zieht das Rad aus JEDER Zwischenstellung in die nächste Mulde.
module detent_profile() {
    polygon([for (k = [0:N-1], i = [0:1]) i == 0 ? P(DET_RV, k*SECT) : P(DET_RP, (k + 0.5)*SECT)]);
}

// =====================================================================
//  SCHALTRAD MIT WELLE (Druck: Zahnseite unten, Welle nach oben, ohne Stützen)
// =====================================================================
SH_TOP = DECK_T + GAP + 7;        // Wellenende im Karussell (Deck-Bezug)
module wheel()  mirror([1,0,0]) wheel_r();
module wheel_r() {
    difference() {
        union() {
            linear_extrude(DET_H + EPS) detent_profile();
            translate([0,0,DET_H]) linear_extrude(TR_H) wheel_profile();
            translate([0,0,-0.3]) cylinder(d = 14, h = 0.3 + EPS);       // Anlaufbund
            cylinder(d = SH_D, h = SH_TOP - WH_Z);                       // Welle
            // Passfeder nur oberhalb der Bodenplatte
            translate([0,0,DECK_T + 0.5 - WH_Z]) rotate(KEY_A)
                translate([0, -KEY_W/2, 0]) cube([KEY_R, KEY_W, SH_TOP - DECK_T - 0.5]);
        }
        // Lagerbohrung für den Zapfen des Trägers
        translate([0,0,-1]) cylinder(d = 6 + 2*FIT, h = 6.5);
        translate([0,0,-0.3-EPS]) cylinder(d1 = 7.4, d2 = 6.4, h = 0.6);
        // Erleichterungen
        for (k = [0:5]) rotate(k*60 + 30) translate([0,0,-1])
            linear_extrude(DET_H + TR_H + 2) hull() {
                translate([14, 0]) circle(d = 7);
                translate([31, 0]) circle(d = 13);
            }
        // Fase oben an der Welle (leichteres Aufsetzen des Karussells)
        translate([0,0,SH_TOP - WH_Z - 1]) difference() {
            cylinder(d = SH_D + 2, h = 2);
            cylinder(d1 = SH_D, d2 = SH_D - 2, h = 1 + EPS);
        }
    }
}

// =====================================================================
//  SCHALTWERK-TRÄGER (hängt mit 3 Schrauben unter der Bodenplatte)
//  Druck: Plattenunterseite auf dem Bett, alles wächst nach oben.
// =====================================================================
RAIL_Y = [-W/2 + WALL + 0.4, -44];
module plate_outline() {
    union() {
        circle(r = 50, $fn = 96);                         // unter Schaltrad und Klinken
        hull() { translate([-40, 0]) circle(r = 10); translate([-62, 26]) square([14, 24]); translate(SCREWS[0]) circle(d = 12); }
        hull() { translate(P(48, DET_A)) circle(r = 8); translate(P(80, DET_A)) circle(r = 8); }
        hull() { circle(r = 12); translate([40, -48]) square([36, 20]); }
        translate([40, RAIL_Y[0]]) square([36, RAIL_Y[1] - RAIL_Y[0] + 16]);
        translate([60, REED_C[1] - 11]) square([22, 22]);           // Ablage Reed-Modul
        for (s = SCREWS) translate(s) circle(d = 12);
    }
}
module plate()  mirror([1,0,0]) plate_r();
module plate_r_body() {
    difference() {
        union() {
            translate([0,0,PL_TOP - PL_T]) linear_extrude(PL_T) plate_outline();
            // Lagerzapfen für das Schaltrad
            translate([0,0,PL_TOP - EPS]) cylinder(d = 6, h = 5.2);
            // Schraubdome bis an die Bodenplatte
            for (s = SCREWS) translate(s) translate([0,0,PL_TOP - EPS]) cylinder(d = 8, h = -PL_TOP + EPS);
            // Führungsschienen links/rechts vom Schieber
            for (x = [[SL_X[0] - 2.0 - FIT, SL_X[0] - FIT], [SL_X[1] + FIT, SL_X[1] + 2.0 + FIT]])
                translate([x[0], RAIL_Y[0], PL_TOP - EPS]) cube([x[1] - x[0], RAIL_Y[1] - RAIL_Y[0], -PL_TOP - 1.5]);
            // Rahmen für das Reed-Modul KY-021 (ca. 15 x 19 mm, flach, Reed zur Taste hin)
            translate([REED_C[0], REED_C[1], PL_TOP - EPS]) linear_extrude(1.6) difference() {
                square([16 + 3, 20 + 3], center = true);
                square([16, 20], center = true);
                translate([-10, 0]) square([6, 12], center = true);     // Seite zur Taste offen
            }
            // Federanschlag (ragt in das Fenster des Schiebers)
            translate([WIN_X[0] + 0.6, POST_Y[0], PL_TOP - EPS]) cube([WIN_X[1] - WIN_X[0] - 1.2, POST_Y[1] - POST_Y[0], -PL_TOP - 1.5]);
        }
        for (s = SCREWS) translate(s) translate([0,0,PL_TOP - PL_T - 1]) cylinder(d = 2.6, h = 20);
        // Fenster in der äußeren Schiene: Magnet lässt sich bei eingebauter Taste einkleben
        translate([SL_X[1] - 1, MAG_Y - 4.5, PL_TOP]) cube([3.3, 9, 20]);
    }
    // Führungskanal für den Rastbolzen (radial), Federanschlag außen, Brücke oben hält den Bolzen
    rotate(DET_A) translate([0, 0, PL_TOP - EPS]) {
        for (sy = [-1, 1]) translate([DET_RP + 1.4, sy*(PL_W/2 + 1) - 1, 0]) cube([DSPR_L + 8 + 6 - 1.4 + 2, 2, CH_H]);
        translate([DET_RV + 6 + DSPR_L, -PL_W/2 - 2, 0]) cube([3, PL_W + 4, CH_H]);            // Federanschlag
        translate([DET_RV + PL_L, -PL_W/2 - 2, CH_H - 1.6]) cube([DSPR_L - 8 + 6, PL_W + 4, 1.6]); // Brücke
    }
}
// Querloch für den Montagestift (Ø 2 mm): Bolzen ganz nach außen drücken, Stift quer durch den
// Kanal stecken -> Nase bleibt hinter dem Stift, Schaltrad lässt sich aufsetzen, Stift ziehen.
PIN_R = DET_RP + 2.5;
module plate_r() {
    difference() {
        plate_r_body();
        rotate(DET_A) translate([PIN_R, 0, PL_TOP + 0.2 + (DET_H - 0.4)/2]) rotate([90,0,0])
            cylinder(d = 2.3, h = PL_W + 10, center = true, $fn = 20);
    }
}
CH_H = DET_H + 1.6;          // Kanalhöhe über der Platte
// Rastbolzen: Nase rund, hinten Bohrung für die Feder. Liegt flach gedruckt.
module plunger_r(open = 0) {           // open = Auslenkung nach außen [mm]
    rotate(DET_A) translate([DET_RV + open, 0, PL_TOP + 0.2]) difference() {
        linear_extrude(DET_H - 0.4) intersection() {
            union() {     // 90°-Keilnase (passt in die Mulde des Rastkranzes), Spitze R 0,6
                translate([0.6*sqrt(2), 0]) offset(r = 0.6, $fn = 16) polygon([[0,0],[6,6],[6,-6]]);
                translate([4, -PL_W/2 + 0.2]) square([PL_L - 4, PL_W - 0.4]);
            }
            translate([-1, -PL_W/2 + 0.2]) square([PL_L + 1, PL_W - 0.4]);
        }
        translate([6, 0, (DET_H - 0.4)/2]) rotate([0, 90, 0]) cylinder(d = 7.4, h = PL_L);   // Federbohrung (oben offen genügt)
        translate([6, -3.7, (DET_H - 0.4)/2]) cube([PL_L, 7.4, 5]);
    }
}
module plunger() mirror([1,0,0]) plunger_r();

// =====================================================================
//  SCHIEBER mit Tastenkappe und Schubklinke
//  Druck: Oberseite (z = -0.8) auf dem Bett, ohne Stützen.
// =====================================================================
SL_FRONT = -W/2 - STROKE;           // Rückseite der Tastenkappe in Ruhe
module slider() mirror([1,0,0]) slider_r();
module slider_r() {
    h = SL_Z[1] - SL_Z[0];
    translate([0,0,SL_Z[0]]) difference() {
        union() {
            linear_extrude(h) {
                translate([SL_X[0], SL_FRONT - EPS]) square([SL_X[1] - SL_X[0], SL_REAR - SL_FRONT + EPS]);
                translate(P_ANCHOR) translate([-1.2, -3]) square([3, 3]);
            }
            // Schubklinke nur in Höhe des Sägezahnkranzes (über dem Rastkranz)
            translate([0, 0, WH_Z + DET_H + 0.3 - SL_Z[0]]) linear_extrude(SL_Z[1] - (WH_Z + DET_H + 0.3)) push_pawl_2d();
        }
        // Federfenster: Feder liegt zwischen Fenster-Vorderkante und Federanschlag
        translate([WIN_X[0], POST_Y[0] - SPR_L, -1]) cube([WIN_X[1] - WIN_X[0], SPR_L + POST_Y[1] - POST_Y[0], h + 2]);
        // Magnettasche (6 x 2 mm) an der Außenseite, für den Nachrüstsatz
        translate([SL_X[1] - 2.2, MAG_Y, h/2]) rotate([0, 90, 0]) difference() {
            cylinder(d = 6.4, h = 3, $fn = 40);
            // 3 Quetschrippen: lichter Durchmesser 5,8 mm -> Magnet 6 mm klemmt ohne Kleber
            for (a = [0, 120, 240]) rotate(a) translate([2.9, -0.4, -1]) cube([1, 0.8, 5]);
        }
        // Federführung: Mulde für das Federende
        translate([mid(WIN_X[0], WIN_X[1]), POST_Y[0] - SPR_L + EPS, h/2]) rotate([90,0,0]) cylinder(d = 5, h = 3);
    }
    // Tastenkappe
    translate([mid(SL_X[0], SL_X[1]) - CAP[0]/2, SL_FRONT - CAP[1], CAP[2]])
        difference() {
            cube([CAP[0], CAP[1], SL_Z[1] - CAP[2]]);
            translate([CAP[0]/2, -EPS, (SL_Z[1] - CAP[2])/2]) rotate([-90,0,0])
                cylinder(d = 10, h = 0.8);                      // Griffmulde
        }
}

// =====================================================================
//  BODENPLATTE (wie v0.6, ohne Motor/Sensor; Wellenloch mit Nut für die Passfeder)
// =====================================================================
module m_deck() {
    post_xy = W/2 - CR + 7;
    difference() {
        union() {
            rbox(W - 2*WALL - 0.6, W - 2*WALL - 0.6, DECK_T, CR - WALL);
            translate([0,0,DECK_T]) ring(R_OUT - 0.4, R_OUT + 2, GAP - 0.3);
        }
        for (sx = [-1,1], sy = [-1,1]) translate([sx*post_xy, sy*post_xy, -EPS]) countersink();
        mirror([1,0,0]) for (s = SCREWS) translate(s) translate([0,0,-EPS]) countersink();
        // Wellenloch + Nut, damit die Passfeder beim Aufsetzen durchpasst
        translate([0,0,-1]) cylinder(d = SH_D + 0.8, h = 10);
        translate([0,0,-1]) rotate(KEY_A) translate([0, -KEY_W/2 - 0.4, 0]) cube([KEY_R + 0.6, KEY_W + 0.8, 10]);
        translate([0,0,-1]) drop_hole(10);
        translate([0, -R_FLANGE - 0.5, DECK_T - 0.6]) linear_extrude(1) polygon([[-3,0],[3,0],[0,-3]]);
    }
}
module countersink() {
    cylinder(d = 3.4, h = 10);
    translate([0,0,DECK_T - 1.7]) cylinder(d1 = 3.4, d2 = 6.6, h = 1.7 + EPS);
}

// =====================================================================
//  KARUSSELL: wie v0.6, Nabe verstärkt, Bohrung mit Nut statt Motorwelle
// =====================================================================
module m_carousel() {
    difference() {
        union() {
            carousel();
            cylinder(d = 24, h = SHAFT_LEN + 3);
        }
        translate([0,0,-EPS]) cylinder(d = SH_D + 2*FIT, h = SH_TOP - DECK_T - GAP + 0.6);
        translate([0,0,-EPS]) rotate(KEY_A) translate([0, -KEY_W/2 - FIT, 0])
            cube([KEY_R + FIT, KEY_W + 2*FIT, SH_TOP - DECK_T - GAP + 0.6]);
        translate([0,0,-EPS]) cylinder(d1 = SH_D + 2, d2 = SH_D + 2*FIT, h = 1);
    }
}

// =====================================================================
//  GEHÄUSE-UNTERTEIL: v0.6 ohne Display/Drehknopf/USB/Piezo, mit Tastenschlitz
// =====================================================================
module m_base() {
    post_xy = W/2 - CR + 7;
    catch_lip();
    difference() {
        union() {
            difference() {
                rbox(W, W, H, CR);
                translate([0,0,FLOOR]) rbox(W - 2*WALL, W - 2*WALL, H, CR - WALL);
                translate([0,0,H-4]) difference() {
                    rbox(W + 2, W + 2, 5, CR);
                    translate([0,0,-1]) rbox(W - WALL, W - WALL, 7, CR - WALL/2);
                }
            }
            for (sx = [-1,1], sy = [-1,1])
                translate([sx*post_xy, sy*post_xy, 0]) cylinder(d = 10, h = H - DECK_T);
            glass_bay_solid();
            cable_clips();
        }
        for (sx = [-1,1], sy = [-1,1]) translate([sx*post_xy, sy*post_xy, 0]) {
            translate([0, 0, H - 30]) cylinder(d = 3.4, h = 40, $fn = 20);          // Durchgang M3
            // Mutternschlitz, zur Gehäusemitte hin offen (Mutter M3 seitlich einschieben)
            rotate(atan2(-sy, -sx)) translate([0, -NUT_AF/2, NUT_Z]) cube([10, NUT_AF, NUT_T]);
            translate([0, 0, NUT_Z]) rotate(30) cylinder(d = NUT_AF/cos(30), h = NUT_T, $fn = 6);
        }
        glass_bay_void();
        // vorne: Öffnung für das Steck-Panel (Blindpanel oder Elektronik-Panel); hinten USB-Ausbruch
        panel_opening();
        knockouts();
        // Schallschlitze für den Summer (seitlich, stören auch ohne Elektronik nicht)
        for (i = [-2:2]) translate([W/2 - WALL - 1, i*7 + 20, 20]) cube([WALL + 2, 3, 22]);
        // Tastenschlitz: nach oben offen, damit das vormontierte Schaltwerk von oben eingesetzt
        // werden kann; oben deckt der Deckelrand den Schlitz ab
        mirror([1,0,0]) translate([SL_X[0] - 0.6, -W/2 - 1, Z0 + SL_Z[0] - 0.4]) cube([SL_X[1] - SL_X[0] + 1.2, WALL + 2, 20]);
    }
}

// Ausbrechteil: Fuge rundum, an 4 Stegen gehalten
module ko_rect(w, h) {
    if (KO_OPEN) square([w + 2*KO_GAP, h + 2*KO_GAP], center = true);
    else difference() {
        square([w + 2*KO_GAP, h + 2*KO_GAP], center = true);
        square([w, h], center = true);
        for (r = [0, 90]) rotate(r) square([KO_TAB, max(w, h) + 4], center = true);
    }
}
module ko_round(d) {
    if (KO_OPEN) circle(d = d + 2*KO_GAP, $fn = 48);
    else difference() {
        circle(d = d + 2*KO_GAP, $fn = 48);
        circle(d = d, $fn = 48);
        for (r = [0, 90]) rotate(r) square([KO_TAB, d + 4], center = true);
    }
}
module knockouts() {
    // hinten: USB-C-Langloch wie v0.6
    translate([0, W/2 - WALL - 1, 19]) rotate([-90,0,0]) linear_extrude(WALL + 2)
        if (KO_OPEN) offset(2 + KO_GAP) square([10, 14], center = true);
        else difference() {
            offset(2 + KO_GAP) square([10, 14], center = true);
            offset(2) square([10, 14], center = true);
            for (r = [0, 90]) rotate(r) square([KO_TAB, 30], center = true);
        }
}

// =====================================================================
//  STECK-PANEL (vorne rechts). Druck: Kragen (Außenseite) aufs Bett, ohne Stützen.
//  Koordinaten: x/z wie Gehäuse, y = 0 ist die Außenfläche der Vorderwand, +y nach innen.
// =====================================================================
module pan_shape(o = 0) {
    translate([PAN_X[0], PAN_Z[0]]) offset(r = PAN_R + o, $fn = 32) offset(delta = -PAN_R)
        square([PAN_X[1] - PAN_X[0], PAN_Z[1] - PAN_Z[0]]);
}
module panel_opening() {
    translate([0, -W/2 + WALL + 1, 0]) rotate([90,0,0]) linear_extrude(WALL + 2) pan_shape();
}
HOOK_X = [44, 92];          // Lage der Rasthaken (oben und unten)
HOOK = [10, 1.2, 7, 1.0];   // Breite, Dicke, freie Länge hinter der Wand, Nasenhöhe
// Rampe (Keil) entlang y: Höhe hmax bei y0, 0 bei y1; in +z gebaut
module ramp(w, y0, y1, hmax) hull() { translate([0, y0, 0]) cube([w, 0.01, hmax]); translate([0, y1 - 0.01, 0]) cube([w, 0.01, 0.01]); }
module panel(electronic = true) {
    zt = PAN_Z[1] - PAN_CL; zb = PAN_Z[0] + PAN_CL;
    difference() {
        union() {
            // Kragen außen (liegt auf der Wand) + Stopfen in der Öffnung
            translate([0, -PAN_FT, 0]) rotate([-90,0,0]) mirror([0,1,0]) linear_extrude(PAN_FT) pan_shape(PAN_FL);
            rotate([-90,0,0]) mirror([0,1,0]) linear_extrude(WALL) pan_shape(-PAN_CL);
            // Rasthaken: Zunge bündig mit Ober-/Unterkante, Nase greift hinter die Wand
            for (x = HOOK_X) {
                translate([x - HOOK[0]/2, 0, zt - HOOK[1]]) {
                    cube([HOOK[0], WALL + HOOK[2], HOOK[1]]);
                    translate([0, 0, HOOK[1]]) ramp(HOOK[0], WALL + 0.3, WALL + HOOK[2], HOOK[3]);
                }
                translate([x - HOOK[0]/2, 0, zb]) {
                    cube([HOOK[0], WALL + HOOK[2], HOOK[1]]);
                    mirror([0,0,1]) ramp(HOOK[0], WALL + 0.3, WALL + HOOK[2], HOOK[3]);
                }
            }
            if (electronic) {
                // Rahmen für das OLED (Platine 27 x 27): Glas liegt am Panel, Platine rastet hinter 2 Nasen
                translate([KO_DISP_X, WALL, UI_Z]) {
                    difference() {
                        translate([-OLED_PCB/2 - 1.2, -0.5, -OLED_PCB/2 - 1.2]) cube([OLED_PCB + 2.4, OLED_GL + 1.9, OLED_PCB + 2.4]);
                        translate([-OLED_PCB/2, -1, -OLED_PCB/2]) cube([OLED_PCB, OLED_GL + 5, OLED_PCB]);
                        translate([-OLED_PCB/2 + 3, -1, OLED_PCB/2 - 1]) cube([OLED_PCB - 6, OLED_GL + 5, 3]);   // Stiftleiste oben
                    }
                    for (m = [0, 1]) mirror([m, 0, 0]) hull() {     // Rastnasen links/rechts, Fangseite zum Panel
                        translate([-OLED_PCB/2 - 0.01, OLED_GL + 0.05, -5]) cube([0.51, 0.01, 10]);
                        translate([-OLED_PCB/2 - 0.01, OLED_GL + 1.38, -5]) cube([0.02, 0.01, 10]);
                    }
                }
            }
        }
        // Hakenzungen vom Stopfen freischneiden (federn bis zum Kragen)
        for (x = HOOK_X) {
            translate([x - HOOK[0]/2 - 0.6, 0.6, zt - HOOK[1] - 1.0]) cube([HOOK[0] + 1.2, WALL, 1.0]);
            translate([x - HOOK[0]/2 - 0.6, 0.6, zb + HOOK[1]]) cube([HOOK[0] + 1.2, WALL, 1.0]);
            for (dx = [-HOOK[0]/2 - 0.6, HOOK[0]/2]) {
                translate([x + dx, 0.6, zt - HOOK[1] - 1.0]) cube([0.6, WALL, HOOK[1] + 1.1]);
                translate([x + dx, 0.6, zb - 0.1]) cube([0.6, WALL, HOOK[1] + 1.1]);
            }
        }
        if (electronic) {
            translate([KO_DISP_X, 0, UI_Z + 2.5]) cube([25.5, 2*(WALL + PAN_FT) + 2, 14.5], center = true);  // Sichtfenster
            translate([KO_ENC_X, -PAN_FT - 1, UI_Z]) rotate([-90,0,0]) cylinder(d = 7.4, h = WALL + PAN_FT + 2, $fn = 40);
        }
        // Griffkerbe am unteren Kragenrand (zum Abhebeln des Panels)
        translate([(PAN_X[0] + PAN_X[1])/2, -PAN_FT - 0.01, PAN_Z[0] - PAN_FL]) rotate([-90,0,0]) cylinder(d = 8, h = 0.8, $fn = 30);
    }
}
module panel_in_place(electronic = true) translate([0, -W/2, 0]) panel(electronic);

// Kabelclips auf dem Boden: Bügel, unter die man die Kabel schiebt
CLIPS = [[70, -96, 0], [-96, -70, 90], [-96, 40, 90]];
module cable_clips() {
    for (c = CLIPS) translate([c[0], c[1], FLOOR - EPS]) rotate(c[2]) difference() {
        translate([-6, -4, 0]) cube([12, 8, 8]);
        translate([-4.5, -5, -1]) cube([9, 10, 7]);
        translate([-1, -5, 6]) cube([2, 10, 3]);    // Einführschlitz oben (Kabel von oben einclipsen)
    }
}

// =====================================================================
//  Ansichten
// =====================================================================
module mechanism(press = 0) {          // Schaltwerk im Gehäuse-Bezug
    rot = press * (SECT + 1.79) / STROKE;   // Simulationsergebnis: 14,2° bei vollem Hub
    translate([0,0,Z0]) mirror([1,0,0]) {
        color([0.25, 0.55, 0.85]) plate_r();
        color([0.95, 0.75, 0.15]) translate([0,0,WH_Z]) rotate(rot) wheel_r();
        phi = rot - floor(rot / SECT + 0.5) * SECT;              // Abstand zur nächsten Mulde
        open = 0.86 * abs(phi);                                  // aus Simulation (ca. 0,86 mm/°)
        color([0.3, 0.75, 0.35]) plunger_r(open);
        color("silver") rotate(DET_A) translate([DET_RV + 6 + open, 0, PL_TOP + 0.2 + (DET_H - 0.4)/2])
            rotate([0, 90, 0]) spring(DSPR_L - open, d = 6.6, w = 0.7, n = 9);
        color([0.85, 0.2, 0.2]) translate([0, press, 0]) slider_r();
        color("silver") translate([mid(WIN_X[0], WIN_X[1]), POST_Y[0] - SPR_L + press, mid(SL_Z[0], SL_Z[1])])
            rotate([-90,0,0]) spring(SPR_L - press);
    }
}
module spring(l, d = 5.5, w = 0.5, n = 12) {
    for (i = [0:n*12-1]) hull() {
        a1 = i*30; a2 = (i+1)*30;
        translate([d/2*cos(a1), d/2*sin(a1), l*i/(n*12)]) sphere(d = w, $fn = 6);
        translate([d/2*cos(a2), d/2*sin(a2), l*(i+1)/(n*12)]) sphere(d = w, $fn = 6);
    }
}
module m_assembly(ex = 0, press = 0) {
    color("lightgrey") m_base();
    color([0.95, 0.5, 0.15]) panel_in_place(PANEL_E);
    translate([0,0,ex*0.25]) mechanism(press);
    color("white") translate([0, 0, Z0 + ex*0.6]) m_deck();
    color("orange", 0.95) translate([0, 0, H + GAP + ex*1.3]) rotate(-press * (SECT + 1.79) / STROKE) m_carousel();
    color("lightblue", 0.35) translate([0, 0, H + ex*2.3]) lid();
}

if (MPART == "base")           m_base();
else if (MPART == "deck")      m_deck();
else if (MPART == "carousel")  m_carousel();
else if (MPART == "lid")       translate([0,0,LID_IN_H + 2]) rotate([180,0,0]) lid();
else if (MPART == "wheel")     wheel();
else if (MPART == "plate")     translate([0,0,-(PL_TOP - PL_T)]) plate();
else if (MPART == "plunger")   translate([0,0,-(PL_TOP + 0.2)]) plunger();
else if (MPART == "slider")    translate([0,0,SL_Z[1]]) rotate([180,0,0]) slider();   // Oberseite aufs Bett
else if (MPART == "assembly")  m_assembly(0);
else if (MPART == "exploded")  m_assembly(40);
else if (MPART == "mechanism") mechanism(0);
else if (MPART == "pressed")   mechanism(STROKE);
else if (MPART == "unit")      { translate([0,0,Z0]) m_deck(); mechanism(0); }   // Bodenplatte + Schaltwerk (Anleitung)
else if (MPART == "pressed_all") m_assembly(0, STROKE);
else if (MPART == "panel")     translate([0, 0, 0]) rotate([90,0,0]) translate([0, PAN_FT, 0]) panel(true);    // Kragen aufs Bett
else if (MPART == "blank")     rotate([90,0,0]) translate([0, PAN_FT, 0]) panel(false);
