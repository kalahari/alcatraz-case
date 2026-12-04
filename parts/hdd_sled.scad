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
rear_t       = 3.2;                          // Rear connecting plate thickness
flange_h     = 16.0;                         // C-channel flange height/depth (~2/3 of prior 24 mm)

module pinch_latch(is_top = true) {
    z_base = is_top ? sled_outer_h : 0;

    // Cantilever flex arm extending 20 mm past the cage catch bars (Y = -25..+4, uniform sled_rail_h thickness)
    translate([sled_outer_w / 2 - 5.5, -25.0, z_base - (is_top ? sled_rail_h : 0)]) {
        cube([11.0, 29.0, sled_rail_h]);

        // Symmetric 45-deg triangular teeth (height = half tab thickness):
        // 2 grip teeth at the front tip (local_y = 1.5, 4.5) + 1 catch tooth at sled Y = -2.5 (local_y = 22.5)
        bump_h  = sled_rail_h / 2;
        bump_z0 = is_top ? sled_rail_h : 0;
        bump_dz = is_top ? bump_h : -bump_h;
        for (bump_cy = [1.5, 4.5, 22.5]) {
            rotate([90, 0, 90])
                linear_extrude(height = 11.0)
                    polygon([
                        [bump_cy - bump_h, bump_z0 + (is_top ? -0.1 : 0.1)],
                        [bump_cy + bump_h, bump_z0 + (is_top ? -0.1 : 0.1)],
                        [bump_cy + bump_h, bump_z0],
                        [bump_cy,          bump_z0 + bump_dz],
                        [bump_cy - bump_h, bump_z0]
                    ]);
        }
    }
}

module hdd_sled() {
    difference() {
        union() {
            // Rear connecting wall (square edges, front left open for unobstructed SATA connector access)
            translate([0, sled_depth - rear_t, 0])
                cube([sled_outer_w, rear_t, sled_outer_h]);

            // Bottom rail
            cube([sled_outer_w, sled_depth, sled_rail_h]);

            // Top rail
            translate([0, 0, sled_outer_h - sled_rail_h])
                cube([sled_outer_w, sled_depth, sled_rail_h]);

            // Left & right side walls (C-channel flanges along top, bottom, and rear)
            for (sx = [0, sled_outer_w - sled_wall]) {
                translate([sx, 0, 0])
                    cube([sled_wall, sled_depth, flange_h]);
                translate([sx, 0, sled_outer_h - flange_h])
                    cube([sled_wall, sled_depth, flange_h]);
                translate([sx, sled_depth - flange_h, 0])
                    cube([sled_wall, flange_h, sled_outer_h]);
            }

            // Tool-less top & bottom pinch latches
            pinch_latch(is_top = true);
            pinch_latch(is_top = false);
        }

        // Rear wall airflow slots (leaves 10 mm solid top/bottom strips to meet cage backstops)
        translate([sled_outer_w / 2, sled_depth - rear_t / 2, sled_outer_h / 2])
            rotate([90, 0, 0])
                slot_vent(sled_inner_w - 4.0, sled_outer_h - 20.0, slot_w = 4.0, pitch = 7.0, depth = rear_t + 4);

        // Relief slots on either side of the front pinch latches, extending back into the top & bottom rails
        // to lengthen the cantilever flex arm and reduce pinch force
        latch_slot_w = 1.6;
        latch_slot_d = 20.0;
        for (sx = [sled_outer_w / 2 - 5.5 - latch_slot_w, sled_outer_w / 2 + 5.5]) {
            translate([sx, -1, -1])
                cube([latch_slot_w, latch_slot_d + 1, sled_rail_h + 2]);
            translate([sx, -1, sled_outer_h - sled_rail_h - 1])
                cube([latch_slot_w, latch_slot_d + 1, sled_rail_h + 2]);
        }

        // Standard 3.5" HDD side mounting holes (6-32 / 3.8mm clearance)
        for (hy = [28.5, 130.1]) {
            for (hz = [sled_rail_h + 6.35, sled_rail_h + 95.25]) {
                translate([-1, hy, hz])
                    rotate([0, 90, 0])
                        cylinder(h = sled_outer_w + 2, d = 3.8);
            }
        }
    }
}
