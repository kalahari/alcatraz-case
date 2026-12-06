// =============================================================================
// Front-Removable 3.5" SATA HDD Sled with Top/Bottom Pinch Latches
// Tool-less: pinch top & bottom compliant tabs together to release & slide out
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

sled_inner_w = hdd_w + 2 * sled_gap;         // 27.1 mm
sled_outer_w = sled_inner_w + 2 * sled_wall; // 31.9 mm (fits in 33.5mm pitch)
sled_outer_h = hdd_h + 2 * sled_rail_h;      // 108.0 mm
sled_depth   = hdd_l + 4.0;                  // 151.0 mm
rear_t       = 3.2;                          // Rear connecting plate thickness
flange_h     = 16.0;                         // C-channel flange height/depth (~2/3 of prior 24 mm)

// Hex-staggered vent holes in the XY plane, centred at the origin, extruded +Z.
module sled_hex_vents(w, h, depth, hole_d = 6.0, hole_pitch = 7.5) {
    row_pitch = hole_pitch * sqrt(3) / 2;
    nx0 = floor((w - hole_d) / hole_pitch) + 1;
    ny  = floor((h - hole_d) / row_pitch) + 1;
    for (iy = [0 : ny - 1]) {
        odd = iy % 2;
        nx  = nx0 - odd;
        x0  = -(nx0 - 1) * hole_pitch / 2 + odd * hole_pitch / 2;
        y   = -(ny - 1) * row_pitch / 2 + iy * row_pitch;
        for (ix = [0 : nx - 1])
            translate([x0 + ix * hole_pitch, y, 0])
                cylinder(h = depth, d = hole_d);
    }
}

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

            // Right-side C-channel only (top, bottom, rear flanges). Left side is open so
            // the sled can later print lying on its right face.
            sx = sled_outer_w - sled_wall;
            translate([sx, 0, 0])
                cube([sled_wall, sled_depth, flange_h]);
            translate([sx, 0, sled_outer_h - flange_h])
                cube([sled_wall, sled_depth, flange_h]);
            translate([sx, sled_depth - flange_h, 0])
                cube([sled_wall, flange_h, sled_outer_h]);

            // Tool-less top & bottom pinch latches
            pinch_latch(is_top = true);
            pinch_latch(is_top = false);
        }

        // Rear wall airflow holes (+2 hex rows vs the prior 10 mm margins)
        row_pitch = 7.5 * sqrt(3) / 2;
        translate([sled_outer_w / 2, sled_depth - rear_t - 1, sled_outer_h / 2])
            rotate([-90, 0, 0])
                sled_hex_vents(sled_inner_w - 4.0, sled_outer_h - 20.0 + 2 * row_pitch, rear_t + 2);

        // Top & bottom rail vents between the latch reliefs and the rear wall.
        // Pull in by one hex row at each end for strength at the latch bases and rear corners.
        rail_vent_y0 = 22.0 + row_pitch;
        rail_vent_y1 = sled_depth - rear_t - 2.0 - row_pitch;
        rail_vent_d  = rail_vent_y1 - rail_vent_y0;
        rail_vent_yc = (rail_vent_y0 + rail_vent_y1) / 2;
        for (z0 = [-1, sled_outer_h - sled_rail_h - 1]) {
            translate([sled_outer_w / 2, rail_vent_yc, z0])
                sled_hex_vents(sled_outer_w - 6.0, rail_vent_d, sled_rail_h + 2);
        }

        // Latch flex: remove the left rail wings entirely; keep a relief slot only on the right
        // (3.2 mm = 8 × 0.4 nozzle — wide enough for removable supports when printing on the right face)
        latch_slot_w = 3.2;
        latch_slot_d = 20.0;
        latch_x0     = sled_outer_w / 2 - 5.5;
        latch_w      = 11.0;
        for (z0 = [-1, sled_outer_h - sled_rail_h - 1]) {
            translate([-1, -1, z0])
                cube([latch_x0 + 1, latch_slot_d + 1, sled_rail_h + 2]);
            translate([sled_outer_w / 2 + 5.5, -1, z0])
                cube([latch_slot_w, latch_slot_d + 1, sled_rail_h + 2]);
        }
        // Halve latch-base thickness on the drive-facing side for easier pinch flex + clearance
        translate([latch_x0, -1, sled_rail_h / 2])
            cube([latch_w, latch_slot_d + 1, sled_rail_h / 2 + 1]);
        translate([latch_x0, -1, sled_outer_h - sled_rail_h])
            cube([latch_w, latch_slot_d + 1, sled_rail_h / 2]);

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
