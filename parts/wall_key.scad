// =============================================================================
// Wall-top keys: loose pieces that drop into the wall tops across every joint
// between wall panels, so the tops can't move in or out relative to each other.
//
//   "mid"      6x, one per mid-seam. A wide roof shape, flat side outward.
//   "corner_a" 2x, front-left and rear-right.
//   "corner_b" 2x, front-right and rear-left (mirror of a; the wrong one won't fit).
//
// Plan section, local frame: u = along the wall, n = in from the wall's outer
// face, z = 0 at the wall top. Walls print outer face down, so a pocket's inner
// side is its ceiling there. It rises at 45° toward the open seam, which lets the
// pocket print without support. At a corner the side wall gets half of the mid
// shape and a straight tongue reaches into the front / rear lip.
//
// Keys are keystoned like the dovetails (dt_keystone narrower at the bottom,
// dt_tol clearance in the pocket, confirmed with the key_test.scad coupons
// 2026-12-31). They seat just below the wall top, the lid
// rim covers them, and a hole through each pocket floor lets a pin push them
// out from below once the walls are off the base.
// =============================================================================

include <../config.scad>

key_show = "mid";   // "mid" | "corner_a" | "corner_b"

key_flat = 0.6;     // Half-width of the flat on the roof's peak

// Convex plan pieces [u, n] of a key. Corner: u = distance from the outer front / rear face.
key_mid_pts = [
    [-key_mid_l / 2, key_n0], [key_mid_l / 2, key_n0],
    [key_mid_l / 2, key_n1 - (key_mid_l / 2 - key_flat)], [key_flat, key_n1],
    [-key_flat, key_n1], [-key_mid_l / 2, key_n1 - (key_mid_l / 2 - key_flat)]
];
key_c_u0 = wall_t + wall_top_lip + wall_top_lip_gap + 0.2;   // 9.6: the side-wall half starts just past the lip gap
key_c_u1 = key_c_u0 + key_mid_l / 2;
key_corner_side = [
    [key_c_u0, key_n0], [key_c_u1, key_n0],
    [key_c_u1, key_n1 - (key_mid_l / 2 - key_flat)], [key_c_u0 + key_flat, key_n1], [key_c_u0, key_n1]
];
key_corner_tongue = [
    [key_tongue_u0, key_tongue_n0], [key_c_u0 + key_flat, key_tongue_n0],
    [key_c_u0 + key_flat, key_n1], [key_tongue_u0, key_n1]
];

function key_pieces(kind) = kind == "mid" ? [key_mid_pts] : [key_corner_side, key_corner_tongue];

module key_piece_2d(pts, grow, ends) {
    // `ends` adds clearance along u only, so a tight key can't wedge the seam open.
    minkowski() {
        offset(delta = grow) polygon(pts);
        square([2 * ends + 0.001, 0.001], center = true);
    }
}

// Tapered solid between z0 (narrow) and z1 (wide).
module key_solid(kind, grow = 0, ends = 0) {
    z1 = -key_recess;
    z0 = z1 - key_h;
    for (p = key_pieces(kind)) hull() {
        translate([0, 0, z1 - 0.02]) linear_extrude(height = 0.02) key_piece_2d(p, grow, ends);
        translate([0, 0, z0]) linear_extrude(height = 0.02) key_piece_2d(p, grow - dt_keystone, ends);
    }
}

module key_pocket(kind) {
    key_solid(kind, dt_tol);
    for (p = key_pieces(kind)) {
        translate([0, 0, -key_recess - 0.02]) linear_extrude(height = key_recess + 1)
            key_piece_2d(p, dt_tol, 0);
        translate([0, 0, -key_pocket_d]) linear_extrude(height = key_pocket_d - key_recess - key_h + 0.02)
            key_piece_2d(p, dt_tol - dt_keystone, 0);
    }
    // Clearance past the ends that point along the wall
    if (kind == "mid")
        translate([-key_mid_l / 2 - key_end_clear, key_n0 - dt_tol, -key_pocket_d])
            cube([key_mid_l + 2 * key_end_clear, key_n1 - (key_mid_l / 2 - key_flat) - key_end_clear - key_n0 + dt_tol, key_pocket_d + 1]);
    else {
        translate([key_c_u0, key_n0 - dt_tol, -key_pocket_d])
            cube([key_mid_l / 2 + key_end_clear, key_n1 - (key_mid_l / 2 - key_flat) - key_end_clear - key_n0 + dt_tol, key_pocket_d + 1]);
        // Open the side wall's half to its lip end, or a sliver is left beside the tongue
        translate([key_c_u0 - 0.3, wall_t, -key_pocket_d])
            cube([0.5, key_tongue_n0 - wall_t + 0.2, key_pocket_d + 1]);
    }
    translate([kind == "mid" ? 0 : key_c_u0 + 1.8, key_n0 + 2.9, -key_pad_t - 1])
        cylinder(h = key_pad_t, d = key_push_d, $fn = 24);
}

// Every key position: [kind, "front" | "rear" | "left" | "right" wall frame, u offset, mirror u]
function key_places() = concat(
    [for (x = wall_front_seam_xs) ["mid", "front", x, false]],
    [for (x = wall_rear_seam_xs)  ["mid", "rear",  x, false]],
    [for (y = grid_seam_ys, s = ["left", "right"]) ["mid", s, y, false]],
    [for (s = ["left", "right"]) ["corner", s, 0, false]],
    [for (s = ["left", "right"]) ["corner", s, case_d, true]]
);

// Map local (u, n, z) to the world for one wall, z = 0 at the wall top.
module key_frame(place) {
    s = place[1];
    m = place[3] ? -1 : 1;
    o = place[2];
    multmatrix(
        s == "front" ? [[m, 0, 0, o], [0,  1, 0, 0],      [0, 0, 1, lid_seat_z], [0, 0, 0, 1]] :
        s == "rear"  ? [[m, 0, 0, o], [0, -1, 0, case_d], [0, 0, 1, lid_seat_z], [0, 0, 0, 1]] :
        s == "left"  ? [[0,  1, 0, 0],      [m, 0, 0, o], [0, 0, 1, lid_seat_z], [0, 0, 0, 1]] :
                       [[0, -1, 0, case_w], [m, 0, 0, o], [0, 0, 1, lid_seat_z], [0, 0, 0, 1]])
        children();
}

// Cutters for every key pocket; subtract from each wall panel.
module wall_key_pockets() {
    for (p = key_places()) key_frame(p) key_pocket(p[0]);
}

// Thicker lip under each pocket. Clip to the panel: front / rear by X, sides by Y.
module wall_key_pads(side) {
    for (p = key_places()) {
        if (p[0] == "mid" && p[1] == side)
            key_frame(p)
                translate([-key_pad_mid / 2, wall_t - 0.5, -key_pad_t])
                    cube([key_pad_mid, wall_top_lip + 0.5, key_pad_t]);
        if (p[0] == "corner" && p[1] == side)
            key_frame(p) {
                u0 = wall_t + wall_top_lip + wall_top_lip_gap;
                translate([u0, wall_t - 0.5, -key_pad_t])
                    cube([key_c_u1 + key_end_clear + key_skin - u0, wall_top_lip + 0.5, key_pad_t]);
            }
        // Front / rear share of a corner, inboard of the side wall's inner face
        if (p[0] == "corner" && side == (p[3] ? "rear" : "front"))
            key_frame(p)
                translate([wall_t - 0.5, wall_t, -key_pad_t])
                    cube([wall_top_lip + 0.5, wall_top_lip, key_pad_t]);
    }
}

// Seated keys in world coordinates
module wall_keys() {
    for (p = key_places()) key_frame(p) key_solid(p[0]);
}

// One key as printed: wide end on the bed.
module wall_key(kind) {
    rotate([180, 0, 0]) translate([0, 0, key_recess])
        mirror([kind == "corner_b" ? 1 : 0, 0, 0])
            key_solid(kind == "mid" ? "mid" : "corner");
}

// Looser mid key, for the seam above the drive door. Its single small dovetail can't hold the seam against a dt_tol
// key, whose sloped sides wedge the panels apart along the wall. `clear` is the clearance per side in the pocket.
// `dots` are dimples in the narrow end, to tell the sizes apart.
module wall_key_loose(clear, dots) {
    dot_d = 1.4;
    dot_depth = 0.6;
    difference() {
        rotate([180, 0, 0]) translate([0, 0, key_recess]) key_solid("mid", dt_tol - clear);
        for (i = [0 : dots - 1])
            translate([(i - (dots - 1) / 2) * 3, -(key_n0 + 2.2), key_h - dot_depth])
                cylinder(h = dot_depth + 1, d = dot_d, $fn = 24);
    }
}

wall_key(key_show);
