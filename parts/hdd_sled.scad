// =============================================================================
// Front-Removable 3.5" SATA HDD Sled with Top/Bottom Pinch Latches
// Tool-less: pinch top & bottom compliant tabs together to release & slide out
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

sled_inner_w = hdd_w + 2 * sled_gap;         // 27.1 mm
sled_outer_w = sled_inner_w + 2 * sled_wall; // 31.9 mm (fits in 33.5mm pitch)
sled_depth   = hdd_l + 4.0;                  // 151.0 mm
rear_t       = 3.2;                          // Rear connecting plate thickness
flange_h     = 16.0;                         // C-channel flange height/depth (~2/3 of prior 24 mm)

module pinch_latch(is_top = true) {
    z_base = is_top ? sled_outer_h : 0;

    // Cantilever flex arm extending 20 mm past the cage catch bars (Y = -25..+4, uniform sled_rail_h thickness)
    translate([sled_outer_w / 2 + sled_latch_dx - sled_latch_w / 2, -25.0, z_base - (is_top ? sled_rail_h : 0)]) {
        cube([sled_latch_w, 29.0, sled_rail_h]);

        // Symmetric 45-deg triangular teeth (height = half tab thickness):
        // 2 grip teeth at the front tip (local_y = 1.5, 4.5) + 1 catch tooth at sled Y = -2.5 (local_y = 22.5)
        bump_h  = sled_rail_h / 2;
        bump_z0 = is_top ? sled_rail_h : 0;
        bump_dz = is_top ? bump_h : -bump_h;
        for (bump_cy = [1.5, 4.5, 22.5]) {
            rotate([90, 0, 90])
                linear_extrude(height = sled_latch_w)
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
    // Pinch latch & front capture tab layout (shared by the solid and the relief cuts)
    latch_slot_w = sled_latch_slot_w;
    latch_slot_d = 20.0;  // Free (flexing) length of the latch and front tabs, measured from the sled front
    latch_w      = sled_latch_w;
    latch_x0     = sled_outer_w / 2 + sled_latch_dx - latch_w / 2;  // 15.3 (right slot ends at the flange)
    latch_flex_t = 2.4;   // Flex-section thickness of the latches and front tabs (drive side thinned)
    // Front capture tabs: left of the latch, past a relief slot. Each is a flexing arm in the rail plane
    // with a hook that turns inward across the drive's front (connector) end.
    ftab_x1     = latch_x0 - latch_slot_w;  // Tab spans X = 0..ftab_x1
    ftab_gap    = 0.3;                      // Hook clearance to the drive's front face (drive front at Y = 0)
    ftab_hook_h = 5.0;                      // Hook reach inward across the drive end (Z)
    ftab_flat   = 1.0;                      // Flat on the hook tip (Y)
    // 45° lead-in ramp on the hook's front face: the drive, sliding in from the front, pushes the tab out
    ftab_y0     = -ftab_gap - ftab_flat - ftab_hook_h;  // Front of the tab (ramp foot)
    ftab_side_l = 16.0;                     // Left side tab length, back from the hook's rear face (Y)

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

            // Right-side C-channel only (top, bottom, rear flanges). Left side is open so
            // the sled can later print lying on its right face.
            sx = sled_outer_w - sled_wall;
            translate([sx, 0, 0])
                cube([sled_wall, sled_depth, flange_h]);
            translate([sx, 0, sled_outer_h - flange_h])
                cube([sled_wall, sled_depth, flange_h]);
            translate([sx, sled_depth - flange_h, 0])
                cube([sled_wall, flange_h, sled_outer_h]);

            // Left-side rear capture tabs (top & bottom rear corners), same thickness as the right flanges.
            // They hold the drive's rear end against -X; first step toward an optional hardware-free sled.
            capture_tab_s = flange_h;
            for (z0 = [0, sled_outer_h - capture_tab_s])
                translate([0, sled_depth - capture_tab_s, z0])
                    cube([sled_wall, capture_tab_s, capture_tab_s]);

            // Front capture tabs (top & bottom): arm extension past the rail front plus the inward hook,
            // as one Y/Z profile (vertical back face against the drive, 45° ramp on the front face)
            ftab_prof = [[ftab_y0, 0], [0, 0], [0, sled_rail_h],
                         [-ftab_gap, sled_rail_h],
                         [-ftab_gap, sled_rail_h + ftab_hook_h],
                         [-ftab_gap - ftab_flat, sled_rail_h + ftab_hook_h],
                         [ftab_y0, sled_rail_h]];
            for (top = [false, true])
                translate([0, 0, top ? sled_outer_h : 0])
                    mirror([0, 0, top ? 1 : 0])
                        union() {
                            rotate([90, 0, 90])
                                linear_extrude(height = ftab_x1)
                                    polygon(ftab_prof);
                            // Left side tab: runs back ftab_side_l from the hook along the drive's left face
                            // (same height as the hook) so the drive can't move out to the left. It joins only
                            // the hook, clearing the thinned arm below by sled_rail_h - latch_flex_t, so the
                            // capture tab still flexes.
                            translate([0, -ftab_gap - ftab_flat, sled_rail_h])
                                cube([sled_wall, ftab_flat + ftab_side_l, ftab_hook_h]);
                        }

            // Tool-less top & bottom pinch latches
            pinch_latch(is_top = true);
            pinch_latch(is_top = false);
        }

        // Rear wall airflow holes (+2 hex rows vs the prior 10 mm margins)
        row_pitch = 7.5 * sqrt(3) / 2;
        translate([sled_outer_w / 2, sled_depth - rear_t - 1, sled_outer_h / 2])
            rotate([-90, 0, 0])
                hex_vents(sled_inner_w - 4.0, sled_outer_h - 20.0 + 2 * row_pitch, rear_t + 2);

        // Top & bottom rail vents between the latch reliefs and the rear wall.
        // Pull in by one hex row at each end for strength at the latch bases and rear corners.
        rail_vent_y0 = 22.0 + row_pitch;
        rail_vent_y1 = sled_depth - rear_t - 2.0 - row_pitch;
        rail_vent_d  = rail_vent_y1 - rail_vent_y0;
        rail_vent_yc = (rail_vent_y0 + rail_vent_y1) / 2;
        for (z0 = [-1, sled_outer_h - sled_rail_h - 1]) {
            translate([sled_outer_w / 2, rail_vent_yc, z0])
                hex_vents(sled_outer_w - 6.0, rail_vent_d, sled_rail_h + 2);
        }

        // Latch flex: relief slots either side of the latch; the left one also frees the front capture tab
        for (z0 = [-1, sled_outer_h - sled_rail_h - 1]) {
            translate([ftab_x1, ftab_y0 - 1, z0])
                cube([latch_slot_w, latch_slot_d - ftab_y0 + 1, sled_rail_h + 2]);
            translate([latch_x0 + latch_w, -1, z0])
                cube([latch_slot_w, latch_slot_d + 1, sled_rail_h + 2]);
        }
        // Thin the latch base (flex portion) on the drive-facing side for easier pinch flex + clearance
        translate([latch_x0, -1, latch_flex_t])
            cube([latch_w, latch_slot_d + 1, sled_rail_h - latch_flex_t + 1]);
        translate([latch_x0, -1, sled_outer_h - sled_rail_h])
            cube([latch_w, latch_slot_d + 1, sled_rail_h - latch_flex_t]);
        // Same thinned flex section on the front capture tabs, from behind the hook back to the slot end
        translate([-1, -ftab_gap, latch_flex_t])
            cube([ftab_x1 + 1, latch_slot_d + ftab_gap, sled_rail_h - latch_flex_t]);
        translate([-1, -ftab_gap, sled_outer_h - sled_rail_h])
            cube([ftab_x1 + 1, latch_slot_d + ftab_gap, sled_rail_h - latch_flex_t]);

        // Round the inner front corners of the right flanges (where each flange's front edge meets
        // the open middle) for extra SATA plug clearance. The top/bottom rails are untouched.
        flange_fillet_r = 12.0;
        for (top = [false, true]) {
            zc = top ? sled_outer_h - flange_h + flange_fillet_r : flange_h - flange_fillet_r;
            zq = top ? sled_outer_h - flange_h - 1 : flange_h - flange_fillet_r;
            translate([sled_outer_w - sled_wall - 1, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = sled_wall + 2)
                        difference() {
                            translate([-1, zq]) square([flange_fillet_r + 1, flange_fillet_r + 1]);
                            translate([flange_fillet_r, zc]) circle(r = flange_fillet_r, $fn = 96);
                        }
        }

        // Standard 3.5" HDD BOTTOM-face mounting holes (SFF-8301; the drive stands on edge so its
        // bottom face is against this wall). 6-32 / 3.8 mm clearance. The drive's connector end is at
        // sled Y = 0. A7 (required) pair = 41.28 from the connector end; a drive also has the A6 pair
        // (+44.45) and/or the A13 pair (+76.20), so all three are cut. Measured on a real drive:
        // 41.5 / 85.8 from the connector end. Across the face: A5 = 3.18 from each edge.
        hole_a7_y  = 41.28;
        hole_a6_y  = hole_a7_y + 44.45;  //  85.73
        hole_a13_y = hole_a7_y + 76.20;  // 117.48
        for (hy = [hole_a7_y, hole_a6_y, hole_a13_y]) {
            for (hz = [sled_rail_h + 3.18, sled_rail_h + hdd_h - 3.18]) {
                translate([-1, hy, hz])
                    rotate([0, 90, 0])
                        cylinder(h = sled_outer_w + 2, d = 3.8);
            }
        }
    }
}
