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
lid_t    = 3.2;        // Top lid thickness
edge_chamfer = 2.0;    // 45-deg chamfer (leg length) on chassis bottom edges and lid top edges

inner_w = case_w - 2 * wall_t;      // 425.6 mm
inner_d = case_d - 2 * wall_t;      // 228.6 mm
inner_h = case_h - floor_t - lid_t; // 163.2 mm

// --- Print Split Coordinate (FROZEN legacy half-split) ---
// Not the live seam system. Kept so the current lid, cage and chassis-half math
// stay put until those parts move onto the grid below. New joints use grid_seam_*.
split_x = case_w / 2 - 2.0;  // 214.0 mm: 2 mm left of centre so the rear seam pad clears the right rear fan
                              // (halves are 214 and 218 mm wide; both stay under the 235 mm case depth)
split_clearance = 0.2; // Fit tolerance between Left & Right halves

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

// Vertical seam tongue & groove (left half = tongue, right half = groove), set in the middle of each wall.
// Spans the full vertical height of the case so the left half slides straight down into the right half
// without interference; intersecting with chassis_solid() keeps it clear of front I/O and vent cutouts.
// The front/rear walls are thickened to seam_wall_t over a pad around the seam so the groove leaves
// 0.8 mm-nozzle-friendly skins: 1.6 skin | 3.2 tongue | 1.6 skin (skins are 1.55 after dt_tol).
seam_tongue_w = 3.2; // Tongue width (across the wall thickness)
seam_tongue_d = 3.0; // Tongue depth past the seam into the right half
seam_pad_t    = 3.2; // Pad thickness added to the inside of the front/rear walls at the seam
seam_wall_t   = wall_t + seam_pad_t;      // 6.4 mm wall at the seam
seam_pad_x0   = split_x - 4.0;            // 210.0

// --- Hardwareless dovetail (LIVE: keystoned, no positive stop) ---
// Seated / trailing section is dt_neck × dt_tip × dt_depth. The leading end is
// dt_keystone narrower on EACH side (half-width undersize; full-width reduction
// is 2*dt_keystone). New helpers (dovetail_keystone, dt_male_tab, dt_female_*)
// do not use a stop.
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
seam_pad_x1   = split_x + seam_tongue_d + dt_tol + 1.6; // 218.65: 1.6 mm end wall (rear seam pad right edge) past the groove
// RETIRED for new joints -- do not use these in dovetail_keystone / dt_male_tab / dt_female_*.
// Left defined so the current chassis and lid (stopped Z-slide) still parse.
dt_stop_h  = 2.0;      // (retired) Positive Z-stop floor thickness on chassis right half
dt_stop_trim = 0.4;    // (retired) Left-half seam tenons stop one 0.4 mm layer short of the right half's Z-stop
lid_stop_h = 1.2;      // (retired) Positive Z-stop cap thickness on lid top surface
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
lid_rail_d       = 5.2;            // Dovetail tenon vertical depth (= how far side walls are lowered); 5.2 puts the
                                   // side-wall top (161.6) and lid skirt bottom on the 0.4 mm layer grid
lid_rail_tol     = 0.20;           // Sliding clearance between tenon and mortise (0.20 from the 0.8 mm nozzle coupons)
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
lid_seg_slide    = 32.0;           // Slide distance (1 section). Live bead/groove keeps this drop+slide.
lid_seg_count    = 3;              // 3 interior locking sections + 3 drop-in gaps
lid_rear_lock_y  = 206.0;          // Rear-edge locking rail start Y (slides in from behind rear wall)

// --- Lid skirt bead & wall outer-face groove (LIVE stubs; lid agent places them) ---
// Frozen lid still uses the wall-top rail above. New lid: male bead on the skirt,
// female groove in the wall outer face. Drop in, then slide lid_seg_slide (32 mm).
// Profile frame: x = 0 at the wall outer face, +x toward the skirt, groove cuts −x
// into the wall. Narrow neck at the face, wider tip inside, so a seated bead cannot lift.
lid_bead_neck  = 1.6;  // Opening height at the outer face
lid_bead_tip   = 3.2;  // Bead height at the bottom of the groove
lid_bead_depth = 1.6;  // Depth into the 3.2 mm wall (leaves a 1.6 mm inner skin)
lid_bead_land  = 1.6;  // Skirt land above/below the bead (lid local z centre uses this)
lid_bead_tol   = 0.15; // Groove cutter growth per side and on depth
lid_bead_seg   = 30.0; // Length of one locking bead / groove segment
lid_bead_cz    = -(lid_bead_land + lid_bead_tip / 2); // -3.2: bead centreline below lid plate
// Drop gaps are lid_seg_slide long. Beads sit one slide out of the grooves when
// dropped, and line up with a lid_bead_seg groove after the slide.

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
    [348, 361.5, 385.5, 409.5]
];
wall_side_foot_ys = [
    [24, 48, 72, 96],
    [139, 163, 187, 211]
];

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

// Lid seam rib: 4 mm rib under the lid seam, front lip clearance to the rear edge. The chassis rear wall gets
// an entry notch (lid_seam_notch_tol clearance) so the rib can pass while the lid slides on from +32 mm.
// Left edge: the rib's bottom edge lands on the 45° outer face of the left centre capture block
// (lid_rail_ctr_shell_xz at lid_rail_tol, which runs from the jaw tip up to the plate at z 0.2).
// Right edge: 1 mm clear of the right centre sockets and chassis centre male tenons (lid_ctr_xr - tip/2).
lid_seam_rib_h   = 4.0;
lid_ctr_jaw_z    = lid_rail_d + lid_rail_lip + lid_rail_tol;          // 6.6: capture block depth below the plate
lid_ctr_jaw_x    = lid_ctr_tip / 2 + lid_rail_house + lid_rail_tol;   // 6.8: jaw tip half-width
lid_seam_rib_x0  = lid_ctr_xl + lid_ctr_jaw_x
                   + (lid_ctr_jaw_z - lid_seam_rib_h) * lid_ctr_jaw_z / (lid_ctr_jaw_z + 0.2); // 203.32
lid_seam_rib_x1  = split_x + 14.0; // 228.0
lid_seam_rib_y0  = wall_t + wall_top_lip + 1; // 10.2: clears the front wall-top lip
lid_seam_notch_tol = 0.3;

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
cage_x      = wall_t + side_rib_d + 1.0;              // 10.2 mm: 1 mm clear of the left-wall ribs. The lid rail jaws only
                                                      // reach down to Z ~160.6, above the cage capture plate (Z 159.5).
cage_lift   = 21.0;                                   // Cage base height above the chassis floor: centres the sleds vertically in the door opening (and clears the 10 mm ITX standoffs)
cage_base_z = cage_lift + cage_wall;                  // Z of the drive-bay floor inside the cage
cage_pad_h  = 7.0;                                    // Lid capture pads (shortened; raises capture plate / shortens cage stack)
cage_cap_rib_in = 6.0;                               // Left/right lid capture rib centres, in from the cage side edges
cage_pad_gap = 0.3;                                   // Clearance between pad bottoms and the cage capture plate
cage_cap_top = lid_seat_z - cage_pad_h - cage_pad_gap - floor_t; // Cage capture plate top (local)
cage_stay_gap = 0.2;                                  // Clearance between the wall stays and the cage ends
cage_stay_t   = 2.4;                                  // Stay thickness (Y; 3 × 0.8 mm lines)
cage_stay_x1  = cage_x + 4.5;                         // Stays run from the left wall to this X (overlap cage top)
// Stay bottom bevel meets the wall here: low enough that the 45° bevel passes cage_stay_gap above the
// front-left top corner of the cage's top catch bar (X = cage_x, Z = top of the drive bays)
cage_stay_z0  = floor_t + cage_base_z + cage_h - (cage_x - wall_t) + cage_stay_gap; // 132.6
cage_stay_z1  = lid_seat_z - lid_rail_hang;           // Stay top Z (abs; meets below the wall-rail 45° brace)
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
sled_open_z1   = lid_seat_z - lid_rail_hang;                  // Sled opening top (world Z); clears wall-rail brace (153.6)

door_x0        = cage_x + cage_wall - 4.0;                    // Door left edge (world X, 9.4)
door_w         = cage_w - 2 * cage_wall + 8.0;                // 148.0 mm
door_t         = 3.2;                                         // Door panel thickness (outside the front wall)
door_z0        = sled_open_z0;                                // Door bottom (world Z, 10.0; 1.37 mm above the shelf lip)
door_h         = sled_open_z1 - sled_open_z0;                 // Door height = sled opening height (143.6)
door_seg_len   = 25.0;                                        // Hook segment length (Z); 3 sets per edge
door_seg_local = [0.0, 50.0, 100.0];                          // Hook segment bottoms, local Z, when locked (25 mm pitch 50);
                                                              // top entry notch ends at Z 160.0, below the wall-top lip (160.8)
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
// The front wall is thinned to a shield-clip panel around the aperture: a recess in the outside face and a
// shallow pocket in the inside face leave an io_panel_t skin whose inside face is at the spec distance from the
// board (the board itself can't move: itx_y also sets the frozen HDD cage's cage_fr_dy).
io_panel_t     = 1.2;                                              // Skin thickness (spec 0.94-1.32 mm)
io_panel_y1    = itx_y + itx_holes[1][1] - 0.483 * atx_in;          // 2.59: skin inside face (wall inside face is 3.2)
io_panel_y0    = io_panel_y1 - io_panel_t;                          // 1.39: skin outside face
io_keepout     = 0.1 * atx_in;                                     // 2.54: flat skin beyond the aperture edge (spec)
io_out_margin  = io_keepout;                                       // Outside recess beyond the aperture edge
io_in_margin   = 3.0;                                              // Inside pocket beyond the aperture edge (shield flange)
assert(itx_x + io_cutout_x_offset - io_out_margin >= door_x0 + door_w, "I/O outside recess must clear the HDD door");
assert(itx_x + io_cutout_x_offset - io_in_margin >= sled_open_x1 + door_lug_w, "I/O inside pocket must clear the door lugs");
assert(io_cut_z0 - io_out_margin >= shelf_lip_h, "I/O recess must stay above the rack shelf lip");
// Print-only breakaway lateral braces for the wall above the I/O aperture. The aperture straddles the seam, so in
// each half that wall is held only along its far aperture edge (left: 54 mm, right: 105 mm free span) and wobbles
// front to back while printing, even with tree supports under it. Fins standing on the floor behind the wall bond
// to the skin's underside and pin its bottom edge in Y; snap them off after printing. They're added to the exported
// STLs only (chassis_print_half), never to the assembly.
io_brace_t    = 2.4;   // Fin thickness along X (3 lines at 0.8 mm)
io_brace_span = 20.0;  // Max unbraced run of the skin's bottom edge along X
io_brace_y0   = wall_t + 0.4;  // Fin back from the wall's inside face (clear of the sill below the aperture)
io_brace_y1   = 13.0;  // Fin rear face at the top (and the whole rear face of a fin over a floor dovetail socket)
io_brace_y1_base = 40.0;  // Fin rear face at the floor: the fin tapers from here to io_brace_y1 for Y stiffness
io_brace_tie_y = io_panel_y0 + 0.1;  // Fin nose under the skin: bonds to its underside only, not to its outside face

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
psu_pad_h = 1.0;       // Cradle height (lowered 3 mm so PSU clears wall-rail sockets near the right wall)

psu_x = case_w - wall_t - psu_w - 2.0; // Right-aligned (340.8 mm; ~8 mm gap to the ITX board edge)
psu_y = case_d - wall_t - psu_d;       // Flush with REAR wall!

// --- Cooling Fans (2x 120mm Rear Exhaust) ---
fan_size         = 120.0;
fan_hole_spacing = 105.0;
case_vent_hole_d = 5.9;    // Chassis vents & fan grilles: 5.9 mm holes on the 7.5 mm hex lattice leave 1.6 mm webs (2 × 0.8 mm lines)
fan_thickness    = 25.0;
fan_bore_d       = 116.0;
rear_fan2_cx     = 280.0;  // Right rear fan: frame x 220..340, 1.35 mm clear of the rear seam pad, 0.8 mm clear of the PSU
rear_fan2_drop   = 12.0;   // Right rear fan sits this far below centre so the rear-right centre-rail 45° gusset clears it
fan_zip_off      = 14.0;   // Extra zip-tie holes: 14 mm beyond the top/bottom M4 rows (outside the 120 mm frame edge)

// --- Front Panel Controls ---
pwr_btn_d = 16.2;      // 16mm momentary power button
pwr_btn_nut_d = 24.0;  // Clearance circle for the M16 retention nut behind the wall (~20-22 mm A/F hex)
pwr_btn_nut_clear = 2.0; // Gap between the nut circle and the zip-tie anchor above it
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
