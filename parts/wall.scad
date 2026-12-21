// =============================================================================
// Alcatraz grid walls — 12 outer-face-down panels
//
//   wall_front(0..3)  X bands [0,108) [108,216) [216,324) [324,432)
//   wall_rear (0..3)  same X bands, at Y = case_d
//   wall_left (0..1)  Y bands [0,117.5) [117.5,235), at X = 0; plate stops at the front/rear inner faces
//   wall_right(0..1)  same Y bands, at X = case_w; plate stops at the front/rear inner faces
//
// Plates run Z = floor_t .. lid_seat_z (full height; no lid_rail_d step).
// The base owns Z = 0 .. floor_t and the bottom chamfer. Preview is the
// seated frame in world coordinates; bottom males hang into the base.
//
// --- Mating contract (see SEAM_CONTRACT.md / MODULE_API.md) ---
//
// Mid-seams: engage along the WALL NORMAL. Front/rear axis="+y"/"-y" from
// the outer face through wall_t; left/right axis="+x"/"-x". protrude across
// the seam (±X front/rear, ±Y sides) with depth = wall_mid_depth (≤ wall_t
// minus skins). Male on higher-index panel. Z bands: front_seam_tabs /
// rear_seam_tabs / side_*_seam_tabs. No inward pads. Both side mid-seams
// stay in the plate and can run the full wall height.
//
// Corners: side walls carry male tabs; front/rear walls carry matching
// sockets. Males extend ±Y through the front/rear thickness (depth = wall_t)
// from the side-panel end. Insertion is toward the case centre: left
// axis="+x", right axis="-x". length = wall_t so the tab fills the side-wall
// thickness. Side plates stop at the front/rear inner faces; front/rear own
// the corner square. Vertical outside corners stay square.
//
// Bottom males: dt_male_tab, axis="-z", length=floor_t, depth=wall_foot_depth
// (≤ wall_t). Neck on OUTER face; tip at/near the inner face. Centers:
// wall_front_foot_xs / wall_side_foot_ys. Base females must match depth.
//
// Lid: side-wall outer faces stay solid; the bead/groove lock is reset.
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

function wall_x0(i) = i * grid_pitch_x;
function wall_x1(i) = (i + 1) * grid_pitch_x;
function wall_y0(r) = r * grid_pitch_y;
function wall_y1(r) = (r + 1) * grid_pitch_y;

// --- Mid-seam section (through wall thickness; bite across the seam) --------
// Insertion axis = wall normal, length = wall_t. protrude across the seam.
// Depth stays ≤ wall_t minus ~0.8 mm skins on each face of a printable web.
wall_mid_skin  = 0.8;
wall_mid_depth = wall_t - 2 * wall_mid_skin; // 1.6
wall_mid_len   = wall_t;                     // through-thickness engagement
assert(wall_mid_depth > 0.6, "mid-seam depth too shallow to print");

// --- Corner joints: side males into front/rear sockets, press toward centre --
corner_tab_tip  = dt_tip;
corner_tab_neck = dt_neck;
corner_tab_len  = wall_t;   // fills the side-wall thickness along the press
corner_tab_depth = wall_t;  // reaches through the front/rear plate
function wall_span_centers(lo, hi, pitch = dt_pitch) =
    (hi < lo + 4) ? [] :
    let(
        span = hi - lo,
        n = max(1, floor(span / pitch) + 1),
        n_use = ((n - 1) * pitch <= span) ? n : 1,
        used = (n_use - 1) * pitch,
        start = lo + (span - used) / 2
    )
    [for (k = [0 : n_use - 1]) start + k * (n_use == 1 ? 0 : pitch)];
corner_tab_z_lo = wall_z0 + corner_tab_tip / 2 + 1.0;
corner_tab_z_hi = wall_z1 - corner_tab_tip / 2 - 1.0;
corner_tab_zs   = wall_span_centers(corner_tab_z_lo, corner_tab_z_hi, dt_pitch);
assert(len(corner_tab_zs) >= 3, "need enough corner dovetails for strength");
assert(min(corner_tab_zs) - corner_tab_tip / 2 >= wall_z0 + 0.5,
       "bottom corner tab breaks the wall foot");
assert(max(corner_tab_zs) + corner_tab_tip / 2 <= wall_z1 - 0.5,
       "top corner tab breaks the wall top");
assert(wall_t <= sled_open_x0 - door_lug_w,
       "front-left corner sockets must clear the door lug");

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

// Mid-seam tabs [z_top, tip]. tip = dovetail width along Z; z_top is the
// upper edge of that band (legacy packing from the old axis="-z" layout).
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
// Side mid seams at Y = 117.5. Through-thickness joints stay in the plate.
// Left stays sit at the cage ends, not on this seam; the anti-tilt rib is on
// the inner face, so the left pockets stop at wall_t.
side_left_seam_tabs  = [[24, 8], [48, 8], [72, 8], [96, 8], [120, 8], [144, 8], [164, 8]];
side_right_seam_tabs = [[24, 8], [48, 8], [72, 8], [96, 8], [120, 8], [144, 8], [164, 8]];
assert(side_left_seam_tabs[0][0] - side_left_seam_tabs[0][1] >= wall_z0 + 0.5,
       "bottom left mid-seam tab breaks the wall foot");
assert(side_left_seam_tabs[len(side_left_seam_tabs) - 1][0] <= wall_z1 - 0.5,
       "top left mid-seam tab breaks the wall top");
assert(side_right_seam_tabs[0][0] - side_right_seam_tabs[0][1] >= wall_z0 + 0.5,
       "bottom right mid-seam tab breaks the wall foot");
assert(side_right_seam_tabs[len(side_right_seam_tabs) - 1][0] <= wall_z1 - 0.5,
       "top right mid-seam tab breaks the wall top");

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

// Side plates stop at the front/rear inner faces; corner males fill the rest.
module wall_plate_left(y0, y1) {
    ya = max(y0, wall_t);
    yb = min(y1, case_d - wall_t);
    translate([0, ya, wall_z0])
        cube([wall_t, yb - ya, wall_h]);
}

module wall_plate_right(y0, y1) {
    ya = max(y0, wall_t);
    yb = min(y1, case_d - wall_t);
    translate([case_w - wall_t, ya, wall_z0])
        cube([wall_t, yb - ya, wall_h]);
}

// Neck on the front/rear inner face; tip reaches the outer face. Press ±X.
function corner_origin_x(side) = (side == "left") ? 0 : case_w;
function corner_neck_y(rear) = rear ? case_d - wall_t : wall_t;
function corner_axis(side) = (side == "left") ? "+x" : "-x";
function corner_protrude(rear) = rear ? "+y" : "-y";

module corner_male_tab(side, rear, zc) {
    translate([corner_origin_x(side), corner_neck_y(rear), zc])
        dt_male_tab(length = corner_tab_len, neck = corner_tab_neck,
                    tip = corner_tab_tip, depth = corner_tab_depth,
                    axis = corner_axis(side), protrude = corner_protrude(rear));
}

module corner_female_pocket(side, rear, zc) {
    translate([corner_origin_x(side), corner_neck_y(rear), zc])
        dt_female_pocket(length = corner_tab_len, neck = corner_tab_neck,
                         tip = corner_tab_tip, depth = corner_tab_depth,
                         axis = corner_axis(side), protrude = corner_protrude(rear),
                         through = 0.4, end_clear = 0);
}

module corner_males(side, rear) {
    for (zc = corner_tab_zs)
        corner_male_tab(side, rear, zc);
}

module corner_females(side, rear) {
    for (zc = corner_tab_zs)
        corner_female_pocket(side, rear, zc);
}

module wall_feet_along_x(centers, y, protrude) {
    // Neck on the outer face so the tab is on the bed when printed outer-face-down.
    // Depth = wall_foot_depth ≤ wall_t: tip stops at/near the inner face.
    // length=floor_t matches base_dt_len so the tip seats on Z=0 with the base pocket.
    sgn = (protrude == "+y") ? 1 : -1;
    dy = sgn * wall_foot_depth;
    for (xc = centers) {
        translate([xc, y, wall_z0])
            dt_male_tab(length = floor_t, depth = wall_foot_depth,
                        axis = "-z", protrude = protrude);
        translate([xc - dt_neck / 2, y + min(dy, 0), wall_z0 - 0.02])
            cube([dt_neck, abs(dy), 0.7]);
    }
}

module wall_feet_along_y(centers, x, protrude) {
    sgn = (protrude == "+x") ? 1 : -1;
    dx = sgn * wall_foot_depth;
    for (yc = centers) {
        translate([x, yc, wall_z0])
            dt_male_tab(length = floor_t, depth = wall_foot_depth,
                        axis = "-z", protrude = protrude);
        // Keep the root pad at the floor plane. A taller pad on the left
        // inner face hits the cage-pocket gusset that reaches the wall.
        translate([x + min(dx, 0), yc - dt_neck / 2, wall_z0 - 0.02])
            cube([abs(dx), dt_neck, 0.04]);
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

// Through-thickness mid-seam keystone. `male` = higher-index panel.
// seam_axis "x": front/rear split at constant X. "y": side split at constant Y.
// Tab list entry [z_top, tip]: tip = Z-width of the dovetail; neck scales with tip.
module wall_mid_joint(seam, z_top, tip, male, seam_axis, inward, end_clear = dt_end_clear) {
    neck = tip * (dt_neck / dt_tip);
    depth = wall_mid_depth;
    zc = z_top - tip / 2;
    // Local: origin on seam at outer face; +X toward lower index; +Y = insertion
    // into the wall (wall normal from outer face); Z up. Male parent is −X.
    module joint_local() {
        if (male)
            translate([0, 0, zc])
                dt_male_tab(length = wall_mid_len, neck = neck, tip = tip,
                            depth = depth, axis = "+y", protrude = "-x");
        else
            translate([0, 0, zc])
                dt_female_pocket(length = wall_mid_len, neck = neck, tip = tip,
                                 depth = depth, axis = "+y", protrude = "-x",
                                 end_clear = end_clear);
    }
    if (seam_axis == "x" && inward == "front")
        translate([seam, 0, 0]) joint_local();
    else if (seam_axis == "x" && inward == "rear")
        // Outer face at Y=case_d; insertion −Y in world = local +Y after Y flip.
        translate([seam, case_d, 0])
            multmatrix([[1, 0, 0, 0], [0, -1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
                joint_local();
    else if (seam_axis == "y" && inward == "left")
        // local +X → world +Y, local +Y → world +X (insertion from X=0).
        translate([0, seam, 0])
            multmatrix([[0, 1, 0, 0], [1, 0, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
                joint_local();
    else if (seam_axis == "y" && inward == "right")
        // local +X → world +Y, local +Y → world −X (insertion from X=case_w).
        translate([case_w, seam, 0])
            multmatrix([[0, -1, 0, 0], [1, 0, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
                joint_local();
}

module front_mid_males(i) {
    if (i > 0)
        for (t = front_seam_tabs[i - 1])
            wall_mid_joint(wall_x0(i), t[0], t[1], true, "x", "front");
}

module front_mid_females(i) {
    if (i < 3)
        for (t = front_seam_tabs[i])
            wall_mid_joint(wall_x1(i), t[0], t[1], false, "x", "front");
}

module rear_mid_males(i) {
    if (i > 0)
        for (t = rear_seam_tabs[i - 1])
            wall_mid_joint(wall_x0(i), t[0], t[1], true, "x", "rear");
}

module rear_mid_females(i) {
    if (i < 3)
        for (t = rear_seam_tabs[i])
            wall_mid_joint(wall_x1(i), t[0], t[1], false, "x", "rear");
}

module side_mid_males(inward) {
    tabs = (inward == "left") ? side_left_seam_tabs : side_right_seam_tabs;
    for (t = tabs)
        wall_mid_joint(grid_pitch_y, t[0], t[1], true, "y", inward);
}

module side_mid_females(inward) {
    tabs = (inward == "left") ? side_left_seam_tabs : side_right_seam_tabs;
    // Left inner face carries the anti-tilt rib across this seam; stop at wall_t.
    clear = (inward == "left") ? 0 : dt_end_clear;
    for (t = tabs)
        wall_mid_joint(grid_pitch_y, t[0], t[1], false, "y", inward, clear);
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
// Left-wall cage stays, anti-tilt rib, vertical ribs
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
    // Keep the Y=118 rib off the mid-seam so it cannot refill the female pocket.
    seam_clear = wall_mid_depth + 0.5;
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
    difference() {
        union() {
            wall_plate_x(x0, x1);
            wall_top_lip_front(max(x0, wall_t), min(x1, case_w - wall_t));
            front_mid_males(i);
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
        front_mid_females(i);
        if (i == 0) corner_females("left", false);
        if (i == 3) corner_females("right", false);
        front_cuts(i);
        // No front/rear lid beads (slide is along Y); leave those faces solid.
        clip_outside_case();
    }
}

module wall_rear(i) {
    x0 = wall_x0(i);
    x1 = wall_x1(i);
    difference() {
        union() {
            wall_plate_rear(x0, x1);
            wall_top_lip_rear(max(x0, wall_t), min(x1, case_w - wall_t));
            rear_mid_males(i);
            wall_feet_along_x(rear_foot_centers(i), case_d, "-y");
        }
        rear_mid_females(i);
        if (i == 0) corner_females("left", true);
        if (i == 3) corner_females("right", true);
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
            if (r == 1) side_mid_males("left");
            wall_feet_along_y(side_foot_centers(r), 0, "+x");
            clip_y(y0, y1) cage_stays_and_tilt();
            left_wall_ribs(y0, y1);
            if (r == 0) corner_males("left", false);
            if (r == 1) corner_males("left", true);
        }
        if (r == 0) side_mid_females("left");
        clip_outside_case();
    }
}

module wall_right(r) {
    y0 = wall_y0(r);
    y1 = wall_y1(r);
    difference() {
        union() {
            wall_plate_right(y0, y1);
            if (r == 1) side_mid_males("right");
            wall_feet_along_y(side_foot_centers(r), case_w, "-x");
            if (r == 0) corner_males("right", false);
            if (r == 1) corner_males("right", true);
        }
        if (r == 0) side_mid_females("right");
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
echo(str("foot depth ", wall_foot_depth, " mid depth ", wall_mid_depth,
         " mid len ", wall_mid_len));
echo(str("corner tab zs ", corner_tab_zs, " len ", corner_tab_len,
         " depth ", corner_tab_depth));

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
