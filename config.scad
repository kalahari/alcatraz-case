// =============================================================================
// Alcatraz Case - Parametric Configuration (4U Compact-Depth Layout)
// 4U Enclosed 3D-Printed Server Case for VEVOR 2U 14" 19" Rack Shelf
// Components: Radxa ROCK 5 ITX, ASRock CL-550B ATX PSU (vertical, front-facing),
//             4x 3.5" SATA HDDs on front-removable sleds, 2x 120mm rear fans
// =============================================================================

$fn = 36;

// --- Rack & Outer Case Envelope (4U = 177.8mm max) ---
case_w = 432.0;        // Fits inside the VEVOR shelf (shelf_inner_w = 436.3 mm, 2.15 mm per side)
case_d = 235.0;        // Compact depth! (~105mm shallower than 3U layout)
case_h = 170.0;        // Under 4U (177.8mm)

wall_t   = 3.2;        // Side/front/rear wall thickness (8x 0.4mm perimeters)
floor_t  = 3.6;        // Bottom plate thickness
lid_t    = 3.2;        // Lid thickness at its edge, where it rests on the walls (sets the frozen cage height; see lid_core_drop)

inner_w = case_w - 2 * wall_t;      // 425.6 mm
inner_d = case_d - 2 * wall_t;      // 228.6 mm
inner_h = case_h - floor_t - lid_t; // 163.2 mm

// --- Panel grid (LIVE seam system): 4 columns × 2 rows on the 432 × 235 envelope ---
// Tile (ix, iy) covers x = [ix, ix+1] * grid_pitch_x, y = [iy, iy+1] * grid_pitch_y
// with ix = 0..grid_nx-1 and iy = 0..grid_ny-1.
// Column seams at X = 108, 216, 324. Row seam at Y = 117.5.
// +X and +Y edges of a tile carry the male tabs; the neighbour's -X / -Y edge is female.
grid_nx = 4;
grid_ny = 2;
grid_pitch_x = case_w / grid_nx; // 108
grid_pitch_y = case_d / grid_ny; // 117.5
grid_seam_xs = [for (i = [1 : grid_nx - 1]) i * grid_pitch_x]; // [108, 216, 324]
grid_seam_ys = [for (j = [1 : grid_ny - 1]) j * grid_pitch_y]; // [117.5]

// --- Hardwareless dovetail (LIVE: keystoned, no positive stop) ---
// Seated / trailing section is dt_neck × dt_tip × dt_depth. The leading end is
// dt_keystone narrower on EACH side (half-width undersize; full-width reduction
// is 2*dt_keystone).
dt_neck      = 12.0;   // Seated neck width
dt_tip       = 18.0;   // Seated tip width
dt_depth     = 10.0;   // Protrusion from the neck plane to the tip
dt_tol       = 0.05;   // Female pocket growth (per side, and on depth) over the male
dt_keystone  = 0.15;   // Leading-end half-width undersize. Coupon sweeps 0.10 / 0.15 / 0.20.
dt_tab_len   = 8.0;    // Default male length along the insertion axis (floor-rib scale; override per joint)
dt_post_len  = 8.0;    // Default female post length, mouth (wide) to narrow end
dt_end_clear = 0.8;    // Default female cutter past the narrow tip; joints may pass 0 to omit it
dt_post_skin = 1.6;    // Post wall outside the seated tip, each side
dt_post_back = 1.6;    // Post material past the seated tip, depth direction
dt_post_w    = dt_tip + 2 * dt_post_skin;  // 21.2 seated post width
dt_post_d    = dt_depth + dt_post_back;    // 11.6 neck plane to post back (before female expand)
dt_min_gap   = 1.6;    // Least material between neighbouring dovetails at their widest (2 lines at 0.8 mm; check_dovetails.sh)
dt_pitch     = 24.0;   // Default tab spacing along a wall edge

// --- Wall top ---
lid_seat_z   = case_h - lid_t; // Underside of lid plate when seated (166.8)
wall_top_lip = 6.0;            // Stiffening lip along the top inside of all four walls: reach in from the wall
wall_top_lip_t = 3.2;          // Lip thickness (Z); square, since the walls print outer face down
lid_core_drop = 4.0;           // Lid is this much thicker inside the wall-top lips (7.2 mm in all)
lid_inset_gap = 0.3;           // Clearance between that thicker core and the lips, each side
lid_inset     = wall_t + wall_top_lip + lid_inset_gap; // 9.5: edge band left at lid_t
wall_top_lip_gap = 0.2;        // Side-wall lips stop this far short of the front / rear lips

// --- Wall↔base perimeter feet (shared; avoid cage pockets / serial plate) ---
// Tab depth from the OUTER face; tip stays under the wall (≤ wall_t), not the old
// dt_depth=10 reach into the floor plate. Wall males and base females both use this.
wall_foot_depth = wall_t; // 3.2
assert(wall_foot_depth <= wall_t, "wall foot tip must not enter the interior floor");
// Packed along each panel edge. Explicit lists so base.scad and wall.scad cannot drift.
// Front c3 skips the FT232H plate (X≈334.6–337). Side feet stay under wall_t, so
// each half can take four tabs on a 24 mm pitch, mirrored about Y = 117.5.
wall_front_foot_xs = [
    [22.5, 46.5, 70.5, 94.5],
    [126, 150, 174, 198],
    [234, 258, 282, 306],
    [348, 370, 392, 414]
];
wall_side_foot_ys = [
    [24, 48, 72, 96],
    [139, 163, 187, 211]
];

// --- Fasteners & Tolerances ---
tol         = 0.25;    // General sliding/fit tolerance
m3_hole_d   = 3.4;     // M3 clearance hole
m3_insert_d = 4.3;     // M3 heat-set insert hole for 4.5 mm OD x 6 mm inserts (ITX standoffs)
m3_insert_h = 6.0;     // M3 heat-set insert depth
m4_hole_d   = 4.4;     // M4 clearance hole (shelf & fan mounting)

// --- 3.5" SATA HDD & Front-Removable Sled ---
hdd_w = 26.1;          // Drive thickness (vertical orientation)
hdd_h = 101.6;         // Drive width (standing vertically)
hdd_l = 147.0;         // Drive length

sled_wall   = 2.4;
sled_gap    = 0.5;     // Clearance around drive in sled
sled_rail_h = 3.2;     // Bottom/top rail + latch thickness (8 × 0.4 mm nozzle)
sled_pitch  = 34.5;    // Center-to-center bay spacing (+0.6 mm clearance between 2 mm guide ribs)
sled_outer_h = hdd_h + 2 * sled_rail_h; // 108.0 mm sled body height (top/bottom rails, excluding latch teeth)
sled_latch_w      = 11.0;  // Pinch-latch width (X)
sled_latch_slot_w = 3.2;   // Relief slot either side of the latch (8 × 0.4 nozzle; room for removable supports)
// Latch centre offset (+X) from the sled centre: pushed right until its right relief slot ends at the right
// flange's inner face, leaving the width on the left for the front capture tabs. The cage catch indents follow it.
sled_latch_dx = (hdd_w + 2 * sled_gap + 2 * sled_wall) / 2 - sled_wall - sled_latch_slot_w - sled_latch_w / 2; // 4.85
sled_clear_z = 0.4;    // Vertical clearance between the sled body and the cage bay ceiling
hdd_count   = 4;

cage_wall    = 3.2;
cage_guide_w = 2.0;                                                   // Internal guide rib (spacer) width
cage_w       = hdd_count * sled_pitch + 2 * cage_wall + cage_guide_w; // 146.4 mm (+1 spacer on right wall)
cage_d      = 158.0;   // Depth of HDD cage
cage_h      = sled_outer_h + sled_clear_z + cage_wall; // 111.6 mm (bay clear height = sled + 0.4 mm, plus top plate)
side_rib_d  = 6.0;                                    // Left-wall vertical stiffening rib depth (X)
cage_x      = wall_t + side_rib_d + 1.0;              // 10.2 mm: 1 mm clear of the left-wall ribs
cage_lift   = 21.0;                                   // Cage base height above the chassis floor: centres the sleds vertically in the door opening (and clears the 10 mm ITX standoffs)
cage_base_z = cage_lift + cage_wall;                  // Z of the drive-bay floor inside the cage
cage_pad_h  = 7.0;                                    // Lid capture pads (shortened; raises capture plate / shortens cage stack)
cage_cap_rib_in = 6.0;                               // Left/right lid capture rib centres, in from the cage side edges
cage_pad_gap = 0.3;                                   // Clearance between pad bottoms and the cage capture plate
cage_cap_top = lid_seat_z - cage_pad_h - cage_pad_gap - floor_t; // Cage capture plate top (local)
cage_brace_gap = 0.3;                                 // Lid corner braces to the cage's outer faces (and to the wall stays)
cage_brace_t   = 3.2;                                 // Brace leg thickness
cage_brace_l   = 14.0;                                // Brace leg length along each cage face
cage_brace_lap = 10.0;                                // How far the braces reach down past the cage's top
cage_brace_lead = 1.5;                                // Lead-in: inner faces flare out this much over the last 3 mm
cage_stay_gap = 0.2;                                  // Clearance between the wall stays and the cage ends
cage_stay_t   = 2.4;                                  // Stay thickness (Y; 3 × 0.8 mm lines)
cage_stay_x1  = cage_x + 4.5;                         // Stays run from the left wall to this X (overlap cage top)
// Stay bottom bevel meets the wall here: low enough that the 45° bevel passes cage_stay_gap above the
// front-left top corner of the cage's top catch bar (X = cage_x, Z = top of the drive bays)
cage_stay_z0  = floor_t + cage_base_z + cage_h - (cage_x - wall_t) + cage_stay_gap; // 132.6
cage_stay_z1  = floor_t + cage_cap_top;               // Stay top Z (abs, 159.5): level with the cage capture plate top
cage_recess = 30.0;    // Recessed behind front door for SATA data + power plugs
cage_y      = wall_t + cage_recess;                   // 33.2 mm from front wall

// --- Rack shelf (VEVOR 2U 14") front lip ---
// The shelf's front edge has a lip rising shelf_lip_h above the shelf surface and returning shelf_lip_d
// back over it. Nothing on the case front below this height may sit in front of the lip.
shelf_lip_h = 8.63;    // Lip top above the shelf surface (case Z = 0)
shelf_lip_d = 8.75;    // Lip depth from the shelf front edge back over the shelf
shelf_t     = 1.35;    // Sheet thickness incl. powder coat
shelf_outer_w = 439.0; // Outside-to-outside width across the side walls (measured)
shelf_inner_w = shelf_outer_w - 2 * shelf_t; // 436.3 mm between the side walls' inner faces
shelf_d       = 355.0; // Overall depth, front curled lip to rear straight lip
shelf_side_h  = 88.8;  // Side wall height above the shelf surface over the front section
shelf_side_flat_d = 135.0; // Side walls stay at full height this far back from the front (ear face), then slope
shelf_side_h_rear = 40.0;  // Side wall height at the back
shelf_side_r  = 15.0;  // Rear top corner radius of the side walls
shelf_rear_lip_h = 9.2;    // Rear straight lip height above the shelf surface
shelf_case_gap = 0.5;  // Case front wall sits this far behind the back of the front lip
shelf_y0 = -(shelf_lip_d + shelf_case_gap); // Shelf front edge (world Y); flush with the ear face
shelf_ear_w = 23.0;    // Rack ears reach this far out (X) from the inner face of each side wall
// Shelf floor slots: 8 groups (2 across the width x 4 front-to-back), 9 slots each, slots run front-to-back (Y)
shelf_slot_l     = 39.0;  // Slot length (Y)
shelf_slot_w     = 7.5;   // Slot width (X)
shelf_slot_pitch = 20.0;  // Center-to-center spacing of slots within a group (X)
shelf_slot_n     = 9;     // Slots per group
shelf_slot_edge = 16.3;   // Side wall OUTER face to the outer edge of the nearest slot (measured, both sides)
shelf_slot_x0   = shelf_slot_edge - shelf_t + shelf_slot_w / 2; // Inner wall face to outermost slot center (18.7)
shelf_slot_y0    = [37, 116, 196, 276]; // Slot front ends, back from the front of the lip (eyeballed, +/- 1-2 mm)
shelf_x0 = case_w / 2 - shelf_inner_w / 2;  // Shelf inner left wall face (world X); case centered on the shelf
// World X of slot k (0 = leftmost) in group g (0 = left, 1 = right)
function shelf_slot_cx(g, k) = shelf_x0 + (g == 0 ? shelf_slot_x0 + k * shelf_slot_pitch
    : shelf_inner_w - shelf_slot_x0 - (shelf_slot_n - 1 - k) * shelf_slot_pitch);
// World Y of the middle of slot row r
function shelf_slot_cy(r) = shelf_y0 + shelf_slot_y0[r] + shelf_slot_l / 2;

// Case floor M4 heat-set insert bosses for bolting the case down from under the shelf.
// Each entry is [group, slot k, row, dy]: X is centered on that shelf slot (+/-1.55 mm play in its 7.5 mm width),
// Y on the middle of its row plus dy (the shelf slot is 39 mm long). Six positions: four corners plus two rear
// centre; none under the ITX board. Front-left is moved 12 mm back so the 45-deg rear bevel of the HDD cage's
// front-left foot clears it (2.1 mm at the boss top) as the cage slides in from the right; its base flare joins the y = 65 floor rib.
// Inserts are pressed in from inside the case, so screw tension pulls them against the boss, not out of it.
cage_slide_d = 40.0;  // How far right of its seat the HDD cage is lowered before sliding left into its floor pockets
                      // (its feet and base plate are swept over this by check_interference.sh's cage_slide check)
shelf_insert_d     = 5.3;   // M4 heat-set insert hole for 5.5 mm OD x 8 mm inserts (adjust to your insert's spec);
                            // 10 mm inserts would need shelf_insert_h = 10, which raises the bosses 2 mm
shelf_insert_h     = 8.0;   // Insert length
shelf_insert_boss_d = 11.0; // Boss diameter
shelf_insert_boss_z = shelf_insert_h + 2.0;  // Boss top above the case bottom (10 mm; 6.4 mm above the floor)
shelf_inserts = [[0, 1, 0, 12], [1, 7, 0, 0],
                 [0, 1, 2, 0], [0, 8, 2, 0], [1, 0, 2, 0], [1, 3, 2, 0]];  // rear-right is off the PSU footprint
function shelf_insert_pos(s) = [shelf_slot_cx(s[0], s[1]), shelf_slot_cy(s[2]) + s[3]];

// --- Front Drive Door: stepped hook retention (option 1: fixed inside hooks) ---
// The door's side edges carry three 25 mm hook segments each. A hook head sits inside the case behind a
// matching lug on the front wall's inside face. To engage, the door is raised to the entry position, pushed
// in through a notch in the wall, then lowered so each head sits behind its lug. The door foot rests on the sill.
sled_open_x0   = cage_x + cage_wall - 0.5;                    // Sled opening left edge (world X, 12.9)
sled_open_x1   = sled_open_x0 + (cage_w - 2 * cage_wall + 1.0); // Sled opening right edge (world X, 153.9)
sled_open_z0   = 10.0;                                        // Sled opening bottom (world Z); door clears the shelf lip
assert(sled_open_z0 >= shelf_lip_h + 1.0, "door bottom must clear the rack shelf front lip");
sled_open_z1   = 2 * (floor_t + cage_base_z + sled_outer_h / 2) - sled_open_z0; // Sled opening top (world Z, 153.6): centred on the sleds

door_x0        = cage_x + cage_wall - 4.0;                    // Door left edge (world X, 9.4)
door_w         = cage_w - 2 * cage_wall + 8.0;                // 148.0 mm
door_t         = 3.2;                                         // Door panel thickness (outside the front wall)
door_z0        = sled_open_z0;                                // Door bottom (world Z, 10.0; 1.37 mm above the shelf lip)
door_h         = sled_open_z1 - sled_open_z0;                 // Door height = sled opening height (143.6)
door_seg_len   = 25.0;                                        // Hook segment length (Z); 3 sets per edge
door_seg_local = [0.0, 50.0, 100.0];                          // Hook segment bottoms, local Z, when locked (25 mm pitch 50);
                                                              // top entry notch ends at Z 160.0, below the wall-top lip (163.6)
door_entry_lift = door_seg_len;                               // Door raised this much for the push-in entry
door_lug_w     = 3.0;                                         // Lug / notch width in X, at each side of the opening
door_stem_t    = 1.6;                                         // Hook stem thickness (X), just inside the opening edge
door_tol       = 0.10;                                        // Door hook sliding clearance (kept at 0.10; the door prints with 0.4 mm)
door_lug_y1    = 4.7;                                         // Lug front-to-back extent into the case (Y)
door_head_y0   = door_lug_y1 + door_tol;                      // Hook head inner face, 0.1 mm clear of the lug
door_head_y1   = door_head_y0 + 1.7;                          // Hook head outer face (Y)
door_foot_h    = 2.0;                                         // Door foot height; rests on the sill (Z 10.0)
door_handle_neck = 8.0;                                       // Full-height center dovetail handle neck width
door_handle_tip  = 14.0;                                      // Full-height center dovetail handle tip width
door_handle_d    = 8.0;                                       // Full-height center dovetail handle protrusion

// --- Radxa ROCK 5 ITX (Standard Mini-ITX, I/O facing FRONT) ---
itx_w = 170.0;
itx_d = 170.0;
itx_pcb_t = 1.6;
itx_standoff_h = 10.0;

// Position ITX board in Front-Center, I/O flush with front wall
itx_x = cage_x + cage_w + 6.0;  // 162.6 mm (6 mm gap to HDD cage; board edge 332.6 clears the PSU stops at 337.6)
itx_y = wall_t + 1.5;           // Slight clearance behind front I/O shield

// Standard Mini-ITX 4 mounting holes relative to board corner (0,0) = Front-Left
// I/O edge is along Y=0
itx_holes = [
    [6.35,   33.02],   // C (near front I/O)
    [163.83, 10.16],   // F (front-right)
    [6.35,   165.10],  // H (rear-left)
    [163.83, 165.10]   // J (rear-right)
];
// Front-right cage foot is set back (+Y) by this amount so it passes behind ITX standoff C (9 mm OD, 0.5 mm
// clearance) while the cage slides in from the right
cage_fr_dy = (itx_y + itx_holes[0][1] + 4.5 + 0.5) - cage_y;

// Standard ATX/Mini-ITX rear I/O aperture, placed per ATX Specification 2.03 Figures 3 and 4 so a standard
// I/O shield clips in. The spec dimensions the aperture from "Datum 0,0", the ATX mounting hole 0.400" from the
// I/O edge; Mini-ITX hole F (itx_holes[1]) sits 4.9" from it on that row, hole C (itx_holes[0]) at (11.1", 0.9").
//   - Aperture edges 5.196" and 5.196 + 6.25" from the datum (it overhangs the hole-C board edge by 2.44 mm)
//   - Aperture bottom 0.088" below the board's underside (0.150" below the top of a 0.062" board)
//   - Inside face of the back panel 0.483" from the datum toward the I/O edge; panel 0.037-0.052" thick
//   - 0.1" keepout around the aperture on both faces (the shield's clip points)
atx_in      = 25.4;
io_cutout_w = 6.25 * atx_in;    // 158.75
io_cutout_h = 1.75 * atx_in;    // 44.45
io_cutout_x_offset = itx_holes[0][0] + 11.1 * atx_in - (5.196 + 6.25) * atx_in; // -2.44: aperture start (board X)
io_cut_z0   = floor_t + itx_standoff_h - 0.088 * atx_in;                         // 11.36: aperture bottom (world Z)
// The shield presses in from inside the case. A shallow pocket in the wall's inside face puts the shield flange at
// the spec distance from the board (the board itself can't move: itx_y also sets the frozen HDD cage's cage_fr_dy).
// The outside face is flat, so the panel is io_panel_y1 thick at the aperture, over the spec's 0.94-1.32 mm.
io_panel_y1    = itx_y + itx_holes[1][1] - 0.483 * atx_in;          // 2.59: pocket floor (wall inside face is 3.2)
io_in_margin   = 3.0;                                              // Inside pocket beyond the aperture edge (shield flange)
assert(itx_x + io_cutout_x_offset >= door_x0 + door_w, "I/O aperture must clear the HDD door");
assert(itx_x + io_cutout_x_offset - io_in_margin >= sled_open_x1 + door_lug_w, "I/O inside pocket must clear the door lugs");
assert(io_cut_z0 >= shelf_lip_h, "I/O aperture must stay above the rack shelf lip");

// --- ASRock Challenger CL-550B ATX PSU (Vertical, Rear-Facing!) ---
// Standing vertically on its 86mm side at Rear-Right:
//   - 86mm width along X
//   - 140mm depth along Y (AC inlet & switch on REAR panel, cables exit FRONT into open bay)
//   - 150mm height along Z (120mm intake fan faces LEFT, into the case)
// The PSU is rotated 180 deg about Y from the usual fan-right orientation: the rack shelf's side wall covers
// about half of the right wall, so the PSU draws case air instead and exhausts it through the rear wall.
// The right wall has no PSU vent.
psu_w = 86.0;          // Along X (vertical orientation)
psu_d = 140.0;         // Along Y
psu_h = 150.0;         // Along Z
psu_pad_h = 4.0;       // Anti-vibration cradle height (PSU top at 157.6)

psu_x = case_w - wall_t - psu_w - 2.0; // Right-aligned (340.8 mm; ~8 mm gap to the ITX board edge)
psu_y = case_d - wall_t - psu_d;       // Flush with REAR wall!

assert(cage_x >= wall_t + wall_top_lip + 0.8, "left wall-top lip must clear the HDD cage dropping in from above");
// The PSU sits under the rear and right wall-top lips, so it goes on the base before the walls are pressed down.
assert(floor_t + psu_pad_h + psu_h <= lid_seat_z - wall_top_lip_t - 1, "PSU must fit under the wall-top lips");

// --- Cooling Fans (2x 120mm Rear Exhaust) ---
fan_size         = 120.0;
fan_hole_spacing = 105.0;
case_vent_hole_d = 5.9;    // Chassis vents & fan grilles: 5.9 mm holes on the 7.5 mm hex lattice leave 1.6 mm webs (2 × 0.8 mm lines)
fan_thickness    = 25.0;
fan_bore_d       = 116.0;
rear_fan2_cx     = 280.0;  // Right rear fan: frame x 220..340, 0.8 mm clear of the PSU
fan_zip_off      = 14.0;   // Extra zip-tie holes: 14 mm beyond the top/bottom M4 rows (outside the 120 mm frame edge)

// --- Front Panel Controls ---
pwr_btn_d = 16.2;      // 16mm momentary power button
pwr_btn_nut_d = 24.0;  // Clearance circle for the M16 retention nut behind the wall (~20-22 mm A/F hex)
pwr_btn_nut_clear = 2.0; // Gap between the nut circle and the clear band under the zip-tie arch above it (zip_z_lo)
pwr_led_dz = 23.0;     // 3 mm status LED sits this far below the power button centre

// --- Front-Panel Serial Console: Adafruit FT232H breakout (#2264, USB-C) ---
// The ROCK 5 ITX's video console doesn't work on the current kernel, so its 3-pin debug UART header
// (GND / UART2_TX / UART2_RX, 3.3 V, 1500000 8N1) is wired to an FT232H (D0 = TX, D1 = RX, GND) whose USB-C
// port faces a front-wall opening just right of the ITX I/O cutout. The board stands on edge (PCB in the YZ
// plane, components facing +X) on a floor-standing plate in the gap between the ITX board edge and the
// front-right intake vent, held by 4 M2 screws into M2 heat-set inserts in two vertical standoff ribs. The inserts
// go in from the back (plate) face, before the ITX board is fitted, so screw tension pulls each one against the
// web in front of it instead of out of its pocket.
// Board outline and holes are from Adafruit's EAGLE file (rev D), checked against the board on hand (2026-12-12):
// hole spans 20.3 / 35.6 mm edge to edge, 22.85 mm short side, 38.7 mm long side including the socket overhang.
ser_pcb_l     = 38.1;    // Along Y (USB-C on the front short edge)
ser_pcb_w     = 22.85;   // Along Z (measured)
ser_pcb_t     = 1.6;
ser_hole_dy   = [2.54, 35.56];  // Mounting hole centres back from the USB edge
ser_hole_dz   = [2.54, 20.32];  // Mounting hole centres up from the PCB bottom edge
ser_insert_d  = 2.8;     // M2 heat-set insert hole for 3.0 mm OD inserts (adjust to your insert's recommended hole)
ser_insert_l  = 4.0;     // Insert length (3.0 mm OD x 4 mm M2 inserts); pocket is 0.3 mm deeper
ser_screw_d   = 2.4;     // M2 clearance through the web in front of the insert
ser_usb_w     = 9.1;     // Receptacle body width (Z, measured), centred on the short edge
ser_usb_h     = 3.2;     // Receptacle height above the PCB face (X, measured: 4.8 over board + socket)
ser_usb_l     = 7.35;    // Receptacle body length (Y)
ser_usb_overhang = 0.5;   // Receptacle face past the PCB edge (measured)
ser_plate_t   = 2.4;     // Mounting plate thickness (3 x 0.8 mm lines)
ser_standoff  = 3.5;     // Rib height off the plate: clears solder joints on the PCB back and leaves a 1.6 mm web
                         // (2 x 0.8 mm lines) in front of the insert pocket
ser_rib_w     = 7.0;     // Standoff rib width (Y): 2.1 mm walls beside the insert pocket
ser_plate_x0  = itx_x + itx_w + 2.0;                        // 334.6: 2 mm clear of the ITX board edge
ser_pcb_x0    = ser_plate_x0 + ser_plate_t + ser_standoff;  // 340.5: PCB back face
ser_usb_cx    = ser_pcb_x0 + ser_pcb_t + ser_usb_h / 2;     // 343.7: receptacle centre (X)
ser_usb_cz    = 35.0;                                       // Receptacle centre (Z), mid-height of the ITX I/O
ser_pcb_y0    = wall_t + 0.2 + ser_usb_overhang;            // Receptacle face 0.2 mm behind the front wall
ser_pcb_z0    = ser_usb_cz - ser_pcb_w / 2;
// Front-wall opening for the USB-C plug's boot: with the plug fully in, the boot stops 2.0 mm short of the
// receptacle face, i.e. ~1.4 mm inside the opening, so the opening fits the boot (measured 6.4 x 12.4 mm rounded
// rectangle, ~1 mm corners) with 1.5 mm clearance all round, so bulkier cords fit too
ser_port_clear = 1.5;
ser_port_w    = 6.4 + 2 * ser_port_clear;   // 9.4 (X)
ser_port_h    = 12.4 + 2 * ser_port_clear;  // 15.4 (Z)
ser_port_r    = 1.0 + ser_port_clear;       // 2.5: corner radius, a true 1.5 mm offset of the boot outline
assert(ser_usb_cx + ser_port_w / 2 <= 350.85 - 2.0, "serial port opening must clear the front-right vent holes");
assert(ser_usb_cz - ser_port_h / 2 >= shelf_lip_h + 1.0, "serial port opening must clear the rack shelf lip");
assert(ser_plate_t + ser_standoff - ser_insert_l - 0.3 >= 1.6, "serial insert pocket must leave a 1.6 mm web");
assert(ser_pcb_y0 + ser_pcb_l + 2 < psu_y - 3.2, "serial mount must stay in front of the PSU front stop");
