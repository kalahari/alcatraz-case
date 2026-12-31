// =============================================================================
// Alcatraz Case - Parametric Configuration (4U Compact-Depth Layout)
// 4U Enclosed 3D-Printed Server Case for VEVOR 2U 14" 19" Rack Shelf
// Components: Radxa ROCK 5 ITX, ASRock CL-550B ATX PSU (vertical, facing the rear),
//             4x 3.5" SATA HDDs on front-removable sleds, 2x 120mm rear fans
// =============================================================================

$fn = 36;

// --- Rack & Outer Case Envelope (4U = 177.8mm max) ---
case_w = 432.0;        // Fits inside the VEVOR shelf (shelf_inner_w = 436.3 mm, 2.15 mm per side)
case_d = 235.0;        // Compact depth! (~105mm shallower than 3U layout)
case_h = 175.0;        // With the shelf's 1.35 mm sheet under it, 1.45 mm under 4U (177.8 mm)

wall_t   = 3.2;        // Side/front/rear wall thickness (8x 0.4mm perimeters)
floor_t  = 3.6;        // Datum the floor (base_t), cage (cage_z0) and rear fan heights are measured from. Not the floor's surface: that is base_t
psu_pad_h = 4.0;       // Floor surface above floor_t; the PSU stands on it (PSU top at 157.6)
base_t    = floor_t + psu_pad_h;  // 7.6: floor thickness; the walls stand on it
cage_z0  = floor_t + 5.0; // Height the HDD cage's feet stand at (8.6), in raised pockets on the floor. The printed cage's height is
                       // set by lid_seat_z - cage_z0 (cage_cap_top), so change case_h and this together
lid_t    = 3.2;        // Lid thickness at its edge, where it rests on the walls (see lid_core_drop)

case_chamfer = 1.0;    // 45° chamfer on every outside edge: base bottom, lid top (and ears), vertical corners

inner_w = case_w - 2 * wall_t;      // 425.6 mm
inner_d = case_d - 2 * wall_t;      // 228.6 mm
inner_h = case_h - floor_t - lid_t; // 168.2 mm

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
lid_seat_z   = case_h - lid_t; // Underside of lid plate when seated (171.8)
wall_top_lip = 6.0;            // Stiffening lip along the top inside of all four walls: reach in from the wall
wall_top_lip_t = 3.2;          // Lip thickness (Z); square, since the walls print outer face down
lid_core_drop = 4.0;           // Lid is this much thicker inside the wall-top lips (7.2 mm in all)
lid_inset_gap = 0.3;           // Clearance between that thicker core and the lips, each side
lid_inset     = wall_t + wall_top_lip + lid_inset_gap; // 9.5: edge band left at lid_t
lid_ear_w     = 90.0;          // Lift ears: one hand's width, centred on the front and rear edges (half on each tile beside the X=216 seam)
lid_ear_d     = 12.0;          // How far the ears stick out past the front / rear walls (the door handle stands 11.2 mm out)
lid_ear_r     = 4.0;           // Ear corner radius: outer corners, and the fillets where the ears meet the case edge
wall_top_lip_gap = 0.2;        // Side-wall lips stop this far short of the front / rear lips

// --- Wall-top keys (parts/wall_key.scad): lock the panel tops against moving in or out ---
key_skin      = 1.6;           // Least wall around a key pocket (2 lines at 0.8 mm)
key_h         = 4.4;           // Key height
key_recess    = 0.4;           // Seated key top below the wall top, so the lid never rests on it
key_pocket_d  = key_recess + key_h + 0.4;   // 5.2: pocket depth, with 0.4 mm under the key
key_pad_t     = key_pocket_d + key_skin;    // 6.8: lip thickness at the keys (down to Z = 165)
key_n0        = key_skin + dt_tol;                          // 1.65: key's flat outer side, in from the wall's outer face
key_n1        = wall_t + wall_top_lip - key_skin - dt_tol;  // 7.55: key's inner peak
key_mid_l     = 10.0;          // Mid-seam key length across the seam
key_end_clear = 0.3;           // Pocket clearance past the key's ends
key_pad_mid   = key_mid_l + 2 * (key_end_clear + key_skin); // 13.8: thickened lip length at a mid-seam
key_tongue_n0 = wall_t + key_skin + dt_tol;    // 4.85: corner tongue's outer side, in from the side wall's outer face
key_tongue_u0 = key_skin + dt_tol;             // 1.65: corner tongue's end, in from the front / rear outer face. No key_end_clear
                                               // here: the end stops the key sliding along its 45° face
key_push_d    = 2.4;           // Push-out hole through each pocket floor

// --- Wall↔base perimeter feet (shared; avoid cage pockets / serial plate) ---
// Tab depth from the OUTER face; tip stays under the wall (≤ wall_t), not the old
// dt_depth=10 reach into the floor plate. Wall males and base females both use this.
wall_foot_depth = wall_t; // 3.2
assert(wall_foot_depth <= wall_t, "wall foot tip must not enter the interior floor");
// Packed along each panel edge. Explicit lists so base.scad and wall.scad cannot drift.
// Front and rear: one list per panel, clear of the panel seams (wall_front_seam_xs / wall_rear_seam_xs)
// and the base seams, spaced so the tabs and the notches between them are similar widths. Side feet stay under wall_t, so
// each half can take four tabs on a 24 mm pitch, mirrored about Y = 117.5.
wall_front_foot_xs = [
    [22.5, 46.5, 70.5, 94.5, 119.5, 143],
    [172, 198, 234, 260, 286, 312],
    [352, 382, 412]
];
wall_rear_foot_xs = [
    [22.5, 46.5, 70.5, 94.5, 122, 146],
    [170, 199, 231, 258, 285],
    [312, 358, 386, 414]
];
wall_side_foot_ys = [
    [24, 48, 72, 96],
    [139, 163, 187, 211]
];

// --- Fasteners & Tolerances ---
tol         = 0.25;    // General sliding/fit tolerance
m3_hole_d   = 3.4;     // M3 clearance hole
m3_insert_d = 4.3;     // M3 heat-set insert hole for 4.5 mm OD x 6 mm inserts (ITX standoffs)
m3_insert_h = 6.0;     // M3 heat-set insert length
m3_hole_h   = 9.5;     // Depth of that hole: room under the insert for the screw's end and for melted plastic. An M3 x 8 screw
                       // reaches 6.4 mm down through a 1.6 mm board, an M3 x 10 8.4 mm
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
cage_x      = wall_t + 7.0;                           // 10.2 mm. Fixed by the printed cage's fit with the base, door and lid; don't move it
cage_lift   = 21.0;                                   // Cage base height above its feet
cage_base_z = cage_lift + cage_wall;                  // Z of the drive-bay floor inside the cage
cage_pad_h  = 7.0;                                    // Lid capture pads (shortened; raises capture plate / shortens cage stack)
cage_cap_rib_in = 6.0;                               // Left/right lid capture rib centres, in from the cage side edges
cage_pad_gap = 0.3;                                   // Clearance between pad bottoms and the cage capture plate
cage_cap_top = lid_seat_z - cage_pad_h - cage_pad_gap - cage_z0; // Cage capture plate top (local)
cage_brace_gap = 0.3;                                 // Lid corner braces to the cage's outer faces (and to the wall stay)
cage_brace_t   = 3.2;                                 // Brace leg thickness
cage_brace_l   = 14.0;                                // Brace leg length along each cage face
cage_brace_gus = 8.0;                                 // Gusset reach out from a brace leg (also the left-wall stay); gussets are cage_brace_t thick
cage_brace_lap = 10.0;                                // How far the braces reach down past the cage's top
cage_brace_lead = 1.5;                                // Lead-in: inner faces flare out this much over the last 3 mm
cage_stay_gap = 0.2;                                  // Clearance between the wall stays and the cage ends
cage_stay_t   = 2.4;                                  // Stay thickness (Y; 3 × 0.8 mm lines)
cage_stay_x1  = cage_x + 4.5;                         // Stays run from the left wall to this X (overlap cage top)
// Rear stay on the left wall, from just above the drive bays to the top of the cage
cage_stay_z0  = cage_z0 + cage_base_z + cage_h + cage_stay_gap; // 144.6
cage_stay_z1  = cage_z0 + cage_cap_top;               // Stay top Z (abs, 164.5): level with the cage capture plate top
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
// Each entry is [group, slot k, row]: X is centered on that shelf slot (+/-1.55 mm play in its 7.5 mm width),
// Y on the middle of its row (the shelf slot is 39 mm long). Six positions: four corners plus two rear
// centre; none under the ITX board.
// Inserts are pressed in from inside the case, so screw tension pulls them against the boss, not out of it.
shelf_insert_d     = 5.3;   // M4 heat-set insert hole for 5.5 mm OD x 8 mm inserts (adjust to your insert's spec);
                            // 10 mm inserts would need shelf_insert_h = 10, which raises the bosses 2 mm
shelf_insert_h     = 8.0;   // Insert length
shelf_insert_boss_d = 11.0; // Boss diameter
shelf_insert_boss_z = shelf_insert_h + 2.0;  // Boss top above the case bottom (10 mm; 2.4 mm above the floor)
shelf_inserts = [[0, 1, 0], [1, 7, 0],
                 [0, 1, 2], [0, 8, 2], [1, 0, 2], [1, 3, 2]];  // rear-right is off the PSU footprint
function shelf_insert_pos(s) = [shelf_slot_cx(s[0], s[1]), shelf_slot_cy(s[2])];

// --- Front Drive Door: stepped hook retention (option 1: fixed inside hooks) ---
// The door's side edges carry four short hook segments each. A hook head sits inside the case behind a
// matching lug on the front wall's inside face. To engage, the door is raised to the entry position, pushed
// in through a notch in the wall, then lowered so each head sits behind its lug. The door foot rests on the sill.
sled_open_x0   = cage_x + cage_wall - 0.5;                    // Sled opening left edge (world X, 12.9)
sled_open_x1   = sled_open_x0 + (cage_w - 2 * cage_wall + 1.0); // Sled opening right edge (world X, 153.9)
// Front wall panel seams: the first runs up the right side of the sled opening, the second passes between the
// power button's nut and the serial port. They don't follow the base grid.
wall_front_seam_xs = [sled_open_x1, 332.0];
sled_open_z0   = 15.0;                                        // Sled opening bottom (world Z), leaving a 7.4 mm sill; door clears the shelf lip
assert(sled_open_z0 >= shelf_lip_h + 1.0, "door bottom must clear the rack shelf front lip");
sled_open_z1   = 2 * (cage_z0 + cage_base_z + sled_outer_h / 2) - sled_open_z0; // Sled opening top (world Z, 158.6): centred on the sleds

door_x0        = cage_x + cage_wall - 4.0;                    // Door left edge (world X, 9.4)
door_w         = cage_w - 2 * cage_wall + 8.0;                // 148.0 mm
door_t         = 3.2;                                         // Door panel thickness (outside the front wall)
assert(case_w / 2 - lid_ear_w / 2 - lid_ear_r >= door_x0 + door_w + 2, "front lid ear must clear the HDD door as it lifts");
door_z0        = sled_open_z0;                                // Door bottom (world Z, 15.0; 6.37 mm above the shelf lip)
door_h         = sled_open_z1 - sled_open_z0;                 // Door height = sled opening height (143.6)
door_seg_n     = 4;                                           // Hooks up each side of the door
door_seg_len   = 12.5;                                        // Hook and lug length (Z). Short, so the door needs little lift to come off
door_notch_len = door_seg_len + 0.5;                          // Entry notch length (Z, 13.0), directly above each lug; 0.5 mm play
door_seg_pitch = (door_h - 2 * door_notch_len) / (door_seg_n - 1);        // 39.2: puts the top notch's end level with the opening's top edge
door_seg_local = [for (i = [0 : door_seg_n - 1]) i * door_seg_pitch];     // Hook segment bottoms, local Z, when locked
door_entry_lift = door_notch_len + 0.25;                      // 13.25: door raised this much for the push-in entry (hooks centred in the notches)
assert(door_seg_pitch >= 2 * door_notch_len + 1.6, "door notches and lugs overlap");
assert(door_z0 + door_h + door_entry_lift <= case_h - 3, "door must lift off under a device standing on the lid");
door_lug_w     = 3.0;                                         // Lug / notch width in X, at each side of the opening
door_stem_t    = 1.6;                                         // Hook stem thickness (X), just inside the opening edge
door_tol       = 0.10;                                        // Door hook sliding clearance (kept at 0.10; the door prints with 0.4 mm)
door_lug_y1    = 4.7;                                         // Lug front-to-back extent into the case (Y)
door_head_y0   = door_lug_y1 + door_tol;                      // Hook head inner face, 0.1 mm clear of the lug
door_head_y1   = door_head_y0 + 1.7;                          // Hook head outer face (Y)
door_foot_h    = 2.0;                                         // Door foot height; rests on the sill (Z 15.0)
door_handle_neck = 8.0;                                       // Full-height center dovetail handle neck width
door_handle_tip  = 14.0;                                      // Full-height center dovetail handle tip width
door_handle_d    = 8.0;                                       // Full-height center dovetail handle protrusion

// --- Radxa ROCK 5 ITX (Standard Mini-ITX, I/O facing FRONT) ---
itx_w = 170.0;
itx_d = 170.0;
itx_pcb_t = 1.6;
itx_standoff_h = 11.0;                   // Above the floor's surface
itx_z0 = base_t + itx_standoff_h;        // 18.6: underside of the board (world Z)
assert(m3_hole_h >= m3_insert_h + 3 && m3_hole_h <= itx_standoff_h, "ITX standoff holes too shallow, or reaching below the floor's surface");

// Position ITX board in Front-Center, I/O flush with front wall
itx_x = cage_x + cage_w + 6.0;  // 162.6 mm (6 mm gap to HDD cage; board edge 332.6 clears the PSU stops at 337.1)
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
// clearance). Set for the original slide-in installation; fixed by the printed cage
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
io_cut_z0   = itx_z0 - 0.088 * atx_in;                                           // 16.36: aperture bottom (world Z)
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

psu_x = case_w - wall_t - psu_w - 2.0; // Right-aligned (340.8 mm; ~8 mm gap to the ITX board edge)
psu_y = case_d - wall_t - psu_d;       // Flush with REAR wall!
// Gaps between the PSU and its floor stops, for PSU size and print tolerance. Its four screws hold it to the rear wall.
psu_stop_t    = 3.2;     // Stop thickness
psu_stop_h    = 5.5;     // Stop height above the floor the PSU stands on: low enough to lift the PSU over (see psu_out_*)
psu_gap_front = 1.0;     // Front stop: takes a PSU up to 141 mm deep
psu_gap_left  = 0.5;     // Left stops (the right side has 2 mm to the wall)

// AC socket and switch: raised frames on the PSU's rear face, which must sit inside the rear wall's opening. Positions
// are estimated from a photo of the CL-550B (about +/-2 mm). The socket is at the bottom with the fan facing left.
psu_ac_z0     = 8.0;     // Lowest edge, from the PSU's bottom (measured 9.5-11.5)
psu_ac_z1     = 59.0;    // Highest edge (the switch)
psu_ac_w      = 28.0;    // Width along X, centred on the PSU (measured about 25)
psu_ac_proud  = 5.0;     // Height above the rear face, switch rocker included (allowance)
psu_ac_relief_z = 5.0;   // The rear opening reaches down to here, from the PSU's bottom, over psu_ac_relief_w
psu_ac_relief_w = 40.0;  // Clears the socket and leaves wall around the bottom screw (6 mm in from the fan side)
assert(psu_ac_relief_z + 2 <= psu_ac_z0 && psu_ac_relief_w >= psu_ac_w + 8, "rear opening must clear the PSU's AC socket");
assert(psu_w / 2 - 6 - psu_ac_relief_w / 2 >= 10, "AC socket relief must leave wall under the PSU screw heads");

assert(cage_x >= wall_t + wall_top_lip + 0.8, "left wall-top lip must clear the HDD cage dropping in from above");
// The PSU sits under the rear and right wall-top lips. To take it out past them with the walls in place, raise it over
// its stops, slide it forward and left, then lift it straight up (check_interference.sh, psu_out).
psu_out_up    = 6.0;     // Raise, under the key pads (7.4 mm of headroom)
psu_out_fwd   = 12.5;    // Slide the AC socket (psu_ac_proud) clear of the rear lip (6 mm)
psu_out_left  = 5.0;     // Slide clear of the right lip (4 mm)
psu_guard_t   = 5.0;     // Allowance for a wire guard on the PSU's fan (left side)
assert(psu_out_up > psu_stop_h && psu_out_up < lid_seat_z - key_pad_t - floor_t - psu_pad_h - psu_h, "PSU must lift over its stops under the wall-top key pads");
assert(psu_y - psu_out_fwd + psu_d + psu_ac_proud < case_d - wall_t - wall_top_lip && psu_x - psu_out_left + psu_w < case_w - wall_t - wall_top_lip, "PSU must slide clear of the wall-top lips");
assert(floor_t + psu_pad_h + psu_h <= lid_seat_z - wall_top_lip_t - 1, "PSU must fit under the wall-top lips");

assert(floor_t + psu_pad_h + psu_h <= lid_seat_z - key_pad_t - 1, "PSU must fit under the wall-top key pads");

// --- Cooling Fans (2x 120mm Rear Exhaust) ---
fan_size         = 120.0;
fan_hole_spacing = 105.0;
case_vent_hole_d = 5.9;    // Chassis vents & fan grilles: 5.9 mm holes on the 7.5 mm hex lattice leave 1.6 mm webs (2 × 0.8 mm lines)
fan_thickness    = 25.0;
fan_bore_d       = 116.0;
rear_fan1_cx     = cage_x + cage_w / 2;  // Left rear fan, behind the HDD cage (83.4)
// Rear wall panel seams, placed to even out the three panels (157 / 139 / 136 mm) while keeping clear of the wall
// feet: between the fans, and between the right fan and the PSU cutout. They don't follow the base grid.
wall_rear_seam_xs = [157.0, 296.0];
rear_fan2_cx     = (wall_rear_seam_xs[0] + wall_rear_seam_xs[1]) / 2;  // Right rear fan, centred on its panel (226.5): frame x 166.5..286.5.
                                                                       // Its mounting and zip-tie holes straddle the lid beam's slot
fan_zip_off      = 14.0;   // Extra zip-tie holes: 14 mm beyond the top/bottom M4 rows (outside the 120 mm frame edge)

// --- Lid support beam (parts/lid_beam.scad): front to back under the lid's centre seam ---
beam_x        = grid_seam_xs[1];                     // 216: under the seam where the four centre lid tiles meet
beam_w        = 16.0;
beam_h        = 30.0;                                // Depth, except at the front end and over the rear fan
beam_z1       = lid_seat_z - lid_core_drop - 0.2;    // 167.6: top, 0.2 mm under the lid so the lid still sits on the walls
beam_arm_z1   = lid_seat_z - key_recess;             // 171.4: hook top in the wall and lip, just under the lid's rim
beam_ridge_z  = beam_z1 - 5.6;                       // 162: top of the lip's ridge, which the hooks rest on (5.6 = hook's thinnest section)
beam_tooth_t  = 4.2;                                 // Tooth thickness, in from the wall's outside face; leaves a 4.7 mm ridge
beam_tooth_h  = 6.0;                                 // How far the tooth hangs below the ridge top
beam_fillet   = 0.8;                                 // Filled inside corners of the hook
beam_gap      = 0.3;                                 // Clearance around the ridge and under the tooth. Confirmed with the beam_test.scad coupons (2026-12-30)
beam_floor_t  = 2.7;                                 // Lip material under the slot (down to Z = 153)
beam_pad_skin = 3.2;                                 // Lip material on each side of the slot
beam_tol      = 0.2;                                 // Slot clearance per side (X)
beam_end_z    = beam_z1 - 16.2;                      // 151.4: underside of the shallow ends, over the right rear fan and the front cables
beam_front_y  = 20.0;                                // The front end is that shallow too, back to here: a 14 mm cable bundle tied to the
                                                     // front wall's upper zip loops passes underneath
beam_step_y   = case_d - wall_t - 1 - fan_thickness - 1.4;             // 204.4: that shallow part starts here, ahead of the fan
assert(beam_end_z >= floor_t + inner_h / 2 + fan_size / 2 + 1.2, "beam must clear the top of the rear fan");
assert(beam_ridge_z - beam_tooth_h - beam_gap - beam_floor_t >= floor_t + inner_h / 2 + fan_size / 2 + 1.5, "beam socket must clear the top of the rear fan");
beam_pad_x0   = beam_x - beam_w / 2 - beam_tol - beam_pad_skin;   // 204.6 .. 227.4: thickened lip around a slot
beam_pad_x1   = beam_x + beam_w / 2 + beam_tol + beam_pad_skin;
for (s = [-1, 1]) let(hx = rear_fan2_cx + s * fan_hole_spacing / 2)
    assert(hx + 3 <= beam_pad_x0 || hx - 3 >= beam_pad_x1, "beam socket must clear the rear fan's zip-tie holes");
for (x = concat(wall_front_seam_xs, wall_rear_seam_xs))
    assert(x + key_pad_mid / 2 <= beam_pad_x0 || x - key_pad_mid / 2 >= beam_pad_x1, "beam sockets must clear the wall-top keys");

// Temperature sensor mount: two pairs of zip-tie slots through the beam, holding a USB sensor or probe on its right side.
// Each pair straddles the middle of the beam's depth, where the slots cost the least stiffness.
tsens_ys      = [155.0, 180.0];                      // Zip tie centres: rear half, in the air heading for the right rear fan
tsens_z       = beam_z1 - beam_h / 2;                // 152.6: sensor centre, 15 mm below the lid
tsens_gap     = 14.0;                                // Between the slots of a pair: the tallest sensor (Z) that fits
tsens_slot_w  = 6.0;                                 // Slot along Y, for ties up to 4.8 mm wide
tsens_slot_h  = 2.4;                                 // Slot along Z
tsens_l       = 60.0;                                // Space kept clear for the sensor: length (Y) ...
tsens_out     = 20.0;                                // ... and reach out from the beam (X)
assert(tsens_gap / 2 + tsens_slot_h <= beam_h / 2 - 5, "sensor slots must leave 5 mm of beam above and below");
assert(max(tsens_ys) + tsens_slot_w / 2 + 5 <= beam_step_y - (beam_h - 16.2), "sensor slots must stay in the beam's deep part");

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
ser_usb_cz    = 40.0;                                       // Receptacle centre (Z), mid-height of the ITX I/O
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
assert(ser_pcb_y0 + ser_pcb_l + 2 < psu_y - psu_gap_front - psu_stop_t, "serial mount must stay in front of the PSU front stop");
