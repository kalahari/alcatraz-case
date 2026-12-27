// =============================================================================
// Assembly markings: each shell part's name, as in its STL file, debossed into its inside face.
//
// Every shell part prints with that face up, so the marks need no support and touch nothing when
// assembled. Subtract mark_*() from the finished part, in that part's own coordinates.
// The base, lid, side walls and beam also carry an arrow to the case's front.
// Text reads upright from inside the case; on the base and lid its foot points to the front.
// The font ships with OpenSCAD.
// The case name on the front is separate: a flush inlay in the outside face (logo_* below).
// =============================================================================

include <../config.scad>

mark_font = "Liberation Sans:style=Bold";
mark_d    = 0.8;    // Depth: 2 layers at 0.4 mm. Leaves 2.4 mm of wall
assert(wall_t - mark_d >= 2.4, "markings too deep for the walls");

module mark_text(s, size, halign = "center") {
    text(s, size = size, font = mark_font, halign = halign, valign = "center", spacing = 1.1);
}

// Arrow as tall as the text, pointing down; dir turns it: "down", "left", "right"
module mark_arrow(size, dir) {
    rotate(dir == "left" ? -90 : dir == "right" ? 90 : 0) scale(size) {
        polygon([[-0.45, 0.0], [0.45, 0.0], [0, -0.5]]);
        translate([-0.15, -0.01]) square([0.3, 0.51]);
    }
}

// "FRONT" with an arrow before it, or after it if the arrow points right
module mark_front(size, dir) {
    m = dir == "right" ? -1 : 1;
    translate([-2.6 * m * size, 0]) mark_arrow(size, dir);
    translate([-1.8 * m * size, 0]) mark_text("FRONT", size, dir == "right" ? "right" : "left");
}

// Cut 2D children (text runs along +x) into a face at z = 0, material below
module mark_cut() {
    translate([0, 0, -mark_d]) linear_extrude(height = mark_d + 0.5) children();
}

// Frames: local x = reading direction, y = up, z = out of the face into the case
module mark_on_front(x, z) { multmatrix([[-1, 0, 0, x], [0, 0, 1, wall_t], [0, 1, 0, z], [0, 0, 0, 1]]) children(); }
module mark_on_rear(x, z)  { multmatrix([[1, 0, 0, x], [0, 0, -1, case_d - wall_t], [0, 1, 0, z], [0, 0, 0, 1]]) children(); }
module mark_on_left(y, z, x = wall_t) { multmatrix([[0, 0, 1, x], [1, 0, 0, y], [0, 1, 0, z], [0, 0, 0, 1]]) children(); }
module mark_on_right(y, z) { multmatrix([[0, 0, -1, case_w - wall_t], [-1, 0, 0, y], [0, 1, 0, z], [0, 0, 0, 1]]) children(); }

// --- Base: on the floor, clear of the cage pockets, bosses, standoffs and PSU stops ---
module mark_base(c, r) {
    translate([[56, 166, 274, 385][c], [72, 148][r], base_t]) mark_cut() {
        translate([0, 6.5]) mark_text(str("BASE C", c, " R", r), 8);
        translate([0, -6.5]) mark_front(8, "down");
    }
}

// --- Lid: under the core, between the cage ribs and clear of the beam. Z = 0 is the rim's underside ---
module mark_lid(c, r) {
    translate([[50, 180.5, 274, 382][c], [75, 155][r], -lid_core_drop]) rotate([0, 180, 0]) mark_cut() {
        translate([0, 12]) mark_text("LID", 7);
        mark_text(str("C", c, " R", r), 7);
        translate([0, -12]) mark_front(7, "down");
    }
}

// --- Walls ---
// Front: above the door opening; between the upper zip loops; above the upper zip loops. [x, z, size]
mark_front_pos = [[83, 163.6, 6], [284, 157, 8], [382, 164.4, 6]];
module mark_wall_front(i) {
    p = mark_front_pos[i];
    mark_on_front(p[0], p[1]) mark_cut() mark_text(str("FRONT ", i), p[2]);
}

// Rear: under each fan; beside the PSU
mark_rear_pos = [[rear_fan1_cx, 17, 8], [rear_fan2_cx, 17, 8], [318, 80, 7]];
module mark_wall_rear(i) {
    p = mark_rear_pos[i];
    mark_on_rear(p[0], p[1]) mark_cut() mark_text(str("REAR ", i), p[2]);
}

module mark_wall_left(r) {
    mark_on_left([60, 176][r], 80) mark_cut() {
        translate([0, 8]) mark_text(str("LEFT ", r), 10);
        translate([0, -8]) mark_front(10, "left");
    }
}

module mark_wall_right(r) {
    mark_on_right([60, 176][r], 80) mark_cut() {
        translate([0, 8]) mark_text(str("RIGHT ", r), 10);
        translate([0, -8]) mark_front(10, "right");
    }
}

// --- Case name on the outside of wall_front_1: a flush inlay in a second colour ---
// The panel prints outer face down, so both parts start on the bed and the colours only change in the first
// logo_d of height. The pocket and the inlay share one outline with no gap, because they print together.
logo_text = "Alcatraz";
logo_size = 18;
logo_d    = 0.8;    // Depth: 2 layers at 0.4 mm
assert(wall_t - logo_d - mark_d >= 1.6, "logo and markings too deep for the walls");

// Centred on x, z; y0 / y1 = extent in from the outside face
module logo_solid(x, z, y0, y1) {
    translate([x, y1, z]) rotate([90, 0, 0]) linear_extrude(height = y1 - y0) mark_text(logo_text, logo_size);
}
module logo_pocket(x, z) { logo_solid(x, z, -0.5, logo_d); }
module logo_inlay(x, z)  { logo_solid(x, z, 0, logo_d); }

// --- Beam: on its right side, which is up as printed ---
module mark_beam() {
    mark_on_left(case_d / 2 - 5, beam_z1 - beam_h / 2, beam_x + beam_w / 2) mark_cut() {
        translate([0, 6.5]) mark_text("BEAM", 8);
        translate([0, -6.5]) mark_front(8, "left");
    }
}
