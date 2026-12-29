// =============================================================================
// Wall joint test coupons. All print like the walls: outer face down, 3.2 mm thick.
//
// The wall feet have sloped sides that rise off the bed, as did the first corner sockets, so at 0.4 mm layers
// the slope prints as stairs that stick out about 0.14 mm past the drawn face. dt_tol (0.05) only suits joints whose
// outline lies flat on the bed on both parts, like the base tile seams.
//
//   foot    four feet on the 24 mm pitch. Fits the printed base: the four pockets on either half of the left or
//           right side, or the first four from the left along the front or rear. The number is the clearance
//           per side, in hundredths of a mm. "25T" is also one layer (0.4 mm) thinner at the feet's inner face.
//   corner  round 2. Two side-wall pieces with three tabs each, and front-wall pieces with sockets for them:
//             A  shallow slope, parallel sides: a plain press fit
//             B  the same, but narrower at the mouth, so the tabs snap in and resist backing out
//   mid     flat seam with deeper tabs: one male (M), and females at each clearance
//   small   the same for the narrow strips above and below the drive door
//
// Results, 2026-12-28 (used in wall.scad): foot 20, mid 05, small 05. Corner round 1 used the old steep dovetail
// (43 degrees, keystoned); 30 fitted best, but the joint pushed itself back out. Round 2: B10, also used in wall.scad.
//
// show = "foot" | "corner" | "mid" | "small"
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

show = "corner";

slope_tols = [0.20, 0.25, 0.30];   // feet
flat_tols  = [0.05, 0.10, 0.15];   // corners and flat seams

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
// The slope is only 14 degrees, so its stairs stick out about 0.05 mm rather than 0.14, and there is no keystone
// taper to push the tabs back out. Half-widths at the wall's inner face (neck) and outer face (tip):
corner_neck = 8.2;
corner_tip  = 9.0;
corner_snap = 0.15;   // B: how much narrower each side is at the mouth than at the inner end
corner_lead = 0.3;    // tabs' last layer is this much narrower per side, to start them in the sockets
corner_n = 3;
corner_h = (corner_n - 1) * pitch + 2 * corner_tip + 4;
function corner_z(k) = 40 + 2 + corner_tip + k * pitch;

// Local frame as dt_frame(): x = neck to tip, z = insertion. g = growth per side at z
module corner_slice(z, g) {
    hw = function(x) corner_neck + (corner_tip - corner_neck) * x / wall_t + g;
    translate([0, 0, z]) linear_extrude(height = 0.01)
        polygon([[-1, -hw(-1)], [wall_t + 0.5, -hw(wall_t + 0.5)], [wall_t + 0.5, hw(wall_t + 0.5)], [-1, hw(-1)]]);
}
module corner_tab(snap) {
    z1 = wall_t - 0.4;
    hull() { corner_slice(0, -snap); corner_slice(z1 - 0.01, 0); }
    hull() { corner_slice(z1 - 0.02, -corner_lead); corner_slice(wall_t - 0.01, -corner_lead); }
}
module corner_socket(snap, t) {
    hull() { corner_slice(-0.5, t - snap); corner_slice(0, t - snap); }
    hull() { corner_slice(-0.01, t - snap); corner_slice(wall_t - 0.4, t); }
    hull() { corner_slice(wall_t - 0.42, t); corner_slice(wall_t + 0.4, t); }
}

module corner_side(snap, name) {
    difference() {
        translate([0, -40, 0]) lay_side() intersection() {
            case_envelope();
            union() {
                translate([0, wall_t, 40]) cube([wall_t, body, corner_h]);
                for (k = [0 : corner_n - 1]) translate([0, wall_t, corner_z(k)])
                    dt_frame("+x", "-y") corner_tab(snap);
            }
        }
        translate([wall_t + body / 2, corner_h / 2, 0]) rotate(90) mark(str("SIDE ", name), 0, 0, 7);
    }
}
module corner_front(snap, name, t) {
    difference() {
        translate([0, 40 + corner_h, 0]) lay_front() intersection() {
            case_envelope();
            difference() {
                translate([0, 0, 40]) cube([wall_t + body, wall_t, corner_h]);
                for (k = [0 : corner_n - 1]) translate([0, wall_t, corner_z(k)])
                    dt_frame("+x", "-y") corner_socket(snap, t);
            }
        }
        translate([wall_t + body / 2 + 1, corner_h / 2, 0]) rotate(90) mark(str("FRONT ", name, label(t)), 0, 0, 6);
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

// --- Sets: 14 mm between parts leaves room for a 5 mm brim on each ---
gap = 14;
module foot_set() {
    for (i = [0 : 2]) translate([0, i * (base_t + 14 + gap), 0]) foot_coupon(slope_tols[i]);
    translate([0, 3 * (base_t + 14 + gap), 0]) foot_coupon(slope_tols[1], thin = 0.4);
}
module corner_set() {
    for (v = [0, 1]) translate([0, v * (corner_h + gap), 0]) {
        snap = v * corner_snap;
        name = v == 0 ? "A" : "B";
        corner_side(snap, name);
        for (i = [0 : 2]) translate([(i + 1) * (wall_t + body + gap), 0, 0]) corner_front(snap, name, flat_tols[i]);
    }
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
