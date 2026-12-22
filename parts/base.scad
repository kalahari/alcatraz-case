// =============================================================================
// Alcatraz base — 4×2 floor tiles (world XY, Z up from the case bottom)
//
//   base_tile(c, r)   tile column c = 0..3, row r = 0..1
//   base_c0_r0() …    same tiles, one module per part name
//   base_all()        the eight tiles in place
//
// Bands: X [0,108) [108,216) [216,324) [324,432]
//        Y [0,117.5) [117.5,235)
//
// Open alone to preview the grid. One tile:
//   openscad -D base_col=0 -D base_row=0 -o /tmp/base_c0_r0.stl parts/base.scad
// base_col / base_row < 0 shows every tile.
//
// -----------------------------------------------------------------------------
// Joint contract (wall agent matches this exactly)
//
// Every base dovetail: axis="-z", length=floor_t, origin Z = floor_t.
// Wide mouth at the top of the plate, narrow tip on the bed (Z=0). The female
// is open through the bottom (end_clear) and 0.4 mm above the plate (through),
// so the tenon never bottoms and both parts print on the bed. dt_tab_len (8)
// does not fit a 3.6 mm floor, so length is floor_t. Tile-seam section is
// dt_neck / dt_tip / dt_depth / dt_keystone.
//
// Tile seams (male on the +X / +Y tile, female on the neighbour):
//   column seams X = 108, 216, 324, protrude="+x"
//   row seam     Y = 117.5,         protrude="+y"
//   centres: col_seam_ys(male_c, r), row_seam_xs(c)
// Internal edges of the plate are pulled back base_seam_gap; the neck stays
// on the grid line. The male's 1 mm heel bridges that gap into its plate.
//
// Wall→base feet (shallow; tip under the wall, not into the interior floor):
// Wall-bottom males press axis="-z", length=floor_t. Neck on the wall OUTER
// face; depth = wall_foot_depth (≤ wall_t = 3.2), NOT the old dt_depth=10.
// Origins on the outer perimeter, protrude inward but tip ends under wall_t:
//   front  wall_front_{c}  origin (x, 0, floor_t)                  protrude="+y"
//   rear   wall_rear_{c}   origin (x, case_d, floor_t)              protrude="-y"
//   left   wall_left_{r}   origin (0, y, floor_t)                  protrude="+x"
//   right  wall_right_{r}  origin (case_w, y, floor_t)             protrude="-x"
//   centres: config wall_front_foot_xs / wall_side_foot_ys (shared with wall)
// The pocket is open at that outer face. The 1 mm heel lies outside the case.
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

// -1,-1 previews the whole grid. Set both to export one tile.
base_col = -1;
base_row = -1;

// Engagement is the full plate. Tip sits on Z=0; the pocket opens past it.
base_dt_len        = floor_t;
base_dt_through    = 0.4;
base_dt_end_clear  = 0.4;
base_dt_z          = floor_t;
base_seam_gap      = 0.15;   // internal plate edges, each side (necks stay on the grid)

assert(base_dt_len == floor_t, "base tenons are the plate thickness so the tip is on the bed");
assert(base_col < 0 || (base_col >= 0 && base_col < grid_nx), "base_col out of range");
assert(base_row < 0 || (base_row >= 0 && base_row < grid_ny), "base_row out of range");

function tile_x0(c) = c * grid_pitch_x;
function tile_y0(r) = r * grid_pitch_y;
function tile_x1(c) = (c + 1) * grid_pitch_x;
function tile_y1(r) = (r + 1) * grid_pitch_y;

// Plate footprint. Outer edges stay on the case; internal edges recede.
function tile_bounds(c, r) = [
    c == 0 ? tile_x0(c) : tile_x0(c) + base_seam_gap,
    r == 0 ? tile_y0(r) : tile_y0(r) + base_seam_gap,
    c == grid_nx - 1 ? tile_x1(c) : tile_x1(c) - base_seam_gap,
    r == grid_ny - 1 ? tile_y1(r) : tile_y1(r) - base_seam_gap
];

function in_tile(c, r, x, y) =
    x >= tile_x0(c) && x < tile_x1(c) && y >= tile_y0(r) && y < tile_y1(r);

function overlaps_tile(c, r, x0, y0, x1, y1) =
    x1 > tile_x0(c) && x0 < tile_x1(c) && y1 > tile_y0(r) && y0 < tile_y1(r);

// -----------------------------------------------------------------------------
// Tab centres. Insets keep a column tab out of a row tab (each protrudes
// dt_depth and is dt_tip wide) and out of the shallow wall pockets. The X=324
// seam and the right / left walls pick different centres so the pockets miss
// the serial plate, ITX standoffs F and J, the Y=65/130/195 ribs, the cage
// foot walls, and the PSU rails.
// -----------------------------------------------------------------------------

function col_seam_ys(c, r) =
    (r == 0 && c == 2) ? [42, 90] :
    (r == 0)           ? [38, 86] :
    (r == 1 && c == 2) ? [148] :
                         [160, 210];

function row_seam_xs(c) =
    (c == 3) ? [384] :
               [c * grid_pitch_x + 36, c * grid_pitch_x + 72];

// Shared with parts/wall.scad via config.scad wall_front_foot_xs / wall_side_foot_ys.
function wall_front_xs(c) = wall_front_foot_xs[c];
function wall_rear_xs(c)  = wall_front_foot_xs[c];
function wall_left_ys(r)  = wall_side_foot_ys[r];
function wall_right_ys(r) = wall_side_foot_ys[r];

assert(wall_front_xs(0) == [22.5, 46.5, 70.5, 94.5]);
assert(wall_front_xs(3) == [348, 370, 392, 414]);
assert(wall_left_ys(0) == [24, 48, 72, 96]);
assert(wall_left_ys(1) == [139, 163, 187, 211]);
assert(wall_rear_xs(3) == wall_front_xs(3));
assert(wall_right_ys(1) == wall_left_ys(1));

// -----------------------------------------------------------------------------
// Plate. All outer edges and corners are square.
// -----------------------------------------------------------------------------

module case_floor() {
    cube([case_w, case_d, floor_t]);
}

module base_plate(c, r) {
    b = tile_bounds(c, r);
    intersection() {
        translate([b[0], b[1], -0.5])
            cube([b[2] - b[0], b[3] - b[1], floor_t + 1]);
        case_floor();
    }
}

module clip_tile(c, r, z0, z1) {
    b = tile_bounds(c, r);
    intersection() {
        translate([b[0], b[1], z0])
            cube([b[2] - b[0], b[3] - b[1], z1 - z0]);
        children();
    }
}

// Every base joint's footprint, [label, x0, x1, y0, y1] (world), for check_dovetails.scad.
function base_dt_boxes() = concat(
    [for (c = [0 : grid_nx - 2], r = [0 : grid_ny - 1], y = col_seam_ys(c, r))
        [str("column seam X=", tile_x1(c), " tab Y=", y), tile_x1(c), tile_x1(c) + dt_depth, y - dt_tip / 2, y + dt_tip / 2]],
    [for (c = [0 : grid_nx - 1], r = [0 : grid_ny - 2], x = row_seam_xs(c))
        [str("row seam Y=", tile_y1(r), " tab X=", x), x - dt_tip / 2, x + dt_tip / 2, tile_y1(r), tile_y1(r) + dt_depth]],
    [for (c = [0 : grid_nx - 1], x = wall_front_xs(c))
        [str("front foot X=", x), x - dt_tip / 2, x + dt_tip / 2, 0, wall_foot_depth]],
    [for (c = [0 : grid_nx - 1], x = wall_rear_xs(c))
        [str("rear foot X=", x), x - dt_tip / 2, x + dt_tip / 2, case_d - wall_foot_depth, case_d]],
    [for (r = [0 : grid_ny - 1], y = wall_left_ys(r))
        [str("left foot Y=", y), 0, wall_foot_depth, y - dt_tip / 2, y + dt_tip / 2]],
    [for (r = [0 : grid_ny - 1], y = wall_right_ys(r))
        [str("right foot Y=", y), case_w - wall_foot_depth, case_w, y - dt_tip / 2, y + dt_tip / 2]]
);

// -----------------------------------------------------------------------------
// Tile-to-tile dovetails
// -----------------------------------------------------------------------------

module base_seam_males(c, r) {
    if (c < grid_nx - 1)
        for (y = col_seam_ys(c, r))
            translate([(c + 1) * grid_pitch_x, y, base_dt_z])
                dt_male_tab(length = base_dt_len, axis = "-z", protrude = "+x");
    if (r < grid_ny - 1)
        for (x = row_seam_xs(c))
            translate([x, (r + 1) * grid_pitch_y, base_dt_z])
                dt_male_tab(length = base_dt_len, axis = "-z", protrude = "+y");
}

module base_seam_females(c, r) {
    if (c > 0)
        for (y = col_seam_ys(c - 1, r))
            translate([c * grid_pitch_x, y, base_dt_z])
                dt_female_pocket(length = base_dt_len, axis = "-z", protrude = "+x",
                                 through = base_dt_through, end_clear = base_dt_end_clear);
    if (r > 0)
        for (x = row_seam_xs(c))
            translate([x, r * grid_pitch_y, base_dt_z])
                dt_female_pocket(length = base_dt_len, axis = "-z", protrude = "+y",
                                 through = base_dt_through, end_clear = base_dt_end_clear);
}

// -----------------------------------------------------------------------------
// Wall-frame sockets. Shallow keep: tip under wall_t, no deep interior cut.
// Wall males use depth=wall_foot_depth (parts/wall.scad); pockets match.
// -----------------------------------------------------------------------------

module wall_pocket_keep(protrude) {
    // Mouth open at the outer face (the wall tab's neck). The 1 mm heel is
    // outside the case; `mouth` lets the cutter cross that face so the neck
    // is actually removed.
    // Reach stops just past the shallow tip — no keep-out for a 10 mm tab.
    z0 = -2;
    zh = floor_t + 8;
    mouth = 0.2;
    reach = wall_foot_depth + dt_tol + 0.5;
    if (protrude == "+x")
        translate([-mouth, -10, z0])
            cube([reach + mouth, case_d + 20, zh]);
    else if (protrude == "-x")
        translate([case_w - reach, -10, z0])
            cube([reach + mouth, case_d + 20, zh]);
    else if (protrude == "+y")
        translate([-10, -mouth, z0])
            cube([case_w + 20, reach + mouth, zh]);
    else
        translate([-10, case_d - reach, z0])
            cube([case_w + 20, reach + mouth, zh]);
}

module wall_pocket(x, y, protrude, depth = wall_foot_depth) {
    intersection() {
        translate([x, y, base_dt_z])
            dt_female_pocket(length = base_dt_len, depth = depth, axis = "-z",
                             protrude = protrude, through = base_dt_through,
                             end_clear = base_dt_end_clear);
        wall_pocket_keep(protrude);
    }
}

module base_wall_females(c, r) {
    if (r == 0)
        for (x = wall_front_xs(c))
            wall_pocket(x, 0, "+y");
    if (r == grid_ny - 1)
        for (x = wall_rear_xs(c))
            wall_pocket(x, case_d, "-y");
    if (c == 0)
        for (y = wall_left_ys(r))
            wall_pocket(0, y, "+x");
    if (c == grid_nx - 1)
        for (y = wall_right_ys(r))
            wall_pocket(case_w, y, "-x");
}

// -----------------------------------------------------------------------------
// HDD cage foot pockets. Positions are the chassis loop, unchanged.
// Rear feet sit at Y ≈ 179, so they land on r1 (the feature map's r0 note
// does not match the frozen foot coordinates).
// -----------------------------------------------------------------------------

module cage_floor_pockets(c, r) {
    foot_s = 12.0;
    pkt_c  = 0.3;
    pkt_cr = 0.5;   // right side: a little more, so the four pockets cannot bind on foot spacing
    pkt_w  = 2.4;
    pkt_h  = cage_lift - 0.3;
    pkt_gus_run = 5.0;
    for (fx = [cage_x, cage_x + cage_w - foot_s], fy0 = [cage_y, cage_y + cage_d - foot_s]) {
        is_front = (fy0 == cage_y);
        fy = (is_front && fx == cage_x + cage_w - foot_s) ? cage_y + cage_fr_dy : fy0;
        if (in_tile(c, r, fx + foot_s / 2, fy + foot_s / 2)) {
            difference() {
                translate([fx - pkt_c - pkt_w, fy - pkt_c - pkt_w, floor_t])
                    cube([foot_s + pkt_c + pkt_cr + 2 * pkt_w,
                          foot_s + (is_front ? (pkt_c + pkt_w) : 2 * (pkt_c + pkt_w)),
                          pkt_h]);
                translate([fx - pkt_c, fy - pkt_c, floor_t - 0.5])
                    cube([foot_s + pkt_c + pkt_cr,
                          foot_s + (is_front ? (pkt_c + pkt_w + 1.0) : 2 * pkt_c),
                          pkt_h + 1.5]);
            }
            pkt_o = pkt_c + pkt_w;
            gussets = concat(
                [[fx - pkt_o, fy + foot_s / 2, 180],
                 [fx + foot_s + pkt_cr + pkt_w, fy + foot_s / 2, 0],
                 [fx + foot_s / 2, fy - pkt_o, 270]],
                is_front ? [] : [[fx + foot_s / 2, fy + foot_s + pkt_o, 90]]);
            for (g = gussets)
                translate([g[0], g[1], floor_t])
                    rotate([0, 0, g[2]])
                        rotate([90, 0, 0])
                            linear_extrude(height = pkt_w, center = true)
                                polygon([[-0.5, 0], [pkt_gus_run, 0], [-0.5, pkt_h]]);
        }
    }
}

// -----------------------------------------------------------------------------
// Shelf M4 bosses. Six inserts; the hole is the chassis pair (insert from the
// top, M4 clearance out the bottom). Centres fall where the shelf slots are,
// which is not one-per-column on the rear row (two of them are on c2_r1).
// -----------------------------------------------------------------------------

module shelf_bosses(c, r) {
    for (s = shelf_inserts) {
        p = shelf_insert_pos(s);
        if (in_tile(c, r, p[0], p[1])) {
            translate([p[0], p[1], 0]) {
                translate([0, 0, floor_t - 0.01]) {
                    cylinder(h = shelf_insert_boss_z - floor_t + 0.01, d = shelf_insert_boss_d);
                    cylinder(h = 2, d1 = shelf_insert_boss_d + 4, d2 = shelf_insert_boss_d);
                }
            }
        }
    }
}

module shelf_boss_holes(c, r) {
    for (s = shelf_inserts) {
        p = shelf_insert_pos(s);
        if (in_tile(c, r, p[0], p[1])) {
            translate([p[0], p[1], shelf_insert_boss_z - shelf_insert_h - 0.5])
                cylinder(h = shelf_insert_h + 1.5, d = shelf_insert_d);
            translate([p[0], p[1], -1])
                cylinder(h = shelf_insert_boss_z + 2, d = m4_hole_d);
        }
    }
}

// -----------------------------------------------------------------------------
// ITX M3 standoffs. The board centroid is on c2_r0; the four holes are not.
// Hole F and hole J are centred just inside c3 and hang across X=324, so that
// tile grows an ear under the boss and c2 loses a matching notch. The ear is
// the only thing that crosses a seam besides the dovetails.
// -----------------------------------------------------------------------------

itx_boss_r  = 4.5;  // od 9
itx_ear_pad = 0.6;

module itx_standoffs(c, r) {
    for (h = itx_holes) {
        x = itx_x + h[0];
        y = itx_y + h[1];
        if (in_tile(c, r, x, y))
            translate([x, y, floor_t - 0.02])
                m3_standoff(h = itx_standoff_h + 0.02, od = 9.0);
    }
}

module itx_standoff_ears(c, r) {
    for (h = itx_holes) {
        x = itx_x + h[0];
        y = itx_y + h[1];
        if (in_tile(c, r, x, y) && x - itx_boss_r < tile_x0(c)) {
            x_ear = x - itx_boss_r - itx_ear_pad;
            translate([x_ear, y - itx_boss_r - itx_ear_pad, 0])
                cube([tile_x0(c) + base_seam_gap + 0.04 - x_ear,
                      2 * (itx_boss_r + itx_ear_pad),
                      floor_t]);
        }
    }
}

module itx_standoff_notches(c, r) {
    if (c < grid_nx - 1)
        for (h = itx_holes) {
            x = itx_x + h[0];
            y = itx_y + h[1];
            if (in_tile(c + 1, r, x, y) && x - itx_boss_r < tile_x1(c)) {
                x_ear = x - itx_boss_r - itx_ear_pad;
                translate([x_ear - base_seam_gap, y - itx_boss_r - itx_ear_pad - base_seam_gap, -1])
                    cube([tile_x1(c) + 1 - (x_ear - base_seam_gap),
                          2 * (itx_boss_r + itx_ear_pad + base_seam_gap),
                          floor_t + 2]);
            }
        }
}

// -----------------------------------------------------------------------------
// PSU cradle rails and stops, clipped to this tile. The left-front stop and
// both rails cross Y=117.5 and are split there.
// -----------------------------------------------------------------------------

module psu_cradle_world() {
    for (px = [psu_x + 8, psu_x + psu_w - 18])
        translate([px, psu_y, floor_t])
            cube([10.0, psu_d, psu_pad_h]);
    translate([psu_x - 3.2, psu_y + 20, floor_t])
        cube([3.2, 24.0, psu_pad_h + 14.0]);
    translate([psu_x - 3.2, psu_y + psu_d - 44, floor_t])
        cube([3.2, 24.0, psu_pad_h + 14.0]);
    translate([psu_x + 20, psu_y - 3.2, floor_t])
        cube([46.0, 3.2, psu_pad_h + 10.0]);
}

module psu_cradle(c, r) {
    x0 = psu_x - 3.2;
    y0 = psu_y - 3.2;
    x1 = psu_x + psu_w;
    y1 = psu_y + psu_d;
    if (overlaps_tile(c, r, x0, y0, x1, y1))
        clip_tile(c, r, floor_t - 0.5, floor_t + psu_pad_h + 16)
            psu_cradle_world();
}

// -----------------------------------------------------------------------------
// FT232H mount. Same plate, ribs and M2 pockets as serial_adapter_mount().
// The plate butts the front wall's inner face (the old model fused 0.5 mm
// into the wall solid, which is a separate part now).
// -----------------------------------------------------------------------------

module serial_mount(c, r) {
    if (in_tile(c, r, ser_plate_x0 + ser_plate_t / 2, ser_pcb_y0 + 1)) {
        top_z = ser_pcb_z0 + ser_pcb_w + 2.0;
        y0 = wall_t;
        y1 = ser_pcb_y0 + ser_pcb_l + 1.0;
        difference() {
            union() {
                translate([ser_plate_x0, y0, floor_t - 0.01])
                    cube([ser_plate_t, y1 - y0, top_z - floor_t]);
                for (hy = ser_hole_dy) {
                    ya = max(y0, ser_pcb_y0 + hy - ser_rib_w / 2);
                    yb = ser_pcb_y0 + hy + ser_rib_w / 2;
                    translate([ser_plate_x0 + ser_plate_t - 0.01, ya, floor_t - 0.01])
                        cube([ser_standoff + 0.01, yb - ya, ser_pcb_z0 + ser_pcb_w - floor_t]);
                }
            }
            for (hy = ser_hole_dy, hz = ser_hole_dz)
                translate([ser_plate_x0 - 1, ser_pcb_y0 + hy, ser_pcb_z0 + hz])
                    rotate([0, 90, 0]) {
                        cylinder(h = ser_insert_l + 0.3 + 1, d = ser_insert_d);
                        cylinder(h = ser_plate_t + ser_standoff + 2, d = ser_screw_d);
                    }
        }
    }
}

// -----------------------------------------------------------------------------
// Floor ribs Y = 65 / 130 / 195. The chassis rib runs almost the full inner
// width and stops 1 mm short of the PSU; each tile keeps the piece inside
// its footprint.
// -----------------------------------------------------------------------------

module floor_ribs(c, r) {
    // Ribs start just past the shallow wall-foot tip (under wall_t). Old
    // wall_t+6 clearance was for the retired 10 mm tip into the plate.
    rib_wall_clear = wall_foot_depth + 1.0;
    x0 = tile_bounds(c, r)[0];
    y0 = tile_bounds(c, r)[1];
    x1 = tile_bounds(c, r)[2];
    y1 = tile_bounds(c, r)[3];
    for (ry = [65, 130, 195]) {
        ryb0 = ry - 1.6;
        ryb1 = ry + 1.6;
        if (ryb1 > tile_y0(r) && ryb0 < tile_y1(r)) {
            under_psu = ry + 1.6 > psu_y && ry - 1.6 < psu_y + psu_d;
            rx0 = rib_wall_clear;
            rx1 = under_psu ? psu_x - 1.0 : case_w - rib_wall_clear;
            cx0 = max(rx0, x0);
            cx1 = min(rx1, x1);
            cy0 = max(ryb0, y0);
            cy1 = min(ryb1, y1);
            if (cx1 > cx0 + 0.2 && cy1 > cy0)
                translate([cx0, cy0, floor_t - 0.01])
                    cube([cx1 - cx0, cy1 - cy0, 3.01]);
        }
    }
}

// -----------------------------------------------------------------------------
// One tile
// -----------------------------------------------------------------------------

module base_tile(c, r) {
    difference() {
        union() {
            base_plate(c, r);
            itx_standoff_ears(c, r);
            base_seam_males(c, r);
            cage_floor_pockets(c, r);
            shelf_bosses(c, r);
            itx_standoffs(c, r);
            psu_cradle(c, r);
            serial_mount(c, r);
            floor_ribs(c, r);
        }
        base_seam_females(c, r);
        base_wall_females(c, r);
        shelf_boss_holes(c, r);
        itx_standoff_notches(c, r);
    }
}

module base_c0_r0() { base_tile(0, 0); }
module base_c1_r0() { base_tile(1, 0); }
module base_c2_r0() { base_tile(2, 0); }
module base_c3_r0() { base_tile(3, 0); }
module base_c0_r1() { base_tile(0, 1); }
module base_c1_r1() { base_tile(1, 1); }
module base_c2_r1() { base_tile(2, 1); }
module base_c3_r1() { base_tile(3, 1); }

module base_all() {
    for (c = [0 : grid_nx - 1], r = [0 : grid_ny - 1])
        base_tile(c, r);
}

if (base_col < 0 || base_row < 0)
    base_all();
else
    base_tile(base_col, base_row);
