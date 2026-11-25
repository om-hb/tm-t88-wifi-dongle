// 3D-printable case for the PoS serial dongle PCB (hardware/pos-serial-dongle.kicad_pcb).
//
// Two parts: a tray (floor, back wall, low side walls) and a lid (roof, side walls).
// The lid goes on straight down, `slide` mm forward of its place, and is pushed back: a
// wedge-shaped tongue under its back edge slides into a slot in the tray's back wall. The
// front is held by two M3 x 10 screws from below through MH1/MH2, which also clamp the PCB.
// The DB25 flange forms the front face. Lips in front of its top and bottom edges hold it,
// so unplugging pulls on the flange, not on the pins.
// A loose (solder-cup, hand-wired) DB25 sits in a groove in the tray, in front of the PCB
// edge. The tray holds each ear with a post behind it and a side piece beside it (both up to
// the roof) and a frame in front of its lower half, up to the printer's 4-40 hex standoff.
// Above the standoff the lid has a block in front of each ear, joined to its lip
// in front of the flange's top edge; between the ears it adds a rib on that edge. Nothing on
// the lid reaches down behind the flange, so the lid can slide in over it.
// Lips on the tray's side walls and tabs on its back wall reach into rebates in the lid's
// walls, so the seams don't show light. Behind the RJ12 opening the tray's back wall carries
// a column up to the opening's top edge; the lid only spans the opening above it.
//
// Coordinates: x as in KiCad, y = -KiCad y (DB25 edge at y = 0, back edge at y = -45),
// z = 0 at the PCB bottom.
//
// Render one part at a time (F6) and export it as STL, or use export.sh.

part = "print"; // [print, tray, lid, assembly, check]
explode = 0;     // lifts the lid in the assembly view

/* [PCB] */
pcb_w = 53;
pcb_d = 45;
pcb_t = 1.6;
mh = [[4.318, -9], [48.768, -9]];  // MH1, MH2

/* [DB25] */
db25_loose = true;   // solder-cup DB25 wired to the J1 pads (true) or PCB-mount J1 (false)
flange_t = 1.0;      // flange thickness. Measure your connector!
flange_h = 12.6;     // flange top above the PCB top
flange_x = [-0.05, 53.05];  // x range of the flange (53.04 mm wide)
db25_body_h = 11.5;  // DB25 body behind the flange, above the PCB top (collision check only)
db25_body_x = [5.95, 47.05];  // x range of that body; the posts sit outside it
db25_body_d = 6.0;   // loose DB25: body depth behind the flange (without solder cups). Measure!
flange_fit = 0.1;    // loose DB25: clearance around the flange in its groove
post_t = 3.0;        // loose DB25: thickness of the posts behind the flange's ears
side_t = 2.0;        // side pieces beside the flange's ends; sets the case's inner width
shroud_x = [6.55, 46.45];  // x range of the D-shaped shroud in front of the flange (39.9 mm)
standoff_d = 6.0;    // loose DB25: room in front of the ears for the printer's 4-40 hex
                     // standoffs (4.8 mm across flats), from the side piece to the shroud. 0 = none
standoff_dx = 23.52; // flange holes from the connector's centre

/* [Parts] */
rj12_h = 11.7;       // 95001-6P6C: 11.7, MEBP 6-6S: 16
rj12_w = 13.4;
rj12_y = -36.12;     // centre of the jack face
esp_lift = 11.3;     // ESP PCB bottom above the PCB top: 2.5 soldered on a pin header, ~8.5 in
                     // female headers. 11.3 = as built (USB-C top 15.5 mm above the PCB)
usb_y = -32.2;       // centre of the ESP's USB-C
j4_slot = false;     // slot in the back wall for a right-angle J4 header

/* [Case] */
wall = 1.8;
floor_t = 1.6;
roof_t = 3.0;        // 3 mm leaves room for the top chamfer above the USB-C opening
back_t = 3.0;
under = 3.5;         // room below the PCB for THT leads
lip_t = 1.2;         // lip thickness in front of the flange
lip_h = 1.2;         // how far the lips overlap the flange edges
gap = 0.2;           // fit clearance between parts
top_clear = 1.0;     // room between the tallest part and the roof
seam_lip = 1.5;      // height of the tray's lips that reach into the lid's walls
seam_c = 0.15;       // clearance between those lips and the lid
screw_pilot = 2.8;   // pilot holes for self-tapping M3 screws in the lid's bosses
use_inserts = false; // M3 heat-set inserts in the lid instead of self-tapping screws
corner_r = 3.0;      // vertical outside corners
edge_c = 0.8;        // 45 deg chamfer on the top and bottom outside edges
groove = 0.4;        // V-groove along the seams between tray and lid

$fn = 48;
eps = 0.01;

// Derived
esp_h = esp_lift + 1.0 + 3.2;      // lift + ESP PCB + USB-C
inner_h = max(flange_h, rj12_h, esp_h, 10.4) + top_clear; // U3 (TSR-1) is 10.4
fg = db25_loose ? flange_fit : gap;  // clearance in front of / behind the flange
ear_c = 0.1;  // clearance between the tray's DB25 holders and the lid's side walls
// inner side faces, centred on the flange with room for the side pieces beside its ends.
// The USB-C (left, sticks out 0.54 mm) and the RJ12 (right) plugs reach into the walls
xi0 = flange_x[0] - fg - side_t - ear_c;
xi1 = flange_x[1] + fg + side_t + ear_c;
x0 = xi0 - wall;
x1 = xi1 + wall;
yb_in = -pcb_d - 0.3;
yb_out = yb_in - back_t;
// y of the flange's back face: PCB-mount from the KiCad model, loose in front of the posts
flange_back = db25_loose ? 0.2 + post_t + fg : -0.1;
flange_front = flange_back + flange_t;
ears = [[xi0 + ear_c, db25_body_x[0] - 0.4], [db25_body_x[1] + 0.4, xi1 - ear_c]];  // x ranges beside the body
y_lip = flange_front + fg;
y_front = y_lip + lip_t;
z_floor = -under - floor_t;
z_seam = pcb_t;
z_ceil = pcb_t + inner_h;
z_top = z_ceil + roof_t;
z_flange = pcb_t + flange_h;
usb_z = pcb_t + esp_h - 1.6;
z_hold = z_ceil - gap;               // top of the tray's DB25 holders, under the roof
z_std = pcb_t + flange_h / 2;        // centre of the flange holes and the printer's standoffs
// x ranges of the front frames, beside the shroud
frames = [[xi0 + ear_c, shroud_x[0] - 0.3], [shroud_x[1] + 0.3, xi1 - ear_c]];
x_mid = [frames[0][1] + gap, frames[1][0] - gap];  // the lid's lip and rib, between the frames
xw = [x0 + wall / 2, x1 - wall / 2]; // split between the walls' outer and inner halves
back_tab = 1.5;                      // tabs on the back wall, into the lid's side walls
rj_y = [rj12_y - rj12_w / 2 - 0.4, rj12_y + rj12_w / 2 + 0.4];  // RJ12 opening
z_rj = pcb_t + rj12_h + 0.4;         // its top edge

// Back edge: a skirt under the roof carries a tongue (flat below, 45 deg on top) that slides
// into a matching slot in the tray's back wall. Both print without overhangs.
tongue_l = 1.5;      // how far the tongue reaches into the back wall
tongue_t = 1.0;      // tongue thickness at its tip
tongue_inset = 3.3;  // from the outer side faces
skirt_h = 3.0;       // skirt height below the roof
skirt_t = 1.2;
hinge_c = 0.25;      // clearance around the tongue
slide = tongue_l + 0.5;  // the lid goes on this far forward of its place
z_tongue = z_ceil - skirt_h;
y_skirt = yb_in + gap;   // the skirt's back face
x_tongue = [x0 + tongue_inset, x1 - tongue_inset];

module box(x, y, z) {
    translate([x[0], y[0], z[0]]) cube([x[1] - x[0], y[1] - y[0], z[1] - z[0]]);
}

module along_x(x) {  // extrudes a 2D (y, z) profile along x
    translate([x[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(x[1] - x[0]) children();
}

module tongue_profile() {  // (y, z)
    yt = yb_in - tongue_l;
    polygon([[yt, z_tongue], [yt, z_tongue + tongue_t],
             [y_skirt + eps, z_tongue + tongue_t + y_skirt + eps - yt], [y_skirt + eps, z_tongue]]);
}

module rounded_box_x(y, z, r, x) {  // box along x with rounded y/z corners
    hull() for (yy = [y[0] + r, y[1] - r], zz = [z[0] + r, z[1] - r])
        translate([x[0], yy, zz]) rotate([0, 90, 0]) cylinder(r = r, h = x[1] - x[0]);
}

// Outside shape both parts are trimmed to: rounded corners, chamfered top and bottom edges
module outline(inset = 0) {
    offset(r = corner_r - inset) offset(delta = -corner_r)
        translate([x0, yb_out]) square([x1 - x0, y_front - yb_out]);
}

module envelope() {
    hull() {
        translate([0, 0, z_floor]) linear_extrude(eps) outline(edge_c);
        translate([0, 0, z_floor + edge_c]) linear_extrude(z_top - z_floor - 2 * edge_c) outline();
        translate([0, 0, z_top - eps]) linear_extrude(eps) outline(edge_c);
    }
}

// V-grooves along the seams, so they read as parting lines and hide uneven gaps
module seam_grooves() {
    s = groove * sqrt(2);
    module along_y(x, y, z) translate([x, (y[0] + y[1]) / 2, z]) rotate([0, 45, 0])
        cube([s, y[1] - y[0], s], center = true);
    module along_z(x, y, z) translate([x, y, (z[0] + z[1]) / 2]) rotate([0, 0, 45])
        cube([s, s, z[1] - z[0]], center = true);
    // left: along the seam, up at the back wall
    along_y(x0, [yb_in, y_front + 1], z_seam);
    along_z(x0, yb_in + gap / 2, [z_seam, z_top + 1]);
    // right: along the seam in front of the RJ12 opening, along the column's top behind it
    along_y(x1, [rj_y[1], y_front + 1], z_seam);
    along_y(x1, [yb_in, rj_y[0]], z_rj + gap / 2);
    along_z(x1, yb_in + gap / 2, [z_rj, z_top + 1]);
    // across the top at the back wall
    translate([(x0 + x1) / 2, yb_in + gap / 2, z_top]) rotate([45, 0, 0])
        cube([x1 - x0 + 2, s, s], center = true);
}

module tray() {
    intersection() { tray_body(); envelope(); }
}

module lid() {
    intersection() { lid_body(); envelope(); }
}

module tray_body() {
    difference() {
        union() {
            box([x0, x1], [yb_out, y_front], [z_floor, z_floor + floor_t]);
            // side walls up to the seam, lips on their inner halves above it
            box([x0, xi0 + eps], [yb_out, y_front], [z_floor, z_seam]);
            box([xi1 - eps, x1], [yb_out, y_front], [z_floor, z_seam]);
            box([xw[0] + seam_c, xi0 + eps], [yb_in - eps, y_front], [z_seam - eps, z_seam + seam_lip]);
            box([xi1 - eps, xw[1] - seam_c], [yb_in - eps, y_front], [z_seam - eps, z_seam + seam_lip]);
            // tabs on the back wall, into the back ends of the lid's side walls
            box([xw[0] + seam_c, xi0], [yb_in - eps, yb_in + back_tab], [z_seam, z_ceil - seam_c]);
            box([xi1, xw[1] - seam_c], [yb_in - eps, yb_in + back_tab], [z_seam, z_ceil - seam_c]);
            // front: low wall below the board, lip in front of the flange's bottom edge
            if (db25_loose) {
                // floor up to the PCB top for the flange; at each ear a post behind it and
                // a side piece beside its end (both up to the roof, the side piece out to the
                // front face) and a frame in front of its lower half, up to the standoff
                box([xi0, xi1], [0.2, y_front], [z_floor, z_seam]);
                for (x = ears) box(x, [0.2, flange_back - fg], [z_floor, z_hold]);
                box([xi0 + ear_c, flange_x[0] - fg], [flange_back - fg - eps, y_front], [z_floor, z_hold]);
                box([flange_x[1] + fg, xi1 - ear_c], [flange_back - fg - eps, y_front], [z_floor, z_hold]);
                for (x = frames)
                    box(x, [y_lip - eps, y_front], [z_floor, standoff_d > 0 ? z_std - standoff_d / 2 : z_hold]);
            }
            else box([xi0, xi1], [0.3, y_front], [z_floor, 0]);
            box([xi0, xi1], [y_lip, y_front], [z_floor, z_seam + lip_h]);
            // back wall, full height, and the column behind the RJ12 opening
            box([x0, x1], [yb_out, yb_in], [z_floor, z_top]);
            box([xi1 - eps, x1], [yb_in - eps, rj_y[0]], [z_floor, z_rj]);
            // PCB supports: ledges along the sides and the back, bosses at MH1/MH2
            box([xi0, 0.8], [yb_in, 0.3], [z_floor, 0]);
            box([pcb_w - 0.8, xi1], [yb_in, 0.3], [z_floor, 0]);
            box([xi0, xi1], [yb_in - eps, -pcb_d + 0.4], [z_floor, 0]);
            for (p = mh) translate([p[0], p[1], z_floor]) cylinder(d = 7, h = -z_floor);
            // hold-down ledge over the PCB's back edge (right half, clear of J4)
            box([30, xi1], [yb_in - eps, -pcb_d + 0.8], [pcb_t + 0.15, pcb_t + 1.35]);
        }
        // M3 clearance holes, counterbored from below
        for (p = mh) translate([p[0], p[1], 0]) {
            translate([0, 0, z_floor - 1]) cylinder(d = 3.4, h = -z_floor + 2);
            translate([0, 0, z_floor - 1]) cylinder(d = 6.2, h = 3.2 + 1);
        }
        // no lip in the RJ12 opening
        box([xi1 - eps, x1 + 1], rj_y, [z_seam, z_seam + seam_lip + 1]);
        // slot for the lid's tongue
        along_x([x_tongue[0] - hinge_c, x_tongue[1] + hinge_c]) offset(delta = hinge_c) tongue_profile();
        if (j4_slot)
            box([0.6, 30.1], [yb_out - 1, yb_in + 1], [pcb_t - 0.2, pcb_t + 3.0]);
        seam_grooves();
    }
}

module lid_body() {
    difference() {
        union() {
            box([x0, x1], [yb_in + gap, y_front], [z_ceil, z_top]);
            // skirt and tongue under the roof's back edge
            box([xi0 + gap, xi1 - gap], [y_skirt, y_skirt + skirt_t], [z_tongue, z_ceil + eps]);
            along_x(x_tongue) tongue_profile();
            // side walls down to the seam
            box([x0, xi0], [yb_in + gap, y_front], [z_seam, z_ceil + eps]);
            box([xi1, x1], [yb_in + gap, y_front], [z_seam, z_ceil + eps]);
            // lip in front of the flange's top edge, blocks in front of the ears above the
            // standoffs (beside the tray's side pieces), rib on the top edge between the ears
            if (db25_loose) {
                xl = [flange_x[0] - fg + ear_c, flange_x[1] + fg - ear_c];
                box(xl, [y_lip, y_front], [z_flange - lip_h, z_ceil + eps]);
                if (standoff_d > 0)
                    for (x = [[xl[0], frames[0][1]], [frames[1][0], xl[1]]])
                        box(x, [y_lip, y_front], [z_std + standoff_d / 2, z_ceil + eps]);
                box(x_mid, [flange_back - fg - eps, y_lip + eps], [z_flange + fg, z_ceil + eps]);
            }
            else box([xi0, xi1], [y_lip, y_front], [z_flange - lip_h, z_ceil + eps]);
            // screw bosses at MH1/MH2, down to the PCB top
            for (p = mh) translate([p[0], p[1], pcb_t]) cylinder(d = 6, h = inner_h + eps);
        }
        for (p = mh) translate([p[0], p[1], pcb_t - 1]) {
            if (use_inserts) cylinder(d = 4.0, h = 6 + 1);
            else cylinder(d = screw_pilot, h = 9 + 1);
            translate([0, 0, 1 - eps])  // lead-in chamfer at the boss's end
                cylinder(d1 = (use_inserts ? 4.0 : screw_pilot) + 1.2, d2 = 0,
                         h = ((use_inserts ? 4.0 : screw_pilot) + 1.2) / 2);
        }
        // rebates in the side walls' inner halves for the tray's lips and back tabs
        box([xw[0], xi0 + eps], [yb_in, y_front + 1], [z_seam - 1, z_seam + seam_lip + seam_c]);
        box([xi1 - eps, xw[1]], [yb_in, y_front + 1], [z_seam - 1, z_seam + seam_lip + seam_c]);
        box([xw[0], xi0 + eps], [yb_in, yb_in + back_tab + seam_c], [z_seam - 1, z_ceil + eps]);
        box([xi1 - eps, xw[1]], [yb_in, yb_in + back_tab + seam_c], [z_seam - 1, z_ceil + eps]);
        // USB-C (left), chamfered outside
        rounded_box_x([usb_y - 6.5, usb_y + 6.5], [usb_z - 3.75, usb_z + 3.75], 2, [x0 - 1, xi0 + 1]);
        hull() {
            rounded_box_x([usb_y - 6.5, usb_y + 6.5], [usb_z - 3.75, usb_z + 3.75], 2, [x0 + 0.5, x0 + 0.5 + eps]);
            rounded_box_x([usb_y - 7.0, usb_y + 7.0], [usb_z - 4.25, usb_z + 4.25], 2.5, [x0 - eps, x0]);
        }
        // RJ12 (right), open towards the seam; behind it the tray's column
        box([xi1 - 1, x1 + 1], rj_y, [z_seam - 1, z_rj]);
        box([xi1 - eps, x1 + 1], [yb_in - 1, rj_y[0] + eps], [z_seam - 1, z_rj + gap]);
        seam_grooves();
    }
}

// Rough stand-ins for the populated board, from the KiCad courtyards and 3D models
module pcb_dummy() {
    color("darkgreen") box([0, pcb_w], [-pcb_d, 0], [0, pcb_t]);
    color("silver") {
        box(flange_x, [flange_back, flange_front], [pcb_t, z_flange]);              // flange
        box(shroud_x, [flange_front, flange_front + 5.2], [pcb_t + 2.2, pcb_t + 10.5]);  // shroud
        if (db25_loose) {
            box(db25_body_x, [flange_back - db25_body_d, flange_back], [pcb_t + 1.0, pcb_t + db25_body_h]);
            box([9.3, 43.7], [flange_back - db25_body_d - 5, flange_back - db25_body_d], [pcb_t + 3.5, pcb_t + 9.5]); // cups
        } else {
            box(db25_body_x, [-4.5, flange_back], [pcb_t, pcb_t + db25_body_h]);    // body
            box([9.3, 43.7], [-12.8, -4.5], [pcb_t, pcb_t + db25_body_h]);          // pins
        }
    }
    color("dimgray") {
        box([34.95, 53.05], [-42.77, -29.47], [pcb_t, pcb_t + rj12_h]);              // J2 RJ12
        box([0.65, 12.45], [-22.05, -14.35], [pcb_t, pcb_t + 10.4]);                // U3
        box([1.35, 29.39], [-44.82, -42.18], [pcb_t, pcb_t + 8.6]);                 // J4 straight
    }
    color("royalblue") {
        box([0.3, 22.82], [-41.2, -23.2], [pcb_t + esp_h - 4.2, pcb_t + esp_h - 3.2]); // ESP PCB
        box([-0.54, 7.0], [usb_y - 4.5, usb_y + 4.5], [pcb_t + esp_h - 3.2, pcb_t + esp_h]); // USB-C
        box([3.0, 20.0], [-41.2, -23.2], [pcb_t, pcb_t + esp_h - 4.2]);             // headers
    }
    color("red") {
        box([33.2, 49.2], [-25.25, -15.75], [pcb_t, pcb_t + 5]);                     // U1 module
        box([27.45, 32.55], [-40.55, -35.45], [pcb_t, pcb_t + 11]);                  // C6
        box([25.69, 32.5], [-34.12, -26.88], [pcb_t, pcb_t + 9.5]);                  // D1, D2
        box([26.57, 29.82], [-21.51, -14.7], [pcb_t, pcb_t + 9.5]);                  // D3
        box([13.9, 24.66], [-21.65, -14.35], [pcb_t, pcb_t + 2.6]);                  // R1, R2
    }
    color("gold") {  // THT leads below the board
        if (!db25_loose) box([9.3, 43.7], [-12.8, -8.8], [-2.4, 0]);   // DB25
        box([1.5, 21.5], [-41, -23.4], [-3.0, 0]);    // ESP headers
        box([1.5, 29.5], [-44.3, -42.7], [-3.0, 0]);  // J4
        box([3, 11], [-20.6, -19.4], [-2.4, 0]);      // U3
        box([24, 39], [-41, -15], [-2.4, 0]);         // middle parts, RJ12
        box([32, 50], [-26, -15], [-2.4, 0]);         // U1 links
    }
}

if (part == "tray") translate([0, 0, -z_floor]) tray();
else if (part == "lid") translate([0, 0, z_top]) rotate([180, 0, 0]) lid();
else if (part == "print") {
    translate([0, 0, -z_floor]) tray();
    translate([0, 2 * y_front + 6, z_top]) rotate([180, 0, 0]) lid();
}
else if (part == "assembly") {
    color("lightgray") tray();
    color("white", 0.6) translate([0, 0, explode]) lid();
    pcb_dummy();
}
else if (part == "check") {  // must render empty
    intersection() { union() { tray(); lid(); } pcb_dummy(); }
    intersection() { tray(); lid(); }
}
