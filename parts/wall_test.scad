// =============================================================================
// Wall joint test coupons. All print like the walls: outer face down, 3.2 mm thick.
//
// The wall feet and the corner sockets have sloped sides that rise off the bed, so at 0.4 mm layers
// the slope prints as stairs that stick out about 0.14 mm past the drawn face. dt_tol (0.05) only suits joints whose
// outline lies flat on the bed on both parts, like the base tile seams.
//
//   foot    four feet on the 24 mm pitch. Fits the printed base: the four pockets on either half of the left or
//           right side, or the first four from the left along the front or rear. The number is the clearance
//           per side, in hundredths of a mm. "25T" is also one layer (0.4 mm) thinner at the feet's inner face.
//   corner  one side-wall piece (S) with three tabs, and front-wall pieces with sockets at each clearance
//   mid     flat seam with deeper tabs: one male (M), and females at each clearance
//   small   the same for the narrow strips above and below the drive door
//
// show = "plate" | "foot" | "corner" | "mid" | "small"
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

show = "plate";

slope_tols = [0.20, 0.25, 0.30];   // feet and corners
flat_tols  = [0.05, 0.10, 0.15];   // flat seams: outline flat on the bed

mid_neck = 8;  mid_tip = 12;  mid_depth = 6;           // clears the I/O shield pocket and the power button
small_neck = 2.4;  small_tip = 4.2;  small_depth = 5;  // 3 lines at the neck
small_h = 7.4;                                         // height of the sill under the door

pitch = 24;
body  = 20;      // plate behind each joint
x0    = 100;     // clear of the case corners, so case_envelope() only chamfers the edges it should
label_d = 0.8;

function label(t) = let(n = round(t * 100)) n < 10 ? str("0", n) : str(n);

// Lay a part on its outer face. Front: outer face Y = 0. Side: outer face X = 0.
module lay_front() { multmatrix([[1, 0, 0, 0], [0, 0, -1, 0], [0, 1, 0, 0], [0, 0, 0, 1]]) children(); }
module lay_side()  { multmatrix([[0, 1, 0, 0], [0, 0, 1, 0], [1, 0, 0, 0], [0, 0, 0, 1]]) children(); }

// Debossed in the face that is up on the bed
module mark(s, x, y, size = 7) {
    translate([x, y, wall_t - label_d]) linear_extrude(height = label_d + 1)
        text(s, size = size, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}

// --- Feet: male only, the printed base is the female ---
foot_n = 4;
foot_w = (foot_n - 1) * pitch + dt_tip + 6;
module foot_coupon(t, thin = 0) {
    d = wall_foot_depth - thin;
    // The keystone hull starts 1 mm behind the neck; keep its slope when the foot is thinner
    tip = dt_neck + (dt_tip - dt_neck) * (d + 1) / (wall_foot_depth + 1);
    difference() {
        translate([-x0, base_t + 14, 0]) lay_front() intersection() {
            case_envelope();
            union() {
                translate([x0, 0, base_t]) cube([foot_w, wall_t, 14]);
                for (k = [0 : foot_n - 1]) translate([x0 + 3 + dt_tip / 2 + k * pitch, 0, base_t]) {
                    dt_male_tab(length = base_t, neck = dt_neck - 2 * t, tip = tip - 2 * t, depth = d,
                                axis = "-z", protrude = "+y");
                    translate([-dt_neck / 2 + t, 0, -0.02]) cube([dt_neck - 2 * t, d, 0.04]);
                }
            }
        }
        mark(str("FOOT ", label(t), thin > 0 ? "T" : ""), foot_w / 2, 7);
    }
}

// --- Corner: side wall tabs pressed toward the case centre into the front wall's sockets ---
corner_n = 3;
corner_h = (corner_n - 1) * pitch + dt_tip + 4;
function corner_z(k) = 40 + 2 + dt_tip / 2 + k * pitch;
module corner_side() {
    difference() {
        translate([0, -40, 0]) lay_side() intersection() {
            case_envelope();
            union() {
                translate([0, wall_t, 40]) cube([wall_t, body, corner_h]);
                for (k = [0 : corner_n - 1]) translate([0, wall_t, corner_z(k)])
                    dt_male_tab(length = wall_t, depth = wall_t, axis = "+x", protrude = "-y");
            }
        }
        translate([wall_t + body / 2, corner_h / 2, 0]) rotate(90) mark("CORNER S", 0, 0, 6);
    }
}
// dt_female_pocket's expand also deepens the pocket, which lowers the slope and loses most of the side clearance
// near the tip. Here the same slope runs on past the outer face, and only the width grows, by t per side.
sock_d   = wall_t + 0.5;
sock_tip = dt_neck + (dt_tip - dt_neck) * (sock_d + 1) / (wall_t + 1);
module corner_front(t) {
    difference() {
        translate([0, 40 + corner_h, 0]) lay_front() intersection() {
            case_envelope();
            difference() {
                translate([0, 0, 40]) cube([wall_t + body, wall_t, corner_h]);
                for (k = [0 : corner_n - 1]) translate([0, wall_t, corner_z(k)])
                    dt_female_pocket(length = wall_t, neck = dt_neck + 2 * t, tip = sock_tip + 2 * t, depth = sock_d,
                                     expand = 0, axis = "+x", protrude = "-y",
                                     through = 0.4, end_clear = 0.4);
            }
        }
        translate([wall_t + body / 2 + 1, corner_h / 2, 0]) rotate(90) mark(str("CORNER ", label(t)), 0, 0, 6);
    }
}

// --- Flat seams: pressed together along the wall's thickness. h = height, n tabs ---
module flat_male(h, n, neck, tip, depth, s, size) {
    difference() {
        translate([-x0 + depth, 40 + h, 0]) lay_front() union() {
            translate([x0, 0, 40]) cube([body, wall_t, h]);
            for (k = [0 : n - 1]) translate([x0, 0, 40 + h / 2 + (k - (n - 1) / 2) * pitch])
                dt_male_tab(length = wall_t, neck = neck, tip = tip, depth = depth, axis = "+y", protrude = "-x");
        }
        mark(s, depth + body / 2 + 0.5, h / 2, size);
    }
}
module flat_female(h, n, neck, tip, depth, t, s, size) {
    w = body + depth;
    difference() {
        translate([-x0 + w, 40 + h, 0]) lay_front() difference() {
            translate([x0 - w, 0, 40]) cube([w, wall_t, h]);
            for (k = [0 : n - 1]) translate([x0, 0, 40 + h / 2 + (k - (n - 1) / 2) * pitch])
                dt_female_pocket(length = wall_t, neck = neck, tip = tip, depth = depth, expand = t,
                                 axis = "+y", protrude = "-x");
        }
        mark(s, body / 2 - 0.5, h / 2, size);
    }
}
mid_h = pitch + mid_tip + 6;
module mid_male()        { flat_male(mid_h, 2, mid_neck, mid_tip, mid_depth, "M", 7); }
module mid_female(t)     { flat_female(mid_h, 2, mid_neck, mid_tip, mid_depth, t, label(t), 7); }
module small_male()      { flat_male(small_h, 1, small_neck, small_tip, small_depth, "M", 4); }
module small_female(t)   { flat_female(small_h, 1, small_neck, small_tip, small_depth, t, label(t), 4); }

// --- Plate: 14 mm between parts leaves room for a 5 mm brim on each ---
gap = 14;
module foot_set() {
    for (i = [0 : 2]) translate([0, i * (base_t + 14 + gap), 0]) foot_coupon(slope_tols[i]);
    translate([0, 3 * (base_t + 14 + gap), 0]) foot_coupon(slope_tols[1], thin = 0.4);
}
module corner_set() {
    corner_side();
    for (i = [0 : 2]) translate([(i + 1) * (wall_t + body + gap), 0, 0]) corner_front(slope_tols[i]);
}
module mid_set() {
    mid_male();
    for (i = [0 : 2]) translate([((i + 1) % 2) * (body + mid_depth + gap), floor((i + 1) / 2) * (mid_h + gap), 0])
        mid_female(flat_tols[i]);
}
module small_set() {
    small_male();
    for (i = [0 : 2]) translate([0, (i + 1) * (small_h + gap), 0]) small_female(flat_tols[i]);
}

if (show == "foot") foot_set();
else if (show == "corner") corner_set();
else if (show == "mid") mid_set();
else if (show == "small") small_set();
else {
    foot_set();
    translate([foot_w + gap, 0, 0]) mid_set();
    translate([foot_w + gap + 2 * (body + mid_depth + gap), 0, 0]) small_set();
    translate([0, 4 * (base_t + 14 + gap), 0]) corner_set();
}
