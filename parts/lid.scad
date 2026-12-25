// =============================================================================
// Removable lid — 2×4 keystoned tiles (lid_c{0-3}_r{0-1})
//
// The rim's underside is z = 0 (world Z = lid_seat_z when seated). +Z is up.
// Each tile is one solid slab lid_t + lid_core_drop thick. Around the lid's outer
// perimeter the underside steps up by lid_core_drop, so the rim rests on the wall
// tops and the thicker core drops inside the wall-top lips and locates the lid.
// Columns X = [0,108), [108,216), [216,324), [324,432).
// Rows    Y = [0,117.5), [117.5,235).
//
// Tile joints (same API as the base): dt_male_tab on each tile's +X and +Y
// edges, dt_female_pocket on the neighbour's −X and −Y. Column seams
// protrude="+x", the row seam protrude="+y". No Z-stop.
//
// The taper of each seam sets which tile slides down onto which, so that every tile
// hangs from the lift-ear tiles (c1, c2) and none can drop out. Assembly order:
//   1. Row seam, each column: rear tile down onto the front tile   (axis "+z")
//   2. Seam X=216: left centre column down onto the right one      (axis "-z")
//   3. Seams X=108 / X=324: each edge column down onto the centre  (axis "-z" / "+z")
// axis "-z": the male tile goes down into the pocket (wide end at the top face).
// axis "+z": the pocket tile goes down over the male (wide end at the underside).
//
// The lid drops straight down from above. Gravity holds it there; there is no latch. To lift it off, an
// ear on the front and rear edges (half on each c1 / c2 tile) gives each hand a grip.
//
// Cage capture ribs on lid_c0_* / lid_c1_* keep the frozen cage's X centres,
// Y extent and drop, and a brace at each corner keeps its top from shifting.
// Each tile carries its own part of the ribs and one brace.
// =============================================================================

include <../config.scad>
use <../lib/markings.scad>
use <../lib/primitives.scad>

// --- Joints -----------------------------------------------------------------
lid_joint_len  = lid_t + lid_core_drop;      // 7.2: the full slab
// Column-seam tabs, Y offset from the tile's front edge, clear of the row-seam pockets.
lid_col_tab_dy = [28, 58.75, 89.5];

// Row-seam tabs, X offset from the tile's left edge: three per tile, evenly spaced about its middle.
// The outer two are as wide apart as the thin rim on c0 / c3 allows.
lid_row_tab_dx = [20, 54, 88];

// Every lid joint's footprint, [label, x0, x1, y0, y1], for check_dovetails.scad.
function lid_dt_boxes() = concat(
    [for (c = [0 : grid_nx - 2], r = [0 : grid_ny - 1], dy = lid_col_tab_dy)
        let(x = (c + 1) * grid_pitch_x, y = r * grid_pitch_y + dy)
        [str("column seam X=", x, " tab Y=", y), x, x + dt_depth, y - dt_tip / 2, y + dt_tip / 2]],
    [for (c = [0 : grid_nx - 1], r = [0 : grid_ny - 2], dx = lid_row_tab_dx)
        let(x = c * grid_pitch_x + dx, y = (r + 1) * grid_pitch_y)
        [str("row seam Y=", y, " tab X=", x), x - dt_tip / 2, x + dt_tip / 2, y, y + dt_depth]]
);

// Every joint must sit in the full-thickness core, not the thin rim.
module lid_assert_core() {
    for (b = lid_dt_boxes())
        assert(b[1] >= lid_inset && b[2] <= case_w - lid_inset && b[3] >= lid_inset && b[4] <= case_d - lid_inset,
               str("lid ", b[0], " reaches the thin rim"));
}

// Insertion axis of the males on each seam (see the assembly order at the top).
lid_row_axis = "+z";
function lid_col_axis(seam) = seam < grid_nx / 2 ? "-z" : "+z";   // seam 0..2 = X 108, 216, 324

module lid_joint(x, y, protrude, role, axis) {
    translate([x, y, axis == "-z" ? lid_t : -lid_core_drop])
        if (role == "male")
            dt_male_tab(length = lid_joint_len, axis = axis, protrude = protrude);
        else
            dt_female_pocket(length = lid_joint_len, axis = axis, protrude = protrude);
}

lid_rib_seam_gap = dt_depth + 1.5;   // rear cage ribs start this far behind the row seam

// One cage-capture rib: 4 mm wide, square ends, bottom `drop` below the rim's underside, Y = cage_y .. cage_y+cage_d.
module lid_capture_rib(x_left, drop) {
    translate([x_left, cage_y, -drop])
        cube([4.0, cage_d, drop]);
}

// --- Cage corner braces ------------------------------------------------------
// One per corner of the frozen cage, hanging from the slab past the cage's top. The right corners
// get an L (right face + front / rear face). On the left the wall is too close for a leg on the
// cage's side, so those braces hold the front / rear face only (the wall also has a stay at the rear);
// the wall's anti-tilt rib and the floor pockets stop leftward movement.

// Leg in local coordinates: runs +X from 0 to len, holding face at Y = 0, body toward -Y.
module lid_brace_leg(len) {
    z0 = -(lid_seat_z - cage_z0 - cage_cap_top + cage_brace_lap);
    rotate([90, 0, 90])
        linear_extrude(height = len)
            polygon([[0, 0], [0, z0 + 3], [-cage_brace_lead, z0], [-cage_brace_t, z0], [-cage_brace_t, 0]]);
}

// Outside gusset for one leg, centred at local X = xc.
module lid_brace_gusset(xc) {
    z0 = -(lid_seat_z - cage_z0 - cage_cap_top + cage_brace_lap);
    translate([xc - cage_brace_t / 2, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(height = cage_brace_t)
                polygon([[-cage_brace_t + 0.5, 0], [-cage_brace_t - cage_brace_gus, 0], [-cage_brace_t - cage_brace_gus, -lid_core_drop],
                         [-cage_brace_t, z0 + 2], [-cage_brace_t + 0.5, z0 + 2]]);
}

module lid_cage_brace(c, r) {
    yf = (r == 0) ? cage_y - cage_brace_gap : cage_y + cage_d + cage_brace_gap;   // front / rear holding face
    translate([0, yf, 0])
        mirror([0, r, 0]) {
            if (c == 0)
                // Front: right at the cage corner. Rear: just inboard of the left wall's stay.
                translate([r == 0 ? cage_x : cage_stay_x1 + cage_brace_gap, 0, 0]) {
                    lid_brace_leg(cage_brace_l);
                    lid_brace_gusset(cage_brace_l / 2);
                }
            else {
                xr = cage_x + cage_w + cage_brace_gap;   // right holding face
                translate([xr - cage_brace_l, 0, 0]) {
                    lid_brace_leg(cage_brace_l + cage_brace_t);
                    lid_brace_gusset(cage_brace_l / 2);
                }
                translate([xr, -cage_brace_t, 0])   // local +X -> +Y, body toward +X
                    rotate([0, 0, 90]) {
                        lid_brace_leg(cage_brace_l + cage_brace_t);
                        lid_brace_gusset(cage_brace_t + cage_brace_l / 2);
                    }
            }
        }
}

// Frozen cage interface, cut to this row's tile: press ribs over the cage's top, and a brace at its corner.
module lid_cage_capture(c, r) {
    cap_rib_w = 4.0;
    intersection() {
        // The rear tile's ribs start behind the row-seam pockets, which would otherwise cut them.
        translate([0, r == 0 ? 0 : grid_pitch_y + lid_rib_seam_gap, -50])
            cube([case_w, grid_pitch_y - (r == 0 ? 0 : lid_rib_seam_gap), 50 + lid_t]);
        if (c == 0) {
            lid_capture_rib(cage_x + cage_cap_rib_in - cap_rib_w / 2, cage_pad_h);
            lid_capture_rib(cage_x + cage_w / 2 - cap_rib_w / 2,       cage_pad_h);
        } else if (c == 1)
            lid_capture_rib(cage_x + cage_w - cage_cap_rib_in - cap_rib_w / 2, cage_pad_h);
    }
    if (c <= 1) lid_cage_brace(c, r);
}

// Tile slab: thin rim over the walls, thicker core inside the lips.
module lid_slab(c, r) {
    x0 = c * grid_pitch_x;
    y0 = r * grid_pitch_y;
    translate([x0, y0, 0])
        cube([grid_pitch_x, grid_pitch_y, lid_t]);
    cx0 = max(x0, lid_inset);
    cy0 = max(y0, lid_inset);
    cx1 = min(x0 + grid_pitch_x, case_w - lid_inset);
    cy1 = min(y0 + grid_pitch_y, case_d - lid_inset);
    translate([cx0, cy0, -lid_core_drop])
        cube([cx1 - cx0, cy1 - cy0, lid_core_drop + 0.5]);
}

// Lift ear frame: origin mid-edge at the front (r = 0) or rear (r = 1) wall face, +Y outward.
module lid_ear_frame(r) {
    translate([case_w / 2, r == 0 ? 0 : case_d, 0])
        mirror([0, r == 0 ? 1 : 0, 0])
            children();
}

// Ear outline with its rounded outer corners, reaching 6 mm in over the rim.
module lid_ear_2d() {
    hull() {
        translate([-lid_ear_w / 2, -6]) square([lid_ear_w, 1]);
        for (s = [-1, 1])
            translate([s * (lid_ear_w / 2 - lid_ear_r), lid_ear_d - lid_ear_r]) circle(r = lid_ear_r);
    }
}

// Fillet in the inside corner between the ear's side and the case edge, same radius as the outer corners.
// The cut flares by case_chamfer at the top and bottom, carrying the edge chamfers around the curve.
module lid_ear_fillet() {
    e = 0.01;
    difference() {
        translate([lid_ear_w / 2 - 2, -2, 0]) cube([lid_ear_r + 2, lid_ear_r + 2, lid_t]);
        translate([lid_ear_w / 2 + lid_ear_r, lid_ear_r, 0]) {
            translate([0, 0, -1]) cylinder(h = lid_t + 2, r = lid_ear_r);
            translate([0, 0, -e]) cylinder(h = case_chamfer + e, r1 = lid_ear_r + case_chamfer + e, r2 = lid_ear_r);
            translate([0, 0, lid_t - case_chamfer]) cylinder(h = case_chamfer + e, r1 = lid_ear_r, r2 = lid_ear_r + case_chamfer + e);
        }
    }
}

// Raw block for this tile's half of its lift ear: the rim carried on past the wall, flush with the top
// face, so it prints flat on the bed with the rest of the tile. lid_envelope() cuts it to shape.
module lid_ear(c, r) {
    if (c == grid_nx / 2 - 1 || c == grid_nx / 2)
        lid_ear_frame(r)
            translate([c < grid_nx / 2 ? -lid_ear_w / 2 - lid_ear_r : 0, -1, 0])
                cube([lid_ear_w / 2 + lid_ear_r, lid_ear_d + 1, lid_t]);
}

// Everything the lid may fill: the case envelope plus the two ears, with their outside edges
// chamfered top and bottom. The ears reach far enough in to cover the envelope's own chamfer.
module lid_envelope() {
    translate([0, 0, -lid_seat_z]) case_envelope();
    for (r = [0, 1]) lid_ear_frame(r) {
        hull() {
            linear_extrude(height = lid_t) offset(delta = -case_chamfer) lid_ear_2d();
            translate([0, 0, case_chamfer])
                linear_extrude(height = lid_t - 2 * case_chamfer) lid_ear_2d();
        }
        for (m = [0, 1]) mirror([m, 0, 0]) lid_ear_fillet();
    }
}

// Column c, row r. Males on +X / +Y, females on −X / −Y.
module lid_tile(c, r) {
    intersection() {
        lid_tile_square(c, r);
        lid_envelope();
    }
}

module lid_tile_square(c, r) {
    assert(c >= 0 && c < grid_nx && r >= 0 && r < grid_ny, "lid_tile index out of range");
    lid_assert_core();
    x0 = c * grid_pitch_x;
    y0 = r * grid_pitch_y;
    x1 = x0 + grid_pitch_x;
    y1 = y0 + grid_pitch_y;

    difference() {
        union() {
            lid_slab(c, r);
            lid_ear(c, r);
            if (c < grid_nx - 1)
                for (dy = lid_col_tab_dy)
                    lid_joint(x1, y0 + dy, "+x", "male", lid_col_axis(c));
            if (r < grid_ny - 1)
                for (dx = lid_row_tab_dx)
                    lid_joint(x0 + dx, y1, "+y", "male", lid_row_axis);
            lid_cage_capture(c, r);
        }

        if (c > 0)
            for (dy = lid_col_tab_dy)
                lid_joint(x0, y0 + dy, "+x", "female", lid_col_axis(c - 1));
        if (r > 0)
            for (dx = lid_row_tab_dx)
                lid_joint(x0 + dx, y0, "+y", "female", lid_row_axis);
        mark_lid(c, r);
    }
}

module lid_c0_r0() { lid_tile(0, 0); }
module lid_c0_r1() { lid_tile(0, 1); }
module lid_c1_r0() { lid_tile(1, 0); }
module lid_c1_r1() { lid_tile(1, 1); }
module lid_c2_r0() { lid_tile(2, 0); }
module lid_c2_r1() { lid_tile(2, 1); }
module lid_c3_r0() { lid_tile(3, 0); }
module lid_c3_r1() { lid_tile(3, 1); }

module lid_all() {
    for (c = [0 : grid_nx - 1], r = [0 : grid_ny - 1])
        lid_tile(c, r);
}

// Preview grouping: left is c0+c1, right is c2+c3.
module lid_half(side = "left") {
    assert(side == "left" || side == "right", "lid_half side must be left or right");
    c0 = (side == "left") ? 0 : 2;
    for (c = [c0, c0 + 1], r = [0 : grid_ny - 1])
        lid_tile(c, r);
}

// Preview when this file is opened. `use` from assembly.scad does not render it.
lid_show = "all";    // "all", "left", "right", "tile"
lid_show_c = 0;
lid_show_r = 0;

if (lid_show == "left" || lid_show == "right")
    lid_half(lid_show);
else if (lid_show == "tile")
    lid_tile(lid_show_c, lid_show_r);
else
    lid_all();
