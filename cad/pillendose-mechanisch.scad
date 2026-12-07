// =====================================================================
//  Pillendose M1  –  rein mechanische Version (ohne Strom, ohne Elektronik)
//
//  Ein Druck auf die Taste vorne rechts dreht das Karussell um genau ein Fach
//  weiter. Prinzip: Schubstange mit federnder Schubklinke -> Schaltrad mit
//  29 Sägezähnen unter der Bodenplatte -> Welle mit Passfeder -> Karussell.
//  Eine zweite federnde Klinke (Sperrklinke) verhindert das Zurückdrehen und
//  legt die Raststellung fest. Rückstellung der Taste: Kugelschreiberfeder.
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
//    "plate"     Schaltwerk-Träger mit Sperrklinke, Führung, Federanschlag
//    "slider"    Taste mit Schubstange und Schubklinke
//    "assembly" / "exploded" / "mechanism"   Ansichten
//
//  Export:  openscad -D 'MPART="wheel"' -o wheel.stl pillendose-mechanisch.scad
// =====================================================================
include <pillendose.scad>
PART  = "none";          // Teileauswahl der Elektronik-Version abschalten
MPART = "exploded";

/* [Schaltwerk] */
TR_T    = 46;     // Kopfkreisradius Schaltrad
TR_R    = 40;     // Fußkreisradius Schaltrad (Zahnhöhe 6 mm)
TR_H    = 6;      // Dicke Schaltrad
STROKE  = 11.6;   // Tastenhub = Weg von der Ruhelage bis die Taste an der Wand anliegt
                  // (Simulation: 1 Fach = 12,41°, Klinke fällt ab 10,4 mm ein, Rast bis 13 mm sicher)
MRG     = 1.6;    // Abstand Schubklinke -> Zahnflanke in Ruhe [°] (ca. 1 mm Leerweg)
FIX_M   = 0.15;   // Spiel Sperrklinke -> Zahnflanke in Raststellung [°]
FING_T  = 1.3;    // Dicke der Federzungen (PETG)
SH_D    = 10;     // Wellendurchmesser
KEY_W   = 3;      // Passfeder Breite
KEY_R   = 8;      // Passfeder Außenradius
KEY_A   = 90;     // Lage der Passfeder (hinten) = Einbaulage Karussell
FIT     = 0.2;    // Passungsspiel

// Höhen im Deck-Bezug: z = 0 ist die Unterseite der Bodenplatte
Z0      = H - DECK_T;         // Lage im Gehäuse
PL_T    = 3;                  // Trägerplatte
PL_TOP  = -10;                // Oberseite Trägerplatte
WH_Z    = PL_TOP + 0.3;       // Unterseite Schaltrad (0,3 mm Anlaufbund)
SL_Z    = [PL_TOP + 0.2, -0.8];          // Schieber unten/oben
SL_X    = [48, 60];                       // Schieber seitlich
WIN_X   = [50.5, 57.5];                   // Federfenster im Schieber
POST_Y  = [-56, -50];                     // Federanschlag am Träger
SPR_L   = 26;                             // Federlänge in Ruhe (Kugelschreiberfeder ca. 30 mm lang, Ø ≤ 6,5)
SL_REAR = -40;                            // Ende Schieberkörper (Ruhe)
CAP     = [20, 6, -16];                   // Tastenkappe: Breite, Dicke, Unterkante (z)
SCREWS  = [[-58, 44], [70, -36], [70, -104]];   // Träger an Bodenplatte (M3x10 Senkkopf)

/* [Nachrüstsatz Erinnerung: Ausbrechfenster im Gehäuse] */
KO_DISP_X = 50;    // Display-Fenster (rechts neben der Glas-Nische)
KO_ENC_X  = 85;    // Drehgeber
KO_GAP    = 0.5;   // Trennfuge rund um die Ausbrechteile
KO_TAB    = 1.6;   // Breite der Haltestege (mit Seitenschneider/Cutter durchtrennen)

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
// Sperrklinke an Zahn 14 (links hinten)
FA  = P(41.2, 14*SECT - FIX_M);
FB  = P(47.8, 14*SECT - FIX_M);
FCC = P(46.6, 14*SECT - FIX_M - 0.45*SECT);
F_ANCHOR = [-50.5, 33];

module beam(p1, p2, t = FING_T) {
    hull() { translate(p1) circle(d = t, $fn = 16); translate(p2) circle(d = t, $fn = 16); }
}
module push_pawl_2d() {
    polygon([PA, PB, PCC]);
    beam(mid(PB, PCC), P_ANCHOR);
}
module fix_pawl_2d() {
    polygon([FA, FB, FCC]);
    beam(mid(FB, FCC), F_ANCHOR);
}

// =====================================================================
//  SCHALTRAD MIT WELLE (Druck: Zahnseite unten, Welle nach oben, ohne Stützen)
// =====================================================================
SH_TOP = DECK_T + GAP + 7;        // Wellenende im Karussell (Deck-Bezug)
module wheel()  mirror([1,0,0]) wheel_r();
module wheel_r() {
    difference() {
        union() {
            linear_extrude(TR_H) wheel_profile();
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
            linear_extrude(TR_H + 2) hull() {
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
        hull() { circle(r = 12); translate([40, -48]) square([36, 20]); }
        translate([40, RAIL_Y[0]]) square([36, RAIL_Y[1] - RAIL_Y[0] + 16]);
        for (s = SCREWS) translate(s) circle(d = 12);
    }
}
module plate()  mirror([1,0,0]) plate_r();
module plate_r() {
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
            // Federanschlag (ragt in das Fenster des Schiebers)
            translate([WIN_X[0] + 0.6, POST_Y[0], PL_TOP - EPS]) cube([WIN_X[1] - WIN_X[0] - 1.2, POST_Y[1] - POST_Y[0], -PL_TOP - 1.5]);
        }
        // Freischnitt: die Sperrklinke steht frei in einem Schlitz und kann nach außen federn
        translate([0,0,PL_TOP - PL_T - 1]) linear_extrude(PL_T + 2) offset(0.7) hull() {
            fix_pawl_2d();
            translate(F_ANCHOR) rotate(-14) translate(-F_ANCHOR) fix_pawl_2d();
        }
        for (s = SCREWS) translate(s) translate([0,0,PL_TOP - PL_T - 1]) cylinder(d = 2.6, h = 20);
    }
    // Sperrklinke (vom Druckbett an, nur am Sockel mit der Platte verbunden)
    translate([0,0,PL_TOP - PL_T]) difference() {
        linear_extrude(-PL_TOP + PL_T - 1.5) {
            fix_pawl_2d();
            translate(F_ANCHOR) translate([-7, -1]) square([8, 14]);
        }
        translate(SCREWS[0]) translate([0,0,-1]) cylinder(d = 2.6, h = 20);
    }
}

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
                push_pawl_2d();
                translate(P_ANCHOR) translate([-1.2, -3]) square([3, 3]);
            }
        }
        // Federfenster: Feder liegt zwischen Fenster-Vorderkante und Federanschlag
        translate([WIN_X[0], POST_Y[0] - SPR_L, -1]) cube([WIN_X[1] - WIN_X[0], SPR_L + POST_Y[1] - POST_Y[0], h + 2]);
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
                translate([sx*post_xy, sy*post_xy, 0]) cylinder(d = 9, h = H - DECK_T);
            glass_bay_solid();
        }
        for (sx = [-1,1], sy = [-1,1])
            translate([sx*post_xy, sy*post_xy, H - 16]) cylinder(d = 2.6, h = 20);
        glass_bay_void();
        // Ausbrechfenster für den Nachrüstsatz (bleiben ohne Elektronik geschlossen)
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
    difference() {
        square([w + 2*KO_GAP, h + 2*KO_GAP], center = true);
        square([w, h], center = true);
        for (r = [0, 90]) rotate(r) square([KO_TAB, max(w, h) + 4], center = true);
    }
}
module ko_round(d) {
    difference() {
        circle(d = d + 2*KO_GAP, $fn = 48);
        circle(d = d, $fn = 48);
        for (r = [0, 90]) rotate(r) square([KO_TAB, d + 4], center = true);
    }
}
module knockouts() {
    // vorne: Display 25 x 14 mm, Drehgeber Ø 7,5 mm (wie v0.6)
    translate([KO_DISP_X, -W/2 - 1, UI_Z]) rotate([-90,0,0]) linear_extrude(WALL + 2) ko_rect(25, 14);
    translate([KO_ENC_X,  -W/2 - 1, UI_Z]) rotate([-90,0,0]) linear_extrude(WALL + 2) ko_round(7.5);
    // hinten: USB-C-Langloch wie v0.6
    translate([0, W/2 - WALL - 1, 19]) rotate([-90,0,0]) linear_extrude(WALL + 2)
        difference() {
            offset(2 + KO_GAP) square([10, 14], center = true);
            offset(2) square([10, 14], center = true);
            for (r = [0, 90]) rotate(r) square([KO_TAB, 30], center = true);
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
else if (MPART == "slider")    translate([0,0,SL_Z[1]]) rotate([180,0,0]) slider();   // Oberseite aufs Bett
else if (MPART == "assembly")  m_assembly(0);
else if (MPART == "exploded")  m_assembly(40);
else if (MPART == "mechanism") mechanism(0);
else if (MPART == "pressed")   mechanism(STROKE);
else if (MPART == "pressed_all") m_assembly(0, STROKE);
