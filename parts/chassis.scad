// =============================================================================
// Main 4U Compact-Depth Enclosed Server Chassis + 2-Half Printable Split
// Halves (Left / Right) are 214 / 218 x 235 x 170 mm — fits Bambu Lab X2D!
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

// Rear exhaust fans (2x 120mm)
rear_fan1_cx = cage_x + cage_w / 2;     // Behind 4-bay HDD cage (83.4 mm)
// Right rear fan X (rear_fan2_cx, 280) is in config.scad (shared with assembly.scad): its frame clears the
// rear seam pad and its bore (x 222..338) stays clear of the PSU rear exhaust (x ~345+).
rear_fan_cz  = floor_t + inner_h / 2;   // Centered vertically (left fan)
rear_fan2_cz = rear_fan_cz - rear_fan2_drop; // Right fan lowered to clear the rear-right centre-rail gusset

// Front seam pad starts above the ITX I/O cutout (the board's front edge sits inside the pad's footprint below it).
// Its underside is a 45° bevel; the tongue/groove starts once the pad reaches full thickness.
seam_front_pad_z0  = io_cut_z0 + io_cutout_h + io_in_margin + 1.0;  // bevel foot on the wall, above the I/O pocket
seam_front_tg_z0   = seam_front_pad_z0 + seam_pad_t;         // tongue/groove bottom in the front wall
// Rear tongue/groove starts one layer above the bottom-edge chamfer, which would otherwise thin the groove's
// outer skin to 0.35 mm on the first layer.
seam_rear_tg_z0    = edge_chamfer + 0.4;                     // 2.4

// Front-wall zip-tie anchor rows (anchor centre Z) and each anchor's Z extent on the wall relative to its centre
// (see front_zip_tie_anchor: 45-deg bevel below the tunnel, solid cap above it)
zip_ctr_z   = [72, 139];   // Above & below the front-center upper vent
zip_right_z = [17, 150];   // Above & below the front-right intake vent
zip_z_lo    = 7.5 / 2 + 1.5 + 5.8;  // 11.05 mm below centre
zip_z_hi    = 7.5 / 2 + 2.5;        //  6.25 mm above centre
// Vent centre Z: midway between the top of the lower anchor row and the bottom of the upper row
function zip_gap_mid(zz) = ((zz[0] + zip_z_hi) + (zz[1] - zip_z_lo)) / 2;

// Chassis body with all four bottom edges chamfered (clears the rack shelf's base-to-wall bends).
module chassis_solid() {
    difference() {
        chassis_body();
        // 45-deg, edge_chamfer on each leg; meets the vertical corner chamfers as flat faces. The face stays outside
        // any shelf bend whose inside radius is <= edge_chamfer / (2 - sqrt(2)) (3.4 mm for a 2 mm chamfer),
        // even with the case pushed against that shelf wall; prints support-free.
        cbox_edge_chamfer_cut(case_w, case_d, edge_chamfer, 0);
    }
}

module chassis_body() {
    // Wall-anchored angled lid-rail males are unioned after the shell cutouts.
    union() {
    difference() {
        union() {
            // Outer shell (open top). Side walls are lowered by lid_rail_d so the dovetail
            // neck sits on the wall top; front/back walls stay at lid_seat_z.
            difference() {
                cbox(case_w, case_d, case_h - lid_t, edge_chamfer);
                translate([wall_t, wall_t, floor_t])
                    rbox(inner_w, inner_d, case_h, r = 1);
                // Lower left & right side walls to wall_top_z (between front/back walls)
                translate([-1, wall_t, wall_top_z])
                    cube([wall_t + 2, case_d - 2 * wall_t, lid_rail_d + 1]);
                translate([case_w - wall_t - 1, wall_t, wall_top_z])
                    cube([wall_t + 2, case_d - 2 * wall_t, lid_rail_d + 1]);
            }

            // Top stays on the inside of the left wall: stop the HDD cage top from moving forward or back.
            // 45-deg bottom bevel meets the wall at cage_stay_z0 (just clear of the front catch bar) for support-free printing.
            // Each stay is braced to the wall on its outer face (front of the front stay, rear of the rear stay) by a
            // 45° plan-view gusset as wide as the stay; its underside follows the same 45° bevel so it prints support-free.
            stay_w = cage_stay_x1 - wall_t;
            stay_front_y = cage_y - cage_stay_gap - cage_stay_t;   // front stay's front face
            stay_rear_y  = cage_y + cage_d + cage_stay_gap;        // rear stay's front face
            // Each stay and its gusset are one solid: the stay profile carried along Y, cut to the stay + gusset
            // plan outline. (Unioning them separately left coplanar tops that meshed with a degenerate,
            // non-manifold seam at the stay face.)
            for (g = [[stay_front_y, -1], [stay_rear_y + cage_stay_t, 1]]) {
                gy = g[0];                      // stay face the gusset grows from
                s  = g[1];                      // direction away from the stay along Y
                y_far  = gy + s * stay_w;       // gusset tip at the wall
                y_back = gy - s * cage_stay_t;  // stay's other face
                ylo = min(y_far, y_back) - 0.01;
                yhi = max(y_far, y_back) + 0.01;
                intersection() {
                    translate([wall_t, yhi, 0])
                        rotate([90, 0, 0])
                            linear_extrude(height = yhi - ylo)
                                cage_stay_xz(stay_w);
                    translate([0, 0, cage_stay_z0 - 1])
                        linear_extrude(height = cage_stay_z1 - cage_stay_z0 + 2)
                            polygon([
                                [wall_t - 0.5,    y_far],
                                [wall_t,          y_far],
                                [wall_t + stay_w, gy],
                                [wall_t + stay_w, y_back],
                                [wall_t - 0.5,    y_back]
                            ]);
                }
            }
            // Anti-tilt rib between the stays: stands off the left wall to cage_stay_gap from the cage's left face,
            // level with the cage's top catch bar, so the top of the cage cannot lean left. 45° underside to the wall.
            tilt_w  = cage_x - cage_stay_gap - wall_t;          // 6.8 mm reach from the wall
            tilt_z1 = floor_t + cage_base_z + cage_h;           // top of the drive bays / catch bar
            tilt_z0 = tilt_z1 - cage_wall;                      // catch bar underside
            translate([wall_t, stay_rear_y + 0.01, 0])
                rotate([90, 0, 0])
                    linear_extrude(height = stay_rear_y - (stay_front_y + cage_stay_t) + 0.02)
                        polygon([
                            [-0.5,   tilt_z0 - tilt_w],
                            [0,      tilt_z0 - tilt_w],
                            [tilt_w, tilt_z0],
                            [tilt_w, tilt_z1],
                            [-0.5,   tilt_z1]
                        ]);
            // Raised locating pockets on the floor for the 4 HDD cage feet (12x12 mm feet, 0.3 mm clearance)
            // Front pockets are open on the +Y side to clear the 45-deg rear bevel; rear pockets wrap all 4 sides.
            // All pockets are open on the +X (right) side so the cage can slide in from the right; the -X walls stop it.
            foot_s = 12.0;
            pkt_c  = 0.3;
            pkt_w  = 2.4;
            pkt_h  = cage_lift - 0.3; // Full foot height (10.7 mm), 0.3 mm clear of the cage base plate
            pkt_gus_run = 5.0;        // Pocket wall gusset reach along the floor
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
                // Triangular gussets centred on the outside of each pocket wall (-X, -Y, and +Y on the rear
                // pockets), full pocket height, tapering to the floor over pkt_gus_run. They sit outside the
                // foot's slide-in path, which is along -X within the pocket's own Y span.
                pkt_o = pkt_c + pkt_w;
                gussets = concat(
                    [[fx - pkt_o, fy + foot_s / 2, 180],
                     [fx + foot_s / 2, fy - pkt_o, 270]],
                    is_front ? [] : [[fx + foot_s / 2, fy + foot_s + pkt_o, 90]]);
                for (g = gussets)
                    translate([g[0], g[1], floor_t])
                        rotate([0, 0, g[2]])
                            rotate([90, 0, 0])
                                linear_extrude(height = pkt_w, center = true)
                                    polygon([[-0.5, 0], [pkt_gus_run, 0], [-0.5, pkt_h]]);
            }

            // VEVOR shelf M4 insert bosses (holes cut below), flared 2 mm at the base into the floor
            for (s = shelf_inserts) {
                p = shelf_insert_pos(s);
                translate([p[0], p[1], floor_t - 0.01]) {
                    cylinder(h = shelf_insert_boss_z - floor_t + 0.01, d = shelf_insert_boss_d);
                    cylinder(h = 2, d1 = shelf_insert_boss_d + 4, d2 = shelf_insert_boss_d);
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
            translate([psu_x - 3.2, psu_y + psu_d - 51, floor_t])  // 7 mm forward of the lowered right rear fan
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

            // Seam pads: thicken the front and rear walls to seam_wall_t around the seam for the wide tongue/groove.
            // Rear: full height from the floor. Front: above the ITX I/O cutout, 45° bevel underneath.
            translate([seam_pad_x0, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = seam_pad_x1 - seam_pad_x0) {
                        polygon([
                            [wall_t - 0.5,      seam_front_pad_z0],
                            [wall_t,            seam_front_pad_z0],
                            [seam_wall_t,       seam_front_tg_z0],
                            [seam_wall_t,       lid_seat_z],
                            [wall_t - 0.5,      lid_seat_z]
                        ]);
                        polygon([
                            [case_d - wall_t + 0.5,  floor_t - 0.01],
                            [case_d - seam_wall_t,   floor_t - 0.01],
                            [case_d - seam_wall_t,   lid_seat_z],
                            [case_d - wall_t + 0.5,  lid_seat_z]
                        ]);
                    }

            // Internal reinforced dovetail seam rib along split_x (floor)
            translate([split_x - 8, wall_t + 6, floor_t])
                cube([24, inner_d - 12, 4.0]);

            // Structural floor stiffening ribs (between ITX/HDD/PSU zones, 3.0mm tall).
            // Ribs that pass under the PSU stop 1 mm short of it (the PSU cradle is only psu_pad_h tall).
            for (ry = [65, 130, 195]) {
                under_psu = ry + 1.6 > psu_y && ry - 1.6 < psu_y + psu_d;
                rx1 = under_psu ? psu_x - 1.0 : wall_t + inner_w - 6;
                translate([wall_t + 6, ry - 1.6, floor_t])
                    cube([rx1 - (wall_t + 6), 3.2, 3.0]);
            }

            // Left side wall vertical stiffening ribs (3.2mm wide x 6mm deep)
            for (ry = [55, 118, 180]) {
                translate([wall_t, ry - 1.6, floor_t])
                    cube([side_rib_d, 3.2, inner_h - 14]);
            }

            // Vertical corner reinforcement gussets (inner corners; the rear-right one is omitted because
            // the PSU sits 2 mm from the right wall, flush with the rear wall, and backs that corner itself)
            for (cx = [wall_t, case_w - wall_t - 6.0], cy = [wall_t, case_d - wall_t - 6.0]) {
                if (!(cx > case_w / 2 && cy > case_d / 2))
                    translate([cx, cy, floor_t])
                        cube([6.0, 6.0, inner_h - 12]);
            }

            // Inside front-wall cable zip-tie anchors (above & below front vents and power button/LED)
            // Front-center upper vent + power button/LED column (above Z = 139, below Z = 72)
            // The upper anchors at X = 180 / 252 are replaced by the zip-tie holes in the front centre-rail gussets.
            for (zx = [180, 252, itx_x + itx_w - 18], zz = zip_ctr_z) {
                if (!(zz == zip_ctr_z[1] && (zx == 180 || zx == 252)))
                    front_zip_tie_anchor(zx, zz);
            }
            // Front-right intake vent (above Z = 150, below Z = 17)
            for (zx = [366, 398], zz = zip_right_z) {
                front_zip_tie_anchor(zx, zz);
            }

            // Front-panel serial console adapter mount (FT232H breakout on edge, USB-C facing the front wall)
            serial_adapter_mount();
        }

        // --- FRONT PANEL CUTOUTS (Y = 0) ---
        // 0. Door entry notches: 3 mm wide strips through the front wall beside the sled opening, at the
        //    entry heights, so the door's hook heads can pass into the case before they drop behind the lugs.
        //    Each notch also spans the hook stem (+ door_tol) because the top stems rise above sled_open_z1.
        notch_w = door_lug_w + door_stem_t + door_tol;
        for (lz = door_seg_local) {
            for (nx = [sled_open_x0 - door_lug_w, sled_open_x1 - door_stem_t - door_tol]) {
                translate([nx, -1, door_z0 + lz + door_entry_lift])
                    cube([notch_w, wall_t + 1, door_seg_len]);
            }
        }

        // 1. 4-Bay HDD Sled Opening (recessed 30mm behind front door; cables stay internal!)
        translate([cage_x + cage_wall - 0.5, -1, sled_open_z0])
            cube([cage_w - 2 * cage_wall + 1.0, wall_t + 4, sled_open_z1 - sled_open_z0]);

        // 2. Radxa ROCK 5 ITX Rear I/O Shield Cutout (facing FRONT)
        //    ATX-spec aperture through a io_panel_t skin so a standard I/O shield clips in (see config.scad).
        //    The recess and pocket roofs slope at 45° so they print without supports.
        translate([itx_x + io_cutout_x_offset, -1, io_cut_z0])
            cube([io_cutout_w, wall_t + 4, io_cutout_h]);
        io_recess_yz(io_out_margin, -1, io_panel_y0, deep_side = io_panel_y0);
        io_recess_yz(io_in_margin, io_panel_y1, wall_t + 1, deep_side = io_panel_y1);
        // Wall-to-recess edge check: the pocket top must stay below the zip-tie anchors above the aperture
        assert(io_cut_z0 + io_cutout_h + io_in_margin + (wall_t + 1 - io_panel_y1) < zip_ctr_z[0] - zip_z_lo,
               "I/O inside pocket must stay below the front zip-tie anchors");

        // 3. Front-Center Upper Intake Vent + 16mm Power Button + 3mm LED (above ITX I/O)
        // 6 mm hex lattice (same as the drive sleds & cage). Holes that would touch the vertical seam
        // seam pad (X = seam_pad_x0 .. seam_pad_x1) plus a 2 mm margin are skipped.
        front_vent_x0 = itx_x + 7.0;
        front_vent_x1 = itx_x + itx_w / 2 + 30.0;
        front_vent_xc = (front_vent_x0 + front_vent_x1) / 2;
        // Centred between the zip-tie anchor rows (holes span Z ~80.6-125.6, ~2.3 mm clear of both rows)
        translate([front_vent_xc, wall_t + 2, zip_gap_mid(zip_ctr_z)])
            rotate([90, 0, 0])
                hex_vents(front_vent_x1 - front_vent_x0, 46, wall_t + 4, hole_d = case_vent_hole_d,
                          skip_x = [[seam_pad_x0 - 2 - front_vent_xc,
                                     seam_pad_x1 + 2 - front_vent_xc]]);

        // Power button: as high as possible while its retention nut clears the zip-tie anchor above it
        pwr_btn_z = zip_ctr_z[1] - zip_z_lo - pwr_btn_nut_clear - pwr_btn_nut_d / 2;   // 113.95
        translate([itx_x + itx_w - 18, wall_t / 2, pwr_btn_z])
            rotate([90, 0, 0])
                cylinder(h = wall_t + 4, d = pwr_btn_d, center = true);

        translate([itx_x + itx_w - 18, wall_t / 2, pwr_btn_z - pwr_led_dz])
            rotate([90, 0, 0])
                cylinder(h = wall_t + 4, d = 3.2, center = true);

        // Serial console USB-C opening (the plug's boot enters the wall to reach the FT232H receptacle).
        // Stops at the wall's inside face so it doesn't nick the standoff rib behind it.
        translate([ser_usb_cx, (wall_t - 1) / 2, ser_usb_cz])
            rotate([90, 0, 0])
                rbox(ser_port_w, ser_port_h, wall_t + 1.01, r = ser_port_r, center = true);

        // Serial adapter M2 heat-set insert pockets from the back (plate) face, M2 clearance through the front web
        for (hy = ser_hole_dy, hz = ser_hole_dz)
            translate([ser_plate_x0 - 1, ser_pcb_y0 + hy, ser_pcb_z0 + hz])
                rotate([0, 90, 0]) {
                    cylinder(h = ser_insert_l + 0.3 + 1, d = ser_insert_d);
                    cylinder(h = ser_plate_t + ser_standoff + 2, d = ser_screw_d);
                }

        // 4. Front-Right Intake Vent, 6 mm hex lattice (feeds cool air into front-right cable/motherboard zone)
        // Centred between the zip-tie anchor rows (holes span Z ~26.2-136.0, ~2.9 mm clear of both rows)
        translate([psu_x + psu_w / 2, wall_t + 2, zip_gap_mid(zip_right_z)])
            rotate([90, 0, 0])
                hex_vents(68, 110, wall_t + 4, hole_d = case_vent_hole_d);

        // --- REAR PANEL CUTOUTS (Y = case_d) ---
        // 1. Rear-Left 120mm Exhaust Fan (behind HDDs)
        translate([rear_fan1_cx, case_d - wall_t / 2, rear_fan_cz])
            rotate([90, 0, 0])
                fan_cutout(depth = wall_t + 4, hole_d = case_vent_hole_d);

        // 2. Rear-Center 120mm Exhaust Fan (behind ITX)
        translate([rear_fan2_cx, case_d - wall_t / 2, rear_fan2_cz])
            rotate([90, 0, 0])
                fan_cutout(depth = wall_t + 4, hole_d = case_vent_hole_d);

        // 3. Rear-Right Vertical ATX PSU Exhaust, AC Inlet & Mounting Holes.
        //    The PSU is rotated 180 deg about Y (fan facing into the case), so the cutout is too.
        translate([psu_x + psu_w / 2, case_d - wall_t / 2, floor_t + psu_pad_h + psu_h / 2])
            rotate([0, 180, 0])
            rotate([90, 90, 0])
                atx_psu_cutout(depth = wall_t + 4);

        // --- VEVOR SHELF M4 INSERT HOLES (shelf_inserts in config.scad) ---
        // Insert pocket from the boss top, M4 clearance through the rest to the case bottom
        for (s = shelf_inserts) {
            p = shelf_insert_pos(s);
            translate([p[0], p[1], shelf_insert_boss_z - shelf_insert_h - 0.5])
                cylinder(h = shelf_insert_h + 1.5, d = shelf_insert_d);
            translate([p[0], p[1], -1])
                cylinder(h = shelf_insert_boss_z + 2, d = m4_hole_d);
        }

        // --- REAR WALL LID-RAIL ENTRY NOTCHES ---
        // Cutouts match the lid capture-block profiles (incl. 45° inner gussets) so the lid
        // can slide on from behind. Tenons are unioned back afterward.
        rear_notch_y0 = case_d - wall_t - wall_top_lip - 1;
        lid_rail_wall_entry_notch_y("left",  rear_notch_y0, case_d + 1);
        lid_rail_wall_entry_notch_y("right", rear_notch_y0, case_d + 1);
        for (rx = [lid_ctr_xl, lid_ctr_xr])
            lid_rail_ctr_entry_notch_y(rx, rear_notch_y0, case_d + 1);
        // Lid seam rib entry notch through the rear lip, seam pad and rear wall (cuts the top of the rear tongue/groove)
        translate([lid_seam_rib_x0 - lid_seam_notch_tol, rear_notch_y0, lid_seat_z - lid_seam_rib_h - lid_seam_notch_tol])
            cube([lid_seam_rib_x1 - lid_seam_rib_x0 + 2 * lid_seam_notch_tol, case_d + 1 - rear_notch_y0,
                  lid_seam_rib_h + lid_seam_notch_tol + 1]);

        // --- FRONT WALL-TOP LIP RELIEFS ---
        // The seated lid's front centre sockets and front side-rail sockets reach into the front
        // stiffening lip; cut the same capture-block profiles through the lip only (front wall untouched).
        // Tenons and braces are unioned back afterward.
        front_lip_y1 = wall_t + wall_top_lip + 1;
        lid_rail_wall_entry_notch_y("left",  wall_t, front_lip_y1);
        lid_rail_wall_entry_notch_y("right", wall_t, front_lip_y1);
        for (rx = [lid_ctr_xl, lid_ctr_xr])
            lid_rail_ctr_entry_notch_y(rx, wall_t, front_lip_y1);
    }

    // --- WALL-ANCHORED LID RAILS: full-length 45° support + segmented dovetail tenons ---
    // Support runs the whole side wall; dovetails only at locking segments (gaps = drop-in).
    lid_rail_wall_brace_y("left",  wall_t, case_d - wall_t);
    lid_rail_wall_brace_y("right", wall_t, case_d - wall_t);
    for (i = [0 : lid_seg_count - 1]) {
        y0 = lid_seg_start + i * (2 * lid_seg_slide);
        y1 = y0 + lid_seg_len;
        lid_rail_wall_male_y("left",  y0, y1);
        lid_rail_wall_male_y("right", y0, y1);
    }
    // Rear-edge locking tenons (lid sockets slide on from behind the rear wall)
    lid_rail_wall_male_y("left",  lid_rear_lock_y, case_d);
    lid_rail_wall_male_y("right", lid_rear_lock_y, case_d);

    // Short centre males, each carried by a 45° gusset from its free end back down to the wall
    for (rx = [lid_ctr_xl, lid_ctr_xr]) {
        lid_rail_ctr_male_y(rx, wall_t, lid_ctr_front_end);
        lid_rail_ctr_gusset_y(rx, lid_ctr_front_end, wall_t, tie_d = 6.0);  // 6 mm zip-tie hole at the base
        lid_rail_ctr_male_y(rx, lid_ctr_back_y - 1.5, case_d);
        // Rear: same tie hole; carried through the rear wall to fill the entry notch under the neck
        lid_rail_ctr_gusset_y(rx, lid_ctr_back_y - 1.5, case_d - wall_t, tie_d = 6.0, through = wall_t);
    }
    } // union (shell + males)
}

// Recess around the I/O aperture between y0 and y1, margin beyond the aperture edges. Its roof is flat at the
// deep face (deep_side) and rises at 45° toward the open face so it prints support-free.
module io_recess_yz(margin, y0, y1, deep_side) {
    x0 = itx_x + io_cutout_x_offset - margin;
    z0 = io_cut_z0 - margin;
    z1 = io_cut_z0 + io_cutout_h + margin;
    open_side = deep_side == y1 ? y0 : y1;
    translate([x0, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(height = io_cutout_w + 2 * margin)
                polygon([
                    [deep_side, z0], [open_side, z0],
                    [open_side, z1 + abs(open_side - deep_side)], [deep_side, z1]
                ]);
}

// FT232H serial adapter mount: a floor-standing plate joined to the front wall, with two full-height
// standoff ribs under the PCB's front and rear mounting-hole pairs. Everything rises straight from the floor,
// so it prints support-free. The board's back is flat (nothing protrudes), so it sits directly on the ribs.
module serial_adapter_mount() {
    top_z = ser_pcb_z0 + ser_pcb_w + 2.0;
    y1    = ser_pcb_y0 + ser_pcb_l + 1.0;
    translate([ser_plate_x0, wall_t - 0.5, floor_t - 0.01])
        cube([ser_plate_t, y1 - (wall_t - 0.5), top_z - floor_t]);
    for (hy = ser_hole_dy)
        translate([ser_plate_x0 + ser_plate_t - 0.01, max(wall_t - 0.5, ser_pcb_y0 + hy - ser_rib_w / 2), floor_t - 0.01])
            cube([ser_standoff + 0.01, ser_pcb_y0 + hy + ser_rib_w / 2 - max(wall_t - 0.5, ser_pcb_y0 + hy - ser_rib_w / 2),
                  ser_pcb_z0 + ser_pcb_w - floor_t]);
}

// Support-free zip-tie anchor loop on the inside of the front wall (Y = wall_t).
// Tunnel runs horizontally along X (7.5 mm tall x 3.2 mm deep) with 45-deg bottom bevel and roof.
module front_zip_tie_anchor(xc, zc) {
    // Z extent on the wall: zc - zip_z_lo .. zc + zip_z_hi (keep those in sync with h / d below)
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

// Vertical seam tongue (expand = 0, left half) or groove (expand = dt_tol, right half), centred in the
// seam_wall_t pads. Rear: from just above the bottom-edge chamfer. Front: from where the pad reaches full thickness (above the ITX I/O
// cutout) to the top. Open at the top so Z-slide mating never interferes.
module seam_tongue_all(expand = 0) {
    x0 = split_x - split_clearance / 2;
    x1 = split_x + seam_tongue_d;
    for (t = [[seam_wall_t / 2, seam_front_tg_z0], [case_d - seam_wall_t / 2, seam_rear_tg_z0]]) {
        yc = t[0]; z0 = t[1];
        translate([x0, yc - seam_tongue_w / 2 - expand, z0])
            cube([x1 + expand - x0, seam_tongue_w + 2 * expand, case_h + 10 - z0]);
    }
}

// Extract one of the 2 printable halves: "left" or "right" with stopped hardwareless dovetails
// Left half slides DOWN into Right half; its tenons stop one layer (dt_stop_trim) short of the 2.0 mm pocket floor
// so the halves seat flush on their bottom faces
module chassis_half(side = "left") {
    if (side == "left") {
        intersection() {
            chassis_solid();
            union() {
                dovetail_left_mask(dt_z_min = dt_stop_h + dt_tol + dt_stop_trim, dt_z_max = case_h + 10, expand = 0);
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

// Exported half: the chassis half plus its print-only braces (see io_brace_* in config.scad).
module chassis_print_half(side = "left") {
    chassis_half(side);
    io_flap_braces(side);
}

// Breakaway fins under the free span of the skin above the I/O aperture: one flush with the free end at the seam,
// the rest evenly spaced so no run of the skin's bottom edge is longer than io_brace_span. Each fin stands on the
// floor io_brace_y0 behind the wall (clear of the sill), widening to io_brace_y1_base at the floor for stiffness in
// Y, and its nose reaches forward at 45° through the aperture
// to the skin underside at io_cut_z0 + io_cutout_h. The skin is the only thing above the nose; the 45° recess and
// pocket roofs and the seam pad bevel sit higher, so the fins bond to the skin's bottom face alone.
module io_flap_braces(side = "left") {
    ap0 = itx_x + io_cutout_x_offset;
    ap1 = ap0 + io_cutout_w;
    // anchored edge a, free end e (at the seam face); fins run from e back toward a
    a = side == "left" ? ap0 : ap1;
    e = side == "left" ? split_x - split_clearance / 2 : split_x + split_clearance / 2;
    n = ceil(abs(e - a) / io_brace_span);
    z_top = io_cut_z0 + io_cutout_h;
    z_nose = z_top - (io_brace_y0 - io_brace_tie_y);
    for (k = [0 : n - 1]) {
        xe = e + (a - e) * k / n;   // fin edge on the free-end side
        x0 = side == "left" ? xe - io_brace_t : xe;
        // The right half's floor dovetail sockets run dt_depth into it from the seam; a fin over one stays shallow
        over_socket = side == "right" && x0 < split_x + dt_depth + 1;
        yb = over_socket ? io_brace_y1 : io_brace_y1_base;
        translate([x0, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = io_brace_t)
                    polygon([
                        [io_brace_y0, floor_t - 0.01],
                        [yb,          floor_t - 0.01],
                        [io_brace_y1, z_top],
                        [io_brace_tie_y, z_top],
                        [io_brace_y0, z_nose]
                    ]);
    }
}

// Left-wall cage stay profile in local XZ (x = 0 at the inner wall face, z absolute):
// 45° bottom bevel from the wall at cage_stay_z0 out to stay_w, then up to just above cage_stay_z1.
module cage_stay_xz(stay_w) {
    polygon([
        [-0.5,   cage_stay_z0],
        [0,      cage_stay_z0],
        [stay_w, cage_stay_z0 + stay_w],
        [stay_w, cage_stay_z1 + 0.5],
        [-0.5,   cage_stay_z1 + 0.5]
    ]);
}
