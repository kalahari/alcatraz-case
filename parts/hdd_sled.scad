// =============================================================================
// Front-Removable 3.5" SATA HDD Sled with Top/Bottom Pinch Latches
// Tool-less: pinch top & bottom compliant tabs together to release & slide out
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

sled_inner_w = hdd_w + 2 * sled_gap;         // 27.1 mm
sled_outer_w = sled_inner_w + 2 * sled_wall; // 31.9 mm (fits in 33.5mm pitch)
sled_outer_h = hdd_h + 2 * sled_rail_h;      // 107.6 mm
sled_depth   = hdd_l + 4.0;                  // 151.0 mm
bezel_t      = 4.0;

module pinch_latch(is_top = true) {
    dir = is_top ? 1 : -1;
    z_base = is_top ? sled_outer_h : 0;

    // Cantilever flex arm extending forward from top/bottom rail
    translate([sled_outer_w / 2 - 5.5, -14.0, z_base - (is_top ? 2.2 : 0)]) {
        // Flex beam (1.8mm thick for crisp PETG/PLA spring action)
        cube([11.0, 18.0, 2.2]);

        // Ramped snap-catch tooth (engages cage front lip notch)
        translate([0, 10.5, is_top ? 2.2 : -2.2])
            hull() {
                cube([11.0, 3.2, 0.1]);
                translate([0, 0.8, is_top ? 2.2 : -2.2])
                    cube([11.0, 1.4, 0.1]);
            }

        // Textured finger pinch pad at the front tip
        translate([0, 0, is_top ? -1.0 : 0.2])
            rbox(11.0, 6.5, 3.0, r = 1.0);
    }
}

module hdd_sled() {
    difference() {
        union() {
            // Front bezel frame
            translate([0, -bezel_t, 0])
                rbox(sled_outer_w, bezel_t, sled_outer_h, r = 1.5);

            // Bottom rail
            cube([sled_outer_w, sled_depth, sled_rail_h]);

            // Top rail
            translate([0, 0, sled_outer_h - sled_rail_h])
                cube([sled_outer_w, sled_depth, sled_rail_h]);

            // Left & right thin side walls (partial height for airflow + screw mounts)
            for (sx = [0, sled_outer_w - sled_wall]) {
                translate([sx, 0, 0])
                    cube([sled_wall, sled_depth, 24.0]);
                translate([sx, 0, sled_outer_h - 24.0])
                    cube([sled_wall, sled_depth, 24.0]);
            }

            // Tool-less top & bottom pinch latches
            pinch_latch(is_top = true);
            pinch_latch(is_top = false);
        }

        // Front SATA Data + Power Connector Access Window (lower half of bezel)
        translate([sled_wall + sled_gap + 1.0, -bezel_t - 2, sled_rail_h + 6.0])
            rbox(18.0, bezel_t + 6, 54.0, r = 2.0);

        // Upper bezel airflow slots
        translate([sled_outer_w / 2, -bezel_t / 2, sled_outer_h - 20])
            rotate([90, 0, 0])
                slot_vent(sled_outer_w - 8, 22, slot_w = 3.2, pitch = 6.0, depth = bezel_t + 4);

        // Standard 3.5" HDD side mounting holes (6-32 / 3.8mm clearance)
        for (hy = [28.5 + 2, 130.1 + 2]) {
            for (hz = [sled_rail_h + 6.35, sled_rail_h + 95.25]) {
                translate([-1, hy, hz])
                    rotate([0, 90, 0])
                        cylinder(h = sled_outer_w + 2, d = 3.8);
            }
        }
    }
}
