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
//  Aucune vis en métal : les vis ET les filetages (taraudages) sont imprimés.
//  Voir « VISSERIE IMPRIMÉE » plus bas. Si les vis forcent : augmenter JEU_FIL.
//
//  Toutes les pièces s'impriment À PLAT, sans supports.
//  Exporter une pièce :  openscad -o piece.stl -D 'part="gauche"' sniper_s3.scad
//  Pièces : voir la liste « Pièces à imprimer » en bas du fichier
// ============================================================

part = "assemblage";
style = "rouge";   // cache de crosse montré dans l'assemblage : "rouge", "carres", "nid" ou "aucun"
poignee = "M";     // taille de poignée montrée dans l'assemblage : "S", "M", "L" ou "aucune"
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
PIN    = [150, 42];         // vis imprimée où s'accrochent les élastiques

PIVOT  = [35, 14];          // axe de la gâchette (partie lisse d'une vis imprimée)
POCKET = 3.4;               // demi-profondeur des logements (pièces de 6 mm)
TRIG_ANG = 17;              // course angulaire de la gâchette (°)

// ---------- positions des vis imprimées ----------
// 6 vis en tout : 5 vis_longue + 1 vis_moyenne. Le reste tient par des plots, des crochets et un rail.
GRIP_SCREW  = [12,-55];              // poignée (noyau seul) : vis_moyenne
NOSE_SCREW  = [183,9];               // serre le long canon entre les 2 plaques : vis_longue
STOCK_CORE  = [8.5,41];              // crosse + noyau : vis_longue
CACHE_SCREW = [-85,-33];             // ferme l'arrière de la crosse ET tient les 2 caches : vis_longue
GUARD_THRU  = [PIVOT, PIN];          // garde-main + noyau : vis_longue
GUARD_LOC   = [[105,12],[160,12]];   // plots pleins du garde-main emboîtés dans le noyau (sans vis)
BOSS_PTS    = concat(GUARD_THRU, GUARD_LOC);
GUARD_PEGS  = [[120,-7],[158,-7],[183,43]];       // pions entre les 2 plaques du garde-main
STOCK_PEGS  = [[-28,47],[-122.5,0],[-50,-15]];    // pions entre les 2 moitiés de crosse

// ============================================================
//  VISSERIE IMPRIMÉE (vis + taraudages, zéro métal)
//  Filetage maison Ø 7, pas de 3 mm, flancs à 45° : gros et facile à imprimer.
//  - 6 vis seulement ; pions, plots, crochets et rail font le reste.
//  - La vis traverse le côté GAUCHE (trou lisse) et se visse dans le côté DROIT.
//    Seule la dernière pièce est taraudée : c'est ce qui permet de serrer.
//  - Les vis s'impriment COUCHÉES sur leur méplat (les couches suivent l'axe : solide).
// ============================================================
VIS_D    = 7;     // diamètre extérieur
VIS_PAS  = 3;     // pas
VIS_PROF = 1.1;   // profondeur du filet
JEU_FIL  = 0.3;   // jeu du taraudage (au rayon). Ça force : 0.4. Ça flotte : 0.2
VIS_TROU = 7.5;   // trou de passage lisse
TETE_D   = 11;  TETE_H = 1.6;   // tête fraisée : disque puis cône à 45°
TETE_JEU = 0.35;                // jeu autour de la tête
TETE_RET = 0.3;                 // la tête est 0,3 mm sous la surface
MEPLAT   = 2.4;                 // distance axe -> méplat (posé sur le plateau)
TAR_L    = 8;                   // longueur taraudée
PLOT_D   = 12.4;  PLOT_H = 4;   // plots taraudés qui s'emboîtent dans le noyau

// section d'un filet ; extrudée en vrillant, elle donne l'hélice
function fil_r(u, dr) = VIS_D/2 + dr - min(VIS_PROF, max(0, abs(u) * VIS_PAS - 0.2));
module fil2d(dr) polygon([for (k = [0:23]) let (a = k * 15, u = a > 180 ? a/360 - 1 : a/360) fil_r(u, dr) * [cos(a), sin(a)]]);

// tige filetée de z0 à z1. zref = altitude du plan milieu : cale la vis et le taraudage.
// gauche = true : filet à gauche, UNIQUEMENT pour les pièces que l'on retourne ensuite en miroir.
module tige_filetee(z0, z1, dr = 0, zref = 0, gauche = false)
    mirror([0, gauche ? 1 : 0, 0])
        translate([0, 0, z0]) rotate(360 * (z0 - zref) / VIS_PAS)
            linear_extrude(height = z1 - z0, twist = -360 * (z1 - z0) / VIS_PAS, slices = ceil((z1 - z0) / VIS_PAS * 24), convexity = 10) fil2d(dr);

// taraudage (à soustraire), avec une entrée évasée à chaque bout
module taraudage(z0, z1, zref, gauche = false) {
    rr = VIS_D/2 + JEU_FIL;  rm = rr - VIS_PROF;
    tige_filetee(z0 - 0.5, z1 + 0.5, JEU_FIL, zref, gauche);
    translate([0, 0, z0 - 0.1]) cylinder(r1 = rr + 0.2, r2 = rm - 0.1, h = 1.4, $fn = 48);
    translate([0, 0, z1 - 1.3]) cylinder(r1 = rm - 0.1, r2 = rr + 0.2, h = 1.4, $fn = 48);
}

// logement de tête (à soustraire) : surface en z = 0, la vis part vers +Z
module logement_tete() {
    r0 = TETE_D/2 + TETE_JEU;  zc = TETE_RET + TETE_H - TETE_JEU;
    translate([0, 0, -1]) cylinder(r = r0, h = 1 + zc, $fn = 64);
    translate([0, 0, zc - 0.001]) cylinder(r1 = r0, r2 = VIS_TROU/2, h = r0 - VIS_TROU/2, $fn = 64);
}

// la vis : dessus de tête en z = 0, pointe en z = l ; lisse jusqu'à z = lisse
module vis(l, lisse, zref = 0) {
    r = VIS_D/2;
    difference() {
        intersection() {
            union() {
                cylinder(d = TETE_D, h = TETE_H + 0.001, $fn = 64);
                translate([0, 0, TETE_H]) cylinder(d1 = TETE_D, d2 = VIS_D, h = (TETE_D - VIS_D)/2, $fn = 64);
                translate([0, 0, 1]) cylinder(r = r, h = lisse - 1, $fn = 64);
                translate([0, 0, lisse - 0.001]) cylinder(r1 = r, r2 = r - VIS_PROF - 0.01, h = VIS_PROF, $fn = 64);
                tige_filetee(lisse - 0.5, l, 0, zref);
            }
            union() {                                                       // pointe chanfreinée
                translate([0, 0, -1]) cylinder(r = 20, h = lisse + 1.5);
                translate([0, 0, lisse]) cylinder(r = r + 0.05, h = l - 1.2 - lisse, $fn = 64);
                translate([0, 0, l - 1.201]) cylinder(r1 = r + 0.05, r2 = r - 1.15, h = 1.2, $fn = 64);
            }
        }
        translate([-20, -20 - MEPLAT, -1]) cube([40, 20, l + 2]);           // méplat
        translate([-1.1, -20, -1]) cube([2.2, 40, 3]);                      // fente (tournevis imprimé ou pièce)
    }
}
ZT_K = T + 4 + 3 - TETE_RET;   // dessus de la tête de la vis des caches (SW + CACHE_T)
ZT_L = T + 4 - TETE_RET;  ZT_M = T - TETE_RET;   // altitude du dessus des têtes
module vis_longue(zref = 0)  vis(ZT_L + T + 4 - 0.6, ZT_L + 4.9, zref);      // x5
module vis_moyenne(zref = 0) vis(ZT_M + T - 0.6,     ZT_M - 4.5, zref);      // x1
module coucher() translate([0, 0, MEPLAT]) rotate([90, 0, 0]) children();    // position d'impression

// pions d'emboîtement (à gauche) et leurs trous (à droite), au plan de joint Z = 0
PION_D = 6;  PION_L = 5;  PION_JEU = 0.15;
module pion()      { translate([0, 0, -0.5]) cylinder(d = PION_D, h = PION_L - 0.5, $fn = 48);
                     translate([0, 0, PION_L - 1.001]) cylinder(d1 = PION_D, d2 = PION_D - 2, h = 1, $fn = 48); }
module trou_pion() { translate([0, 0, -PION_L - 0.6]) cylinder(d = PION_D + 2*PION_JEU, h = PION_L + 1, $fn = 48);
                     translate([0, 0, -0.6]) cylinder(d1 = PION_D + 2*PION_JEU, d2 = PION_D + 1.6, h = 0.7, $fn = 48); }

// petit écrou pour essayer le filetage avant de lancer les grosses pièces
module ecrou_essai() difference() {
    cylinder(d = 20, h = TAR_L, $fn = 6);
    taraudage(0, TAR_L, 0);
}
module tournevis() {
    linear_extrude(1.8) translate([-5.2, 0]) square([10.4, 12]);
    linear_extrude(7) polygon([[-5.2,4],[5.2,4],[6,20],[11,26],[11,70],[7,75],[-7,75],[-11,70],[-11,26],[-6,20]]);
}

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
            polygon([[0,0],[L,0],[L,50],[L-10,60],[92,60],[86,H],[6,H],[0,H-6]]);       // corps
            polygon([[8.7,2],[24.9,2],[18.55,-68],[3.55,-68]]);         // âme de la poignée (fine, on glisse une poignée ronde dessus)
            polygon([[20,2],[32,2],[28.1,-31],[20,-31]]);               // arrière du trou du doigt
            polygon([[26,1],[76,1],[76,-24],[66,-31],[26,-31]]);        // pontet
        }
        polygon([[33,0],[69,0],[69,-19],[62,-25],[30,-25],[31.5,-6]]);  // trou du doigt
    }
}

// ============================================================
//  Pièces internes en 2D (position « armé / au repos »)
// ============================================================
module trigger2d_solid() {
    at(PIVOT) circle(r = 5.5);
    translate([PIVOT[0], 12.5]) square([57.6 - PIVOT[0], 3]);            // bras vers le loquet
    hull() { translate([36, 11]) circle(3.5); translate([41, -1]) circle(3.5); }
    hull() { translate([41, -1]) circle(3.5); translate([44, -16]) circle(3.5); }  // doigt
}
module trigger2d() difference() { trigger2d_solid(); at(PIVOT) circle(d = VIS_TROU); }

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
// cran sur le dessus où clique la languette de la monture de lunette
module cran2d(j = 0) polygon([[142.6-j,60.3+j],[143.7-j*0.5,59.2-j],[144.7+j*0.5,59.2-j],[145.8+j,60.3+j],[145.8+j,62],[142.6-j,62]]);

AME_T = 6.5;                 // demi-épaisseur de l'âme de la poignée

// demi-coque du NOYAU (le mécanisme), fine : 10 mm. tar = true : côté droit, taraudé
module body_half(tar = false) {
    difference() {
        linear_extrude(T) body_profile();
        cavities();
        translate([0, 0, -1]) linear_extrude(T + 2) cran2d(0.25);
        // passages lisses des vis longues + logements des plots de la coque
        for (p = concat(GUARD_THRU, [STOCK_CORE])) at(p) translate([0, 0, -1]) cylinder(d = VIS_TROU, h = T + 2);
        for (p = concat(BOSS_PTS, [STOCK_CORE])) at(p) translate([0, 0, T - PLOT_H]) cylinder(d = PLOT_D + 0.4, h = PLOT_H + 1, $fn = 64);
        // âme de la poignée : plus fine que le reste du noyau
        translate([-20, -100, AME_T]) cube([51.2, 100, T]);
        // vis de la poignée
        at(GRIP_SCREW) if (tar) taraudage(0, AME_T, 0, gauche = true);
        else {
            translate([0, 0, -1]) cylinder(d = VIS_TROU, h = T + 2);
            translate([0, 0, AME_T - 0.75]) cylinder(r1 = VIS_TROU/2, r2 = VIS_TROU/2 + 0.8, h = 0.8, $fn = 48);
        }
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
RAIL_Y = 49.5;  RAIL_H = 3;    // rail de la monture dans le garde-main
CACHE_T = 3;  CACHE_X = -36;  // caches de crosse : épaisseur, et bord avant (juste derrière le trou du pouce)
GLISSE = 3;  CROC = 2.2;      // course pour accrocher le cache ; prise des crochets
CACHE_PLOT_Z = 2.5;          // début du plot taraudé du cache droit
CARRE = 14;                  // côté des 3 carrés du cache « carres »
REBORD = 1.6;                // bord noir autour des incrustations rouges (soutient le pont à l'impression)
BUTTONS = [[120,29],[134,29],[148,29]];  BTN_D = 12;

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
module inl_pad2d()   intersection() { offset(delta = -REBORD) stock_outer2d(); polygon([[-123.4,80],[-220,80],[-220,-80],[-134.5,-80]]); }

// s'imprime face EXTÉRIEURE sur le plateau (comme le garde-main)
module stock_half(tar = false) {
    difference() {
        union() {
            difference() {
                linear_extrude(SW) difference() { stock_outer2d(); stock_holes2d(); }
                // logement de l'arrière du noyau (la crosse l'entoure comme une fourche)
                translate([0, 0, -1]) linear_extrude(T + 1.2)
                    intersection() { offset(delta = 0.25) body_profile(); translate([-0.25, -0.25]) square([26.6, 60]); }
            }
            if (!tar) for (p = STOCK_PEGS) at(p) mirror([0, 0, 1]) pion();
            at(STOCK_CORE) translate([0, 0, T - PLOT_H + 0.2]) cylinder(d = PLOT_D, h = PLOT_H + 0.5, $fn = 64);   // plot emboîté dans le noyau
        }
        if (tar) for (p = STOCK_PEGS) at(p) mirror([0, 0, 1]) trou_pion();
        at(STOCK_CORE) if (tar) {
            translate([0, 0, -1]) cylinder(d = VIS_TROU, h = SW - TAR_L + 1);
            taraudage(SW - TAR_L, SW, 0, gauche = true);
        } else {
            translate([0, 0, -1]) cylinder(d = VIS_TROU, h = SW + 2);
            translate([0, 0, SW]) mirror([0, 0, 1]) logement_tete();
        }
        translate([0, 0, SW - INL_D]) linear_extrude(INL_D + 1) inl_ring2d();
        // vis unique des caches : passage lisse à gauche ; à droite, logement oblong du plot taraudé du cache
        at(CACHE_SCREW) {
            translate([0, 0, -1]) cylinder(d = VIS_TROU, h = SW + 2);
            if (tar) translate([0, 0, CACHE_PLOT_Z - 0.3]) linear_extrude(SW)
                hull() { circle(d = PLOT_D + 0.4, $fn = 64); translate([0, -GLISSE - 0.3]) circle(d = PLOT_D + 0.4, $fn = 64); }
            else translate([0, 0, SW - 1.05]) cylinder(r1 = VIS_TROU/2, r2 = 4.85, h = 1.1, $fn = 48);
        }
        // rebords où s'accrochent les crochets des caches
        for (b = CROCHETS) crochet(b, 0.4);
    }
}

// ---------- CACHES DE CROSSE INTERCHANGEABLES ----------
// Un cache de chaque côté : on le pose 3 mm trop bas, on le pousse vers le HAUT (les crochets
// passent sous le bord de l'ouverture), et UNE seule vis bloque les deux caches.
// Pour créer un style : ajouter un nom dans cache_plein2d / cache_creux2d.
CROCHETS = [[-104,-66],[-54,-47]];     // crochets : du X au X, le long du haut de l'ouverture
module nervure_ext2d() intersection() { offset(delta = -0.3) stock_opening2d(); translate([0, GLISSE]) offset(delta = -0.3) stock_opening2d(); }
module nervure_int2d() offset(delta = -2) nervure_ext2d();
module bande2d(b) intersection() { difference() { nervure_ext2d(); nervure_int2d(); } translate([b[0], 18]) square([b[1] - b[0], 60]); }
// crochet à 45° (j = 0) ou sa place creusée dans la crosse (j > 0)
module crochet(b, j = 0) {
    module tr(z, dy) translate([0, 0, z]) linear_extrude(0.01) offset(delta = j) translate([0, dy]) bande2d(b);
    hull() { tr(SW - 3 + (j > 0 ? 0.1 : 0), 0); tr(SW - 3 - CROC, CROC); }
    hull() { tr(SW - 3 - CROC, CROC); tr(j > 0 ? -1 : SW - 4 - CROC, CROC); }
}
module cache_zone2d() intersection() { stock_outer2d(); translate([-200, -100]) square([200 + CACHE_X, 200]); }
module carres2d() for (x = [-97, -77, -57]) translate([x, 17]) square(CARRE, center = true);
module nid2d() offset(delta = 1) offset(delta = -1) intersection() {   // (les offsets enlèvent les trous minuscules du bord)
    offset(delta = -2) nervure_int2d();
    for (i = [-6:6], j = [-6:6]) translate([-80 + i * 11.3, 5 + (j + (i % 2 == 0 ? 0 : 0.5)) * 13]) circle(r = 6.2, $fn = 6);
}
module cache_plein2d(st) difference() {                 // contour du cache
    cache_zone2d();
    if (st == "rouge") nervure_int2d();
    if (st == "nid")   nid2d();
}
module cache_creux2d(st) {                              // creux pour les pièces de couleur
    if (st == "rouge")  { inl_frame2d(); inl_pad2d(); }
    if (st == "carres") { carres2d(); inl_pad2d(); }
    if (st == "nid")    inl_pad2d();
}
// côté gauche, en place (face extérieure en Z = SW + CACHE_T)
module cache(st, tar = false) difference() {
    union() {
        translate([0, 0, SW]) linear_extrude(CACHE_T - 0.6) cache_plein2d(st);
        for (i = [1:3]) translate([0, 0, SW + CACHE_T - 0.8 + 0.2 * i]) linear_extrude(0.2) offset(delta = -0.2 * i) cache_plein2d(st);  // bord adouci
        // nervure qui entre dans l'ouverture de la crosse : centre le cache et le rigidifie
        translate([0, 0, SW - 3]) linear_extrude(3.5) difference() { nervure_ext2d(); nervure_int2d(); }
        for (b = CROCHETS) crochet(b);
        if (tar) at(CACHE_SCREW) translate([0, 0, CACHE_PLOT_Z]) cylinder(d = PLOT_D, h = SW + 1 - CACHE_PLOT_Z, $fn = 64);
    }
    translate([0, 0, SW + CACHE_T - INL_D]) linear_extrude(INL_D + 1) cache_creux2d(st);
    at(CACHE_SCREW) if (tar) taraudage(CACHE_PLOT_Z, CACHE_PLOT_Z + 9, 0, gauche = true);
                    else translate([0, 0, SW + CACHE_T]) mirror([0, 0, 1]) logement_tete();
}

// ---------- POIGNÉES RONDES INTERCHANGEABLES ----------
// Une seule pièce : elle se glisse par le bas sur l'âme du noyau, serre ses 2 moitiés, et la vis de la poignée la bloque.
//            demi-profondeur, demi-largeur (mm) : changer ces nombres pour une taille sur mesure
TAILLES = [["S", 13.8, 11.8], ["M", 15.5, 14], ["L", 17.5, 16.5]];
POI_JEU = 0.3;  POI_BAS = 78;
function poi_dim(t) = [for (q = TAILLES) if (q[0] == t) [q[1], q[2]]][0];
function poi_axe(h) = 17 - 0.0875 * h;                                               // l'axe penche comme le noyau
function poi_galbe(h) = 0.985 + 0.065 * cos((h - 47) * 4.8);                         // creux en haut, bombé dans la paume
function poi_bord(h) = max(0, h - POI_BAS + 3) + 0.5 * max(0, 3 - h);                // bords adoucis
function poi_devant(h) = lookup(h, [[0,32],[6,31],[25,29.5],[32,29.5],[38,45]]);     // laisse la place au doigt
function sgnpow(v, e) = sign(v) * pow(abs(v), e);
module poignee_pleine(t) {
    d = poi_dim(t);  n = 72;
    hs = concat([for (h = [0.6 : 1.6 : POI_BAS - 3]) h], [POI_BAS - 3, POI_BAS]);  m = len(hs);
    pts = [for (h = hs) let (g = poi_galbe(h), e = poi_bord(h), a = d[0] * g - e, b = d[1] * g - e, af = min(a, poi_devant(h) - poi_axe(h)))
           for (k = [0:n-1]) let (w = k * 360 / n, cw = sgnpow(cos(w), 2/2.4))
               [poi_axe(h) + cw * (cw > 0 ? af : a), -h, b * sgnpow(sin(w), 2/2.4)]];
    polyhedron(points = pts, convexity = 6, faces = concat([[for (k = [0:n-1]) k]], [[for (k = [n-1:-1:0]) (m-1)*n + k]],
        [for (i = [0:m-2], k = [0:n-1]) let (k2 = (k+1) % n) [i*n+k, (i+1)*n+k, (i+1)*n+k2]],
        [for (i = [0:m-2], k = [0:n-1]) let (k2 = (k+1) % n) [i*n+k, (i+1)*n+k2, i*n+k2]]));
}
module poignee_ronde(t) difference() {
    poignee_pleine(t);
    translate([0, 0, -AME_T - POI_JEU]) linear_extrude(2 * (AME_T + POI_JEU)) {
        intersection() { offset(delta = POI_JEU) body_profile(); translate([-20, -100]) square([49, 101]); }
        translate([15, -31 - POI_JEU]) square([60, 40]);                             // ouvert devant : passage du pontet
    }
    // vis_moyenne : tête à gauche ; à droite, un trou borgne guide la pointe
    at(GRIP_SCREW) {
        translate([0, 0, -T - 0.2]) cylinder(d = VIS_TROU, h = T);
        translate([0, 0, T]) mirror([0, 0, 1]) logement_tete();
        translate([0, 0, T]) cylinder(r = TETE_D/2 + TETE_JEU, h = 20, $fn = 64);
    }
}

// ---------- GARDE-MAIN (2 plaques, face extérieure posée sur le plateau) ----------
module guard_outer2d() {
    round2d(2) union() {
        polygon([[26.3,0],[78,0],[86,-6],[110,-14],[150,-18],[180,-12],[192,0],[192,46],
                 [184,52],[160,60],[92,60],[86,57],[52,57],[46,64],[40,60],[26.3,56]]);
        for (x = [115, 129, 143, 157, 170]) {                                    // bosses sous le garde-main
            y = x < 150 ? -14 - (x - 110) * 0.1 : -18 + (x - 150) * 6 / 26;
            translate([x, y - 1]) circle(6);
        }
    }
}
module inl_scales2d() intersection() { offset(delta = -REBORD) guard_outer2d(); translate([106, -40]) square([74, 32]); }  // sous y = -8

module guard_half(tar = false) {
    difference() {
        union() {
            linear_extrude(PT) guard_outer2d();
            // blocs intérieurs : bas du garde-main + nez qui serre le canon
            translate([0, 0, PT - 0.01]) linear_extrude(T + 0.01) intersection() {
                guard_outer2d();
                union() { translate([78, -60]) square([120, 59.75]); translate([NOSE_X0, -60]) square([30, 140]); }
            }
            if (!tar) for (p = GUARD_PEGS) at(p) translate([0, 0, SW]) pion();
            // plots emboîtés dans le noyau : ils centrent, et allongent le filetage
            for (p = BOSS_PTS) at(p) translate([0, 0, PT - 0.5]) cylinder(d = PLOT_D, h = PLOT_H + 0.3, $fn = 64);
        }
        // logement du canon fin + de sa bride
        translate([NOSE_X0 + FLANGE_T + 0.4, BORE_Y, SW]) rotate([0, 90, 0]) cylinder(d = BAR_OD + 0.4, h = 30, $fn = 64);
        translate([NOSE_X0 - 0.1, BORE_Y, SW]) rotate([0, 90, 0]) cylinder(d = FLANGE_D + 0.6, h = FLANGE_T + 0.5, $fn = 64);
        // vis longues : tête à gauche, taraudage à droite (face extérieure = en bas)
        for (p = concat(GUARD_THRU, [NOSE_SCREW])) at(p) if (tar) {
            taraudage(0, TAR_L, SW);
            translate([0, 0, TAR_L]) cylinder(d = VIS_TROU, h = SW);
        } else {
            translate([0, 0, -1]) cylinder(d = VIS_TROU, h = SW + 2);
            logement_tete();
        }
        if (tar) for (p = GUARD_PEGS) at(p) translate([0, 0, SW]) trou_pion();
        // rail de la monture de lunette (ouvert à l'avant, butée à l'arrière) + cran
        translate([SAD_X0 - 0.2, RAIL_Y - 0.3, -1]) cube([100, RAIL_H + 0.6, 2.9]);
        translate([0, 0, -1]) linear_extrude(PT + 1.5) cran2d(0.25);
        // creux : 3 boutons ronds, écailles rouges, fente décorative
        for (p = BUTTONS) translate([p[0], p[1], -1]) cylinder(d = BTN_D + 0.4, h = 1.6 + 1, $fn = 48);
        translate([0, 0, -1]) linear_extrude(INL_D + 1) inl_scales2d();
        translate([0, 0, -1]) linear_extrude(2) hull() { translate([80, 28]) circle(2.5); translate([100, 40]) circle(2.5); }
        translate([0, 0, -1]) linear_extrude(2) hull() { translate([60, 46]) circle(1.5); translate([94, 46.5]) circle(1.5); }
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
// Sans vis : elle glisse sur le rail du garde-main par l'avant, et sa languette clique dans le cran.
module saddle() {
    zi = SW + 0.25;  zo = zi + SAD_LEG;
    difference() {
        union() {
            for (s = [0, 1]) mirror([0, 0, s]) {
                translate([SAD_X0, 48.6, zi]) cube([SAD_L, 18.4, SAD_LEG]);                    // jambe
                translate([SAD_X0, RAIL_Y, zi - 1.85]) cube([SAD_L, RAIL_H, 2.5]);             // lèvre dans le rail
            }
            translate([SAD_X0, 63.6, -zo]) cube([SAD_L, 3.4, 2 * zo]);                         // dessus
            translate([SAD_X0, 60.3, -zo]) cube([3, 4, 2 * zo]);                               // racine de la languette
            translate([SAD_X0, 60.3, -13]) cube([27, 2, 26]);                                  // languette souple
            translate([0, 0, -13]) linear_extrude(26) cran2d();
            translate([SAD_X0, SCOPE_Y, 0]) rotate([0, 90, 0]) cylinder(r = 14, h = SAD_L, $fn = 64);
        }
        translate([SAD_X0 - 1, SCOPE_Y, 0]) rotate([0, 90, 0]) cylinder(d = SCOPE_D + 0.3, h = SAD_L + 2, $fn = 64);
        translate([SAD_X0 - 1, SCOPE_Y + 7, -8]) cube([SAD_L + 2, 20, 16]);                    // ouverture du clip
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
    translate([0, 0, SW - INL_D]) { inlay() inl_ring2d(); inlay() inl_scales2d(); }
    if (style != "aucun") translate([0, 0, SW + CACHE_T - INL_D]) inlay() cache_creux2d(style);
    translate([SCOPE_X0 + 64, SCOPE_Y, 13.6 - 0.9]) red_disc();
}
// toutes les vis en place. dz = écartement pour la vue éclatée
module vis_g(p, zt, dz = 0) at(p) translate([0, 0, zt + dz]) rotate([180, 0, 0]) children();
module screws_asm(dz = 0) {
    for (p = concat(GUARD_THRU, [NOSE_SCREW, STOCK_CORE])) vis_g(p, ZT_L, dz) vis_longue(ZT_L);
    vis_g(CACHE_SCREW, ZT_K, dz) vis_longue(ZT_K);
    vis_g(GRIP_SCREW, ZT_M, dz) vis_moyenne(ZT_M);
}
module caches_asm(dz = 0) { translate([0, 0, dz]) cache(style); mirror([0, 0, 1]) translate([0, 0, dz]) cache(style, true); }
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
if (part == "gauche")   flat([0, -68]) body_half(false);
if (part == "droite")   flat([0, -60]) mirror([0, 1, 0]) body_half(true);
if (part == "piston")   flat([-47, 20.5]) slider();
if (part == "gachette") flat([31, -19.5]) trigger();
if (part == "loquet")   flat([54.5, 9]) latch();
if (part == "ressort")  spring();
// coque sniper (PrusaSlicer pose toute seule les pièces sur le plateau)
// (face extérieure sur le plateau ; même sens que dans l'assemblage, sinon le filet serait à l'envers)
if (part == "crosse_gauche")      translate([0, 0, SW]) rotate([180, 0, 0]) stock_half(false);
if (part == "crosse_droite")      translate([0, 0, SW]) mirror([0, 0, 1]) stock_half(true);
if (part == "garde_main_gauche")  mirror([0, 1, 0]) guard_half(false);
if (part == "garde_main_droite")  guard_half(true);
if (part == "canon_long")         barrel();
if (part == "lunette")            scope();
// poignées rondes (debout, fond sur le plateau)
if (part == "poignee_S") translate([0, 0, POI_BAS]) rotate([90, 0, 0]) poignee_ronde("S");
if (part == "poignee_M") translate([0, 0, POI_BAS]) rotate([90, 0, 0]) poignee_ronde("M");
if (part == "poignee_L") translate([0, 0, POI_BAS]) rotate([90, 0, 0]) poignee_ronde("L");
// caches de crosse (face extérieure sur le plateau)
module cache_g(st) translate([0, 0, SW + CACHE_T]) rotate([180, 0, 0]) cache(st);
module cache_d(st) translate([0, 0, SW + CACHE_T]) mirror([0, 0, 1]) cache(st, true);
if (part == "cache_rouge_gauche")   cache_g("rouge");
if (part == "cache_rouge_droite")   cache_d("rouge");
if (part == "cache_carres_gauche")  cache_g("carres");
if (part == "cache_carres_droite")  cache_d("carres");
if (part == "cache_nid_gauche")     cache_g("nid");
if (part == "cache_nid_droite")     cache_d("nid");
if (part == "carre_crosse")         inlay() square(CARRE);     // x6, pour le cache « carres »
if (part == "monture")            rotate([0, -90, 0]) saddle();
if (part == "rouge_trou_pouce")   inlay() inl_ring2d();
if (part == "rouge_cadre")        inlay() inl_frame2d();
if (part == "rouge_talon")        inlay() inl_pad2d();
if (part == "rouge_ecailles")     inlay() inl_scales2d();
if (part == "rouge_disque")       red_disc();
if (part == "bouton")             button();
// visserie imprimée
if (part == "vis_longue")         coucher() vis_longue();     // x5
if (part == "vis_moyenne")        coucher() vis_moyenne();    // x1
if (part == "ecrou_essai")        ecrou_essai();              // pour tester le filetage
if (part == "tournevis")          tournevis();
if (part == "plateau_vis") {                                  // 5 longues + 1 moyenne, 1 rechange de chaque, essai, tournevis
    for (i = [0:5]) translate([i * 15, 0, 0]) coucher() vis_longue();
    for (i = [0:1]) translate([i * 15, 26, 0]) coucher() vis_moyenne();
    translate([48, 18, 0]) ecrou_essai();
    translate([100, -28, 0]) tournevis();
}

// ---------- vues (images) ----------
module full_asm() {
    color("#33373e") body_half(false);
    color("#33373e") mirror([0, 0, 1]) body_half(true);
    color("#1c1f24") { stock_left_asm(); stock_right_asm(); guard_left_asm(); guard_right_asm(); barrel_asm(); scope_asm(); saddle(); if (style != "aucun") caches_asm(); }
    if (poignee != "aucune") color("#33373e") poignee_ronde(poignee);
    color("#e0262e") red_asm();
    color("#e0262e") buttons_asm();
    color("#f2a900") screws_asm();
    color("#38c8ff") translate([COCK_X, 0, -BLADE_T/2]) slider();
    color("#555") translate([0, 0, -3]) trigger();
}
if (part == "assemblage") full_asm();

// vue éclatée : où va chaque vis
if (part == "eclate") {
    color("#9aa6b8") body_half(false);
    color("#9aa6b8") mirror([0, 0, 1]) body_half(true);
    color("#38c8ff") translate([COCK_X, 0, -BLADE_T/2]) slider();
    color("#555") translate([0, 0, -3]) trigger();
    translate([0, 0, 45])  color("#3a404a") { stock_left_asm(); guard_left_asm(); }
    translate([0, 0, -45]) color("#3a404a") { stock_right_asm(); guard_right_asm(); }
    translate([60, 0, 0]) color("#3a404a") barrel_asm();
    translate([0, 45, 0]) color("#3a404a") saddle();
    if (style != "aucun") color("#c23a40") caches_asm(75);
    if (poignee != "aucune") color("#c23a40") translate([-7, -80, 0]) poignee_ronde(poignee);
    color("#f2a900") screws_asm(95);
}

// les 3 tailles de poignée côte à côte
if (part == "poignees") for (i = [0:2]) translate([i * 48, 0, 0]) color(["#c23a40", "#33373e", "#38c8ff"][i]) poignee_ronde(TAILLES[i][0]);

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
    color("#f2a900") for (p = [PIVOT, PIN]) at(p) translate([0, 0, -6]) cylinder(d = VIS_D, h = 16);   // vis imprimées (partie lisse)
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
if (part == "a_vis")       screws_asm();
