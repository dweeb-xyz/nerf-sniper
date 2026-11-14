// ============================================================
//  Sniper S-3 — blaster à élastiques imprimable (Prusa MINI)
//  Tire des fléchettes Nerf « Elite » standard (Ø 12,7 mm, 72 mm).
//
//  Principe :
//   - Un poussoir (pièce « piston ») glisse dans le canon. Sa poignée Y
//     dépasse sur le dessus.
//   - Des élastiques de bureau, cachés DANS le corps, tirent le poussoir
//     vers l'avant.
//   - On tire le Y en arrière : le loquet remonte et bloque le poussoir.
//   - On met une fléchette par l'avant du canon.
//   - On appuie sur la gâchette : le loquet descend, le poussoir part
//     et pousse la fléchette. Pioum !
//
//  Toutes les pièces s'impriment À PLAT, sans supports.
//  Exporter une pièce :  openscad -o piece.stl -D 'part="gauche"' sniper_s3.scad
//  Pièces : voir la liste « Pièces à imprimer » en bas du fichier
// ============================================================

part = "assemblage";
$fn = 48;

// ---------- dimensions générales (mm) ----------
// Repère « impression » d'une demi-coque :
//   X = longueur (avant du canon à X = L), Y = hauteur, Z = épaisseur
//   (la face intérieure de la demi-coque est posée sur le plateau, Z = 0)
L      = 170;   // longueur du corps
H      = 54;    // dessus du corps
T      = 10;    // épaisseur d'une demi-coque du noyau (largeur totale 20 : version fine)
PT     = 4;     // épaisseur des plaques de la coque extérieure

BORE_Y = 26;    // axe du canon
BORE_R = 6.6;   // canon Ø 13,2 (fléchette Ø 12,7)
BORE_X0 = 14;   // début du canon (arrière fermé)

BLADE_T = 5.5;  // épaisseur du poussoir / piston
SLOT_W  = 6.5;  // fente du piston (dessus)
SLOT_X0 = 16;  SLOT_X1 = 86;

CH_X0 = 18;  CH_X1 = 158;   // chambre des élastiques
CH_Y0 = 36;  CH_Y1 = 48;  CH_W = 12;
WIN_X0 = 124; WIN_X1 = 156; WIN_W = 10;  // fenêtre pour voir les élastiques
PIN    = [150, 42];         // vis M3 où s'accrochent les élastiques

PIVOT  = [35, 14];          // axe de la gâchette (vis M3)
POCKET = 3.4;               // demi-profondeur des logements (pièces de 6 mm)
TRIG_ANG = 17;              // course angulaire de la gâchette (°)

// vis qui ferment le noyau
OPEN_SCREWS    = [[7,30],[12,-55]];                 // têtes/écrous encastrés dans le noyau (la 1re passe aussi dans la crosse)
COVERED_SCREWS = [[105,12],[160,12],[100,50.5]];    // passent aussi dans le garde-main : M3 x 25 (+ PIVOT et PIN)
SADDLE_SCREWS  = [[125,50.5],[150,50.5]];          // tiennent la monture de lunette : M3 x 35
NOSE_SCREWS    = [[180,9],[180,40]];               // serrent le long canon entre les 2 plaques : M3 x 25
FOREND_SCREWS  = [[120,-3.5],[158,-3.5]];          // ferment le bas du garde-main : M3 x 25
STOCK_SCREWS   = [[7,30],[-14,46],[-80,45],[-50,-15],[-121,0]];  // crosse : M3 x 25
SCREWS = concat(OPEN_SCREWS, COVERED_SCREWS, SADDLE_SCREWS);

COCK_X = 56;                // avant du piston quand il est armé

// ---------- petits outils ----------
module at(p) translate([p[0], p[1]]) children();
module rot_about(p, a) translate([p[0], p[1]]) rotate(a) translate([-p[0], -p[1]]) children();
module round2d(r) offset(r = r) offset(delta = -2*r) offset(r = r) children();

// ============================================================
//  Profil du corps (vue de côté)
// ============================================================
module body_profile() {
    round2d(1.5)
    difference() {
        union() {
            polygon([[0,0],[L,0],[L,44],[L-10,H],[6,H],[0,H-6]]);       // corps
            polygon([[2,2],[32,2],[22,-78],[-2,-78]]);                  // poignée
            polygon([[26,1],[76,1],[76,-24],[66,-31],[26,-31]]);        // pontet
        }
        polygon([[33,0],[69,0],[69,-19],[62,-25],[30,-25],[31.5,-6]]);  // trou du doigt
    }
}

// ============================================================
//  Pièces internes en 2D (position « armé / au repos »)
// ============================================================
module trigger2d_solid() {
    at(PIVOT) circle(r = 4);
    translate([PIVOT[0], 12.5]) square([57.6 - PIVOT[0], 3]);            // bras vers le loquet
    hull() { translate([36, 11]) circle(3.5); translate([41, -1]) circle(3.5); }
    hull() { translate([41, -1]) circle(3.5); translate([44, -16]) circle(3.5); }  // doigt
}
module trigger2d() difference() { trigger2d_solid(); at(PIVOT) circle(d = 3.4); }

module latch2d() {
    difference() {
        union() {
            translate([54.5, 9]) square([9, 10]);                        // corps du loquet
            polygon([[56,18.9],[56,24.5],[58,24.5],[62,18.9]]);          // dent (rampe à l'avant)
        }
        translate([54.4, 12]) square([3.6, 4]);                          // encoche pour le bras
    }
}

// ressort en zigzag (libre : 13,2 mm de haut, monté : 11,3 mm)
module spring2d() {
    w = 11.2; c = 1.4;
    square([w, 1.5]);
    translate([w - c, 1.4])  square([c, 3.0]);
    translate([0, 4.3])      square([w, 0.9]);
    translate([0, 5.1])      square([c, 3.0]);
    translate([0, 8.0])      square([w, 0.9]);
    translate([w - c, 8.8])  square([c, 3.0]);
    translate([0, 11.7])     square([w, 1.5]);
}

// piston + poignée Y (coordonnées relatives : avant du piston à x = 0)
module slider2d() {
    difference() {
        union() {
            polygon([[-36,20.5],[0,20.5],[0,31.5],[-38,31.5],[-38,22.5]]);   // poussoir
            translate([-38, 31]) square([20, 31]);                          // aileron
            hull() { translate([-28, 58]) circle(4.5); translate([-28, 64]) circle(4.5); }
            hull() { translate([-28, 64]) circle(3.6); translate([-42, 78]) circle(3.6); }
            hull() { translate([-28, 64]) circle(3.6); translate([-14, 78]) circle(3.6); }
            translate([-42, 78]) circle(5);
            translate([-14, 78]) circle(5);
        }
        hull() { translate([-25, 42]) circle(d = 6); translate([-31, 42]) circle(d = 6); } // trou des élastiques
    }
}

// ============================================================
//  Logements creusés dans chaque demi-coque
// ============================================================
module trigger_sweep2d() {
    offset(r = 0.5) union() for (a = [0 : 2 : TRIG_ANG + 1]) rot_about(PIVOT, -a) trigger2d_solid();
}

module cavities() {
    // canon (demi-cylindre)
    translate([BORE_X0, BORE_Y, 0]) rotate([0, 90, 0]) cylinder(r = BORE_R, h = L, $fn = 64);
    // chanfrein d'entrée à la bouche
    translate([L - 2, BORE_Y, 0]) rotate([0, 90, 0]) cylinder(r1 = BORE_R, r2 = BORE_R + 1.5, h = 2.01, $fn = 64);
    // fente du piston
    translate([SLOT_X0, BORE_Y, -1]) cube([SLOT_X1 - SLOT_X0, H, SLOT_W/2 + 1]);
    // chambre des élastiques
    translate([CH_X0, CH_Y0, -1]) cube([CH_X1 - CH_X0, CH_Y1 - CH_Y0, CH_W/2 + 1]);
    // fenêtre sur le dessus
    translate([WIN_X0, CH_Y0, -1]) cube([WIN_X1 - WIN_X0, H, WIN_W/2 + 1]);
    // gâchette, ressort, loquet
    translate([0, 0, -1]) linear_extrude(POCKET + 1) {
        trigger_sweep2d();
        translate([41.5, 1.2]) square([12.3, 11.6]);            // logement du ressort
        translate([54.2, 2.5]) square([9.6, 16.5]);             // glissière du loquet
        translate([55.7, 18]) square([6.6, BORE_Y - 18]);       // passage de la dent
    }
}

// ============================================================
//  Demi-coque
// ============================================================
TILE = 14;  TILE_DEPTH = 1.6;  TILE_ANG = -26;
TILES = [[100, 26], [120, 26], [140, 26]];

module head_or_nut(p, nuts, depth) {
    if (nuts) translate([p[0], p[1], 0]) rotate(30) cylinder(r = 3.45, h = depth, $fn = 6);
    else      translate([p[0], p[1], 0]) cylinder(d = 6.2, h = depth, $fn = 32);
}

// demi-coque du NOYAU (le mécanisme), fine : 10 mm
module body_half(nuts = false) {
    difference() {
        linear_extrude(T) body_profile();
        cavities();
        // trous de vis M3 qui traversent
        for (p = concat(SCREWS, [PIVOT, PIN]))
            translate([p[0], p[1], -1]) cylinder(d = 3.3, h = T + 2, $fn = 24);
        // têtes / écrous encastrés seulement là où la coque ne recouvre pas
        for (p = OPEN_SCREWS) translate([0, 0, T - 3]) head_or_nut(p, nuts, 4);
    }
}

// ============================================================
//  COQUE « SNIPER » (v2) — style crosse squelette, noir et rouge
//  Se pose par-dessus le noyau fin. Pièces :
//   crosse (2 moitiés), garde-main (2 plaques), canon long fin,
//   lunette + monture, incrustations rouges, boutons.
// ============================================================
SW = T + PT;                 // 14 : épaisseur d'une moitié de coque (largeur totale 28)
INL_D = 1.2;  INL_T = 2.0;   // incrustations : creux de 1,2 mm, pièces de 2 mm (dépassent de 0,8)
NOSE_X0 = L + 0.3;
BAR_OD = 19;  BAR_ID = 14;  BAR_L = 172;  FLANGE_D = 28;  FLANGE_T = 4;
SCOPE_Y = 80;  SCOPE_X0 = 100;  SCOPE_D = 22;
SAD_X0 = 120;  SAD_L = 36;  SAD_LEG = 5;
BUTTONS = [[120,30],[134,30],[148,30]];  BTN_D = 12;

// ---------- CROSSE ----------
module stock_outer2d() {
    round2d(3) union() {
        polygon([[26,0],[26,54],[-20,53.5],[-95,49],[-114,58],[-124,62],[-133,40],[-137,10],
                 [-139,-20],[-141,-46],[-130,-58],[-112,-56],[-60,-36],[-22,-16],[-8,-6],[-4,0]]);
        hull() { translate([-90, 52]) circle(5); translate([-30, 54]) circle(5); }      // appui-joue
        for (t = [0.15, 0.4, 0.65, 0.9])                                                 // talon ondulé
            translate([-124 - 17*t - 3, 62 - 108*t]) circle(8);
    }
}
OPENING = [[-114,40],[-58,34],[-38,14],[-110,-38]];
module stock_opening2d() offset(r = 7) offset(delta = -7) polygon(OPENING);
module stock_holes2d() { stock_opening2d(); translate([-14, 24]) circle(r = 13); }

module inl_ring2d()  translate([-14, 24]) difference() { circle(r = 17.5); circle(r = 13); }
module inl_frame2d() difference() { offset(r = 4) stock_opening2d(); stock_opening2d(); }
module inl_pad2d()   intersection() { stock_outer2d(); polygon([[-123.4,80],[-220,80],[-220,-80],[-134.5,-80]]); }

module stock_half(nuts = false) {
    difference() {
        linear_extrude(SW) difference() { stock_outer2d(); stock_holes2d(); }
        // logement de l'arrière du noyau (la crosse l'entoure comme une fourche)
        translate([0, 0, -1]) linear_extrude(T + 1.2)
            intersection() { offset(delta = 0.25) body_profile(); translate([-0.25, -0.25]) square([26.6, 60]); }
        for (p = STOCK_SCREWS) {
            translate([p[0], p[1], -1]) cylinder(d = 3.3, h = SW + 2, $fn = 24);
            translate([0, 0, SW - 3.2]) head_or_nut(p, nuts, 4);
        }
        translate([0, 0, SW - INL_D]) linear_extrude(INL_D + 1) { inl_ring2d(); inl_frame2d(); inl_pad2d(); }
    }
}

// ---------- GARDE-MAIN (2 plaques, face extérieure posée sur le plateau) ----------
module guard_outer2d() {
    round2d(2) union() {
        polygon([[26.3,0],[78,0],[86,-6],[110,-14],[150,-18],[176,-12],[186,0],[186,44],
                 [150,55],[52,57],[46,64],[40,60],[26.3,56]]);
        for (x = [115, 129, 143, 157, 170]) {                                    // bosses sous le garde-main
            y = x < 150 ? -14 - (x - 110) * 0.1 : -18 + (x - 150) * 6 / 26;
            translate([x, y - 1]) circle(6);
        }
    }
}
module inl_scales2d() intersection() { guard_outer2d(); translate([106, -40]) square([74, 32]); }  // sous y = -8

module guard_half(nuts = false) {
    difference() {
        union() {
            linear_extrude(PT) guard_outer2d();
            // blocs intérieurs : bas du garde-main + nez qui serre le canon
            translate([0, 0, PT - 0.01]) linear_extrude(T + 0.01) intersection() {
                guard_outer2d();
                union() { translate([78, -60]) square([120, 59.75]); translate([NOSE_X0, -60]) square([30, 140]); }
            }
        }
        // logement du canon fin + de sa bride
        translate([NOSE_X0 + FLANGE_T + 0.4, BORE_Y, SW]) rotate([0, 90, 0]) cylinder(d = BAR_OD + 0.4, h = 30, $fn = 64);
        translate([NOSE_X0 - 0.1, BORE_Y, SW]) rotate([0, 90, 0]) cylinder(d = FLANGE_D + 0.6, h = FLANGE_T + 0.5, $fn = 64);
        // vis avec tête ou écrou encastré (face extérieure = en bas)
        for (p = concat(COVERED_SCREWS, [PIVOT, PIN], NOSE_SCREWS, FOREND_SCREWS)) {
            translate([p[0], p[1], -1]) cylinder(d = 3.3, h = SW + 2, $fn = 24);
            translate([0, 0, -1]) head_or_nut(p, nuts, 4.2);
        }
        // trous simples pour les vis de la monture de lunette
        for (p = SADDLE_SCREWS) translate([p[0], p[1], -1]) cylinder(d = 3.3, h = SW + 2, $fn = 24);
        // creux : 3 boutons ronds, écailles rouges, fente décorative
        for (p = BUTTONS) translate([p[0], p[1], -1]) cylinder(d = BTN_D + 0.4, h = 1.6 + 1, $fn = 48);
        translate([0, 0, -1]) linear_extrude(INL_D + 1) inl_scales2d();
        translate([0, 0, -1]) linear_extrude(2) hull() { translate([80, 28]) circle(2.5); translate([100, 40]) circle(2.5); }
        translate([0, 0, -1]) linear_extrude(2) hull() { translate([60, 46]) circle(1.5); translate([140, 47]) circle(1.5); }
    }
}

// ---------- CANON LONG FIN (s'imprime debout) ----------
module barrel() {
    difference() {
        union() {
            cylinder(d = FLANGE_D, h = FLANGE_T, $fn = 64);
            cylinder(d = BAR_OD, h = BAR_L, $fn = 64);
            translate([0, 0, BAR_L - 34]) cylinder(d1 = BAR_OD, d2 = 25, h = 4, $fn = 64);   // frein de bouche
            translate([0, 0, BAR_L - 30]) cylinder(d = 25, h = 30, $fn = 64);
        }
        translate([0, 0, -1]) cylinder(d = BAR_ID, h = BAR_L + 2, $fn = 64);
        translate([0, 0, BAR_L - 1.5]) cylinder(d1 = BAR_ID, d2 = BAR_ID + 3, h = 1.51, $fn = 64);
        for (s = [-1, 1], i = [0:2]) translate([s > 0 ? 6 : -20, -2, BAR_L - 26 + i * 8]) cube([14, 4, 4.5]);  // fentes
    }
}

// ---------- LUNETTE (s'imprime debout, oculaire en bas) ----------
module scope() {
    difference() {
        union() {
            cylinder(d1 = 34, d2 = 23, h = 16, $fn = 64);                    // oculaire évasé
            translate([0, 0, 16]) cylinder(d = SCOPE_D, h = 72, $fn = 64);   // tube
            translate([0, 0, 88]) cylinder(d1 = SCOPE_D, d2 = 30, h = 8, $fn = 64);
            translate([0, 0, 96]) cylinder(d = 30, h = 38, $fn = 64);        // objectif
            // tourelle du dessus (pente à 45° dessous : pas de support)
            hull() { translate([0, 13, 66]) cylinder(d = 10, h = 9, $fn = 32); translate([0, 6, 58]) cylinder(d = 10, h = 1, $fn = 32); }
            // molettes sur les côtés (avec creux pour un disque rouge)
            for (s = [-1, 1]) hull() {
                translate([s * 12.5, 0, 64]) rotate([0, 90, 0]) cylinder(d = 14, h = 2, center = true, $fn = 48);
                translate([s * 6, 0, 56]) rotate([0, 90, 0]) cylinder(d = 2, h = 2, center = true);
            }
        }
        translate([0, 0, -1]) cylinder(d = 16, h = 200, $fn = 48);                       // creux, on voit à travers
        translate([0, 0, 130]) rotate([28, 0, 0]) translate([-50, -50, 0]) cube(100);   // pare-soleil en biais
        for (z = [100 : 4 : 124]) translate([0, 0, z]) difference() {                  // stries de mise au point
            cylinder(d = 31, h = 1.6, $fn = 64); cylinder(d = 29, h = 1.6, $fn = 64);
        }
        for (s = [-1, 1]) translate([s * 13.6, 0, 64]) rotate([0, 90, 0]) cylinder(d = 8.4, h = 2, center = true, $fn = 32);
        translate([0, 0, 30]) difference() { cylinder(d = 23, h = 2.5, $fn = 64); cylinder(d = 20.6, h = 2.5, $fn = 64); } // rainure pour anneau
    }
}

// ---------- MONTURE DE LUNETTE (s'imprime debout) ----------
module saddle() {
    difference() {
        union() {
            for (s = [-1, 1]) translate([SAD_X0, 44, s > 0 ? SW + 0.2 : -SW - 0.2 - SAD_LEG]) cube([SAD_L, 18, SAD_LEG]);
            translate([SAD_X0, 56, -SW - 0.2 - SAD_LEG]) cube([SAD_L, 6, 2 * (SW + 0.2 + SAD_LEG)]);
            translate([SAD_X0, 61, -6]) cube([SAD_L, 9, 12]);
            translate([SAD_X0, SCOPE_Y, 0]) rotate([0, 90, 0]) cylinder(r = 14, h = SAD_L, $fn = 64);
        }
        translate([SAD_X0 - 1, SCOPE_Y, 0]) rotate([0, 90, 0]) cylinder(d = SCOPE_D + 0.3, h = SAD_L + 2, $fn = 64);
        translate([SAD_X0 - 1, SCOPE_Y + 7, -8]) cube([SAD_L + 2, 20, 16]);           // ouverture du clip
        for (p = SADDLE_SCREWS) {
            translate([p[0], p[1], -40]) cylinder(d = 3.3, h = 80, $fn = 24);
            translate([p[0], p[1], SW + 0.2 + SAD_LEG - 3.2]) cylinder(d = 6.2, h = 5, $fn = 32);
            translate([p[0], p[1], -SW - 0.2 - SAD_LEG - 1.8]) rotate(30) cylinder(r = 3.45, h = 5, $fn = 6);
        }
    }
}

// ---------- petites pièces ----------
module inlay() linear_extrude(INL_T) offset(delta = -0.2) children();
module button() { cylinder(d = BTN_D, h = 1.6, $fn = 48); translate([0, 0, 1.6]) scale([1, 1, 0.35]) sphere(d = BTN_D - 0.6, $fn = 48); }
module red_disc() cylinder(d = 8, h = 1.8, $fn = 32);

// placement monté (plan du milieu Z = 0, côté gauche en +Z)
module stock_left_asm()  stock_half(false);
module stock_right_asm() mirror([0, 0, 1]) stock_half(true);
module guard_left_asm()  translate([0, 0, SW]) mirror([0, 0, 1]) guard_half(false);
module guard_right_asm() translate([0, 0, -SW]) guard_half(true);
module barrel_asm()      translate([NOSE_X0, BORE_Y, 0]) rotate([0, 90, 0]) barrel();
module scope_asm()       translate([SCOPE_X0, SCOPE_Y, 0]) rotate([0, 90, 0]) scope();
module both_sides()      { children(); mirror([0, 0, 1]) children(); }
module red_asm()  both_sides() {
    translate([0, 0, SW - INL_D]) { inlay() inl_ring2d(); inlay() inl_frame2d(); inlay() inl_pad2d(); inlay() inl_scales2d(); }
    translate([SCOPE_X0 + 64, SCOPE_Y, 13.6 - 0.9]) red_disc();
}
module buttons_asm() both_sides() for (p = BUTTONS) translate([p[0], p[1], SW - 1.6]) button();

// ============================================================
//  Pièces à imprimer
// ============================================================
module slider()  linear_extrude(BLADE_T) slider2d();
module trigger() linear_extrude(6) trigger2d();
module latch()   linear_extrude(6) latch2d();
module spring()  linear_extrude(6) spring2d();

// pose une pièce à plat avec son coin à (0,0) — pratique pour les exports
module flat(minxy) translate([-minxy[0], -minxy[1], 0]) children();

// noyau + mécanisme
if (part == "gauche")   flat([-2, -78]) body_half(false);
if (part == "droite")   flat([-2, -54]) mirror([0, 1, 0]) body_half(true);
if (part == "piston")   flat([-47, 20.5]) slider();
if (part == "gachette") flat([31, -19.5]) trigger();
if (part == "loquet")   flat([54.5, 9]) latch();
if (part == "ressort")  spring();
// coque sniper (PrusaSlicer pose toute seule les pièces sur le plateau)
if (part == "crosse_gauche")      stock_half(false);
if (part == "crosse_droite")      mirror([0, 1, 0]) stock_half(true);
if (part == "garde_main_gauche")  guard_half(false);
if (part == "garde_main_droite")  mirror([0, 1, 0]) guard_half(true);
if (part == "canon_long")         barrel();
if (part == "lunette")            scope();
if (part == "monture")            rotate([0, -90, 0]) saddle();
if (part == "rouge_trou_pouce")   inlay() inl_ring2d();
if (part == "rouge_cadre")        inlay() inl_frame2d();
if (part == "rouge_talon")        inlay() inl_pad2d();
if (part == "rouge_ecailles")     inlay() inl_scales2d();
if (part == "rouge_disque")       red_disc();
if (part == "bouton")             button();

// ---------- vues (images) ----------
module full_asm() {
    color("#33373e") body_half(false);
    color("#33373e") mirror([0, 0, 1]) body_half(true);
    color("#1c1f24") { stock_left_asm(); stock_right_asm(); guard_left_asm(); guard_right_asm(); barrel_asm(); scope_asm(); saddle(); }
    color("#e0262e") red_asm();
    color("#e0262e") buttons_asm();
    color("#38c8ff") translate([COCK_X, 0, -BLADE_T/2]) slider();
    color("#555") translate([0, 0, -3]) trigger();
}
if (part == "assemblage") full_asm();

if (part == "noyau") {
    color("gainsboro")   body_half(false);
    color("gainsboro")   mirror([0, 0, 1]) body_half(true);
    color("deepskyblue") translate([COCK_X, 0, -BLADE_T/2]) slider();
    color("dimgray")     translate([0, 0, -3]) trigger();
}

if (part == "mecanisme") mirror([0, 0, 1]) {
    color("white")       body_half(false);
    color("deepskyblue") translate([COCK_X, 0, -BLADE_T/2]) slider();
    color("dimgray")     translate([0, 0, -3]) trigger();
    color("orange")      translate([0, 0, -3]) latch();
    color("lime")        translate([41.6, 1.2, -3]) scale([1, 11.3/13.2, 1]) spring();
    color("tomato")      translate([62.5, BORE_Y, 0]) rotate([0, 90, 0]) cylinder(d = 12.5, h = 72);
    color("red") for (z = [-4.5, 4.5]) hull() {
        translate([COCK_X - 28, 42, z]) sphere(1.2);
        translate([PIN[0], PIN[1], z]) sphere(1.2);
    }
}

// ---------- pièces en position montée (pour la visionneuse 3D) ----------
if (part == "a_noyau_g")   body_half(false);
if (part == "a_noyau_d")   mirror([0, 0, 1]) body_half(true);
if (part == "a_piston")    translate([COCK_X, 0, -BLADE_T/2]) slider();
if (part == "a_gachette")  translate([0, 0, -3]) trigger();
if (part == "a_loquet")    translate([0, 0, -3]) latch();
if (part == "a_ressort")   translate([41.6, 1.2, -3]) scale([1, 11.3/13.2, 1]) spring();
if (part == "a_crosse_g")  stock_left_asm();
if (part == "a_crosse_d")  stock_right_asm();
if (part == "a_garde_g")   guard_left_asm();
if (part == "a_garde_d")   guard_right_asm();
if (part == "a_canon")     barrel_asm();
if (part == "a_lunette")   scope_asm();
if (part == "a_monture")   saddle();
if (part == "a_rouge")     red_asm();
if (part == "a_boutons")   buttons_asm();
