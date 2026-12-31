// =============================================================================
// Wall-top key test coupons: mid and corner keys at five clearances, to try in the pockets of the printed walls.
//
// The pockets' sloped inner side rises off the bed as the walls print, so like the wall feet it comes out as small
// stairs that stick out past the drawn face. These coupons check that the keys' dt_tol (0.05) isn't too tight there.
//
// Each key hangs under a labelled grip, so it can be pulled back out without the push-out hole. Seated, the grip
// is grip_gap above the wall top; if the gap is bigger, the key isn't all the way down. The grip points out of the case.
//
//   top row     mid keys, for any mid-seam
//   bottom row  corner_a keys, for the front-left and rear-right corners (corner_b is the mirror image)
//
// The number is the clearance per side, in hundredths of a mm. 05 is the key as designed,
// and fitted best for both types in the printed walls (2026-12-31).
// Prints grip down, key up. Use the nozzle, layer height and settings the real keys will have.
// =============================================================================

include <../config.scad>
use <wall_key.scad>

clears   = [0.05, 0.10, 0.15, 0.20, 0.25];
grip_gap = 0.8;     // between the wall top and a seated coupon's grip
grip_t   = 2.4;
grip_w   = 16;      // along the wall
grip_n0  = -11;     // out past the wall's outer face, room for the label
grip_n1  = 8;       // over the key
label_d  = 0.8;
spacing  = 10;

function label(c) = let(n = round(c * 100)) n < 10 ? str("0", n) : str(n);
function grip_u(kind) = kind == "mid" ? 0 : 8.5;   // middle of the key along the wall

// A corner key is two convex pieces that overlap by only key_flat. Shrinking each one pulls them apart at the narrow
// end, so fill the joint. The fill's end follows the shrunk 45 degree side, so it adds nothing past the key's outline.
module corner_fill(grow) {
    u0 = wall_t + wall_top_lip + wall_top_lip_gap + 0.2;    // key_c_u0 and key_flat in wall_key.scad
    flat = 0.6;
    hull() for (e = [[-key_recess - 0.02, grow], [-key_recess - key_h, grow - dt_keystone]])
        translate([u0 - 1, key_tongue_n0 - e[1], e[0]])
            cube([1 + flat + e[1] * (sqrt(2) - 1), key_n1 - key_tongue_n0 + 2 * e[1], 0.02]);
}

// Local wall frame of wall_key.scad: u along the wall, n in from the outer face, z = 0 at the wall top
module key_coupon(kind, c) {
    grow = dt_tol - c;     // the pocket is dt_tol bigger than the drawn key
    key_solid(kind, grow);
    if (kind == "corner") corner_fill(grow);
    // The key's wide end carried up to the grip
    for (p = key_pieces(kind))
        translate([0, 0, -key_recess - 0.02]) linear_extrude(height = key_recess + grip_gap + 0.04)
            key_piece_2d(p, grow, 0);
    difference() {
        translate([grip_u(kind) - grip_w / 2, grip_n0, grip_gap]) cube([grip_w, grip_n1 - grip_n0, grip_t]);
        translate([grip_u(kind), grip_n0 / 2 + 0.2, grip_gap + label_d]) rotate([180, 0, 0])
            linear_extrude(height = label_d + 1)
                text(label(c), size = 7, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }
}

module key_coupon_print(kind, c) {
    translate([-grip_u(kind), 0, grip_gap + grip_t]) rotate([180, 0, 0]) key_coupon(kind, c);
}

module key_coupon_set() {
    for (i = [0 : len(clears) - 1], k = [0, 1])
        translate([i * (grip_w + spacing), k * (grip_n1 - grip_n0 + spacing), 0])
            key_coupon_print(k == 0 ? "corner" : "mid", clears[i]);
}

key_coupon_set();
