// =============================================================================
// Stopped Dovetail Tolerance Test Coupon
// Matches exact chassis floor seam geometry (7.6mm thick, 2.0mm Z-stop)
// Prints 1 male tenon + labeled female sockets (default 0.10, 0.05 mm clearance;
// override with -D 'tols=[0.05]' for a single set). -D 'show="male"' or -D 'show="female"'
// exports one part on its own (the male is the same at every clearance).
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

coupon_h = floor_t + 4.0;   // 7.6 mm (matches chassis seam rib thickness)
coupon_w = 24.0;            // Width of each block in X
coupon_d = 34.0;            // Length along Y
tols     = [0.10, 0.05];

// "all" = plate layout, "male" = male only, "female" = the female socket(s) in tols only
show = "all";

module male_coupon() {
    difference() {
        union() {
            // Base block
            cube([coupon_w, coupon_d, coupon_h]);
            // Stopped dovetail tenon protruding +X, starting at dt_stop_h + dt_tol
            translate([coupon_w, coupon_d / 2, dt_stop_h + 0.20])
                linear_extrude(height = coupon_h - (dt_stop_h + 0.20))
                    dovetail_2d(expand = 0);
        }
        // Embossed "M" label on top
        translate([coupon_w / 2, coupon_d / 2, coupon_h - 0.6])
            linear_extrude(height = 1.0)
                text("M", size = 8, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }
}

module female_coupon(t = 0.20) {
    difference() {
        // Base block
        cube([coupon_w + dt_depth, coupon_d, coupon_h]);

        // Blind stopped dovetail pocket (open at top, closed by dt_stop_h = 2.0mm at bottom)
        translate([0, coupon_d / 2, dt_stop_h])
            linear_extrude(height = coupon_h - dt_stop_h + 1)
                dovetail_2d(expand = t);

        // Embossed tolerance label on top
        translate([dt_depth + coupon_w / 2, coupon_d / 2, coupon_h - 0.6])
            linear_extrude(height = 1.0)
                text(str(t), size = 6.5, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }
}

// Print-ready plate layout: 1 male coupon on the left, 2 female sockets on the right
if (show != "female") male_coupon();

if (show != "male")
    for (i = [0 : len(tols) - 1]) {
        translate([show == "all" ? coupon_w + dt_depth + 14 : 0, i * (coupon_d + 8), 0])
            female_coupon(t = tols[i]);
    }
