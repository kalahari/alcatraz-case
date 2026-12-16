// =============================================================================
// Keystone Dovetail Tolerance Test Coupon
// No Z-stop. Seated section is dt_neck / dt_tip / dt_depth. The leading end
// (bottom of each coupon) is `keystone` narrower on each side. Press the male
// down (-Z) into the matching female; the taper locks, the tenon does not bottom.
//
// Default plate: one male per candidate keystone, two females per keystone
// (candidate clearances), plus one nominal female post.
// Override with -D 'keystones=[0.15]' or -D 'tols=[0.05]'.
// -D 'show="male"' / "female" / "post" exports that set alone.
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

coupon_h = 8.0;             // Engagement length (full-height taper, no stop shelf)
coupon_w = 24.0;            // Block length behind the neck
coupon_d = 36.0;            // Block width across the dovetail
keystones = [0.10, 0.15, 0.20];
tols      = [0.05, 0.10];
gap       = 8.0;

// "all" = plate, "male" / "female" / "post" = that set on its own
show = "all";

module coupon_label(s, size = 4.2) {
    translate([0, 0, coupon_h - 0.6])
        linear_extrude(height = 1.0)
            text(s, size = size, halign = "center", valign = "center",
                 font = "Liberation Sans:style=Bold");
}

// Male: wide seated section at the top, narrow leading tip at the bed.
module male_coupon(k) {
    difference() {
        union() {
            cube([coupon_w, coupon_d, coupon_h]);
            translate([coupon_w, coupon_d / 2, coupon_h])
                dt_male_tab(length = coupon_h, keystone = k, axis = "-z", protrude = "+x");
        }
        translate([coupon_w / 2, coupon_d / 2, 0])
            coupon_label(str("k", k), size = 5);
    }
}

// Female pocket, open top and bottom, same keystone, section grown by t.
module female_coupon(k, t) {
    difference() {
        cube([coupon_w + dt_depth, coupon_d, coupon_h]);
        translate([0, coupon_d / 2, coupon_h])
            dt_female_pocket(length = coupon_h, keystone = k, expand = t,
                             axis = "-z", protrude = "+x", through = 1, end_clear = 1);
        translate([dt_depth + coupon_w / 2, coupon_d / 2, 0])
            coupon_label(str("k", k));
        translate([dt_depth + coupon_w / 2, coupon_d / 2 - 5.2, 0])
            coupon_label(str("t", t));
    }
}

// Nominal corner-style post (config keystone and tol), mouth up, tip down.
// A tag behind the tip carries the label; it does not close the slot.
module post_coupon() {
    yw = dt_tip + 2 * (dt_tol + dt_post_skin);
    xd = dt_depth + dt_tol + dt_post_back;
    difference() {
        union() {
            translate([0, coupon_d / 2, coupon_h])
                dt_female_post(length = coupon_h, axis = "-z", protrude = "+x");
            translate([xd - 0.4, coupon_d / 2 - yw / 2, 0])
                cube([12, yw, coupon_h]);
        }
        translate([xd + 5, coupon_d / 2, 0])
            coupon_label("post", size = 4.5);
    }
}

module coupon_plate() {
    if (show != "female" && show != "post")
        for (i = [0 : len(keystones) - 1])
            translate([0, i * (coupon_d + gap), 0])
                male_coupon(keystones[i]);

    x_fem = (show == "all") ? coupon_w + dt_depth + 14 : 0;
    if (show != "male" && show != "post")
        for (i = [0 : len(keystones) - 1], j = [0 : len(tols) - 1])
            translate([x_fem + j * (coupon_w + dt_depth + gap), i * (coupon_d + gap), 0])
                female_coupon(keystones[i], tols[j]);

    if (show == "post")
        post_coupon();
    else if (show == "all") {
        x_post = x_fem + len(tols) * (coupon_w + dt_depth + gap) + 6;
        translate([x_post, 0, 0])
            post_coupon();
    }
}

coupon_plate();
