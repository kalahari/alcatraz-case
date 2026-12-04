// =============================================================================
// Main 4U Compact-Depth Enclosed Server Chassis + 2-Half Printable Split
// Each half (Left / Right) is 216 x 235 x 170 mm — fits Bambu Lab X2D!
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

// Rear exhaust fans (2x 120mm)
rear_fan1_cx = cage_x + cage_w / 2;     // Behind 4-bay HDD cage (~75.4 mm)
// Right rear fan: moved toward the PSU so its bore (x 222..338) sits fully right of the chassis seam (x 216)
// and clear of the PSU rear exhaust (x ~345+).
rear_fan2_cx = 280.0;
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

            // Top stays on the inside of the left wall: stop the HDD cage top from moving forward or back.
            // 45-deg bottom bevel meets the wall at cage_stay_z0 (top of the drive bay shelf) for support-free printing.
            stay_w = cage_stay_x1 - wall_t;
            for (sy = [cage_y - cage_stay_gap - cage_stay_t, cage_y + cage_d + cage_stay_gap]) {
                translate([wall_t, sy + cage_stay_t, 0])
                    rotate([90, 0, 0])
                        linear_extrude(height = cage_stay_t)
                            polygon([
                                [-0.5,   cage_stay_z0],
                                [0,      cage_stay_z0],
                                [stay_w, cage_stay_z0 + stay_w],
                                [stay_w, cage_stay_z1 + 0.5],
                                [-0.5,   cage_stay_z1 + 0.5]
                            ]);
            }

            // Raised locating pockets on the floor for the 4 HDD cage feet (12x12 mm feet, 0.3 mm clearance)
            // Front pockets are open on the +Y side to clear the 45-deg rear bevel; rear pockets wrap all 4 sides.
            // All pockets are open on the +X (right) side so the cage can slide in from the right; the -X walls stop it.
            foot_s = 12.0;
            pkt_c  = 0.3;
            pkt_w  = 2.4;
            pkt_h  = cage_lift - 0.3; // Full foot height (10.7 mm), 0.3 mm clear of the cage base plate
            for (fx = [cage_x, cage_x + cage_w - foot_s], fy0 = [cage_y, cage_y + cage_d - foot_s]) {
                is_front = (fy0 == cage_y);
                // Front-right pocket follows the cage foot set back by cage_fr_dy
                fy = (is_front && fx == cage_x + cage_w - foot_s) ? cage_y + cage_fr_dy : fy0;
                difference() {
                    translate([fx - pkt_c - pkt_w, fy - pkt_c - pkt_w, floor_t])
                        cube([foot_s + 2 * (pkt_c + pkt_w),
                              foot_s + (is_front ? (pkt_c + pkt_w) : 2 * (pkt_c + pkt_w)),
                              pkt_h]);
                    translate([fx - pkt_c, fy - pkt_c, floor_t - 0.5])
                        cube([foot_s + 2 * pkt_c + pkt_w + 1.0,
                              foot_s + (is_front ? (pkt_c + pkt_w + 1.0) : 2 * pkt_c),
                              pkt_h + 1.5]);
                }
            }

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

            // Door hook lugs on the inside of the front wall, either side of the sled opening (2 segments per side)
            for (lz = door_seg_local) {
                for (lx = [sled_open_x0 - door_lug_w, sled_open_x1]) {
                    translate([lx, wall_t - 0.2, door_z0 + lz])
                        cube([door_lug_w, door_lug_y1 - (wall_t - 0.2), door_seg_len]);
                }
            }

            // Top rim lid ledges: solid strips along the inside top of both side walls for the sliding dovetails
            translate([2.0, wall_t, lid_seat_z - lid_ledge_h])
                cube([lid_ledge_w - 2.0, case_d - 2 * wall_t, lid_ledge_h]);
            translate([case_w - lid_ledge_w, wall_t, lid_seat_z - lid_ledge_h])
                cube([lid_ledge_w - 2.0, case_d - 2 * wall_t, lid_ledge_h]);

            // Short centre ledges (front and back) straddling the chassis seam for the centre locking rails
            translate([split_x - 32, wall_t, lid_seat_z - lid_ledge_h])
                cube([64, lid_ctr_front_ledge_end - wall_t, lid_ledge_h]);
            translate([split_x - 32, lid_ctr_back_ledge_start, lid_seat_z - lid_ledge_h])
                cube([64, case_d - wall_t - lid_ctr_back_ledge_start, lid_ledge_h]);

            // Triangular stiffening lips along the inside top of the front and back walls
            // (flat top flush with lid_seat_z, 45-deg bottom slope prints support-free)
            translate([wall_t, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = inner_w)
                        polygon([
                            [wall_t - 0.5,                   lid_seat_z],
                            [wall_t + wall_top_lip,          lid_seat_z],
                            [wall_t,                         lid_seat_z - wall_top_lip],
                            [wall_t - 0.5,                   lid_seat_z - wall_top_lip]
                        ]);
            translate([wall_t, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = inner_w)
                        polygon([
                            [case_d - wall_t + 0.5,          lid_seat_z],
                            [case_d - wall_t - wall_top_lip, lid_seat_z],
                            [case_d - wall_t,                lid_seat_z - wall_top_lip],
                            [case_d - wall_t + 0.5,          lid_seat_z - wall_top_lip]
                        ]);

            // Triangular gussets under the front & rear centre ledges, aligned with the centre rails
            // (12 mm legs, 4 mm thick; 45-deg hypotenuse prints support-free floor-down and clears the rear fan)
            ctr_gusset_g = 12.0;
            ctr_gusset_t = 4.0;
            ctr_ledge_z  = lid_seat_z - lid_ledge_h;
            for (gx = [lid_ctr_xl, lid_ctr_xr]) {
                // Front centre ledge gusset
                translate([gx - ctr_gusset_t / 2, 0, 0])
                    rotate([90, 0, 90])
                        linear_extrude(height = ctr_gusset_t)
                            polygon([
                                [wall_t - 0.5,          ctr_ledge_z + 0.5],
                                [wall_t - 0.5,          ctr_ledge_z - ctr_gusset_g],
                                [wall_t,                ctr_ledge_z - ctr_gusset_g],
                                [wall_t + ctr_gusset_g, ctr_ledge_z],
                                [wall_t + ctr_gusset_g, ctr_ledge_z + 0.5]
                            ]);
                // Rear centre ledge gusset
                translate([gx - ctr_gusset_t / 2, 0, 0])
                    rotate([90, 0, 90])
                        linear_extrude(height = ctr_gusset_t)
                            polygon([
                                [case_d - wall_t + 0.5,          ctr_ledge_z + 0.5],
                                [case_d - wall_t + 0.5,          ctr_ledge_z - ctr_gusset_g],
                                [case_d - wall_t,                ctr_ledge_z - ctr_gusset_g],
                                [case_d - wall_t - ctr_gusset_g, ctr_ledge_z],
                                [case_d - wall_t - ctr_gusset_g, ctr_ledge_z + 0.5]
                            ]);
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

            // Inside front-wall cable zip-tie anchors (above & below front vents and power button/LED)
            // Front-center upper vent banks + power button/LED column (above Z = 139, below Z = 72)
            for (zx = [180, 252, itx_x + itx_w - 18], zz = [72, 139]) {
                front_zip_tie_anchor(zx, zz);
            }
            // Front-right intake vent (above Z = 150, below Z = 17)
            for (zx = [366, 398], zz = [17, 150]) {
                front_zip_tie_anchor(zx, zz);
            }
        }

        // --- FRONT PANEL CUTOUTS (Y = 0) ---
        // 0. Door entry notches: 3 mm wide strips through the front wall beside the sled opening, at the
        //    two entry heights, so the door's hook heads can pass into the case before they drop behind the lugs.
        for (lz = door_seg_local) {
            for (nx = [sled_open_x0 - door_lug_w, sled_open_x1]) {
                translate([nx, -1, door_z0 + lz + door_entry_lift])
                    cube([door_lug_w, wall_t + 1, door_seg_len]);
            }
        }

        // 1. 4-Bay HDD Sled Opening (recessed 30mm behind front door; cables stay internal!)
        translate([cage_x + cage_wall - 0.5, -1, sled_open_z0])
            cube([cage_w - 2 * cage_wall + 1.0, wall_t + 4, sled_open_z1 - sled_open_z0]);

        // 2. Radxa ROCK 5 ITX Rear I/O Shield Cutout (facing FRONT)
        translate([itx_x + io_cutout_x_offset, -1, floor_t + itx_standoff_h + itx_pcb_t - 2.0])
            cube([io_cutout_w, wall_t + 4, io_cutout_h]);

        // 3. Front-Center Upper Intake Vent + 16mm Power Button + 3mm LED (above ITX I/O)
        // Split into left & right banks. The left bank is shifted 5 mm toward the left so its right-most slot
        // clears the vertical seam tongue/groove (X = 215.9+); the right bank stays clear of the seam.
        for (vx = [itx_x + itx_w / 2 - 22 - 27 - 5, itx_x + itx_w / 2 - 22 + 27]) {
            translate([vx, wall_t / 2, floor_t + 105])
                rotate([90, 0, 0])
                    slot_vent(41, 46, slot_w = 5.0, pitch = 9.0, depth = wall_t + 4);
        }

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
        // PSU 120mm Side Intake Vent (vertical slots, so they print without bridging)
        translate([case_w - wall_t / 2, psu_y + psu_d / 2, floor_t + psu_pad_h + psu_h / 2])
            rotate([90, 0, 90])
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

        // --- LID SEGMENTED DROP-IN DOVETAIL CHANNELS + REAR-EDGE LOCK ---
        // Full dovetail channel from front stop (lid_seg_start) through the rear wall entry
        dovetail_run_y(lid_rail_xl, lid_seat_z, lid_seg_start, case_d + 1,
                       lid_rail_neck, lid_rail_tip, lid_rail_d, expand = lid_rail_tol);
        dovetail_run_y(lid_rail_xr, lid_seat_z, lid_seg_start, case_d + 1,
                       lid_rail_neck, lid_rail_tip, lid_rail_d, expand = lid_rail_tol);

        // Straight-sided drop-in pockets (wide enough for lid_rail_tip) at the 3 offset sections
        drop_w = lid_rail_tip + 2 * lid_rail_tol + 0.4;
        drop_h = lid_rail_d + lid_rail_tol + 1.0;
        for (i = [0 : lid_seg_count - 1]) {
            py0 = lid_seg_start + i * (2 * lid_seg_slide) + lid_seg_slide - 1.0;
            py_len = lid_seg_len + 2.0;
            for (rx = [lid_rail_xl, lid_rail_xr]) {
                translate([rx - drop_w / 2, py0, lid_seat_z - lid_rail_d - lid_rail_tol])
                    cube([drop_w, py_len, drop_h]);
            }
        }

        // --- SHORT CENTRE LOCKING CHANNELS (front and back, either side of the seam) ---
        for (rx = [lid_ctr_xl, lid_ctr_xr]) {
            // Front: dovetail channel from the front wall to the front ledge end
            dovetail_run_y(rx, lid_seat_z, wall_t, lid_ctr_front_ledge_end,
                           lid_rail_neck, lid_rail_tip, lid_rail_d, expand = lid_rail_tol);
            // Back: dovetail channel open at the rear (rail enters from behind the case)
            dovetail_run_y(rx, lid_seat_z, lid_ctr_back_y - 1.5, case_d + 1,
                           lid_rail_neck, lid_rail_tip, lid_rail_d, expand = lid_rail_tol);
        }
    }
}

// Support-free zip-tie anchor loop on the inside of the front wall (Y = wall_t).
// Tunnel runs horizontally along X (7.5 mm tall x 3.2 mm deep) with 45-deg bottom bevel and roof.
module front_zip_tie_anchor(xc, zc) {
    w   = 10.0; // Anchor width along X
    d   = 5.8;  // Total protrusion into case (+Y from wall_t)
    gap = 3.2;  // Zip-tie pass-through depth (Y)
    h   = 7.5;  // Zip-tie pass-through height (Z)
    difference() {
        translate([xc - w / 2, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = w)
                    polygon([
                        [wall_t - 0.5, zc - h / 2 - 1.5 - d],
                        [wall_t,       zc - h / 2 - 1.5 - d],
                        [wall_t + d,   zc - h / 2 - 1.5],
                        [wall_t + d,   zc + h / 2 + 2.5],
                        [wall_t - 0.5, zc + h / 2 + 2.5]
                    ]);
        // Pass-through tunnel with 45-deg peaked roof for support-free printing
        translate([xc - w / 2 - 1, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = w + 2)
                    polygon([
                        [wall_t,       zc - h / 2],
                        [wall_t + gap, zc - h / 2],
                        [wall_t + gap, zc + h / 2 - gap / 2],
                        [wall_t + gap / 2, zc + h / 2],
                        [wall_t,       zc + h / 2 - gap / 2]
                    ]);
    }
}

// Vertical seam tongue (expand = 0, left half) or groove (expand = dt_tol, right half)
// Spans full height in both front and rear walls so Z-slide mating never interferes.
module seam_tongue_all(expand = 0) {
    x0 = split_x - split_clearance / 2;
    x1 = split_x + seam_tongue_d;
    for (yc = [wall_t / 2, case_d - wall_t / 2]) {
        translate([x0, yc - seam_tongue_w / 2 - expand, -5])
            cube([x1 + expand - x0, seam_tongue_w + 2 * expand, case_h + 15]);
    }
}

// Extract one of the 2 printable halves: "left" or "right" with stopped hardwareless dovetails
// Left half slides DOWN into Right half and bottoms out flush on the 2.0mm Z-stop floor!
module chassis_half(side = "left") {
    if (side == "left") {
        intersection() {
            chassis_solid();
            union() {
                dovetail_left_mask(dt_z_min = dt_stop_h + dt_tol, dt_z_max = case_h + 10, expand = 0);
                seam_tongue_all(expand = 0);
            }
        }
    } else {
        difference() {
            chassis_solid();
            dovetail_left_mask(dt_z_min = dt_stop_h, dt_z_max = case_h + 10, expand = dt_tol);
            seam_tongue_all(expand = dt_tol);
        }
    }
}
