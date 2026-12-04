// =============================================================================
// Removable Top Lid (Split into Left & Right printable halves)
// Attaches to the case by sliding dovetail rails (no hardware).
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

module lid_solid() {
    rib_h = 4.0;
    rib_w = 3.2;

    union() {
        // Solid main lid plate (front-to-back rack airflow; another device may sit directly above)
        rbox(case_w, case_d, lid_t, r = corner_r);

        // Underside structural waffle ribbing (stopping clear of the side ledges and the centre seam dovetails)
        for (ry = [58, 118, 178]) {
            translate([lid_ledge_w + 2, ry - rib_w / 2, -rib_h])
                cube([split_x - 14 - (lid_ledge_w + 2), rib_w, rib_h]);
            translate([split_x + dt_depth + 8, ry - rib_w / 2, -rib_h])
                cube([case_w - lid_ledge_w - 2 - (split_x + dt_depth + 8), rib_w, rib_h]);
        }
        for (rx = [75, 155, 275, 355]) {
            translate([rx - rib_w / 2, 18, -rib_h])
                cube([rib_w, case_d - 36, rib_h]);
        }

        // Sliding dovetail rails hanging from the lid underside (run along Y, slide in from the rear).
        // Front end stops against the front wall; rear end is open for removal.
        dovetail_run_y(lid_rail_xl, 0, wall_t, case_d - wall_t,
                       lid_rail_neck, lid_rail_tip, lid_rail_d, expand = 0);
        dovetail_run_y(lid_rail_xr, 0, wall_t, case_d - wall_t,
                       lid_rail_neck, lid_rail_tip, lid_rail_d, expand = 0);
    }
}

// Left lid half slides into Right lid half from underneath and stops flush against the 1.2mm top cap!
// Top exterior surface shows only a clean straight seam.
module lid_half(side = "left") {
    if (side == "left") {
        intersection() {
            lid_solid();
            dovetail_left_mask(z_min = -12, z_max = lid_t + 5, dt_z_min = -5, dt_z_max = lid_t - lid_stop_h - dt_tol, expand = 0);
        }
    } else {
        difference() {
            lid_solid();
            dovetail_left_mask(z_min = -12, z_max = lid_t + 5, dt_z_min = -5, dt_z_max = lid_t - lid_stop_h, expand = dt_tol);
        }
    }
}
