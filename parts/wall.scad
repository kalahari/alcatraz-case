// =============================================================================
// Alcatraz grid walls — 12 outer-face-down panels
//
//   wall_front(0..3)  X bands [0,108) [108,216) [216,324) [324,432)
//   wall_rear (0..3)  same X bands, at Y = case_d
//   wall_left (0..1)  Y bands [0,117.5) [117.5,235), at X = 0
//   wall_right(0..1)  same Y bands, at X = case_w
//
// Plates run Z = floor_t .. lid_seat_z (full height; no lid_rail_d step).
// The base owns Z = 0 .. floor_t and the bottom chamfer. Preview is the
// seated frame in world coordinates; bottom males hang into the base.
//
// --- Mating contract (base perimeter females must match) ---
// Bottom males: dt_male_tab, axis="-z", length=floor_t (same as base pockets).
// Origin Z = floor_t, on the OUTER face, protrude inward:
//   front "+y" at Y=0, rear "-y" at Y=case_d,
//   left  "+x" at X=0, right "-x" at X=case_w.
// Centers: wall_foot_centers() along each panel edge.
//
// Corners: dt_female_post on the side-wall front/rear edges, dt_male_tab on
// the front/rear ends. Front axis="+y" (slides in from −Y). Rear axis="-y".
// Mid abutments: axis="-z", male on the +index panel, protrude toward the
// lower index. Section is the shared dt_* size; the pad is inside the case
// because the tail is wider than wall_t.
//
// Lid: outer-face grooves at wall_groove_z, segments from lid_seg_*.
// show = "frame" | "front0".."front3" | "rear0".."rear3" | "left0"|"left1"
//      | "right0"|"right1" | "front1print" | "front2print"
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

show = "frame";

// --- Shared wall span -------------------------------------------------------
wall_z0 = floor_t;
wall_z1 = lid_seat_z;
wall_h  = wall_z1 - wall_z0;

// Groove centreline matches lid_bead_cz on the seated lid.
wall_groove_z = lid_seat_z + lid_bead_cz;

// Inward dovetail centre, measured from the outer face. Leaves wall_seam_skin
// outside the expanded tip so the pocket does not break the outer skin.
wall_seam_skin = 1.6;
function wall_dt_center() = dt_tip / 2 + dt_tol + wall_seam_skin; // 10.65
function wall_pad_reach() = wall_dt_center() + dt_tip / 2 + dt_tol + wall_seam_skin; // 21.3

// How far a foot-tab centre stays off an outer corner (clears the other
// wall's inward feet) and off an in-plane seam (keeps the tab on this panel).
function wall_foot_end_inset()  = dt_depth + dt_tip / 2 + 1; // 20
function wall_foot_seam_inset() = dt_tip / 2 + 2;            // 11

function wall_x0(i) = i * grid_pitch_x;
function wall_x1(i) = (i + 1) * grid_pitch_x;
function wall_y0(r) = r * grid_pitch_y;
function wall_y1(r) = (r + 1) * grid_pitch_y;

// Centers from lo to hi at `pitch`, packed in the middle of the span.
function wall_foot_centers(lo, hi, pitch = dt_pitch) =
    (hi < lo + 4) ? [] :
    let(
        span = hi - lo,
        n = max(1, floor(span / pitch) + 1),
        n_use = ((n - 1) * pitch <= span) ? n : 1,
        used = (n_use - 1) * pitch,
        start = lo + (span - used) / 2
    )
    [for (k = [0 : n_use - 1]) start + k * (n_use == 1 ? 0 : pitch)];

// --- Corner posts -----------------------------------------------------------
// Back skin is past the 2 mm vertical chamfer, so the chamfer stays in solid
// skin and does not open the dovetail cavity (cavity starts at X = back).
corner_back = edge_chamfer + 0.4; // 2.4
corner_len  = 7.0;

// Front-left is shallow: the male's 1 mm heel (opposite the tip) must stay
// clear of the door lug at X = 9.9. Other corners use the full dt_depth.
corner_fl_depth = 5.8;
corner_fl_neck  = corner_fl_depth + dt_tol + corner_back; // 8.25
corner_neck     = dt_depth + dt_tol + corner_back;        // 12.45
corner_heel     = 1.0; // dovetail_2d parent bite opposite the tip

// Rear-right sits above the PSU. Only ~12 mm of Z is free there, so the
// section is smaller and the back skin is thick enough for the lid groove.
corner_rr_neck_w = 5.2;
corner_rr_tip    = 8.0;
corner_rr_depth  = 8.0;
corner_rr_skin   = 1.0;
corner_rr_back   = 3.4; // groove depth ~1.75 leaves a 1.6 mm web
corner_rr_xd     = corner_rr_depth + dt_tol + corner_rr_back;
corner_rr_yw     = corner_rr_tip + 2 * (dt_tol + corner_rr_skin);
psu_top_z        = floor_t + psu_pad_h + psu_h;
// Centred in the band above the PSU and below the wall top.
corner_rr_z      = (psu_top_z + lid_seat_z) / 2;
assert(corner_rr_z - corner_rr_yw / 2 > psu_top_z + 0.3, "rear-right post hits the PSU");
assert(corner_rr_z + corner_rr_yw / 2 < lid_seat_z - 0.3, "rear-right post exits the wall top");
assert(corner_fl_neck + corner_heel + 0.4 <= sled_open_x0 - door_lug_w,
       "front-left male heel must clear the door lug");

// Standard post width (matches dt_female_post with default skin).
corner_yw = dt_tip + 2 * (dt_tol + dt_post_skin); // 21.3
// Keep every standard post below the lid groove.
corner_z_hi = wall_groove_z - (lid_bead_tip / 2 + lid_bead_tol) - 1.0;
corner_z0 = wall_z0 + corner_yw / 2 + 2;
corner_z1 = corner_z_hi - corner_yw / 2;
corner_post_n = 5;
corner_post_zs = [for (k = [0 : corner_post_n - 1])
    corner_z0 + k * (corner_z1 - corner_z0) / (corner_post_n - 1)];

// --- Copied chassis feature placement (world frame) ------------------------
rear_fan1_cx = cage_x + cage_w / 2;
rear_fan_cz  = floor_t + inner_h / 2;
rear_fan2_cz = rear_fan_cz - rear_fan2_drop;

zip_ctr_z   = [72, 139];
zip_right_z = [17, 150];
zip_z_lo    = 7.5 / 2 + 1.5 + 5.8;
zip_z_hi    = 7.5 / 2 + 2.5;
function zip_gap_mid(zz) = ((zz[0] + zip_z_hi) + (zz[1] - zip_z_lo)) / 2;

pwr_btn_x = itx_x + itx_w - 18;
pwr_btn_z = zip_ctr_z[1] - zip_z_lo - pwr_btn_nut_clear - pwr_btn_nut_d / 2;

// Mid-seam tabs [z_top, length]. z_top is the wide mouth (axis="-z").
// Placed only in solid bands: door, I/O, vents, fans, button and zip anchors
// punch the seam, so a full-height tail cannot live there.
front_seam_tabs = [
    [[9.2, 5.0], [159.0, 4.5]],             // X = 108, in the door sill and above it
    [[73, 8], [142, 8], [156, 8]],          // X = 216, between I/O and vent, and above
    [[87, 6], [103, 7], [155, 8]]           // X = 324, clear of aperture, zip, LED, button
];
rear_seam_tabs = [
    [[14, 8], [26, 8], [150, 8], [158, 8]], // X = 108, outside fan 1's bore
    [[30, 8], [60, 8], [90, 8], [120, 8], [150, 8]], // X = 216, beside fan 2
    [[16, 8], [28, 8], [128, 8], [148, 8]]  // X = 324, outside fan 2's bore
];
// Left mid seam at Y = 117.5. Stays start near Z = 132, so tabs stay below.
side_left_seam_tabs = [[24, 8], [48, 8], [72, 8], [96, 8], [120, 8]];
// Right mid seam: the PSU body fills X≈341–427 up to Z≈154.6, so only a tab
// above the PSU has room. One short tab between the PSU top and the lid groove.
side_right_seam_tabs = [[psu_top_z + 6.5, 5]];
// Left mid-seam must clear the frozen cage left face (cage_x = 10.2). Default
// dt_tip pads reach 21.3 mm in; this compact section keeps the pad ≤ 8.5 mm.
side_left_tip   = 6.0;
side_left_neck  = 4.0;
side_left_depth = 5.0;
side_left_skin  = 1.2;
function side_left_dt_center() = side_left_tip / 2 + dt_tol + side_left_skin; // 4.25
function side_left_pad_reach() = side_left_dt_center() + side_left_tip / 2 + dt_tol + side_left_skin; // 8.5
assert(side_left_pad_reach() <= cage_x - 0.3, "left mid-seam pad must clear the cage");
assert(side_right_seam_tabs[0][0] - side_right_seam_tabs[0][1] > psu_top_z + 0.5,
       "right mid-seam tab must sit above the PSU");

// =============================================================================
// Plates, feet, corners, mid seams
// =============================================================================

module wall_plate_x(x0, x1) {
    translate([x0, 0, wall_z0])
        cube([x1 - x0, wall_t, wall_h]);
}

module wall_plate_rear(x0, x1) {
    translate([x0, case_d - wall_t, wall_z0])
        cube([x1 - x0, wall_t, wall_h]);
}

module wall_plate_left(y0, y1) {
    translate([0, y0, wall_z0])
        cube([wall_t, y1 - y0, wall_h]);
}

module wall_plate_right(y0, y1) {
    translate([case_w - wall_t, y0, wall_z0])
        cube([wall_t, y1 - y0, wall_h]);
}

// 45° chamfer on an outer vertical corner. up_y = true chamfers the rear edge.
module wall_corner_chamfer(side, rear) {
    c = edge_chamfer;
    translate([side == "right" ? case_w : 0, rear ? case_d : 0, wall_z0 - 0.2])
        mirror([side == "right" ? 1 : 0, rear ? 1 : 0, 0])
            linear_extrude(height = wall_h + 0.4)
                polygon([[0, 0], [c + 0.2, 0], [0, c + 0.2]]);
}

module wall_feet_along_x(centers, y, protrude) {
    // Neck on the outer face so the tab is on the bed when printed outer-face-down.
    // A short neck slab runs up into the plate; the tab below wall_z0 is the male.
    // length=floor_t matches base_dt_len so the tip seats on Z=0 with the base pocket.
    sgn = (protrude == "+y") ? 1 : -1;
    dy = sgn * (wall_t + 0.4);
    for (xc = centers) {
        translate([xc, y, wall_z0])
            dt_male_tab(length = floor_t, axis = "-z", protrude = protrude);
        translate([xc - dt_neck / 2, y + min(dy, 0), wall_z0 - 0.02])
            cube([dt_neck, abs(dy), 0.7]);
    }
}

module wall_feet_along_y(centers, x, protrude) {
    sgn = (protrude == "+x") ? 1 : -1;
    dx = sgn * (wall_t + 0.4);
    for (yc = centers) {
        translate([x, yc, wall_z0])
            dt_male_tab(length = floor_t, axis = "-z", protrude = protrude);
        translate([x + min(dx, 0), yc - dt_neck / 2, wall_z0 - 0.02])
            cube([abs(dx), dt_neck, 0.7]);
    }
}

// The dovetail parent bite is 1 mm opposite the tip. With the neck on the
// outer face that bite lands outside the case; cut it off.
module clip_outside_case() {
    translate([-40, -40, -40])
        cube([40, case_d + 80, case_h + 80]);
    translate([case_w, -40, -40])
        cube([40, case_d + 80, case_h + 80]);
    translate([-40, -40, -40])
        cube([case_w + 80, 40, case_h + 80]);
    translate([-40, case_d, -40])
        cube([case_w + 80, 40, case_h + 80]);
}

// Bounding box of one post, used to keep the arriving wall out of the post skin.
module corner_post_bbox(x0, x1, y0, y1, zc, yw) {
    translate([min(x0, x1), min(y0, y1), zc - yw / 2])
        cube([abs(x1 - x0), abs(y1 - y0), yw]);
}

module corner_posts_left(front) {
    depth = front ? corner_fl_depth : dt_depth;
    neck  = front ? corner_fl_neck  : corner_neck;
    axis  = front ? "+y" : "-y";
    y_mouth = front ? 0 : case_d;
    for (zc = corner_post_zs)
        translate([neck, y_mouth, zc])
            dt_female_post(length = corner_len, depth = depth, back = corner_back,
                           axis = axis, protrude = "-x");
}

module corner_posts_right_front() {
    for (zc = corner_post_zs)
        translate([case_w - corner_neck, 0, zc])
            dt_female_post(length = corner_len, back = corner_back,
                           axis = "+y", protrude = "+x");
}

// One compact post above the PSU. Same orientation as the other rear posts.
module corner_post_right_rear() {
    translate([case_w - corner_rr_xd, case_d, corner_rr_z])
        dt_female_post(length = corner_len,
                       neck = corner_rr_neck_w, tip = corner_rr_tip,
                       depth = corner_rr_depth, skin = corner_rr_skin,
                       back = corner_rr_back,
                       axis = "-y", protrude = "+x");
}

module corner_males_front_left() {
    for (zc = corner_post_zs)
        translate([corner_fl_neck, 0, zc])
            dt_male_tab(length = corner_len, depth = corner_fl_depth,
                        axis = "+y", protrude = "-x");
}

module corner_males_front_right() {
    for (zc = corner_post_zs)
        translate([case_w - corner_neck, 0, zc])
            dt_male_tab(length = corner_len, axis = "+y", protrude = "+x");
}

module corner_males_rear_left() {
    for (zc = corner_post_zs)
        translate([corner_neck, case_d, zc])
            dt_male_tab(length = corner_len, axis = "-y", protrude = "-x");
}

module corner_males_rear_right() {
    translate([case_w - corner_rr_xd, case_d, corner_rr_z])
        dt_male_tab(length = corner_len,
                    neck = corner_rr_neck_w, tip = corner_rr_tip,
                    depth = corner_rr_depth,
                    axis = "-y", protrude = "+x");
}

// Remove the front/rear plate where a post's skin occupies the corner.
module corner_clear_front_left() {
    for (zc = corner_post_zs)
        corner_post_bbox(wall_t, corner_fl_neck, 0, corner_len, zc, corner_yw + 0.2);
}

module corner_clear_front_right() {
    for (zc = corner_post_zs)
        corner_post_bbox(case_w - corner_neck, case_w - wall_t, 0, corner_len, zc, corner_yw + 0.2);
}

module corner_clear_rear_left() {
    for (zc = corner_post_zs)
        corner_post_bbox(wall_t, corner_neck, case_d - corner_len, case_d, zc, corner_yw + 0.2);
}

module corner_clear_rear_right() {
    corner_post_bbox(case_w - corner_rr_xd, case_w - wall_t,
                     case_d - corner_len, case_d, corner_rr_z, corner_rr_yw + 0.2);
}

// Inward pad + keystoned tail. `male` is the +index side of the seam.
// seam_axis "x": seam plane is constant X (front/rear splits). Center is Y or,
// for a rear wall, the center is measured inward from Y = case_d.
// seam_axis "y": side-wall split, center measured inward from the outer face.
// Optional neck/tip/depth/skin override the default dt_* section (left mid-seam).
module wall_mid_joint(seam, z_top, length, male, seam_axis, inward,
                      neck = dt_neck, tip = dt_tip, depth = dt_depth,
                      skin = wall_seam_skin) {
    reach = depth + dt_tol + skin;
    ctr   = tip / 2 + dt_tol + skin;
    pad_r = ctr + tip / 2 + dt_tol + skin;
    // Local frame: +X toward the male parent (+index), +Y inward, +Z up.
    // Pads stop on their own side of the seam so the two panels do not occupy
    // the same solid. The tail itself crosses; the pocket is dt_tol larger.
    module pad_block(x0, x1) {
        translate([x0, 0, z_top - length - dt_end_clear - 0.3])
            cube([x1 - x0,
                  pad_r,
                  length + dt_end_clear + 0.4 + 0.6]);
    }
    module joint_local() {
        if (male) {
            translate([0, ctr, z_top])
                dt_male_tab(length = length, neck = neck, tip = tip, depth = depth,
                            axis = "-z", protrude = "-x");
            // Rear bosses stay short of the fan frames (outer edge at X = 220 / holes near 332).
            boss = (inward == "rear") ? 3.5 : min(6.0, pad_r);
            pad_block(-0.02, boss);
        } else {
            difference() {
                pad_block(-reach, 0);
                translate([0, ctr, z_top])
                    dt_female_pocket(length = length, neck = neck, tip = tip, depth = depth,
                                     axis = "-z", protrude = "-x");
            }
        }
    }
    // Proper rotations (det +1). Rear mirrors Y; side walls swap X/Y.
    if (seam_axis == "x" && inward == "front")
        translate([seam, 0, 0]) joint_local();
    else if (seam_axis == "x" && inward == "rear")
        translate([seam, case_d, 0])
            multmatrix([[1, 0, 0, 0], [0, -1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
                joint_local();
    else if (seam_axis == "y" && inward == "left")
        // local +X → world +Y, local +Y → world +X
        translate([0, seam, 0])
            multmatrix([[0, 1, 0, 0], [1, 0, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
                joint_local();
    else if (seam_axis == "y" && inward == "right")
        // local +X → world +Y, local +Y → world −X
        translate([case_w, seam, 0])
            multmatrix([[0, -1, 0, 0], [1, 0, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
                joint_local();
}

module front_mid_joints(i) {
    if (i > 0)
        for (t = front_seam_tabs[i - 1])
            wall_mid_joint(wall_x0(i), t[0], t[1], true, "x", "front");
    if (i < 3)
        for (t = front_seam_tabs[i])
            wall_mid_joint(wall_x1(i), t[0], t[1], false, "x", "front");
}

module rear_mid_joints(i) {
    if (i > 0)
        for (t = rear_seam_tabs[i - 1])
            wall_mid_joint(wall_x0(i), t[0], t[1], true, "x", "rear");
    if (i < 3)
        for (t = rear_seam_tabs[i])
            wall_mid_joint(wall_x1(i), t[0], t[1], false, "x", "rear");
}

module side_mid_joint(male, inward) {
    tabs = (inward == "left") ? side_left_seam_tabs : side_right_seam_tabs;
    for (t = tabs) {
        if (inward == "left")
            wall_mid_joint(grid_pitch_y, t[0], t[1], male, "y", inward,
                           neck = side_left_neck, tip = side_left_tip,
                           depth = side_left_depth, skin = side_left_skin);
        else
            wall_mid_joint(grid_pitch_y, t[0], t[1], male, "y", inward);
    }
}

// =============================================================================
// Lid grooves
// =============================================================================

// Side-wall groove. Left: mirror so the cutter enters +X. Right: origin at X = case_w.
module side_groove(y0, y1, side) {
    if (side == "left")
        mirror([1, 0, 0])
            lid_groove_segment(y0, y1, z = wall_groove_z);
    else
        translate([case_w, 0, 0])
            lid_groove_segment(y0, y1, z = wall_groove_z);
}

module side_grooves(y0, y1, side) {
    // Three interior locks + the rear lock. Windows match lid_lock_spans():
    // [8,38], [72,102], [136,166], and [case_d - lid_bead_seg, case_d] = [205,235].
    for (k = [0 : lid_seg_count - 1]) {
        g0 = lid_seg_start + k * (2 * lid_seg_slide);
        g1 = g0 + lid_bead_seg;
        c0 = max(g0, y0);
        c1 = min(g1, y1);
        if (c1 - c0 > 2)
            side_groove(c0, c1, side);
    }
    c0 = max(case_d - lid_bead_seg, y0);
    c1 = min(case_d, y1);
    if (c1 - c0 > 2)
        side_groove(c0, c1, side);
}

// Front outer face: channel along X. Profile +x (skirt) maps to world −Y.
module front_groove(x0, x1) {
    multmatrix([[0, 0, 1, x0],
                [-1, 0, 0, 0],
                [0, 1, 0, wall_groove_z],
                [0, 0, 0, 1]])
        linear_extrude(height = x1 - x0)
            lid_groove_xz();
}

// Rear outer face: profile +x (skirt) maps to world +Y, past Y = case_d.
module rear_groove(x0, x1) {
    multmatrix([[0, 0, 1, x0],
                [1, 0, 0, case_d],
                [0, 1, 0, wall_groove_z],
                [0, 0, 0, 1]])
        linear_extrude(height = x1 - x0)
            lid_groove_xz();
}

module front_grooves(x0, x1) {
    for (k = [0 : 6]) {
        g0 = lid_seg_start + k * (2 * lid_seg_slide);
        g1 = g0 + lid_bead_seg;
        if (g1 <= case_w - 4) {
            c0 = max(g0, x0);
            c1 = min(g1, x1);
            if (c1 - c0 > 2)
                front_groove(c0, c1);
        }
    }
}

module rear_grooves(x0, x1) {
    // Stop short of the rear-right compact post so the groove does not stack
    // on that tail. Other X segments use the same pitch as the front.
    x_stop = case_w - corner_rr_xd - 1;
    for (k = [0 : 6]) {
        g0 = lid_seg_start + k * (2 * lid_seg_slide);
        g1 = g0 + lid_bead_seg;
        if (g1 <= case_w - 4) {
            c0 = max(g0, x0);
            c1 = min(g1, x1, x_stop);
            if (c1 - c0 > 2)
                rear_groove(c0, c1);
        }
    }
}

// =============================================================================
// Front / rear features ported from parts/chassis.scad
// =============================================================================

module front_zip_tie_anchor(xc, zc) {
    w   = 10.0;
    d   = 5.8;
    gap = 3.2;
    h   = 7.5;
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
        translate([xc - w / 2 - 1, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = w + 2)
                    polygon([
                        [wall_t,           zc - h / 2],
                        [wall_t + gap,     zc - h / 2],
                        [wall_t + gap,     zc + h / 2 - gap / 2],
                        [wall_t + gap / 2, zc + h / 2],
                        [wall_t,           zc + h / 2 - gap / 2]
                    ]);
    }
}

module wall_top_lip_front(x0, x1) {
    translate([x0, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(height = x1 - x0)
                polygon([
                    [wall_t - 0.5,          lid_seat_z],
                    [wall_t + wall_top_lip, lid_seat_z],
                    [wall_t,                lid_seat_z - wall_top_lip],
                    [wall_t - 0.5,          lid_seat_z - wall_top_lip]
                ]);
}

module wall_top_lip_rear(x0, x1) {
    translate([x0, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(height = x1 - x0)
                polygon([
                    [case_d - wall_t + 0.5,          lid_seat_z],
                    [case_d - wall_t - wall_top_lip, lid_seat_z],
                    [case_d - wall_t,                lid_seat_z - wall_top_lip],
                    [case_d - wall_t + 0.5,          lid_seat_z - wall_top_lip]
                ]);
}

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

module door_lugs() {
    for (lz = door_seg_local)
        for (lx = [sled_open_x0 - door_lug_w, sled_open_x1])
            translate([lx, wall_t - 0.2, door_z0 + lz])
                cube([door_lug_w, door_lug_y1 - (wall_t - 0.2), door_seg_len]);
}

module front_zip_anchors() {
    // Centre-rail gussets are gone with the old lid lock, so both rows are cut
    // at 180 and 252 again. The button column keeps its real X (pwr_btn_x).
    for (zx = [180, 252, pwr_btn_x], zz = zip_ctr_z)
        front_zip_tie_anchor(zx, zz);
    for (zx = [366, 398], zz = zip_right_z)
        front_zip_tie_anchor(zx, zz);
}

function overlaps(a0, a1, b0, b1) = (a1 > b0) && (a0 < b1);

module front_cuts(i) {
    x0 = wall_x0(i);
    x1 = wall_x1(i);
    notch_w = door_lug_w + door_stem_t + door_tol;
    if (overlaps(sled_open_x0 - door_lug_w, sled_open_x1 + door_lug_w, x0, x1)) {
        for (lz = door_seg_local)
            for (nx = [sled_open_x0 - door_lug_w, sled_open_x1 - door_stem_t - door_tol])
                if (overlaps(nx, nx + notch_w, x0, x1))
                    translate([nx, -1, door_z0 + lz + door_entry_lift])
                        cube([notch_w, wall_t + 2, door_seg_len]);
        translate([sled_open_x0, -1, sled_open_z0])
            cube([sled_open_x1 - sled_open_x0, wall_t + 4, sled_open_z1 - sled_open_z0]);
    }
    ap0 = itx_x + io_cutout_x_offset;
    if (overlaps(ap0 - io_in_margin, ap0 + io_cutout_w + io_in_margin, x0, x1)) {
        translate([ap0, -1, io_cut_z0])
            cube([io_cutout_w, wall_t + 4, io_cutout_h]);
        io_recess_yz(io_out_margin, -1, io_panel_y0, deep_side = io_panel_y0);
        io_recess_yz(io_in_margin, io_panel_y1, wall_t + 1, deep_side = io_panel_y1);
    }
    front_vent_x0 = itx_x + 7.0;
    front_vent_x1 = itx_x + itx_w / 2 + 30.0;
    if (overlaps(front_vent_x0, front_vent_x1, x0, x1)) {
        front_vent_xc = (front_vent_x0 + front_vent_x1) / 2;
        translate([front_vent_xc, wall_t + 2, zip_gap_mid(zip_ctr_z)])
            rotate([90, 0, 0])
                hex_vents(front_vent_x1 - front_vent_x0, 46, wall_t + 4,
                          hole_d = case_vent_hole_d);
    }
    if (overlaps(pwr_btn_x - pwr_btn_d / 2, pwr_btn_x + pwr_btn_d / 2, x0, x1)) {
        translate([pwr_btn_x, wall_t / 2, pwr_btn_z])
            rotate([90, 0, 0])
                cylinder(h = wall_t + 4, d = pwr_btn_d, center = true);
        translate([pwr_btn_x, wall_t / 2, pwr_btn_z - pwr_led_dz])
            rotate([90, 0, 0])
                cylinder(h = wall_t + 4, d = 3.2, center = true);
    }
    if (overlaps(ser_usb_cx - ser_port_w / 2, ser_usb_cx + ser_port_w / 2, x0, x1))
        translate([ser_usb_cx, (wall_t - 1) / 2, ser_usb_cz])
            rotate([90, 0, 0])
                rbox(ser_port_w, ser_port_h, wall_t + 1.01, r = ser_port_r, center = true);
    fr_xc = psu_x + psu_w / 2;
    if (overlaps(fr_xc - 34, fr_xc + 34, x0, x1))
        translate([fr_xc, wall_t + 2, zip_gap_mid(zip_right_z)])
            rotate([90, 0, 0])
                hex_vents(68, 110, wall_t + 4, hole_d = case_vent_hole_d);
}

module rear_cuts(i) {
    x0 = wall_x0(i);
    x1 = wall_x1(i);
    if (overlaps(rear_fan1_cx - fan_size / 2, rear_fan1_cx + fan_size / 2, x0, x1))
        translate([rear_fan1_cx, case_d - wall_t / 2, rear_fan_cz])
            rotate([90, 0, 0])
                fan_cutout(depth = wall_t + 4, hole_d = case_vent_hole_d);
    if (overlaps(rear_fan2_cx - fan_size / 2, rear_fan2_cx + fan_size / 2, x0, x1))
        translate([rear_fan2_cx, case_d - wall_t / 2, rear_fan2_cz])
            rotate([90, 0, 0])
                fan_cutout(depth = wall_t + 4, hole_d = case_vent_hole_d);
    if (overlaps(psu_x, psu_x + psu_w, x0, x1))
        translate([psu_x + psu_w / 2, case_d - wall_t / 2, floor_t + psu_pad_h + psu_h / 2])
            rotate([0, 180, 0])
            rotate([90, 90, 0])
                atx_psu_cutout(depth = wall_t + 4);
}

// Print-only fins under the I/O skin. The aperture crosses X = 216, so each
// panel braces its own span; a fin whose centre is on the seam goes to front_2.
module io_flap_braces(panel) {
    ap0 = itx_x + io_cutout_x_offset;
    ap1 = ap0 + io_cutout_w;
    seam = 2 * grid_pitch_x; // 216
    z_top = io_cut_z0 + io_cutout_h;
    z_nose = z_top - (io_brace_y0 - io_brace_tie_y);
    // [anchored edge, free end, sign] — sign +1 means the fin grows toward +X
    spans = [[ap0, seam, 1], [ap1, seam, -1]];
    for (sp = spans) {
        a = sp[0];
        e = sp[1];
        s = sp[2];
        n = ceil(abs(e - a) / io_brace_span);
        for (k = [0 : n - 1]) {
            xe = e + (a - e) * k / n;
            x0 = s > 0 ? xe - io_brace_t : xe;
            xc = x0 + io_brace_t / 2;
            on_panel = (panel == 2 && xc >= seam - 0.2 && xc < wall_x1(2))
                    || (panel == 1 && xc >= wall_x0(1) && xc < seam - 0.2);
            if (on_panel) {
                yb = io_brace_y1_base;
                translate([x0, 0, 0])
                    rotate([90, 0, 90])
                        linear_extrude(height = io_brace_t)
                            polygon([
                                [io_brace_y0,     wall_z0],
                                [yb,              wall_z0],
                                [io_brace_y1,     z_top],
                                [io_brace_tie_y,  z_top],
                                [io_brace_y0,     z_nose]
                            ]);
            }
        }
    }
}

// =============================================================================
// Left-wall cage stays, anti-tilt rib, vertical ribs, corner cubes
// =============================================================================

module cage_stay_xz(stay_w) {
    polygon([
        [-0.5,   cage_stay_z0],
        [0,      cage_stay_z0],
        [stay_w, cage_stay_z0 + stay_w],
        [stay_w, cage_stay_z1 + 0.5],
        [-0.5,   cage_stay_z1 + 0.5]
    ]);
}

module cage_stays_and_tilt() {
    stay_w = cage_stay_x1 - wall_t;
    stay_front_y = cage_y - cage_stay_gap - cage_stay_t;
    stay_rear_y  = cage_y + cage_d + cage_stay_gap;
    for (g = [[stay_front_y, -1], [stay_rear_y + cage_stay_t, 1]]) {
        gy = g[0];
        s  = g[1];
        y_far  = gy + s * stay_w;
        y_back = gy - s * cage_stay_t;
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
    tilt_w  = cage_x - cage_stay_gap - wall_t;
    tilt_z1 = floor_t + cage_base_z + cage_h;
    tilt_z0 = tilt_z1 - cage_wall;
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
}

module left_wall_ribs(y0, y1) {
    // Pull the Y=118 rib back from the mid-seam so it cannot refill the
    // compact left mid-seam pocket (centred near X=4.25, depth 5).
    seam_clear = side_left_depth + 0.5;
    for (ry = [55, 118, 180]) {
        ry0 = ry - 1.6;
        ry1 = ry + 1.6;
        c0 = max(ry0, y0,
                 (y0 >= grid_pitch_y - 0.01) ? grid_pitch_y + seam_clear : -1e9);
        c1 = min(ry1, y1,
                 (y1 <= grid_pitch_y + 0.01) ? grid_pitch_y - seam_clear : 1e9);
        if (c1 > c0)
            translate([wall_t, c0, wall_z0])
                cube([side_rib_d, c1 - c0, inner_h - 14]);
    }
}

// FL / FR on row 0, RL on row 1. Rear-right is omitted (PSU fills it).
// Sit the cube behind the corner_len mouth so it cannot refill the post slot.
module corner_cube(side, rear) {
    cx = side == "left" ? wall_t : case_w - wall_t - 6;
    cy = rear ? case_d - corner_len - 6 : corner_len;
    translate([cx, cy, wall_z0])
        cube([6, 6, inner_h - 12]);
}

module clip_y(y0, y1) {
    intersection() {
        children();
        translate([-5, y0, -5])
            cube([case_w + 10, y1 - y0, case_h + 10]);
    }
}

// =============================================================================
// Panels
// =============================================================================

function front_foot_centers(i) = wall_front_foot_xs[i];
function rear_foot_centers(i) = wall_front_foot_xs[i];
function side_foot_centers(r) = wall_side_foot_ys[r];

module wall_front(i) {
    x0 = wall_x0(i);
    x1 = wall_x1(i);
    // Plate meets the side skins at X = wall_t. Posts own the thickened corner.
    px0 = max(x0, wall_t);
    px1 = min(x1, case_w - wall_t);
    difference() {
        union() {
            difference() {
                wall_plate_x(px0, px1);
                if (i == 0) corner_clear_front_left();
                if (i == 3) corner_clear_front_right();
            }
            wall_top_lip_front(px0, px1);
            if (i == 0) corner_males_front_left();
            if (i == 3) corner_males_front_right();
            front_mid_joints(i);
            wall_feet_along_x(front_foot_centers(i), 0, "+y");
            // Lugs and zip anchors are filtered by the plate span after union
            // via intersection, so a feature centred on this panel cannot leak.
            intersection() {
                union() {
                    door_lugs();
                    front_zip_anchors();
                }
                translate([x0, -1, -1])
                    cube([x1 - x0, 40, case_h]);
            }
        }
        front_cuts(i);
        // No front/rear lid beads (slide is along Y); leave those faces solid.
        clip_outside_case();
    }
}

module wall_rear(i) {
    x0 = wall_x0(i);
    x1 = wall_x1(i);
    px0 = max(x0, wall_t);
    px1 = min(x1, case_w - wall_t);
    difference() {
        union() {
            difference() {
                wall_plate_rear(px0, px1);
                if (i == 0) corner_clear_rear_left();
                if (i == 3) corner_clear_rear_right();
            }
            wall_top_lip_rear(px0, px1);
            if (i == 0) corner_males_rear_left();
            if (i == 3) corner_males_rear_right();
            rear_mid_joints(i);
            wall_feet_along_x(rear_foot_centers(i), case_d, "-y");
        }
        rear_cuts(i);
        clip_outside_case();
    }
}

module wall_left(r) {
    y0 = wall_y0(r);
    y1 = wall_y1(r);
    difference() {
        union() {
            wall_plate_left(y0, y1);
            if (r == 0) corner_posts_left(true);
            if (r == 1) corner_posts_left(false);
            if (r == 1) side_mid_joint(true, "left");
            if (r == 0) side_mid_joint(false, "left");
            wall_feet_along_y(side_foot_centers(r), 0, "+x");
            clip_y(y0, y1) cage_stays_and_tilt();
            left_wall_ribs(y0, y1);
            if (r == 0) corner_cube("left", false);
            if (r == 1) corner_cube("left", true);
        }
        if (r == 0) wall_corner_chamfer("left", false);
        if (r == 1) wall_corner_chamfer("left", true);
        side_grooves(y0, y1, "left");
        clip_outside_case();
    }
}

module wall_right(r) {
    y0 = wall_y0(r);
    y1 = wall_y1(r);
    difference() {
        union() {
            wall_plate_right(y0, y1);
            if (r == 0) corner_posts_right_front();
            if (r == 1) corner_post_right_rear();
            if (r == 1) side_mid_joint(true, "right");
            if (r == 0) side_mid_joint(false, "right");
            wall_feet_along_y(side_foot_centers(r), case_w, "-x");
            if (r == 0) corner_cube("right", false);
        }
        if (r == 0) wall_corner_chamfer("right", false);
        if (r == 1) wall_corner_chamfer("right", true);
        side_grooves(y0, y1, "right");
        clip_outside_case();
    }
}

// Print helpers: panel plus the breakaway I/O fins that stand on it.
module wall_front_1_print() {
    wall_front(1);
    io_flap_braces(1);
}
module wall_front_2_print() {
    wall_front(2);
    io_flap_braces(2);
}

module wall_frame() {
    for (i = [0 : 3]) {
        color(["#5f7f90", "#7494a6", "#89a9bb", "#9ebed0"][i]) wall_front(i);
        color(["#6a6248", "#7c7356", "#8e8464", "#a09572"][i]) wall_rear(i);
    }
    for (r = [0 : 1]) {
        color(["#4d6b4d", "#6a8a6a"][r]) wall_left(r);
        color(["#6b4d4d", "#8a6a6a"][r]) wall_right(r);
    }
}

echo(str("feet front0 ", front_foot_centers(0)));
echo(str("feet front1 ", front_foot_centers(1)));
echo(str("feet front2 ", front_foot_centers(2)));
echo(str("feet front3 ", front_foot_centers(3)));
echo(str("feet side0 ", side_foot_centers(0)));
echo(str("feet side1 ", side_foot_centers(1)));
echo(str("corner zs ", corner_post_zs));
echo(str("corner fl neck ", corner_fl_neck, " full neck ", corner_neck,
         " rr z ", corner_rr_z, " rr xd ", corner_rr_xd));

if (show == "frame") wall_frame();
else if (show == "front0") wall_front(0);
else if (show == "front1") wall_front(1);
else if (show == "front2") wall_front(2);
else if (show == "front3") wall_front(3);
else if (show == "rear0") wall_rear(0);
else if (show == "rear1") wall_rear(1);
else if (show == "rear2") wall_rear(2);
else if (show == "rear3") wall_rear(3);
else if (show == "left0") wall_left(0);
else if (show == "left1") wall_left(1);
else if (show == "right0") wall_right(0);
else if (show == "right1") wall_right(1);
else if (show == "front1print") wall_front_1_print();
else if (show == "front2print") wall_front_2_print();
