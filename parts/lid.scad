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

        // Underside structural waffle ribbing (stopping clear of the side ledges, centre rails, and rear wall at drop offset)
        for (ry = [70, 118, 166]) {
            translate([lid_ledge_w + 2, ry - rib_w / 2, -rib_h])
                cube([split_x - 14 - (lid_ledge_w + 2), rib_w, rib_h]);
            translate([split_x + dt_depth + 8, ry - rib_w / 2, -rib_h])
                cube([case_w - lid_ledge_w - 2 - (split_x + dt_depth + 8), rib_w, rib_h]);
        }
        // Transverse ribs on the right lid half (left half is stiffened by the full-depth HDD cage capture ribs);
        // end before the rear wall lip so the lid can be lowered at the +32 mm drop offset
        for (rx = [275, 355]) {
            translate([rx - rib_w / 2, 18, -rib_h])
                cube([rib_w, (case_d - wall_t - wall_top_lip - lid_seg_slide - 1) - 18, rib_h]);
        }

        // Segmented drop-in sliding dovetail rails (3 interior segments + 1 rear-edge lock per side)
        // Drop lid in offset +32mm to the rear, then slide forward 32mm to lock against front stop.
        for (i = [0 : lid_seg_count - 1]) {
            y0 = lid_seg_start + i * (2 * lid_seg_slide);
            y1 = y0 + lid_seg_len;
            dovetail_run_y(lid_rail_xl, 0, y0, y1,
                           lid_rail_neck, lid_rail_tip, lid_rail_d, expand = 0);
            dovetail_run_y(lid_rail_xr, 0, y0, y1,
                           lid_rail_neck, lid_rail_tip, lid_rail_d, expand = 0);
        }
        // Rear-edge locking rail segment (extends flush to case_d so rear wall notch is completely filled)
        dovetail_run_y(lid_rail_xl, 0, lid_rear_lock_y, case_d,
                       lid_rail_neck, lid_rail_tip, lid_rail_d, expand = 0);
        dovetail_run_y(lid_rail_xr, 0, lid_rear_lock_y, case_d,
                       lid_rail_neck, lid_rail_tip, lid_rail_d, expand = 0);

        // Capture ribs: run the full depth of the HDD cage to hold it down when the lid is seated
        // (left edge of the cage is already captured by the left lid ledge).
        // Both ends are filleted in the YZ plane so they don't catch on the cage when sliding the lid.
        cap_rib_w = 4.0;
        cap_rib_r = 4.0;
        for (cx = [cage_x + cage_w / 2, cage_x + cage_w - 6.0]) {
            translate([cx - cap_rib_w / 2, cage_y, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = cap_rib_w)
                        hull() {
                            // Top edge flush with lid underside
                            translate([0, -0.5]) square([cage_d, 0.5]);
                            // Filleted bottom-front and bottom-rear corners
                            translate([cap_rib_r, -cage_pad_h + cap_rib_r]) circle(r = cap_rib_r);
                            translate([cage_d - cap_rib_r, -cage_pad_h + cap_rib_r]) circle(r = cap_rib_r);
                        }
        }
        // Third capture rib: drops down along the right side of the cage to prevent +X movement once seated
        side_rib_h = cage_pad_h + 10.0;
        side_rib_x = cage_x + cage_w + cage_pad_gap;
        translate([side_rib_x, cage_y, 0])
            rotate([90, 0, 90])
                linear_extrude(height = cap_rib_w)
                    hull() {
                        translate([0, -0.5]) square([cage_d, 0.5]);
                        translate([cap_rib_r, -side_rib_h + cap_rib_r]) circle(r = cap_rib_r);
                        translate([cage_d - cap_rib_r, -side_rib_h + cap_rib_r]) circle(r = cap_rib_r);
                    }
        // Gussets on the right (+X) side of the stay rib, aligned with the front & rear cross-ribs
        gusset_w = 12.0;
        gusset_h = side_rib_h - 2.0;
        for (gy = [70, 166]) {
            translate([side_rib_x + cap_rib_w - 0.5, gy + rib_w / 2, 0])
                rotate([90, 0, 0])
                    linear_extrude(height = rib_w)
                        polygon([
                            [0, 0],
                            [gusset_w + 0.5, 0],
                            [0.5, -gusset_h],
                            [0, -gusset_h]
                        ]);
        }

        // Short centre locking rails: one pair at the front, one pair at the back, straddling the lid seam
        for (rx = [lid_ctr_xl, lid_ctr_xr]) {
            dovetail_run_y(rx, 0, lid_ctr_front_y, lid_ctr_front_y + lid_ctr_len,
                           lid_rail_neck, lid_rail_tip, lid_rail_d, expand = 0);
            dovetail_run_y(rx, 0, lid_ctr_back_y, case_d,
                           lid_rail_neck, lid_rail_tip, lid_rail_d, expand = 0);
        }
    }
}

// Left lid half slides into Right lid half from underneath and stops flush against the 1.2mm top cap!
// Top exterior surface shows only a clean straight seam.
module lid_half(side = "left") {
    if (side == "left") {
        intersection() {
            lid_solid();
            dovetail_left_mask(z_min = -25, z_max = lid_t + 5, dt_z_min = -5, dt_z_max = lid_t - lid_stop_h - dt_tol, expand = 0, y_list = lid_dt_y_pos);
        }
    } else {
        difference() {
            lid_solid();
            dovetail_left_mask(z_min = -25, z_max = lid_t + 5, dt_z_min = -5, dt_z_max = lid_t - lid_stop_h, expand = dt_tol, y_list = lid_dt_y_pos);
        }
    }
}
