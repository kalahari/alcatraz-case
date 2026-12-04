// =============================================================================
// Removable Vented Top Lid (Split into Left & Right printable halves)
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

module lid_solid() {
    rib_h = 4.0;
    rib_w = 3.2;

    difference() {
        union() {
            // Solid main lid plate (front-to-back rack airflow; another device may sit directly above)
            rbox(case_w, case_d, lid_t, r = corner_r);

            // Underside structural waffle ribbing (drops inside chassis walls, clear of lid tabs & dovetails)
            // Longitudinal ribs along X (Left & Right halves, stopping clear of split_x dovetails)
            for (ry = [58, 118, 178]) {
                // Left half rib
                translate([18, ry - rib_w / 2, -rib_h])
                    cube([split_x - 32, rib_w, rib_h]);
                // Right half rib
                translate([split_x + dt_depth + 8, ry - rib_w / 2, -rib_h])
                    cube([case_w - (split_x + dt_depth + 8) - 18, rib_w, rib_h]);
            }

            // Transverse ribs along Y
            for (rx = [75, 155, 275, 355]) {
                translate([rx - rib_w / 2, 18, -rib_h])
                    cube([rib_w, case_d - 36, rib_h]);
            }
        }

        // M3 mounting clearance holes matching chassis top rim tabs
        lid_holes = [
            [30, wall_t + 5], [split_x - 20, wall_t + 5], [split_x + 20, wall_t + 5], [case_w - 30, wall_t + 5],
            [30, case_d - wall_t - 5], [split_x - 20, case_d - wall_t - 5],
            [split_x + 20, case_d - wall_t - 5], [case_w - 30, case_d - wall_t - 5]
        ];
        for (p = lid_holes) {
            translate([p[0], p[1], -1])
                cylinder(h = lid_t + 2, d = m3_hole_d);
        }
    }
}

// Left lid half slides into Right lid half from underneath and stops flush against the 1.2mm top cap!
// Top exterior surface shows only a clean straight seam.
module lid_half(side = "left") {
    if (side == "left") {
        intersection() {
            lid_solid();
            dovetail_left_mask(z_min = -5, z_max = lid_t + 5, dt_z_min = -5, dt_z_max = lid_t - lid_stop_h - dt_tol, expand = 0);
        }
    } else {
        difference() {
            lid_solid();
            dovetail_left_mask(z_min = -5, z_max = lid_t + 5, dt_z_min = -5, dt_z_max = lid_t - lid_stop_h, expand = dt_tol);
        }
    }
}
