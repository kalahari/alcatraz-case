// =============================================================================
// Removable Top Lid (Split into Left & Right printable halves)
// Attaches via female dovetail mortises that slide onto chassis tenons
// (inverted dovetail + 45° brace to the wall — no ledge, per design sketch).
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

// Lid with all four top edges chamfered to match the chassis bottom edges.
module lid_solid() {
    difference() {
        lid_body();
        cbox_edge_chamfer_cut(case_w, case_d, edge_chamfer, lid_t, up = true);
    }
}

module lid_body() {
    rib_h = 4.0;
    rib_w = 3.2;
    // Keep underside ribs clear of wall-rail sockets and centre sockets
    rail_clear = lid_rail_clear_x + 2.0;

    union() {
        // Solid main lid plate (front-to-back rack airflow; another device may sit directly above)
        cbox(case_w, case_d, lid_t, edge_chamfer);

        // Seam rib (lid_seam_rib_* in config.scad): thickens the plate under the seam so the lid dovetails
        // run through it (tenons 5.55 mm tall instead of 1.55, after dt_stop_trim), like the chassis floor seam rib.
        // Runs out to the rear edge; the chassis rear wall has a matching entry notch for the slide-on.
        seam_rib_x0 = lid_seam_rib_x0;
        seam_rib_x1 = lid_seam_rib_x1;
        translate([seam_rib_x0, lid_seam_rib_y0, -lid_seam_rib_h])
            cube([seam_rib_x1 - seam_rib_x0, case_d - lid_seam_rib_y0, lid_seam_rib_h]);

        // Underside structural waffle ribbing
        // Left-half ribs start at the left HDD cage capture rib's centre line so they join it;
        // both sets run into the seam rib.
        lat_x0 = cage_x + cage_cap_rib_in;
        for (ry = [70, 118, 166]) {
            translate([lat_x0, ry - rib_w / 2, -rib_h])
                cube([seam_rib_x0 + 0.01 - lat_x0, rib_w, rib_h]);
            translate([seam_rib_x1 - 0.01, ry - rib_w / 2, -rib_h])
                cube([case_w - rail_clear - (seam_rib_x1 - 0.01), rib_w, rib_h]);
        }
        // Transverse ribs on the right lid half (left half is stiffened by the HDD cage capture ribs);
        // end before the rear wall lip so the lid can be lowered at the +32 mm drop offset
        for (rx = [275, 355]) {
            translate([rx - rib_w / 2, 18, -rib_h])
                cube([rib_w, (case_d - wall_t - wall_top_lip - lid_seg_slide - 1) - 18, rib_h]);
        }

        // Continuous outer skirts covering the lowered side walls between socket segments.
        // Stop at the front wall (full-height); rear corners chamfered to match the lid plate.
        difference() {
            union() {
                lid_rail_side_skirt_y("left",  wall_t, case_d);
                lid_rail_side_skirt_y("right", wall_t, case_d);
                lid_rail_wall_socket_y("left",  lid_rear_lock_y, case_d);
                lid_rail_wall_socket_y("right", lid_rear_lock_y, case_d);
            }
            lid_rear_corner_chamfer_cut();
        }

        // Segmented drop-in female wall sockets
        // Drop lid in offset +32mm to the rear, then slide forward 32mm onto chassis males.
        for (i = [0 : lid_seg_count - 1]) {
            y0 = lid_seg_start + i * (2 * lid_seg_slide);
            y1 = y0 + lid_seg_len;
            lid_rail_wall_socket_y("left",  y0, y1);
            lid_rail_wall_socket_y("right", y0, y1);
        }

        // Capture ribs: run the full depth of the HDD cage to hold it down when the lid is seated.
        // Both ends are filleted in the YZ plane so they don't catch on the cage when sliding the lid.
        cap_rib_w = 4.0;
        cap_rib_r = 4.0;
        // Left and right ribs sit the same 6 mm in from the cage's side edges (cage_cap_rib_in).
        for (cx = [cage_x + cage_cap_rib_in, cage_x + cage_w / 2, cage_x + cage_w - cage_cap_rib_in]) {
            translate([cx - cap_rib_w / 2, cage_y, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = cap_rib_w)
                        hull() {
                            translate([0, -0.5]) square([cage_d, 0.5]);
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

        // Short centre locking sockets (45° shell, no flat underside ledge)
        for (rx = [lid_ctr_xl, lid_ctr_xr]) {
            lid_rail_ctr_socket_y(rx, lid_ctr_front_y, lid_ctr_front_y + lid_ctr_len);
            lid_rail_ctr_socket_y(rx, lid_ctr_back_y, case_d);
        }
    }
}

// Left lid half slides into Right lid half from underneath and stops flush against the 1.2mm top cap!
// Top exterior surface shows only a clean straight seam.
module lid_half(side = "left") {
    if (side == "left") {
        intersection() {
            lid_solid();
            dovetail_left_mask(z_min = -25, z_max = lid_t + 5, dt_z_min = -5, dt_z_max = lid_t - lid_stop_h - dt_tol - dt_stop_trim, expand = 0, y_list = lid_dt_y_pos);
        }
    } else {
        difference() {
            lid_solid();
            dovetail_left_mask(z_min = -25, z_max = lid_t + 5, dt_z_min = -5, dt_z_max = lid_t - lid_stop_h, expand = dt_tol, y_list = lid_dt_y_pos);
        }
    }
}
