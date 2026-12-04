// =============================================================================
// Main 4U Compact-Depth Enclosed Server Chassis + 2-Half Printable Split
// Each half (Left / Right) is 216 x 235 x 170 mm — fits Bambu Lab X2D!
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>
use <hdd_cage.scad>

// Rear exhaust fans (2x 120mm)
rear_fan1_cx = cage_x + cage_w / 2;     // Behind 4-bay HDD cage (~75.4 mm)
rear_fan2_cx = itx_x + itx_w / 2;       // Behind Radxa ROCK 5 ITX (~240.6 mm)
rear_fan_cz  = floor_t + inner_h / 2;   // Centered vertically

module chassis_solid() {
    difference() {
        union() {
            // Outer shell (open top)
            difference() {
                rbox(case_w, case_d, case_h - lid_t, r = corner_r);
                translate([wall_t, wall_t, floor_t])
                    rbox(inner_w, inner_d, case_h, r = max(1, corner_r - wall_t));
            }

            // Integrated 4-Bay HDD Cage (Front-Left)
            translate([cage_x, cage_y, floor_t])
                hdd_cage();

            // Radxa ROCK 5 ITX Standoffs (4x M3 heat-set bosses)
            for (h = itx_holes) {
                translate([itx_x + h[0], itx_y + h[1], floor_t])
                    m3_standoff(h = itx_standoff_h, od = 9.0);
            }

            // ASRock CL-550B Vertical PSU Cradle Rails (Rear-Right)
            for (px = [psu_x + 8, psu_x + psu_w - 18]) {
                translate([px, psu_y, floor_t])
                    cube([10.0, psu_d, psu_pad_h]);
            }
            // PSU left & front retention stops
            translate([psu_x - 3.2, psu_y + 20, floor_t])
                cube([3.2, 24.0, psu_pad_h + 14.0]);
            translate([psu_x - 3.2, psu_y + psu_d - 44, floor_t])
                cube([3.2, 24.0, psu_pad_h + 14.0]);
            translate([psu_x + 20, psu_y - 3.2, floor_t])
                cube([46.0, 3.2, psu_pad_h + 10.0]);

            // Top rim M3 lid mounting tabs (around perimeter)
            lid_tab_positions = [
                [30, wall_t], [split_x - 20, wall_t], [split_x + 20, wall_t], [case_w - 30, wall_t],
                [30, case_d - wall_t - 10], [split_x - 20, case_d - wall_t - 10],
                [split_x + 20, case_d - wall_t - 10], [case_w - 30, case_d - wall_t - 10]
            ];
            for (p = lid_tab_positions) {
                translate([p[0] - 6, p[1], case_h - lid_t - 10])
                    cube([12, 10, 10]);
            }

            // Front-left hinge bosses for the HDD bay door (mate with hdd_door knuckles)
            for (hz = [floor_t + 2.0, floor_t + 34.0, floor_t + cage_h - 14.0]) {
                translate([cage_x + cage_wall - 4.0, -1.6, hz])
                    difference() {
                        cylinder(h = 12.0, d = 6.5);
                        translate([0, 0, -1])
                            cylinder(h = 14.0, d = 2.2);
                    }
            }

            // Internal reinforced dovetail seam rib along split_x (floor)
            translate([split_x - 8, wall_t + 6, floor_t])
                cube([24, inner_d - 12, 4.0]);

            // Structural floor stiffening ribs (between ITX/HDD/PSU zones, 3.0mm tall)
            for (ry = [65, 130, 195]) {
                translate([wall_t + 6, ry - 1.6, floor_t])
                    cube([inner_w - 12, 3.2, 3.0]);
            }

            // Left side wall vertical stiffening ribs (3.2mm wide x 6mm deep)
            for (ry = [55, 118, 180]) {
                translate([wall_t, ry - 1.6, floor_t])
                    cube([6.0, 3.2, inner_h - 14]);
            }

            // Vertical corner reinforcement gussets (all 4 inner corners)
            for (cx = [wall_t, case_w - wall_t - 6.0], cy = [wall_t, case_d - wall_t - 6.0]) {
                translate([cx, cy, floor_t])
                    cube([6.0, 6.0, inner_h - 12]);
            }
        }

        // --- FRONT PANEL CUTOUTS (Y = 0) ---
        // 1. 4-Bay HDD Sled Opening (recessed 30mm behind front door; cables stay internal!)
        translate([cage_x + cage_wall - 0.5, -1, floor_t + 0.5])
            cube([cage_w - 2 * cage_wall + 1.0, wall_t + 4, cage_h + 8.0]);

        // 2. Radxa ROCK 5 ITX Rear I/O Shield Cutout (facing FRONT)
        translate([itx_x + io_cutout_x_offset, -1, floor_t + itx_standoff_h + itx_pcb_t - 2.0])
            cube([io_cutout_w, wall_t + 4, io_cutout_h]);

        // 3. Front-Center Upper Intake Vent + 16mm Power Button + 3mm LED (above ITX I/O)
        translate([itx_x + itx_w / 2 - 22, wall_t / 2, floor_t + 105])
            rotate([90, 0, 0])
                slot_vent(100, 46, slot_w = 5.0, pitch = 9.0, depth = wall_t + 4);

        translate([itx_x + itx_w - 18, wall_t / 2, floor_t + 115])
            rotate([90, 0, 0])
                cylinder(h = wall_t + 4, d = pwr_btn_d, center = true);

        translate([itx_x + itx_w - 18, wall_t / 2, floor_t + 92])
            rotate([90, 0, 0])
                cylinder(h = wall_t + 4, d = 3.2, center = true);

        // 4. Front-Right Slotted Intake Vent (feeds cool air into front-right cable/motherboard zone)
        translate([psu_x + psu_w / 2, wall_t / 2, floor_t + inner_h / 2])
            rotate([90, 0, 0])
                slot_vent(68, 110, slot_w = 5.0, pitch = 9.0, depth = wall_t + 4);

        // --- RIGHT SIDE WALL CUTOUT (X = case_w) ---
        // PSU 120mm Side Intake Vent
        translate([case_w - wall_t / 2, psu_y + psu_d / 2, floor_t + psu_pad_h + psu_h / 2])
            rotate([0, 90, 0])
                slot_vent(112, 112, slot_w = 5.0, pitch = 9.0, depth = wall_t + 4);

        // --- REAR PANEL CUTOUTS (Y = case_d) ---
        // 1. Rear-Left 120mm Exhaust Fan (behind HDDs)
        translate([rear_fan1_cx, case_d - wall_t / 2, rear_fan_cz])
            rotate([90, 0, 0])
                fan_cutout(depth = wall_t + 4);

        // 2. Rear-Center 120mm Exhaust Fan (behind ITX)
        translate([rear_fan2_cx, case_d - wall_t / 2, rear_fan_cz])
            rotate([90, 0, 0])
                fan_cutout(depth = wall_t + 4);

        // 3. Rear-Right Vertical ATX PSU Exhaust, AC Inlet & Mounting Holes
        translate([psu_x + psu_w / 2, case_d - wall_t / 2, floor_t + psu_pad_h + psu_h / 2])
            rotate([90, 90, 0])
                atx_psu_cutout(depth = wall_t + 4);

        // --- BOTTOM PLATE VEVOR SHELF MOUNTING SLOTS ---
        for (mx = [45, 175, 255, 385], my = [45, 190]) {
            translate([mx, my, -1])
                rbox(16, m4_hole_d, floor_t + 4, r = m4_hole_d / 2 - 0.1, center = true);
        }

        // --- LID MOUNTING M3 HEAT-SET INSERT HOLES ---
        lid_tab_holes = [
            [30, wall_t + 5], [split_x - 20, wall_t + 5], [split_x + 20, wall_t + 5], [case_w - 30, wall_t + 5],
            [30, case_d - wall_t - 5], [split_x - 20, case_d - wall_t - 5],
            [split_x + 20, case_d - wall_t - 5], [case_w - 30, case_d - wall_t - 5]
        ];
        for (p = lid_tab_holes) {
            translate([p[0], p[1], case_h - lid_t - m3_insert_h])
                cylinder(h = m3_insert_h + 1, d = m3_insert_d);
        }
    }
}

// Extract one of the 2 printable halves: "left" or "right" with stopped hardwareless dovetails
// Left half slides DOWN into Right half and bottoms out flush on the 2.0mm Z-stop floor!
module chassis_half(side = "left") {
    if (side == "left") {
        intersection() {
            chassis_solid();
            dovetail_left_mask(dt_z_min = dt_stop_h + dt_tol, dt_z_max = case_h + 10, expand = 0);
        }
    } else {
        difference() {
            chassis_solid();
            dovetail_left_mask(dt_z_min = dt_stop_h, dt_z_max = case_h + 10, expand = dt_tol);
        }
    }
}
