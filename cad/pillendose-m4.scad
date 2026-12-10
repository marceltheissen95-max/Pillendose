// =====================================================================
//  Pillendose M4  –  flach, alles gesteckt/geklickt, Auswurf seitlich (Basis: M3)
//
//  Wünsche (10.12.2026):
//   * Alle Module steckbar, Klickverbindungen statt Schrauben (kein Gewinde in PETG).
//   * Fach nur noch halb so groß: 17,5 cm³ statt 35 cm³.
//   * Anderer Auswurf, deutlich flacher (M3: ca. 166 mm hoch).
//
//  Prinzip:
//   * Die Fächer haben keinen eigenen Boden. Sie laufen über einen feststehenden
//     45°-Kegelboden, der nach außen abfällt. Die Tabletten liegen dadurch immer an der
//     Außenwand. Vorne ist in der Außenwand ein Fenster: steht ein Fach davor, rutschen
//     seine Tabletten über eine kurze Rutsche in die vorne eingesteckte Ausgabeschale.
//     Kein Trichter, keine Glas-Nische mehr -> Gesamthöhe ca. 65 mm.
//   * Schaltwerk unverändert (Schaltrad, Rastbolzen, Taste aus M2/M3, nur flacher eingebaut).
//     Der Schaltwerk-Träger ist jetzt der Boden des Sockels (keine 3 Schrauben mehr).
//
//  Teile (Auswahl über M4PART), alle für Bambu Lab A1, PETG, ohne Stützen:
//    "sockel"   Unterteil: Boden mit Schaltwerk-Führungen, Rand mit 4 Rastzungen
//    "trog"     Fachboden: Deckplatte, 45°-Kegel, Außenwand mit Auswurffenster und Rutsche
//    "carousel" Fächerrad (28 Fächer + Blindfach, kopfüber drucken)
//    "lid"      Deckel (transparent, klickt auf die Außenwand)
//    "tray"     Ausgabeschale (Schwalbenschwanz, von oben einschieben)
//    "wheel", "plunger", "slider"   Schaltwerk wie M3 (Taste: Kappe an neuen Radius angepasst)
//    "erkerlid"  Deckel des Elektronik-Erkers (Erker selbst ist Teil des Sockels)
//    "assembly" / "exploded" / "section" / "pressed"   Ansichten
//
//  Export:  openscad -D 'M4PART="trog"' -o trog.stl pillendose-m4.scad
// =====================================================================
include <pillendose-m3.scad>
/* [Gehäuse] (nach dem include, damit die Werte aus M3 überschrieben werden) */
R3      = 103.2;   // Außenradius Sockel (Ø 206,4; Taste/Rutsche beziehen sich darauf)
WALL3   = 1.6;     // Wand Sockelrand
HOOD_T  = 1;
SCREWS  = [[-58, 44], [70, -36], [70, -60]];   // nur noch Stützen im Sockel (keine Schrauben)
REED_C  = [35.5, -78];   // Reed-Modul innen neben der Taste (an den kleineren Radius angepasst)       // (M3-Haube, hier nicht benutzt; nur für die M3-Prüfung)
MPART  = "none";
M3PART = "none";
M4PART = "exploded";

// Höhenbezug: z = 0 Tischfläche. Z0 = Unterseite der Fach-Deckplatte (wie M2: "Deck-Bezug").
Z0      = 16;      // Schaltwerk braucht 16 mm unter der Deckplatte (Träger-Unterseite = Tisch)
DECK_T  = 2;       // Deckplatte des Trogs
CAP     = [20, 6, -15];   // Tastenkappe 1 mm über dem Tisch
SH_TOP  = DECK_T + GAP + 18;   // Welle 18 mm in die Nabe (Nabe ist jetzt lang)

/* [Fächer] */
R_W     = 100;     // Innenfläche der Außenwand (Tabletten liegen hier an)
R_TW    = 101.4;   // Außenfläche der Trogwand
R_IN4   = 62;      // Innenring der Fächer
R_P     = R_W - 0.6;   // Rippenspitzen
SLOPE_Z = 4.5;     // Kegeloberfläche an der Außenwand über Z0 (45° nach innen steigend)
CONE_T  = 1.2;     // Kegelwand (senkrecht zur Fläche, 3 Linien)
CL      = 0.6;     // Luft Rippe <-> Kegel / Wand
POCKET4 = 45;      // Fachhöhe über der Kegelkante außen -> 17,5 cm³ (siehe fach_volumen())
Z_TOP   = Z0 + SLOPE_Z + POCKET4 + 1;   // Oberkante Fächerrad
Z_WALL  = Z_TOP + 0.8;                  // Oberkante Trogwand (Deckel liegt auf)
FL_W    = 5;       // Nummernkranz oben außen
WIN_H   = 24;      // Höhe Auswurffenster
function zc(r) = Z0 + SLOPE_Z + (R_W - r);      // Kegeloberfläche
// Auswurffenster: so breit wie möglich, Nachbarfächer bleiben zu
WIN_A   = SECT/2 - (RIB/2) / (PI*R_W/180) - 0.6;
SPOUT_A = WIN_A + 1.6/(PI*R_W/180)*1.0 + 1.0;   // Rutsche mit Seitenwangen
function zl(r) = Z0 + SLOPE_Z - (r - R_W);      // Rutschenlinie (45° nach außen)

/* [Verriegelung Deckel] */
LOCK_A    = -150;    // Lage der Lasche (vorne links neben der Taste, frei von Fenster und Erker)
LOCK_HOLE = true;    // Loch Ø 5 in der Öse für Vorhängeschloss/Plombe (false = Öse ohne Loch)
LOCK_W    = 22;      // Breite der Deckellasche
LOCK_H    = 14;      // Länge der Deckellasche unter der Schürze
/* [Steckverbindungen] */
TONGUES = [10, 90, 170, 215];   // Rastzungen Sockel -> Trog (Winkel)
RIM_H   = 6;                    // Sockelrand ragt über Z0 (Führung + Rastung)
TRAY_R  = R3 + 4.4;             // Rückfläche Ausgabeschale
ERK_A   = -35;                  // Elektronik-Erker vorne rechts
ERK     = [84, 40, 56];         // Breite, Tiefe vor der Sockelwand, Höhe
EW      = 1.6;                  // Wand Erker
DT      = [14, 20, 3.5];        // Schwalbenschwanz: Breite innen, außen, Tiefe
DT_CL   = 0.3;

assert(2*R3 <= BED, "Sockel zu groß für das A1");
assert(2*R_P <= BED, "Fächerrad zu groß für das A1");

// ---------------------------------------------------------------------
//  Hilfsmodule
// ---------------------------------------------------------------------
module at_angle(a, r) rotate(a - 90) translate([0, r, 0]) children();   // lokal: +y radial nach außen
module annulus(r1, r2, h) linear_extrude(h) difference() { circle(r = r2, $fn = 256); circle(r = r1, $fn = 256); }
module sector2d(r, a1, a2, r0 = 0) polygon(concat(
    r0 > 0 ? [for (i = [24:-1:0]) let(a = a1 + (a2 - a1)*i/24) r0*[cos(a), sin(a)]] : [[0,0]],
    [for (i = [0:24]) let(a = a1 + (a2 - a1)*i/24) r*[cos(a), sin(a)]]));
module dovetail2d(cl = 0) polygon([[-DT[0]/2 - cl, -0.01], [DT[0]/2 + cl, -0.01], [DT[1]/2 + cl, DT[2] + cl], [-DT[1]/2 - cl, DT[2] + cl]]);

// Fachvolumen numerisch (Kontrolle): Fläche über Kegel bis Oberkante minus Rippe
function fach_volumen(n = 200) = let(dr = (R_W - R_IN4)/n)
    sum([for (i = [0:n-1]) let(r = R_IN4 + (i + 0.5)*dr, h = (Z_TOP - 1.6*0) - zc(r))
        (h > 0 ? h : 0) * (2*PI*r/N - RIB) * dr]);
function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);
echo(str("M4 Fachvolumen [cm³]: ", fach_volumen()/1000, "  Gesamthöhe ohne Deckel [mm]: ", Z_WALL));

// =====================================================================
//  SOCKEL: Boden = Schaltwerk-Träger, Rand mit Rastzungen, Rutschenblock, Steckaufnahmen
// =====================================================================
FLOOR_RING4 = 8;
module sockel_floor_2d() intersection() { circle(r = R3, $fn = 256); union() {
    mirror([1,0,0]) plate_outline();
    difference() { circle(r = R3, $fn = 256); circle(r = R3 - FLOOR_RING4, $fn = 256); }
    for (a = [45, 135, 225, 315]) rotate(a) translate([0, -4]) square([R3 - 2, 8]);   // Speichen
    for (s = SCREWS) translate([-s[0], s[1]]) circle(d = 12);
} }
// Schaltwerk-Funktionsteile (aus M3, ohne Schrauben), Deck-Bezug, ungespiegelt
module sockel_mech_r() {
    difference() {
        union() {
            translate([0,0,PL_TOP - EPS]) cylinder(d = 6, h = 5.2);                         // Lagerzapfen Schaltrad
            for (s = SCREWS) translate(s) translate([0,0,PL_TOP - EPS]) cylinder(d = 8, h = -PL_TOP - 0.2 + EPS);  // Stützen (keine Schrauben)
            intersection() {
                for (x = [[SL_X[0] - 2.0 - FIT, SL_X[0] - FIT], [SL_X[1] + FIT, SL_X[1] + 2.0 + FIT]])
                    translate([x[0], RAIL_Y[0], PL_TOP - EPS]) cube([x[1] - x[0], RAIL_Y[1] - RAIL_Y[0], -PL_TOP - 1.5]);
                translate([0,0,-50]) cylinder(r = R3 - WALL3 + EPS, h = 100, $fn = 256);
            }
            translate([REED_C[0], REED_C[1], PL_TOP - EPS]) linear_extrude(1.6) difference() {
                square([16 + 3, 20 + 3], center = true);
                square([16, 20], center = true);
                translate([10, 0]) square([6, 12], center = true);
            }
            translate([WIN_X[0] + 0.6, POST_Y[0], PL_TOP - EPS]) cube([WIN_X[1] - WIN_X[0] - 1.2, POST_Y[1] - POST_Y[0], -PL_TOP - 1.5]);
        }
        translate([SL_X[0] - 2.3 - FIT, MAG_Y - 4.5, PL_TOP]) cube([3.3, 9, 20]);   // Magnetfenster
    }
    rotate(DET_A) translate([0, 0, PL_TOP - EPS]) difference() {
        union() {
            for (sy = [-1, 1]) translate([DET_RP + 1.4, sy*(PL_W/2 + 1) - 1, 0]) cube([DSPR_L + 8 + 6 - 1.4 + 2, 2, CH_H]);
            translate([DET_RV + 6 + DSPR_L, -PL_W/2 - 2, 0]) cube([3, PL_W + 4, CH_H]);
            translate([DET_RV + PL_L, -PL_W/2 - 2, CH_H - 1.6]) cube([DSPR_L - 8 + 6, PL_W + 4, 1.6]);
        }
        translate([PIN_R, 0, 0.2 + (DET_H - 0.4)/2]) rotate([90,0,0]) cylinder(d = 2.3, h = PL_W + 10, center = true, $fn = 20);
    }
}
SL_SLOT_A = [atan2(-R3, -(SL_X[1] + 1)), atan2(-R3, -(SL_X[0] - 1))];
module sockel() {
    difference() {
        union() {
            linear_extrude(PL_T) sockel_floor_2d();
            annulus(R3 - WALL3, R3, Z0 + RIM_H);
            translate([0,0,Z0]) mirror([1,0,0]) sockel_mech_r();
            // Auflage für die Trog-Deckplatte: Konsolen innen am Rand (45° darunter, stützenfrei)
            for (a = [-60, -20, 30, 60, 120, 145, 190, 222]) rotate(a) hull() {
                translate([R3 - WALL3 - 3, -6, Z0 - 2]) cube([3 + EPS, 12, 2]);
                translate([R3 - WALL3 - EPS, -6, Z0 - 5]) cube([EPS, 12, 1]);
            }
            sockel_chute();
            erker();
            cable_clips4();
        }
        // Tastenschlitz (oben offen, die Trogwand dahinter schließt ihn ab)
        mirror([1,0,0]) translate([SL_X[0] - 0.6, -R3 - 1, Z0 + SL_Z[0] - 0.4]) cube([SL_X[1] - SL_X[0] + 1.2, 30, 40]);
        // Aussparung für die Rutsche des Trogs (zugleich Verdrehsicherung)
        translate([0,0,Z0 - 0.3]) linear_extrude(20) intersection() { sector2d(R3 + 1, -90 - SPOUT_A - 0.8, -90 + SPOUT_A + 0.8, R3 - WALL3 - 0.5); circle(r = R3 + 0.01, $fn = 256); }
        // Rastzungen: Fenster + 2 Schlitze, Zunge federt nach außen
        for (a = TONGUES) rotate(a) {
            translate([R3 - WALL3 - 1, -6, Z0 + 2]) cube([WALL3 + 2, 12, 2.6]);               // Fenster für die Rastnase
            for (s = [-1, 1]) translate([R3 - WALL3 - 1, s*7 - 0.6, Z0 - 6]) cube([WALL3 + 2, 1.2, 20]);
        }
        erker_void();
        // Schallschlitze nicht nötig (Summer sitzt im Modul)
    }
}
// Rutschenblock vorne außen: setzt die 45°-Rutsche fort, trägt den Schwalbenschwanz der Schale
module sockel_chute() {
    intersection() {
        rotate([0,0,0]) rotate_extrude($fn = 256) polygon([[R3 - 0.01, 0], [TRAY_R, 0], [TRAY_R, zl(TRAY_R) - 0.3], [R3 - 0.01, zl(R3) - 0.3]]);
        linear_extrude(40) sector2d(TRAY_R + 5, -90 - SPOUT_A, -90 + SPOUT_A);
    }
    // Seitenwangen
    for (s = [-1, 1]) intersection() {
        rotate_extrude($fn = 256) polygon([[R3 - 0.01, 0], [TRAY_R, 0], [TRAY_R, zl(TRAY_R) + 6], [R3 - 0.01, zl(R3) + 6]]);
        linear_extrude(40) difference() {
            sector2d(TRAY_R + 5, -90 - SPOUT_A, -90 + SPOUT_A, 100);
            sector2d(TRAY_R + 6, -90 - SPOUT_A + 1.4/(PI*R3/180)*1.0, -90 + SPOUT_A - 1.4/(PI*R3/180)*1.0, 99);
        }
    }
    // Schwalbenschwanz für die Ausgabeschale (z 1..zl-3)
    at_angle(-90, TRAY_R - EPS) translate([0,0,1]) linear_extrude(5.9) dovetail2d();
}
CLIPS4 = [-62, -76, -98];   // Kabelweg Reed (vorne links) -> Elektronik-Modul (vorne rechts)
module cable_clips4() {
    for (a = CLIPS4) rotate(a) translate([R3 - FLOOR_RING4/2 - 0.5, 0, PL_T - EPS]) rotate(90) difference() {
        translate([-6, -3.5, 0]) cube([12, 7, 8]);
        translate([-4.5, -5, -1]) cube([9, 10, 7]);
        translate([-1, -5, 6]) cube([2, 10, 3]);
    }
}

// =====================================================================
//  TROG: Deckplatte + 45°-Kegel (hohl) + Außenwand mit Fenster und Rutsche
//  Druck: Deckplatte auf dem Bett (so wie eingebaut), keine Stützen.
// =====================================================================
module trog() {
    difference() {
        union() {
            translate([0,0,Z0]) cylinder(r = R_IN4 - 2, h = DECK_T, $fn = 256);         // Deckplatte innen
            translate([0,0,Z0]) annulus(R_W - 4, R_TW, DECK_T);                           // Auflagering außen (liegt auf den Konsolen)
            // Kegel als Ring mit dreieckigem, hohlem Querschnitt + innere Schürze
            rotate_extrude($fn = 256) difference() {
                polygon([[R_IN4 - 3.2, Z0 + 1], [R_W + 0.5, Z0 + 1], [R_W + 0.5, Z0 + SLOPE_Z], [R_IN4 - 2, zc(R_IN4 - 2)], [R_IN4 - 3.2, zc(R_IN4 - 2)]]);
                polygon([[R_IN4 - 2, Z0 - 1], [R_W - 4, Z0 - 1], [R_W - 4, Z0 + DECK_T], [R_W - 4 - 0.01, zc(R_W - 4) - CONE_T*sqrt(2)], [R_IN4 - 2, zc(R_IN4 - 2) - CONE_T*sqrt(2)]]);
            }
            // Anlaufring für die Nabe des Fächerrads
            translate([0,0,Z0 + DECK_T - EPS]) annulus(SH_D/2 + 2, 12, 0.6 + EPS);
            // Außenwand
            translate([0,0,Z0]) annulus(R_W, R_TW, Z_WALL - Z0);
            // Rastnasen für die Sockel-Zungen (unten 45° Einführschräge, oben Haltekante)
            for (a = TONGUES) rotate(a) translate([R_TW - EPS, -5, Z0 + 2.2]) rotate([90,0,0]) mirror([0,0,1])
                linear_extrude(10) polygon([[0, 0], [0.9, 0.9], [0.9, 2.2], [0, 2.2]]);
            // Rastwulst oben für den Deckel (4 Segmente)
            for (a = [0, 90, 180, 270]) rotate(a + 45) translate([0,0,Z_WALL - 5.4])
                rotate_extrude(angle = 20, $fn = 256) polygon([[R_TW - EPS, 0], [R_TW + 0.3, 0.3], [R_TW + 0.3, 1.2], [R_TW - EPS, 1.5]]);
            // Niederhalter über der Taste (die Deckplatte reicht dort nicht mehr hin): Steg vom Bett bis unter den Kegel
            intersection() {
                translate([-mid(SL_X[0], SL_X[1]) - 1.5, -R_W, Z0]) cube([3, R_W - 46, 60]);
                rotate_extrude($fn = 256) polygon([[R_IN4 - 2.5, Z0], [R_W - 3.5, Z0], [R_W - 3.5, zc(R_W - 3.5) - CONE_T*sqrt(2) + 0.5], [R_IN4 - 2.5, zc(R_IN4 - 2.5) - CONE_T*sqrt(2) + 0.5]]);
            }
            // Öse für die Deckel-Verriegelung (geht durch den Schlitz der Deckellasche; verhindert auch das Verdrehen)
            rotate(LOCK_A) difference() {
                translate([R_TW - EPS, -1.2, Z_WALL - LID_SK - LOCK_H + 1]) cube([9 + EPS, 2.4, LOCK_H - 2.5]);
                if (LOCK_HOLE) translate([R_TW + 1.55 + 3.2, 0, Z_WALL - LID_SK - LOCK_H/2 - 0.5]) rotate([90,0,0]) cylinder(d = 5, h = 10, center = true, $fn = 32);
            }
            // Stütze unter der Öse (45°, stützenfrei)
            rotate(LOCK_A) hull() {
                translate([R_TW - EPS, -1.2, Z_WALL - LID_SK - LOCK_H + 1]) cube([9, 2.4, EPS]);
                translate([R_TW - EPS, -1.2, Z_WALL - LID_SK - LOCK_H + 1 - 9]) cube([EPS, 2.4, EPS]);
            }
            // Rutsche außen (setzt den Kegel fort, 45° nach außen)
            intersection() {
                rotate_extrude($fn = 256) polygon([[R_W, Z0], [R3, Z0], [R3, zl(R3)], [R_W, zl(R_W)]]);
                linear_extrude(Z_WALL) sector2d(R3 + 1, -90 - SPOUT_A, -90 + SPOUT_A);
            }
            // Seitenwangen der Rutsche
            for (s = [-1, 1]) intersection() {
                rotate_extrude($fn = 256) polygon([[R_TW - EPS, Z0], [R3, Z0], [R3, zl(R3) + 10], [R_TW - EPS, zl(R_W) + 12]]);
                linear_extrude(Z_WALL) difference() {
                    sector2d(R3 + 1, -90 - SPOUT_A, -90 + SPOUT_A, 100);
                    sector2d(R3 + 2, -90 - SPOUT_A + 1.2/(PI*R_W/180), -90 + SPOUT_A - 1.2/(PI*R_W/180), 99);
                }
            }
        }
        // Auswurffenster
        translate([0,0,zc(R_W) - 0.3]) linear_extrude(WIN_H) sector2d(R3 + 5, -90 - WIN_A, -90 + WIN_A, R_W - 0.01);
        // Wellenloch + Nut für die Passfeder
        translate([0,0,Z0 - 1]) cylinder(d = SH_D + 0.8, h = 10);
        translate([0,0,Z0 - 1]) rotate(KEY_A) translate([0, -KEY_W/2 - 0.4, 0]) cube([KEY_R + 0.6, KEY_W + 0.8, 10]);
        // Pfeil "vorne" auf der Deckplatte
        translate([0, -R_IN4 + 8, Z0 + DECK_T - 0.6]) linear_extrude(1) polygon([[-3,0],[3,0],[0,-3]]);
        // Erleichterungen in der Deckplatte (nicht über der Taste/Rastung)
        for (k = [0:4]) rotate(KEY_A + 36 + k*72) translate([0,0,Z0 - 1]) wedge(16, R_IN4 - 9, -24, 24, DECK_T + 2);
    }
}

// =====================================================================
//  FÄCHERRAD: Rippen ohne Boden, laufen 0,6 mm über dem Kegel.
//  Druck: Oberseite auf dem Bett (kopfüber), keine Stützen.
// =====================================================================
HUB_Z = Z0 + DECK_T + 0.6;   // Nabe läuft auf dem Anlaufring der Deckplatte
module rib2d() polygon([[R_IN4 - 0.6, zc(R_IN4 - 0.6) + CL], [R_P, zc(R_P) + CL], [R_P, Z_TOP], [R_IN4 - 0.6, Z_TOP]]);
module carousel4() {
    difference() {
        union() {
            // Nabe
            translate([0,0,HUB_Z]) cylinder(d = 24, h = Z_TOP - HUB_Z);
            // Nabenscheibe oben mit 5 Speichen
            translate([0,0,Z_TOP - 1.6]) difference() {
                cylinder(r = R_IN4, h = 1.6, $fn = 256);
                for (k = [0:4]) rotate(KEY_A + 36 + k*72) translate([0,0,-1]) wedge(16, R_IN4 - 5, -26, 26, 4);
            }
            // Innenring
            rotate_extrude($fn = 256) polygon([[R_IN4 - 1.2, zc(R_IN4 - 1.2) + CL], [R_IN4, zc(R_IN4 - 1.2) + CL], [R_IN4, Z_TOP], [R_IN4 - 1.2, Z_TOP]]);
            // Trennrippen
            for (i = [0:N-1]) rotate(FRONT + (i + 0.5)*SECT) rotate([90,0,0]) translate([0,0,-RIB/2]) linear_extrude(RIB) rib2d();
            // Nummernkranz oben außen
            translate([0,0,Z_TOP - 1.6]) annulus(R_P - FL_W, R_P, 1.6);
            // Blindfach: Außenwand (sperrt das Fenster in Startstellung) + Abdeckung oben
            intersection() {
                rotate_extrude($fn = 256) polygon([[R_P - 1.4, zc(R_P - 1.4) + CL], [R_P, zc(R_P) + CL], [R_P, Z_TOP], [R_P - 1.4, Z_TOP]]);
                translate([0,0,0]) linear_extrude(100) sector2d(R_P + 1, FRONT - SECT/2, FRONT + SECT/2);
            }
            translate([0,0,Z_TOP - 1.6]) linear_extrude(1.6) intersection() {
                difference() { circle(r = R_P, $fn = 256); circle(r = R_IN4 - 1, $fn = 256); }
                sector2d(R_P + 1, FRONT - SECT/2, FRONT + SECT/2);
            }
        }
        // Bohrung für die Welle mit Nut
        translate([0,0,HUB_Z - EPS]) cylinder(d = SH_D + 2*FIT, h = SH_TOP - DECK_T - GAP + 0.6);
        translate([0,0,HUB_Z - EPS]) rotate(KEY_A) translate([0, -KEY_W/2 - FIT, 0]) cube([KEY_R + FIT, KEY_W + 2*FIT, SH_TOP - DECK_T - GAP + 0.6]);
        translate([0,0,HUB_Z - EPS]) cylinder(d1 = SH_D + 2, d2 = SH_D + 2*FIT, h = 1);
        // Fachnummern
        for (i = [1:N-1]) rotate(FRONT + i*SECT) translate([R_P - FL_W/2, 0, Z_TOP - 0.6]) rotate(90)
            linear_extrude(1) text(str(i), size = 3.4, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
        rotate(FRONT) translate([R_P - FL_W/2, 0, Z_TOP - 0.6]) cylinder(d = 3, h = 1);
        // Griffmulden in der Nabe (zum Herausheben)
        translate([0,0,Z_TOP - 4]) cylinder(d = 14, h = 5);
    }
}

// =====================================================================
//  DECKEL: flache Scheibe, Schürze klickt über den Wulst der Trogwand
//  Druck: Oberseite auf dem Bett.
// =====================================================================
LID_SK = 7;
LID_T  = 1.2;
module lid4() {
    difference() {
        union() {
            translate([0,0,Z_WALL]) cylinder(r = R_TW + 0.35 + 1.2, h = LID_T, $fn = 256);
            translate([0,0,Z_WALL - LID_SK]) annulus(R_TW + 0.35, R_TW + 0.35 + 1.2, LID_SK + EPS);
            // Innenwulst unten an der Schürze (rastet unter den Wulst der Trogwand)
            translate([0,0,Z_WALL - LID_SK]) rotate_extrude($fn = 256) polygon([[R_TW + 0.35 + EPS, 0], [R_TW, 0.35], [R_TW, 1.0], [R_TW + 0.35 + EPS, 1.4]]);
            // Lasche für die Verriegelung (hängt außen über der Öse des Trogs)
            rotate(LOCK_A) translate([R_TW + 0.35, -LOCK_W/2, Z_WALL - LID_SK - LOCK_H]) cube([1.2, LOCK_W, LOCK_H + EPS]);
        }
        // Schlitz in der Lasche (unten offen) für die Öse
        rotate(LOCK_A) translate([R_TW - 1, -1.6, Z_WALL - LID_SK - LOCK_H - 1]) cube([4, 3.2, LOCK_H + 0.5]);
        // Griffmulde
        translate([0, -40, Z_WALL + LID_T - 0.6]) linear_extrude(1) offset(4) square([40, 4], center = true);
        // Schlitze in der Schürze -> federnde Abschnitte (nicht an der Lasche)
        for (a = [15:30:359]) rotate(a) translate([R_TW - 1, -0.5, Z_WALL - LID_SK - 1]) cube([4, 1, LID_SK - 0.5]);
    }
}

// =====================================================================
//  AUSGABESCHALE: steht vor dem Gerät, Schwalbenschwanz von oben auf den Rutschenblock
//  Lokal: y = 0 Rückseite (Radius TRAY_R), +y nach vorne. Druck: Boden auf dem Bett.
// =====================================================================
TRAY = [70, 50, 18];   // Breite, Tiefe, Höhe vorne
TB   = 1.6;
module tray_local() {
    bh = zl(TRAY_R) - 0.6;          // Rückwand: Oberkante setzt die Rutsche fort
    difference() {
        union() {
            // Schale
            hull() {
                translate([-TRAY[0]/2, 0, 0]) cube([TRAY[0], 1, bh]);
                translate([-TRAY[0]/2 + 6, TRAY[1] - 6, 0]) cylinder(r = 6, h = TRAY[2]);
                translate([TRAY[0]/2 - 6, TRAY[1] - 6, 0]) cylinder(r = 6, h = TRAY[2]);
            }
            // Rückwand verdickt für den Schwalbenschwanz
            translate([-DT[1]/2 - 4, 0, 0]) cube([DT[1] + 8, DT[2] + 3, bh]);
        }
        // Innenraum
        hull() {
            translate([-TRAY[0]/2 + TB, DT[2] + 3, TB]) cube([TRAY[0] - 2*TB, 1, 40]);
            translate([-TRAY[0]/2 + 6, TRAY[1] - 6, TB]) cylinder(r = 6 - TB, h = 40);
            translate([TRAY[0]/2 - 6, TRAY[1] - 6, TB]) cylinder(r = 6 - TB, h = 40);
        }
        // Rückwand-Oberkante als Fortsetzung der Rutsche (45°)
        translate([-50, 0, 0]) rotate([90,0,90]) linear_extrude(100) polygon([[-1, bh + 1], [DT[2] + 3 + EPS, bh - DT[2] - 3 - EPS], [DT[2] + 3 + EPS, 100], [-1, 100]]);
        // Nut für den Schwalbenschwanz (unten offen, oben zu)
        translate([0, -EPS, -1]) linear_extrude(8) dovetail2d(DT_CL);
    }
}
module tray_inplace() at_angle(-90, TRAY_R) tray_local();

// =====================================================================
//  ELEKTRONIK-ERKER (Teil des Sockels, vorne rechts): Nano auf Mini-Steckbrett, DS3231, Summer,
//  OLED + Drehgeber in der Front. Oben ein Klickdeckel. Lokal: y radial nach außen, x quer.
// =====================================================================
ERK_F  = R3 + ERK[1];          // Außenfläche Front
BB     = [47.4, 35.4];         // Mini-Steckbrett 170 Kontakte (47 x 35) + Spiel
BB_C   = [-12, R3 + 0.2 + 1.2 + BB[1]/2];
OLED_C = [-14, ERK[2] - 18];   // Display (x, z) in der Front
ENC_C  = [22, ERK[2] - 20];    // Drehgeber (x, z)
module erker_outer2d() intersection() {
    translate([-ERK[0]/2, R3 - 30]) square([ERK[0], ERK_F - R3 + 30]);
    difference() { square(400, center = true); circle(r = R3 - WALL3, $fn = 256); }
}
module erker_inner2d() intersection() {
    translate([-ERK[0]/2 + EW, R3 - 31]) square([ERK[0] - 2*EW, ERK_F - EW - R3 + 31]);
    difference() { square(400, center = true); circle(r = R3, $fn = 256); }
}
module erker() at_angle(ERK_A, 0) {
    difference() {
        linear_extrude(ERK[2]) erker_outer2d();
        translate([0,0,1.6]) linear_extrude(ERK[2]) erker_inner2d();
    }
    // Mulde für das Steckbrett (Rand 3 mm, Brett klemmt)
    translate([BB_C[0], BB_C[1], 1.6 - EPS]) linear_extrude(3) difference() {
        square([BB[0] + 2.4, BB[1] + 2.4], center = true); square([BB[0], BB[1]], center = true);
    }
    // Nuten für die DS3231-Platine (38 x 22), steht hochkant an der rechten Wand
    for (dy = [0, 38.6]) translate([ERK[0]/2 - EW - 5 + EPS, R3 + 2 + dy, 1.6 - EPS]) mirror([0, dy > 0 ? 0 : 1, 0]) difference() {
        translate([0, -1, 0]) cube([5, 3, 26]); translate([1.6, -1 - EPS, 2]) cube([1.8, 1.2, 30]);
    }
    // OLED-Rahmen innen an der Front
    translate([OLED_C[0], ERK_F - EW, OLED_C[1]]) mirror([0,1,0]) oled_frame();
}
module erker_void() at_angle(ERK_A, 0) {
    // Front: Sichtfenster OLED, Drehgeber mit Verdrehsicherung
    translate([OLED_C[0] - 25.5/2, ERK_F - EW - 1, OLED_C[1] + 2.5 - 14.5/2]) cube([25.5, EW + 2, 14.5]);
    translate([ENC_C[0], ERK_F + 1, ENC_C[1]]) rotate([90,0,0]) cylinder(d = 7.4, h = EW + 2, $fn = 40);
    translate([ENC_C[0] + 6.5, ERK_F - EW - 0.5, ENC_C[1] - 1.25]) cube([1.6, EW + 1, 2.5]);
    // USB-Buchse des Nano (linke Seite), Schallschlitze (linke Seite oben)
    translate([-ERK[0]/2 - 1, BB_C[1] - 8, 6]) cube([EW + 2, 16, 13]);
    for (i = [0:3]) translate([-ERK[0]/2 - 1, ERK_F - 10 - i*5, 30]) cube([EW + 2, 2.4, 16]);
    // Kabeldurchführung vom Sockel-Inneren (Reed)
    translate([-6, R3 - 6, 4]) cube([12, 10, 7]);
    // Rastfenster für den Deckel in den Seitenwänden
    for (s = [-1, 1]) translate([s*(ERK[0]/2 - EW/2), ERK_F - 14, ERK[2] - 3.3]) cube([EW + 2, 14, 2.0], center = true);
}
module erkerlid() at_angle(ERK_A, 0) {
    translate([0,0,ERK[2]]) linear_extrude(1.6) offset(delta = -0.2) erker_outer2d();
    for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) translate([ERK[0]/2 - EW - 0.3, ERK_F - 14 - 6, 0]) {
        translate([-1.4, 0, ERK[2] - 7]) cube([1.4, 12, 7 + EPS]);
        translate([0, 0, ERK[2] - 3.2]) rotate([90,0,0]) mirror([0,0,1]) linear_extrude(12)
            polygon([[-EPS, -1.0], [0.7, -0.3], [0.7, 0.6], [-EPS, 0.6]]);
    }
    // Zentrierleiste hinten an der Front
    translate([-10, ERK_F - EW - 0.3 - 1.2, ERK[2] - 3]) cube([4, 1.2, 3 + EPS]);
}
module oled_frame() {   // Platine liegt mit dem Glas an der Front (y = 0), Nasen halten sie
    difference() {
        translate([-OLED_PCB/2 - 1.2, -0.5, -OLED_PCB/2 - 1.2]) cube([OLED_PCB + 2.4, OLED_GL + 1.9, OLED_PCB + 2.4]);
        translate([-OLED_PCB/2, -1, -OLED_PCB/2]) cube([OLED_PCB, OLED_GL + 5, OLED_PCB]);
        translate([-OLED_PCB/2 + 3, -1, OLED_PCB/2 - 1]) cube([OLED_PCB - 6, OLED_GL + 5, 3]);
    }
    for (m = [0, 1]) mirror([m, 0, 0]) hull() {
        translate([-OLED_PCB/2 - 0.01, OLED_GL + 0.05, -5]) cube([0.51, 0.01, 10]);
        translate([-OLED_PCB/2 - 0.01, OLED_GL + 1.38, -5]) cube([0.02, 0.01, 10]);
    }
}

module m4_mechanism(press = 0) {
    rot = press * (SECT + 1.79) / STROKE;
    translate([0,0,Z0]) mirror([1,0,0]) {
        color([0.95, 0.75, 0.15]) translate([0,0,WH_Z]) rotate(rot) wheel_r();
        phi = rot - floor(rot / SECT + 0.5) * SECT;
        open = 0.86 * abs(phi);
        color([0.3, 0.75, 0.35]) plunger_r(open);
        color([0.85, 0.2, 0.2]) translate([0, press, 0]) slider_r();
    }
}
module m4_assembly(ex = 0, press = 0, electronic = true) {
    color("dimgray") sockel();
    m4_mechanism(press);
    color("lightgrey") translate([0,0,ex*0.6]) trog();
    color([0.95, 0.5, 0.15]) translate([0,0,ex*1.2]) rotate(-press*(SECT + 1.79)/STROKE) carousel4();
    color("lightblue", 0.35) translate([0,0,ex*2.0]) lid4();
    color("white") translate([0, -ex*0.8, 0]) tray_inplace();
    if (electronic) color("dimgray") translate([0,0,ex*0.8]) erkerlid();
}

module cut2d() projection(cut = true) rotate([0, 0, 90]) rotate([0, 90, 0]) children();   // Schnitt x = 0: rechts = vorne, oben = oben
module m4_section2d(rot = 0) {
    color("dimgray")   cut2d() sockel();
    color("lightgrey") cut2d() trog();
    color([0.95, 0.5, 0.15]) cut2d() rotate(rot) carousel4();
    color("lightblue") cut2d() lid4();
    color("white")     cut2d() tray_inplace();
    color([0.95, 0.75, 0.15]) cut2d() translate([0,0,Z0]) mirror([1,0,0]) translate([0,0,WH_Z]) wheel_r();
}

if (M4PART == "sockel")         rotate(80) sockel();   // gedreht, damit es mit dem Erker auf das A1-Bett passt
else if (M4PART == "trog")      translate([0,0,-Z0]) trog();
else if (M4PART == "carousel")  translate([0,0,Z_TOP]) rotate([180,0,0]) carousel4();      // kopfüber
else if (M4PART == "lid")       translate([0,0,Z_WALL + LID_T]) rotate([180,0,0]) lid4();
else if (M4PART == "tray")      tray_local();
else if (M4PART == "erkerlid")  translate([0,0,ERK[2] + 1.6]) rotate([180,0,0]) rotate(90 - ERK_A) erkerlid();
else if (M4PART == "wheel")     wheel();
else if (M4PART == "plunger")   translate([0,0,-(PL_TOP + 0.2)]) plunger();
else if (M4PART == "slider")    translate([0,0,SL_Z[1]]) rotate([180,0,0]) slider();
else if (M4PART == "assembly")  m4_assembly(0);
else if (M4PART == "exploded")  m4_assembly(40);
else if (M4PART == "pressed")   m4_assembly(0, STROKE);
else if (M4PART == "schnitt")   m4_section2d(0);
else if (M4PART == "section")   difference() { m4_assembly(0, 0, false); translate([-300, -300, -1]) cube([300, 600, 200]); }
