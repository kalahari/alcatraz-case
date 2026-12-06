// =============================================================================
// Alcatraz Case - Parametric Configuration (4U Compact-Depth Layout)
// 4U Enclosed 3D-Printed Server Case for VEVOR 2U 14" 19" Rack Shelf
// Components: Radxa ROCK 5 ITX, ASRock CL-550B ATX PSU (vertical, front-facing),
//             4x 3.5" SATA HDDs on front-removable sleds, 2x 120mm rear fans
// =============================================================================

$fn = 36;

// --- Rack & Outer Case Envelope (4U = 177.8mm max) ---
case_w = 432.0;        // Fits inside 19" rack shelf (~435-440mm inner width)
case_d = 235.0;        // Compact depth! (~105mm shallower than 3U layout)
case_h = 170.0;        // Under 4U (177.8mm)

wall_t   = 3.2;        // Side/front/rear wall thickness (8x 0.4mm perimeters)
floor_t  = 3.6;        // Bottom plate thickness
lid_t    = 3.2;        // Top lid thickness
corner_r = 4.0;        // Outer vertical corner fillet radius

inner_w = case_w - 2 * wall_t;      // 425.6 mm
inner_d = case_d - 2 * wall_t;      // 228.6 mm
inner_h = case_h - floor_t - lid_t; // 163.2 mm

// --- Print Split Coordinate (Only 2 Halves: 216 x 235 x 170 mm for Bambu Lab X2D) ---
split_x = case_w / 2;  // 216.0 mm
split_clearance = 0.2; // Fit tolerance between Left & Right halves

// Vertical seam tongue & groove (left half = tongue, right half = groove), set in the middle of each wall.
// Spans the full vertical height of the case so the left half slides straight down into the right half
// without interference; intersecting with chassis_solid() keeps it clear of front I/O and vent cutouts.
seam_tongue_w = 1.6; // Tongue width (across the wall thickness)
seam_tongue_d = 3.0; // Tongue depth past the seam into the right half

// --- Hardwareless Dovetail Joint Parameters (stopped vertical Z-slide) ---
dt_neck    = 12.0;     // Narrow neck width at seam
dt_tip     = 18.0;     // Wide tip width
dt_depth   = 10.0;     // Protrusion depth (+X into right half)
dt_tol     = 0.05;     // Seam dovetail & tongue/groove clearance between left & right halves
dt_stop_h  = 2.0;      // Positive Z-stop floor thickness on chassis right half
lid_stop_h = 1.2;      // Positive Z-stop cap thickness on lid top surface
// Chassis seam tenons (floor-to-top, along the whole chassis split): 9 evenly spaced at a 24 mm pitch,
// centred on the seam. Outer tips sit ~9 mm clear of the front and rear inner walls.
dt_count = 9;
dt_pitch = 24.0;
dt_y_pos = [for (i = [0 : dt_count - 1]) case_d / 2 + (i - (dt_count - 1) / 2) * dt_pitch];

// Lid seam tenons: evenly spaced along the FULL seam (front to back), symmetric about the seam centre.
// They live inside the 3.2 mm lid plate, so they never interfere with the wall rails or the drop-in.
lid_dt_count = 7;
lid_dt_pitch = 32.0;
lid_dt_y_pos = [for (i = [0 : lid_dt_count - 1]) case_d / 2 + (i - (lid_dt_count - 1) / 2) * lid_dt_pitch];

// --- Lid-to-Case Wall Rails: dovetail tenon + 45° brace to wall (no ledge) ---
// Side walls stop at the dovetail neck; the lid skirt extends down over them on the outside.
// Inverted dovetail (wide tip at top) sits in a lid mortise; below the neck a 45° brace is
// solid-filled into the wall. Drop lid offset +32 mm rear, slide forward 32 mm to lock.
lid_seat_z       = case_h - lid_t; // Underside of lid plate when seated (166.8)
lid_rail_tip     = 10.0;           // Dovetail tip width at top (wide)
lid_rail_neck    = 6.0;            // Dovetail neck width at bottom of tenon (narrow)
lid_rail_d       = 5.0;            // Dovetail tenon vertical depth (= how far side walls are lowered)
lid_rail_tol     = 0.10;           // Sliding clearance between tenon and mortise
lid_rail_house   = 1.6;            // Lid female inner-jaw thickness (case side of mortise)
lid_rail_lip     = 1.2;            // Extra female depth below the neck for the catch jaws
wall_top_z       = lid_seat_z - lid_rail_d; // Side-wall top (= dovetail neck height)
// 45° brace from the case-side neck corner down to the wall (setback 0 — solid to the wall)
lid_rail_brace_x = (lid_rail_tip + lid_rail_neck) / 2; // neck inner X from inner wall face
lid_rail_hang    = lid_rail_d + lid_rail_brace_x;      // total depth to where brace meets the wall
// Clearance to the 45° gusset on the lid capture blocks (gusset run = jaw depth)
lid_rail_clear_x = lid_rail_tip + lid_rail_house + (lid_rail_d + lid_rail_lip) + lid_rail_tol;
wall_top_lip     = 6.0;            // Triangular stiffening lip along top inside of front/back walls
lid_seg_start    = 8.0;            // Front stop Y coordinate
lid_seg_len      = 30.0;           // Length of each of the 3 interior locking rail segments
lid_seg_slide    = 32.0;           // Slide distance (1 section)
lid_seg_count    = 3;              // 3 interior locking sections + 3 drop-in gaps
lid_rear_lock_y  = 206.0;          // Rear-edge locking rail start Y (slides in from behind rear wall)

// --- Short centre locking rails (front & back; dovetail + 45° flanks, no ledge) ---
lid_ctr_off      = 20.0;           // Centre rail offset from the seam (clears the seam tenon pocket)
lid_ctr_xl       = split_x - lid_ctr_off;
lid_ctr_xr       = split_x + lid_ctr_off;
lid_ctr_tip      = lid_rail_tip;   // Same dovetail tip as the wall rails
lid_ctr_neck     = lid_rail_neck;
lid_ctr_len      = 22.0;
lid_ctr_front_y  = 6.0;
lid_ctr_back_len = lid_ctr_len + 4.0;
lid_ctr_back_y   = case_d - wall_t - lid_ctr_back_len; // 205.8
lid_ctr_front_end = 36.0;          // Chassis front centre male end (sockets drop over open air behind it)
lid_ctr_back_start = 201.5;        // Chassis rear centre male forward edge


// --- Fasteners & Tolerances ---
tol         = 0.25;    // General sliding/fit tolerance
m3_hole_d   = 3.4;     // M3 clearance hole
m3_insert_d = 4.6;     // M3 heat-set insert hole (Voron/standard)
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
sled_clear_z = 0.4;    // Vertical clearance between the sled body and the cage bay ceiling
hdd_count   = 4;

cage_wall    = 3.2;
cage_guide_w = 2.0;                                                   // Internal guide rib (spacer) width
cage_w       = hdd_count * sled_pitch + 2 * cage_wall + cage_guide_w; // 146.4 mm (+1 spacer on right wall)
cage_d      = 158.0;   // Depth of HDD cage
cage_h      = sled_outer_h + sled_clear_z + cage_wall; // 111.6 mm (bay clear height = sled + 0.4 mm, plus top plate)
side_rib_d  = 6.0;                                    // Left-wall vertical stiffening rib depth (X)
cage_x      = wall_t + side_rib_d + 1.0;              // 10.2 mm: 1 mm clear of the left-wall ribs. The lid rail jaws only
                                                      // reach down to Z ~160.6, above the cage capture plate (Z 159.5).
cage_lift   = 11.0;                                   // Cage base height above the chassis floor (clears the 10 mm ITX standoffs)
cage_base_z = cage_lift + cage_wall;                  // Z of the drive-bay floor inside the cage
cage_pad_h  = 7.0;                                    // Lid capture pads (shortened; raises capture plate / shortens cage stack)
cage_pad_gap = 0.3;                                   // Clearance between pad bottoms and the cage capture plate
cage_cap_top = lid_seat_z - cage_pad_h - cage_pad_gap - floor_t; // Cage capture plate top (local)
cage_stay_gap = 0.2;                                  // Clearance between the wall stays and the cage ends
cage_stay_t   = 2.2;                                  // Stay thickness (Y)
cage_stay_x1  = cage_x + 4.5;                         // Stays run from the left wall to this X (overlap cage top)
cage_stay_z0  = floor_t + cage_base_z + cage_h;       // Stay bottom bevel meets wall at top of drive bay shelf
cage_stay_z1  = lid_seat_z - lid_rail_hang;           // Stay top Z (abs; meets below the wall-rail 45° brace)
cage_recess = 30.0;    // Recessed behind front door for SATA data + power plugs
cage_y      = wall_t + cage_recess;                   // 33.2 mm from front wall

// --- Rack shelf (VEVOR 2U 14") front lip ---
// The shelf's front edge has a lip rising shelf_lip_h above the shelf surface and returning shelf_lip_d
// back over it. Nothing on the case front below this height may sit in front of the lip.
shelf_lip_h = 8.63;
shelf_lip_d = 8.75;

// --- Front Drive Door: stepped hook retention (option 1: fixed inside hooks) ---
// The door's side edges carry three 25 mm hook segments each. A hook head sits inside the case behind a
// matching lug on the front wall's inside face. To engage, the door is raised to the entry position, pushed
// in through a notch in the wall, then lowered so each head sits behind its lug. The door foot rests on the sill.
sled_open_x0   = cage_x + cage_wall - 0.5;                    // Sled opening left edge (world X, 12.9)
sled_open_x1   = sled_open_x0 + (cage_w - 2 * cage_wall + 1.0); // Sled opening right edge (world X, 153.9)
sled_open_z0   = 10.0;                                        // Sled opening bottom (world Z); door clears the shelf lip
assert(sled_open_z0 >= shelf_lip_h + 1.0, "door bottom must clear the rack shelf front lip");
sled_open_z1   = lid_seat_z - lid_rail_hang;                  // Sled opening top (world Z); clears wall-rail brace (153.8)

door_x0        = cage_x + cage_wall - 4.0;                    // Door left edge (world X, 9.4)
door_w         = cage_w - 2 * cage_wall + 8.0;                // 148.0 mm
door_t         = 3.2;                                         // Door panel thickness (outside the front wall)
door_z0        = sled_open_z0;                                // Door bottom (world Z, 10.0; 1.37 mm above the shelf lip)
door_h         = sled_open_z1 - sled_open_z0;                 // Door height = sled opening height (143.8)
door_seg_len   = 25.0;                                        // Hook segment length (Z); 3 sets per edge
door_seg_local = [0.0, 50.0, 100.0];                          // Hook segment bottoms, local Z, when locked (25 mm pitch 50);
                                                              // top entry notch ends at Z 160.0, below the wall-top lip (160.8)
door_entry_lift = door_seg_len;                               // Door raised this much for the push-in entry
door_lug_w     = 3.0;                                         // Lug / notch width in X, at each side of the opening
door_stem_t    = 1.6;                                         // Hook stem thickness (X), just inside the opening edge
door_lug_y1    = 4.7;                                         // Lug front-to-back extent into the case (Y)
door_head_y0   = door_lug_y1 + lid_rail_tol;                  // Hook head inner face, 0.1 mm clear of the lug
door_head_y1   = door_head_y0 + 1.7;                          // Hook head outer face (Y)
door_foot_h    = 2.0;                                         // Door foot height; rests on the sill (Z 10.0)
door_tol       = lid_rail_tol;                                // Same sliding clearance as the lid rails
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

// Standard ATX/Mini-ITX Rear I/O Shield Cutout
io_cutout_w = 158.75;
io_cutout_h = 44.45;
io_cutout_x_offset = 5.6;

// --- ASRock Challenger CL-550B ATX PSU (Vertical, Rear-Facing!) ---
// Standing vertically on its 86mm side at Rear-Right:
//   - 86mm width along X
//   - 140mm depth along Y (AC inlet & switch on REAR panel, cables exit FRONT into open bay)
//   - 150mm height along Z (120mm intake fan faces RIGHT wall vent)
psu_w = 86.0;          // Along X (vertical orientation)
psu_d = 140.0;         // Along Y
psu_h = 150.0;         // Along Z
psu_pad_h = 1.0;       // Cradle height (lowered 3 mm so PSU clears wall-rail sockets near the right wall)

psu_x = case_w - wall_t - psu_w - 2.0; // Right-aligned (340.8 mm; ~8 mm gap to the ITX board edge)
psu_y = case_d - wall_t - psu_d;       // Flush with REAR wall!

// --- Cooling Fans (2x 120mm Rear Exhaust) ---
fan_size         = 120.0;
fan_hole_spacing = 105.0;
fan_thickness    = 25.0;
fan_bore_d       = 116.0;
fan_zip_off      = 14.0;   // Extra zip-tie holes: 14 mm beyond the top/bottom M4 rows (outside the 120 mm frame edge)

// --- Front Panel Controls ---
pwr_btn_d = 16.2;      // 16mm momentary power button
pwr_btn_nut_d = 24.0;  // Clearance circle for the M16 retention nut behind the wall (~20-22 mm A/F hex)
pwr_btn_nut_clear = 2.0; // Gap between the nut circle and the zip-tie anchor above it
pwr_led_dz = 23.0;     // 3 mm status LED sits this far below the power button centre
