// =============================================================================
// Removable lid — 2×4 keystoned tiles (lid_c{0-3}_r{0-1})
//
// Plate underside is z = 0 (world Z = lid_seat_z when seated). +Z is up.
// Columns X = [0,108), [108,216), [216,324), [324,432).
// Rows    Y = [0,117.5), [117.5,235).
//
// Tile joints (same API as the base): dt_male_tab on each tile's +X and +Y
// edges, dt_female_pocket on the neighbour's −X and −Y. Column seams
// protrude="+x", the row seam protrude="+y", both press axis="-z"
// (wide mouth at the top face, narrow tip down). No Z-stop.
//
// Lock: outboard side skirts carry lid_bead_segment males. The wall agent
// cuts matching lid_groove_segment females in the side-wall outer faces.
// Drop the lid lid_seg_slide (32 mm) rearward of seated, then slide it
// forward 32 mm. Front/rear skirts are omitted: a bead can only enter its
// groove along the bead, and this slide is along Y, so only the side beads
// engage. The old wall-top inverted tenons and centre-rail sockets are gone.
//
// Bead frame (lid_bead_segment): x = 0 at the wall outer face, +x toward the
// skirt, bulb toward −x (into the wall). Right side uses that frame at
// x = case_w. Left side is mirrored. Centreline local z = lid_bead_cz
// (world Z = lid_seat_z + lid_bead_cz when seated). Skirt is lid_skirt_t
// outboard of the outer face (0.55 mm left to the shelf inner wall).
//
// Cage capture ribs on lid_c0_r0 / lid_c1_r0 keep the frozen cage's X centres,
// Y extent and drop. They run past the row seam (the cage does). Row-seam
// tabs on c0/c1 sit in the gaps between those ribs.
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

// --- Joints -----------------------------------------------------------------
// Engagement equals dt_tab_len: the 3.2 mm plate plus a short boss under it.
lid_joint_len  = dt_tab_len;                 // 8.0
lid_joint_drop = lid_joint_len - lid_t;      // 4.8 under the plate
lid_boss_w     = dt_tip + 4;                 // 22: ~2 mm skin each side of the tip
lid_boss_fem   = dt_depth + 6;               // 16: skin past the seated tip
lid_boss_male  = 8;                          // parent-side anchor for the hanging tab
// Column-seam tabs, Y offset from the tile's front edge. Inset past the row
// bosses (lid_boss_fem) plus half a tip, so a row pocket never meets a column pocket.
lid_col_tab_dy = [28, 58.75, 89.5];

// Row-seam tabs, X offset from the tile's left edge.
// c0 / c1 are shifted off the frozen capture-rib X centres (see assert below).
function lid_row_tab_dx(c) =
    c == 0 ? [38, 62] :
    c == 1 ? [24, 72] :
             [22, 86];

// Capture-rib X blocks the row-seam tabs must miss (1 mm gap, checked below).
// Press ribs are 4 mm centred; the side stay runs +X from its inner face.
function lid_capture_x_blocks() = [
    [cage_x + cage_cap_rib_in - 2,           cage_x + cage_cap_rib_in + 2],
    [cage_x + cage_w / 2 - 2,                cage_x + cage_w / 2 + 2],
    [cage_x + cage_w - cage_cap_rib_in - 2,  cage_x + cage_w - cage_cap_rib_in + 2],
    [cage_x + cage_w + cage_pad_gap,         cage_x + cage_w + cage_pad_gap + 4]
];

// --- Side lock --------------------------------------------------------------
// lid_bead_land / lid_bead_cz live in config.scad (shared with wall grooves).
lid_skirt_t    = 1.6;                                   // outboard of the outer face
lid_skirt_drop = lid_bead_tip + 2 * lid_bead_land;      // 6.4
// Seated bead windows. Pitch is 2*lid_seg_slide, so a bead shifted +32 mm
// sits in the gap (34 mm) between windows. The rear bead, shifted +32 mm,
// hangs behind the case and slides in from the rear.
function lid_lock_spans() = concat(
    [for (i = [0 : lid_seg_count - 1])
        [lid_seg_start + i * 2 * lid_seg_slide,
         lid_seg_start + i * 2 * lid_seg_slide + lid_bead_seg]],
    [[case_d - lid_bead_seg, case_d]]
);

// --- Underside stiffeners (not the cage ribs) ------------------------------
lid_rib_h     = 4.0;
lid_rib_w     = 3.2;
lid_rib_inset = 22;   // stops short of the joint bosses
// X centre of the Y-running rib: between the capture ribs on c0/c1.
function lid_stiff_cx(c) =
    c == 0 ? 54 :
    c == 1 ? 128 :
    c == 2 ? (2 * grid_pitch_x + grid_pitch_x / 2) :
             (3 * grid_pitch_x + grid_pitch_x / 2);

assert((shelf_inner_w - case_w) / 2 - lid_skirt_t >= 0.4, "lid skirt eats the shelf clearance");
assert(lid_joint_drop > 2, "lid dovetail needs a boss under the plate");

module lid_assert_lock() {
    spans = lid_lock_spans();
    for (i = [0 : len(spans) - 1]) {
        assert(spans[i][1] <= grid_pitch_y + 0.01 || spans[i][0] >= grid_pitch_y - 0.01,
            str("bead crosses the row seam: ", spans[i]));
        d0 = spans[i][0] + lid_seg_slide;
        d1 = spans[i][1] + lid_seg_slide;
        for (j = [0 : len(spans) - 1])
            assert(d1 <= spans[j][0] + 0.01 || d0 >= spans[j][1] - 0.01,
                str("dropped bead overlaps a seated bead: ", spans[i]));
    }
    for (c = [0 : 1])
        for (dx = lid_row_tab_dx(c)) {
            x = c * grid_pitch_x + dx;
            for (blk = lid_capture_x_blocks())
                assert(x + dt_tip / 2 <= blk[0] - 1 || x - dt_tip / 2 >= blk[1] + 1,
                    str("row tab on c", c, " hits a capture rib"));
        }
}

// Boss under one tab. `role` "male" anchors the parent side of the neck;
// "female" is the meat the pocket is cut from (protrude side of the neck).
module lid_joint_boss(x, y, protrude, role) {
    d = (role == "male") ? lid_boss_male : lid_boss_fem;
    w = lid_boss_w;
    if (protrude == "+x") {
        x0 = (role == "male") ? x - d : x;
        translate([x0, y - w / 2, -lid_joint_drop])
            cube([d, w, lid_joint_drop]);
    } else {
        y0 = (role == "male") ? y - d : y;
        translate([x - w / 2, y0, -lid_joint_drop])
            cube([w, d, lid_joint_drop]);
    }
}

module lid_joint(x, y, protrude, role) {
    translate([x, y, lid_t])
        if (role == "male")
            dt_male_tab(length = lid_joint_len, axis = "-z", protrude = protrude);
        else
            dt_female_pocket(length = lid_joint_len, axis = "-z", protrude = protrude);
}

// Continuous outboard skirt along one side of a tile, overlapped 0.02 mm
// into the plate and 0.02 mm past each Y end so neighbouring tiles fuse.
module lid_side_skirt(side, y0, y1) {
    yb = y0 - 0.02;
    ys = (y1 - y0) + 0.04;
    if (side == "left")
        translate([-lid_skirt_t, yb, -lid_skirt_drop])
            cube([lid_skirt_t + 0.02, ys, lid_skirt_drop]);
    else
        translate([case_w - 0.02, yb, -lid_skirt_drop])
            cube([lid_skirt_t + 0.02, ys, lid_skirt_drop]);
}

// Male beads whose seated window lies wholly inside [y0, y1].
module lid_side_beads(side, y0, y1) {
    for (span = lid_lock_spans())
        if (span[0] >= y0 - 0.01 && span[1] <= y1 + 0.01) {
            if (side == "right")
                translate([case_w, 0, 0])
                    lid_bead_segment(span[0], span[1], z = lid_bead_cz);
            else
                mirror([1, 0, 0])
                    lid_bead_segment(span[0], span[1], z = lid_bead_cz);
        }
}

// One cage-capture rib. Profile matches the printed lid: 4 mm wide, filleted
// ends, bottom cage_pad_h (or `drop`) below the plate, Y = cage_y .. cage_y+cage_d.
// A 0.04 mm wafer ties it into THIS tile's plate only — the run past y_fuse
// stays under the next row without biting that tile.
module lid_fillet_rib(x_left, drop, y_fuse) {
    cap_rib_w = 4.0;
    cap_rib_r = 4.0;
    translate([x_left, cage_y, 0])
        rotate([90, 0, 90])
            linear_extrude(height = cap_rib_w)
                hull() {
                    translate([0, -0.5]) square([cage_d, 0.5]);
                    translate([cap_rib_r, -drop + cap_rib_r]) circle(r = cap_rib_r);
                    translate([cage_d - cap_rib_r, -drop + cap_rib_r]) circle(r = cap_rib_r);
                }
    y1 = min(cage_y + cage_d, y_fuse);
    translate([x_left, cage_y, -0.02])
        cube([cap_rib_w, max(y1 - cage_y, 0.01), 0.04]);
}

// Frozen cage interface, split across the two left-front tiles.
// c0: inboard press ribs. c1: outer press rib, +X stay, and its gussets.
module lid_cage_capture(c) {
    cap_rib_w = 4.0;
    y_fuse = grid_pitch_y; // r0 / r1 seam; both callers are r0
    if (c == 0) {
        lid_fillet_rib(cage_x + cage_cap_rib_in - cap_rib_w / 2, cage_pad_h, y_fuse);
        lid_fillet_rib(cage_x + cage_w / 2 - cap_rib_w / 2,       cage_pad_h, y_fuse);
    } else if (c == 1) {
        lid_fillet_rib(cage_x + cage_w - cage_cap_rib_in - cap_rib_w / 2, cage_pad_h, y_fuse);
        side_rib_h = cage_pad_h + 10.0;
        side_rib_x = cage_x + cage_w + cage_pad_gap;
        lid_fillet_rib(side_rib_x, side_rib_h, y_fuse);
        gusset_w = 12.0;
        gusset_h = side_rib_h - 2.0;
        rib_w = 3.2;
        for (gy = [70, 166])
            translate([side_rib_x + cap_rib_w - 0.5, gy + rib_w / 2, 0])
                rotate([90, 0, 0])
                    linear_extrude(height = rib_w)
                        polygon([
                            [0, 0],
                            [gusset_w + 0.5, 0],
                            [0.5, -gusset_h],
                            [0, -gusset_h]
                        ]);
    }
}

// Clearance boxes around the capture ribs / stay / gussets (stiffener cut only).
module lid_capture_keepout() {
    // 2.5 mm closes the 4.3 mm gap between the c1 press rib and the side stay
    // so a stiffener cannot leave a hair sliver between them.
    m = 2.5;
    cap_rib_w = 4.0;
    ys = cage_y - m;
    yd = cage_d + 2 * m;
    for (cx = [cage_x + cage_cap_rib_in, cage_x + cage_w / 2,
               cage_x + cage_w - cage_cap_rib_in])
        translate([cx - cap_rib_w / 2 - m, ys, -cage_pad_h - m])
            cube([cap_rib_w + 2 * m, yd, cage_pad_h + m + 0.2]);
    side_rib_x = cage_x + cage_w + cage_pad_gap;
    side_h = cage_pad_h + 10.0;
    translate([side_rib_x - m, ys, -side_h - m])
        cube([cap_rib_w + 2 * m, yd, side_h + m + 0.2]);
    for (gy = [70, 166])
        translate([side_rib_x - m, gy - 1.6 - m, -side_h - m])
            cube([cap_rib_w + 12.0 + 2 * m, 3.2 + 2 * m, side_h + m + 0.2]);
}

// One short cross per tile, stopped inside the joint bosses.
// Keepout splits any run that would cross a capture rib on the other row.
module lid_stiffeners(c, r) {
    x0 = c * grid_pitch_x;
    y0 = r * grid_pitch_y;
    dx = grid_pitch_x - 2 * lid_rib_inset;
    dy = grid_pitch_y - 2 * lid_rib_inset;
    difference() {
        union() {
            translate([lid_stiff_cx(c) - lid_rib_w / 2, y0 + lid_rib_inset, -lid_rib_h])
                cube([lid_rib_w, dy, lid_rib_h]);
            translate([x0 + lid_rib_inset, y0 + grid_pitch_y / 2 - lid_rib_w / 2, -lid_rib_h])
                cube([dx, lid_rib_w, lid_rib_h]);
        }
        lid_capture_keepout();
    }
}

// Top-edge chamfer of the full lid (only the outer perimeter bites a tile)
// plus the four vertical corner chamfers, carried out through the skirts.
module lid_perimeter_cuts() {
    cbox_edge_chamfer_cut(case_w, case_d, edge_chamfer, lid_t, up = true);
    c = edge_chamfer;
    s = lid_skirt_t + 1;
    z0 = -lid_skirt_drop - 1;
    for (sx = [0, 1], sy = [0, 1])
        translate([sx * case_w, sy * case_d, z0])
            mirror([sx, 0, 0])
                mirror([0, sy, 0])
                    linear_extrude(height = lid_t - z0 + 1)
                        polygon([[-s, -s], [c + s, -s], [-s, c + s]]);
}

// Column c, row r. Males on +X / +Y, females on −X / −Y.
module lid_tile(c, r) {
    assert(c >= 0 && c < grid_nx && r >= 0 && r < grid_ny, "lid_tile index out of range");
    lid_assert_lock();
    x0 = c * grid_pitch_x;
    y0 = r * grid_pitch_y;
    x1 = x0 + grid_pitch_x;
    y1 = y0 + grid_pitch_y;

    difference() {
        union() {
            translate([x0, y0, 0])
                cube([grid_pitch_x, grid_pitch_y, lid_t]);

            if (c < grid_nx - 1)
                for (dy = lid_col_tab_dy) {
                    lid_joint_boss(x1, y0 + dy, "+x", "male");
                    lid_joint(x1, y0 + dy, "+x", "male");
                }
            if (r < grid_ny - 1)
                for (dx = lid_row_tab_dx(c)) {
                    lid_joint_boss(x0 + dx, y1, "+y", "male");
                    lid_joint(x0 + dx, y1, "+y", "male");
                }
            // Female bosses are unioned here and opened by the pocket below.
            if (c > 0)
                for (dy = lid_col_tab_dy)
                    lid_joint_boss(x0, y0 + dy, "+x", "female");
            if (r > 0)
                for (dx = lid_row_tab_dx(c))
                    lid_joint_boss(x0 + dx, y0, "+y", "female");

            if (c == 0) {
                lid_side_skirt("left", y0, y1);
                lid_side_beads("left", y0, y1);
            }
            if (c == grid_nx - 1) {
                lid_side_skirt("right", y0, y1);
                lid_side_beads("right", y0, y1);
            }
            if (r == 0 && (c == 0 || c == 1))
                lid_cage_capture(c);

            lid_stiffeners(c, r);
        }

        if (c > 0)
            for (dy = lid_col_tab_dy)
                lid_joint(x0, y0 + dy, "+x", "female");
        if (r > 0)
            for (dx = lid_row_tab_dx(c))
                lid_joint(x0 + dx, y0, "+y", "female");
        lid_perimeter_cuts();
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

// Tiles covering one old half. Left is c0+c1 (seam now at X=216, was 214).
// Implicit union, so the current assembly preview still reads as two halves.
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
