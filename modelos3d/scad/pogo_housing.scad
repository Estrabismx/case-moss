// =====================================================
//  Carcasa para cable — Conector magnético Pogo Pin 3 pines
//  Sirve para el MACHO y la HEMBRA (mismo cuerpo y pestaña)
//  Cotas del conector tomadas de pogo_3pin_macho.scad
//  Dos mitades (corte en Y = 0) que se imprimen planas sobre la cara de unión.
//  Alineación: 2 pasadores de filamento Ø1,75 x 4,5 mm + pegamento.
//  Ejes: X = largo del conector, Y = ancho, Z = eje del conector
//  Origen: centro de la base del conector; cara de acople en Z = alto_cuerpo
//  Unidades: milímetros
// =====================================================

// ================= VARIABLES GLOBALES =================

// --- Conector (no cambiar salvo que cambie el conector) ---
largo_cuerpo   = 15;
ancho_cuerpo   = 4;
alto_cuerpo    = 4;
largo_pestana  = 17;
pestana_z0     = 0.9;
pestana_esp    = 0.9;

// --- Carcasa ---
holgura        = 0.15;   // juego entre conector y carcasa
largo_ext      = 21;     // sección exterior (X)
ancho_ext      = 9;      // sección exterior (Y)
chaflan        = 0.6;    // chaflán del borde frontal
z_camara       = -16;    // fondo de la cámara de soldaduras
largo_camara   = 13;
ancho_camara   = 5.6;
z_fin          = -26;    // punta de la salida del cable
d_punta        = 9.2;     // diámetro exterior en la punta

// --- Cable y alivio de tensión ---
d_cable        = 5.2;    // canal para cable de 5 mm (forro espiral)
d_anillo       = 4.6;    // diámetro libre de los anillos que aprietan el cable
z_anillos      = [-24, -21, -18];
esp_anillo     = 0.8;

// --- Pasadores (filamento 1,75) ---
d_pasador      = 1.9;
prof_pasador   = 2.5;
x_pasador      = 8.6;
z_pasador      = -6;

// --- Qué generar ---
// "imprimir" = las dos mitades planas sobre la cama
// "armado"   = carcasa completa en posición (para revisar)
modo = "imprimir";

eps = 0.01;
$fn = 64;


// ================= UTILIDADES =================
module estadio(L, A, z0, z1) {
    translate([0, 0, z0])
        hull()
            for (x = [-(L - A) / 2, (L - A) / 2])
                translate([x, 0, 0]) cylinder(d = A, h = z1 - z0);
}


// ================= CARCASA COMPLETA =================
module exterior() {
    hull() {
        estadio(largo_ext, ancho_ext, z_camara, alto_cuerpo - chaflan);
        estadio(largo_ext - 2 * chaflan, ancho_ext - 2 * chaflan,
                alto_cuerpo - chaflan, alto_cuerpo);
        translate([0, 0, z_fin]) cylinder(d = d_punta, h = eps);
    }
}

module cavidades() {
    h = holgura;
    // abertura frontal (cuerpo del conector)
    estadio(largo_cuerpo + 2 * h, ancho_cuerpo + 2 * h,
            pestana_z0 + pestana_esp, alto_cuerpo + 1);
    // alojamiento de la pestaña
    estadio(largo_pestana + 2 * h, ancho_cuerpo + 2 * h,
            pestana_z0 - h, pestana_z0 + pestana_esp + h);
    // cuerpo detrás de la pestaña
    estadio(largo_cuerpo + 2 * h, ancho_cuerpo + 2 * h, -0.2, pestana_z0);
    // cámara de soldaduras
    estadio(largo_camara, ancho_camara, z_camara, 0);
    // canal del cable
    translate([0, 0, z_fin - 1]) cylinder(d = d_cable, h = z_camara - z_fin + 1.1);
}

module anillos() {
    for (z = z_anillos)
        translate([0, 0, z - esp_anillo / 2])
            difference() {
                cylinder(d = d_cable + 0.6, h = esp_anillo);
                translate([0, 0, -eps]) cylinder(d = d_anillo, h = esp_anillo + 2 * eps);
            }
}

module agujeros_pasador() {
    for (x = [-x_pasador, x_pasador])
        translate([x, prof_pasador, z_pasador])
            rotate([90, 0, 0]) cylinder(d = d_pasador, h = 2 * prof_pasador);
}

module carcasa() {
    difference() {
        union() {
            difference() { exterior(); cavidades(); }
            anillos();
        }
        agujeros_pasador();
    }
}

// mitad = 1 (Y >= 0) o -1 (Y <= 0)
module mitad(lado) {
    intersection() {
        carcasa();
        translate([-50, lado > 0 ? 0 : -50, -50]) cube([100, 50, 100]);
    }
}


// ================= SALIDA =================
if (modo == "armado") {
    carcasa();
} else {
    // cara de unión (Y = 0) apoyada en la cama
    translate([-13, 0, 0]) rotate([90, 0, 0])  mitad(1);
    translate([ 13, 0, 0]) rotate([-90, 0, 0]) mitad(-1);
}
