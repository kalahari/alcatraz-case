// =============================================================================
// Alcatraz grid walls — 10 outer-face-down panels
//
//   wall_front(0..2)  X bands [0,153.9) [153.9,332) [332,432], split at wall_front_seam_xs
//   wall_rear (0..2)  X bands [0,157) [157,296) [296,432], split at wall_rear_seam_xs, at Y = case_d
//   wall_left (0..1)  Y bands [0,117.5) [117.5,235), at X = 0; plate stops at the front/rear inner faces
//   wall_right(0..1)  same Y bands, at X = case_w; plate stops at the front/rear inner faces
//
// Plates run Z = base_t .. lid_seat_z (full height).
// The base owns Z = 0 .. base_t. Preview is the
// seated frame in world coordinates; bottom males hang into the base.
//
// --- Mating contract (see SEAM_CONTRACT.md / MODULE_API.md) ---
//
// Mid-seams: engage along the WALL NORMAL. Front/rear axis="+y"/"-y" from
// the outer face through wall_t; left/right axis="+x"/"-x". protrude across
// the seam (±X front/rear, ±Y sides), wall_mid_depth deep. The outline lies flat on the bed on both
// panels, so its depth isn't limited by wall_t. Male on higher-index panel. Z bands: front_seam_tabs /
// rear_seam_tabs / side_*_seam_tabs. No inward pads. Both side mid-seams
// stay in the plate and can run the full wall height.
//
// Corners: side walls carry male tabs; front/rear walls carry matching
// sockets. Males extend ±Y through the front/rear thickness (depth = wall_t)
// from the side-panel end, and snap in (see corner_snap). Insertion is toward the case centre: left
// axis="+x", right axis="-x". length = wall_t so the tab fills the side-wall
// thickness. Side plates stop at the front/rear inner faces; front/rear own
// the corner square. case_envelope() then chamfers every outside edge (case_chamfer).
//
// Bottom males: dt_male_tab, axis="-z", length=base_t, depth=wall_foot_depth
// (≤ wall_t). Neck on OUTER face; tip at/near the inner face. Centers:
// wall_front_foot_xs / wall_rear_foot_xs / wall_side_foot_ys. Base females must match depth.
//
// Top keys: loose keys (parts/wall_key.scad) drop into pockets in the wall tops across
// every mid-seam and corner. The lip is key_pad_t thick there; the top mid-seam tabs stop below.
//
// Lid beam: the front and rear walls each have one slot through the lip and plate for the beam under the lid
// (parts/lid_beam.scad), both in panel 1.
//
// Lid: drops straight down onto the wall tops; outer faces stay solid.
// show = "frame" | "front0".."front2" | "rear0".."rear2" | "left0"|"left1"
//      | "right0"|"right1"
// =============================================================================

include <../config.scad>
use <../lib/markings.scad>
use <../lib/primitives.scad>
use <wall_key.scad>
use <lid_beam.scad>

show = "frame";

// --- Shared wall span -------------------------------------------------------
wall_z0 = base_t;
wall_z1 = lid_seat_z;
wall_h  = wall_z1 - wall_z0;

// Front and rear panels have their own seams, off the base grid
function front_x0(i) = i == 0 ? 0 : wall_front_seam_xs[i - 1];
function front_x1(i) = i == len(wall_front_seam_xs) ? case_w : wall_front_seam_xs[i];
function rear_x0(i) = i == 0 ? 0 : wall_rear_seam_xs[i - 1];
function rear_x1(i) = i == len(wall_rear_seam_xs) ? case_w : wall_rear_seam_xs[i];
function wall_y0(r) = r * grid_pitch_y;
function wall_y1(r) = (r + 1) * grid_pitch_y;

// --- Mid-seam section (through wall thickness; bite across the seam) --------
// Insertion axis = wall normal, length = wall_t. protrude across the seam.
// Tabs are listed by tip width: wall_mid_tip, or wall_mid_small_tip in the narrow strips above and below the door.
// Both sizes and dt_tol confirmed with the wall_test.scad coupons (2026-12-28).
wall_mid_tip         = 12.0;
wall_mid_depth       = 6.0;    // keeps clear of the I/O shield pocket and the power button beside X = 332
wall_mid_small_tip   = 4.2;
wall_mid_small_depth = 5.0;
wall_mid_len         = wall_t; // through-thickness engagement
function wall_mid_neck(tip)     = tip == wall_mid_small_tip ? 2.4 : tip * (dt_neck / dt_tip);   // 8, or 3 lines
function wall_mid_tab_depth(tip) = tip == wall_mid_small_tip ? wall_mid_small_depth : wall_mid_depth;

// --- Corner joints: side males into front/rear sockets, press toward centre --
// The sockets' sloped sides rise off the bed, so the slope is only 14 degrees: its 0.4 mm layer stairs stick out about
// 0.05 mm. No keystone, which would push the tabs back out; instead the mouth is narrower than the inner end, so the
// tabs snap in. Coupon B10 in wall_test.scad, confirmed 2026-12-28.
corner_tab_neck = 16.4;   // tab width along Z at the front/rear wall's inner face
corner_tab_tip  = 18.0;   // and at its outer face
corner_tol      = 0.10;   // socket clearance per side
corner_snap     = 0.15;   // each side is this much narrower at the mouth
corner_lead     = 0.3;    // the tabs' last layer (0.4 mm) is this much narrower per side, to start them
corner_end      = 0.4;    // sockets run this much deeper than the tabs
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
assert(wall_t + corner_end <= sled_open_x0 - door_lug_w,
       "front-left corner sockets must clear the door lug");

// --- Copied chassis feature placement (world frame) ------------------------
rear_fan_cz  = floor_t + inner_h / 2;

zip_ctr_z   = [77, 144];
zip_right_z = [17, 155];
// Half-round tie loops, printed standing on the wall's inner face. The tie runs along Z,
// so it wraps around cables running horizontally.
zip_arch_w  = 10.0;   // Loop length (Z)
zip_arch_ri = 3.75;   // Opening radius: 7.5 mm wide (X) at the wall, 3.75 mm high (Y)
zip_arch_t  = 2.4;    // Band thickness (3 lines at 0.8 mm)
// Band kept clear below / above each loop centre. Sets the vent and power-button heights;
// deeper than the arch needs (5) so those stay where they were.
zip_z_lo    = 11.05;
zip_z_hi    = 6.25;
assert(zip_arch_w / 2 <= min(zip_z_lo, zip_z_hi), "zip loop leaves its clear band");
function zip_gap_mid(zz) = ((zz[0] + zip_z_hi) + (zz[1] - zip_z_lo)) / 2;

pwr_btn_x = itx_x + itx_w - 18;
pwr_btn_z = zip_ctr_z[1] - zip_z_lo - pwr_btn_nut_clear - pwr_btn_nut_d / 2;

// Mid-seam tabs [z_top, tip]. tip = dovetail width along Z; z_top is the
// upper edge of that band (legacy packing from the old axis="-z" layout).
// Placed only in solid bands: door, I/O, vents, fans, button and zip anchors
// punch the seam, so a full-height tail cannot live there.
mid_tops = [22, 45, 69, 93, 117, 141, 165];     // full-height row
function mid_row(tops) = [for (z = tops) [z, wall_mid_tip]];
front_seam_tabs = [
    [[13.4, wall_mid_small_tip], [164.7, wall_mid_small_tip]],   // X = 153.9, in the sill under the door opening and above it
    mid_row([22, 46, 70, 96, 144, 165])                          // X = 332, skipping the power button's nut
];
rear_seam_tabs = [
    mid_row(mid_tops),   // X = 157, between the fans
    mid_row(mid_tops)    // X = 296, between fan 2 and the PSU
];
for (seam = concat(front_seam_tabs, rear_seam_tabs), t = seam)
    assert(t[0] - t[1] >= wall_z0 + 0.5 && t[0] <= wall_z1 - 0.5, "front/rear mid-seam tab breaks the wall edge");
for (tabs = concat(front_seam_tabs, rear_seam_tabs, [side_left_seam_tabs, side_right_seam_tabs]))
    assert(max([for (t = tabs) t[0]]) <= wall_z1 - key_pocket_d - dt_min_gap + 0.001, "top mid-seam tab too close to the key pocket");
// Side mid seams at Y = 117.5. Through-thickness joints stay in the plate.
// The left stay sits at the cage's rear end, not on this seam; the anti-tilt rib is on
// the inner face, so the left pockets stop at wall_t.
side_left_seam_tabs  = mid_row(mid_tops);
side_right_seam_tabs = mid_row(mid_tops);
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

// Local frame as dt_frame(): x = neck to tip, z = insertion. g = growth per side at z
module corner_slice(z, g) {
    hw = function(x) (corner_tab_neck + (corner_tab_tip - corner_tab_neck) * x / corner_tab_depth) / 2 + g;
    xa = -1;                        // into the side wall
    xb = corner_tab_depth + 0.5;    // past the outer face; case_envelope() trims it
    translate([0, 0, z]) linear_extrude(height = 0.01)
        polygon([[xa, -hw(xa)], [xb, -hw(xb)], [xb, hw(xb)], [xa, hw(xa)]]);
}

module corner_male_tab(side, rear, zc) {
    z1 = corner_tab_len - 0.4;
    translate([corner_origin_x(side), corner_neck_y(rear), zc])
        dt_frame(corner_axis(side), corner_protrude(rear)) {
            hull() { corner_slice(0, -corner_snap); corner_slice(z1 - 0.01, 0); }
            hull() { corner_slice(z1 - 0.02, -corner_lead); corner_slice(corner_tab_len - 0.01, -corner_lead); }
        }
}

module corner_female_pocket(side, rear, zc) {
    z1 = corner_tab_len - 0.4;
    mouth = corner_tol - corner_snap;
    translate([corner_origin_x(side), corner_neck_y(rear), zc])
        dt_frame(corner_axis(side), corner_protrude(rear)) {
            hull() { corner_slice(-0.5, mouth); corner_slice(0, mouth); }
            hull() { corner_slice(-0.01, mouth); corner_slice(z1, corner_tol); }
            hull() { corner_slice(z1 - 0.02, corner_tol); corner_slice(corner_tab_len + corner_end, corner_tol); }
        }
}

module corner_males(side, rear) {
    for (zc = corner_tab_zs)
        corner_male_tab(side, rear, zc);
}

module corner_females(side, rear) {
    for (zc = corner_tab_zs)
        corner_female_pocket(side, rear, zc);
}

// The feet print with their sloped sides rising off the bed, so 0.4 mm layers leave stairs that stick out about
// 0.14 mm. The base pockets are printed and frozen, so the clearance for that comes off the feet.
// Confirmed on the printed base with the wall_test.scad coupons (2026-12-28).
wall_foot_tol = 0.20;                        // per side, on top of the pocket's dt_tol
foot_neck     = dt_neck - 2 * wall_foot_tol;
foot_tip      = dt_tip - 2 * wall_foot_tol;

module wall_feet_along_x(centers, y, protrude) {
    // Neck on the outer face so the tab is on the bed when printed outer-face-down.
    // Depth = wall_foot_depth ≤ wall_t: tip stops at/near the inner face.
    // length=base_t matches base_dt_len so the tip seats on Z=0 with the base pocket.
    sgn = (protrude == "+y") ? 1 : -1;
    dy = sgn * wall_foot_depth;
    for (xc = centers) {
        translate([xc, y, wall_z0])
            dt_male_tab(length = base_t, neck = foot_neck, tip = foot_tip, depth = wall_foot_depth,
                        axis = "-z", protrude = protrude);
        translate([xc - foot_neck / 2, y + min(dy, 0), wall_z0 - 0.02])
            cube([foot_neck, abs(dy), 0.7]);
    }
}

module wall_feet_along_y(centers, x, protrude) {
    sgn = (protrude == "+x") ? 1 : -1;
    dx = sgn * wall_foot_depth;
    for (yc = centers) {
        translate([x, yc, wall_z0])
            dt_male_tab(length = base_t, neck = foot_neck, tip = foot_tip, depth = wall_foot_depth,
                        axis = "-z", protrude = protrude);
        // Keep the root pad at the floor plane. A taller pad on the left
        // inner face hits the cage-pocket gusset that reaches the wall.
        translate([x + min(dx, 0), yc - foot_neck / 2, wall_z0 - 0.02])
            cube([abs(dx), foot_neck, 0.04]);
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
// Tab list entry [z_top, tip]: tip = Z-width of the dovetail, which also sets its neck and depth.
module wall_mid_joint(seam, z_top, tip, male, seam_axis, inward, end_clear = dt_end_clear) {
    neck = wall_mid_neck(tip);
    depth = wall_mid_tab_depth(tip);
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
            wall_mid_joint(front_x0(i), t[0], t[1], true, "x", "front");
}

module front_mid_females(i) {
    if (i < len(wall_front_seam_xs))
        for (t = front_seam_tabs[i])
            wall_mid_joint(front_x1(i), t[0], t[1], false, "x", "front");
}

module rear_mid_males(i) {
    if (i > 0)
        for (t = rear_seam_tabs[i - 1])
            wall_mid_joint(rear_x0(i), t[0], t[1], true, "x", "rear");
}

module rear_mid_females(i) {
    if (i < len(wall_rear_seam_xs))
        for (t = rear_seam_tabs[i])
            wall_mid_joint(rear_x1(i), t[0], t[1], false, "x", "rear");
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
// Front / rear features
// =============================================================================

module front_zip_tie_anchor(xc, zc) {
    ro = zip_arch_ri + zip_arch_t;
    translate([xc, wall_t, zc - zip_arch_w / 2])
        linear_extrude(height = zip_arch_w)
            difference() {
                union() {
                    intersection() {
                        circle(r = ro);
                        translate([-ro, 0]) square([2 * ro, ro]);
                    }
                    translate([-ro, -0.5]) square([2 * ro, 0.51]);   // root in the wall
                }
                intersection() {
                    circle(r = zip_arch_ri);
                    translate([-ro, 0]) square([2 * ro, ro]);
                }
            }
}

module wall_top_lip_front(x0, x1) {
    translate([x0, wall_t - 0.5, lid_seat_z - wall_top_lip_t])
        cube([x1 - x0, wall_top_lip + 0.5, wall_top_lip_t]);
}

module wall_top_lip_rear(x0, x1) {
    translate([x0, case_d - wall_t - wall_top_lip, lid_seat_z - wall_top_lip_t])
        cube([x1 - x0, wall_top_lip + 0.5, wall_top_lip_t]);
}

// Side-wall lips run between the front and rear lips. y0 / y1 are the panel's ends.
module wall_top_lip_side(side, y0, y1) {
    end = wall_t + wall_top_lip + wall_top_lip_gap;
    a = max(end, y0);
    b = min(case_d - end, y1);
    translate([side == "left" ? wall_t - 0.5 : case_w - wall_t - wall_top_lip, a, lid_seat_z - wall_top_lip_t])
        cube([wall_top_lip + 0.5, b - a, wall_top_lip_t]);
}

module io_pocket(margin, y0, y1) {
    translate([itx_x + io_cutout_x_offset - margin, y0, io_cut_z0 - margin])
        cube([io_cutout_w + 2 * margin, y1 - y0, io_cutout_h + 2 * margin]);
}

// Only the lugs on this panel: one that merely touches the seam would leave a zero-thickness face there.
module door_lugs(x0, x1) {
    for (lz = door_seg_local)
        for (lx = [sled_open_x0 - door_lug_w, sled_open_x1])
            if (overlaps(lx, lx + door_lug_w, x0 + 0.01, x1 - 0.01)) translate([lx, wall_t - 0.2, door_z0 + lz])
                cube([door_lug_w, door_lug_y1 - (wall_t - 0.2), door_seg_len]);
}

module front_zip_anchors() {
    for (zx = [180, 252, pwr_btn_x], zz = zip_ctr_z)
        front_zip_tie_anchor(zx, zz);
    for (zx = [366, 398], zz = zip_right_z)
        front_zip_tie_anchor(zx, zz);
}

function overlaps(a0, a1, b0, b1) = (a1 > b0) && (a0 < b1);

// Centre intake vent, above the I/O aperture
front_vent_x0 = itx_x + 7.0;
front_vent_x1 = itx_x + itx_w / 2 + 30.0;
front_vent_h  = 46;
front_vent_xc = (front_vent_x0 + front_vent_x1) / 2;
front_vent_zc = zip_gap_mid(zip_ctr_z);

// Case name: centred over that vent, midway between it and the lid beam's slot
logo_x = front_vent_xc;
logo_z = (front_vent_zc + front_vent_h / 2 + beam_ridge_z - beam_tooth_h - beam_gap) / 2;

// The inlay that fills the logo pocket in wall_front(1). Same coordinates as that panel.
module wall_front_1_text() { logo_inlay(logo_x, logo_z); }

module front_cuts(i) {
    x0 = front_x0(i);
    x1 = front_x1(i);
    notch_w = door_lug_w + door_stem_t + door_tol;
    if (overlaps(sled_open_x0 - door_lug_w, sled_open_x1 + door_lug_w, x0, x1)) {
        for (lz = door_seg_local)
            for (nx = [sled_open_x0 - door_lug_w, sled_open_x1 - door_stem_t - door_tol])
                if (overlaps(nx, nx + notch_w, x0, x1))
                    translate([nx, -1, door_z0 + lz + door_notch_len])
                        cube([notch_w, wall_t + 2, door_notch_len]);
        translate([sled_open_x0, -1, sled_open_z0])
            cube([sled_open_x1 - sled_open_x0, wall_t + 4, sled_open_z1 - sled_open_z0]);
    }
    ap0 = itx_x + io_cutout_x_offset;
    if (overlaps(ap0 - io_in_margin, ap0 + io_cutout_w + io_in_margin, x0, x1)) {
        translate([ap0, -1, io_cut_z0])
            cube([io_cutout_w, wall_t + 4, io_cutout_h]);
        io_pocket(io_in_margin, io_panel_y1, wall_t + 1);
    }
    if (overlaps(front_vent_x0, front_vent_x1, x0, x1)) {
        translate([front_vent_xc, wall_t + 2, front_vent_zc])
            rotate([90, 0, 0])
                hex_vents(front_vent_x1 - front_vent_x0, front_vent_h, wall_t + 4,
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
    x0 = rear_x0(i);
    x1 = rear_x1(i);
    if (overlaps(rear_fan1_cx - fan_size / 2, rear_fan1_cx + fan_size / 2, x0, x1))
        translate([rear_fan1_cx, case_d - wall_t / 2, rear_fan_cz])
            rotate([90, 0, 0])
                fan_cutout(depth = wall_t + 4, hole_d = case_vent_hole_d);
    if (overlaps(rear_fan2_cx - fan_size / 2, rear_fan2_cx + fan_size / 2, x0, x1))
        translate([rear_fan2_cx, case_d - wall_t / 2, rear_fan_cz])
            rotate([90, 0, 0])
                fan_cutout(depth = wall_t + 4, hole_d = case_vent_hole_d);
    if (overlaps(psu_x, psu_x + psu_w, x0, x1))
        translate([psu_x + psu_w / 2, case_d - wall_t / 2, floor_t + psu_pad_h + psu_h / 2])
            rotate([90, 90, 0])   // the cutout's fan side (-Y) to -X: the fan faces left, into the case
                atx_psu_cutout(depth = wall_t + 4);
}

// =============================================================================
// Left-wall cage stay (rear), anti-tilt rib
// =============================================================================

// Rear stay only: the lid's corner braces hold the front, so the cage can drop straight in from above.
module cage_stay_and_tilt() {
    stay_w  = cage_stay_x1 - wall_t;
    stay_y  = cage_y + cage_d + cage_stay_gap;   // holding face
    stay_y1 = stay_y + cage_stay_t;
    translate([wall_t - 0.5, stay_y, cage_stay_z0])
        cube([stay_w + 0.5, cage_stay_t, cage_stay_z1 - cage_stay_z0]);
    // Outside gusset at mid-height, like those on the lid's corner braces
    translate([0, 0, (cage_stay_z0 + cage_stay_z1 - cage_brace_t) / 2])
        linear_extrude(height = cage_brace_t)
            polygon([
                [wall_t - 0.5,        stay_y1 - 0.5],
                [wall_t - 0.5,        stay_y1 + cage_brace_gus],
                [wall_t,              stay_y1 + cage_brace_gus],
                [wall_t + stay_w - 2, stay_y1],
                [wall_t + stay_w - 2, stay_y1 - 0.5]
            ]);
    // Anti-tilt rib along the cage's left side
    tilt_z1 = cage_z0 + cage_base_z + cage_h;
    translate([wall_t - 0.5, cage_y - cage_stay_gap, tilt_z1 - cage_wall])
        cube([cage_x - cage_stay_gap - wall_t + 0.5, stay_y - (cage_y - cage_stay_gap), cage_wall]);
}

module clip_x(x0, x1) {
    intersection() {
        children();
        translate([x0, -5, -5])
            cube([x1 - x0, case_d + 10, case_h + 10]);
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
function rear_foot_centers(i) = wall_rear_foot_xs[i];
function side_foot_centers(r) = wall_side_foot_ys[r];

function has_beam(x0, x1) = beam_x > x0 && beam_x < x1;   // this panel holds an end of the lid beam

module wall_front(i) { intersection() { wall_front_square(i); case_envelope(); } }

module wall_front_square(i) {
    x0 = front_x0(i);
    x1 = front_x1(i);
    difference() {
        union() {
            wall_plate_x(x0, x1);
            wall_top_lip_front(max(x0, wall_t), min(x1, case_w - wall_t));
            clip_x(x0, x1) wall_key_pads("front");
            if (has_beam(x0, x1)) beam_socket_pad("front");
            front_mid_males(i);
            wall_feet_along_x(front_foot_centers(i), 0, "+y");
            // Lugs and zip anchors are filtered by the plate span after union
            // via intersection, so a feature centred on this panel cannot leak.
            intersection() {
                union() {
                    door_lugs(x0, x1);
                    front_zip_anchors();
                }
                translate([x0, -1, -1])
                    cube([x1 - x0, 40, case_h]);
            }
        }
        front_mid_females(i);
        wall_key_pockets();
        if (has_beam(x0, x1)) beam_socket("front");
        if (i == 0) corner_females("left", false);
        if (i == len(wall_front_seam_xs)) corner_females("right", false);
        front_cuts(i);
        mark_wall_front(i);
        if (i == 1) logo_pocket(logo_x, logo_z);
        clip_outside_case();
    }
}

module wall_rear(i) { intersection() { wall_rear_square(i); case_envelope(); } }

module wall_rear_square(i) {
    x0 = rear_x0(i);
    x1 = rear_x1(i);
    difference() {
        union() {
            wall_plate_rear(x0, x1);
            wall_top_lip_rear(max(x0, wall_t), min(x1, case_w - wall_t));
            clip_x(x0, x1) wall_key_pads("rear");
            if (has_beam(x0, x1)) beam_socket_pad("rear");
            rear_mid_males(i);
            wall_feet_along_x(rear_foot_centers(i), case_d, "-y");
        }
        rear_mid_females(i);
        wall_key_pockets();
        if (has_beam(x0, x1)) beam_socket("rear");
        if (i == 0) corner_females("left", true);
        if (i == len(wall_rear_seam_xs)) corner_females("right", true);
        rear_cuts(i);
        mark_wall_rear(i);
        clip_outside_case();
    }
}

module wall_left(r) { intersection() { wall_left_square(r); case_envelope(); } }

module wall_left_square(r) {
    y0 = wall_y0(r);
    y1 = wall_y1(r);
    difference() {
        union() {
            wall_plate_left(y0, y1);
            wall_top_lip_side("left", y0, y1);
            clip_y(y0, y1) wall_key_pads("left");
            if (r == 1) side_mid_males("left");
            wall_feet_along_y(side_foot_centers(r), 0, "+x");
            clip_y(y0, y1) cage_stay_and_tilt();
            if (r == 0) corner_males("left", false);
            if (r == 1) corner_males("left", true);
        }
        if (r == 0) side_mid_females("left");
        mark_wall_left(r);
        wall_key_pockets();
        clip_outside_case();
    }
}

module wall_right(r) { intersection() { wall_right_square(r); case_envelope(); } }

module wall_right_square(r) {
    y0 = wall_y0(r);
    y1 = wall_y1(r);
    difference() {
        union() {
            wall_plate_right(y0, y1);
            wall_top_lip_side("right", y0, y1);
            clip_y(y0, y1) wall_key_pads("right");
            if (r == 1) side_mid_males("right");
            wall_feet_along_y(side_foot_centers(r), case_w, "-x");
            if (r == 0) corner_males("right", false);
            if (r == 1) corner_males("right", true);
        }
        if (r == 0) side_mid_females("right");
        mark_wall_right(r);
        wall_key_pockets();
        clip_outside_case();
    }
}

// Joint footprints in each wall's own plane, [label, u0, u1, z0, z1] with u = X (front / rear) or
// Y (left / right), for check_dovetails.scad. side = "front" | "rear" | "left" | "right".
function wall_dt_boxes(side) =
    let(
        along_x = side == "front" || side == "rear",
        u1 = along_x ? case_w : case_d,
        seams = side == "front" ? wall_front_seam_xs : along_x ? wall_rear_seam_xs : grid_seam_ys,
        tabs = side == "front" ? front_seam_tabs :
               side == "rear"  ? rear_seam_tabs :
               side == "left"  ? [side_left_seam_tabs] : [side_right_seam_tabs],
        feet = side == "front" ? wall_front_foot_xs : along_x ? wall_rear_foot_xs : wall_side_foot_ys
    )
    concat(
        [for (i = [0 : len(seams) - 1], t = tabs[i])
            [str("mid seam ", seams[i], " tab top Z=", t[0]), seams[i] - wall_mid_tab_depth(t[1]), seams[i], t[0] - t[1], t[0]]],
        [for (e = [0, u1 - wall_t], z = corner_tab_zs)
            [str("corner at ", e == 0 ? 0 : u1, " tab Z=", z), e, e + wall_t, z - corner_tab_tip / 2, z + corner_tab_tip / 2]],
        [if (along_x) ["lid beam socket", beam_x - beam_w / 2, beam_x + beam_w / 2, beam_ridge_z - beam_tooth_h - beam_gap, lid_seat_z]],
        [for (panel = feet, u = panel)
            [str("foot ", u), u - dt_tip / 2, u + dt_tip / 2, 0, base_t]]
    );

module wall_frame() {
    for (i = [0 : 2]) {
        color(["#5f7f90", "#7494a6", "#9ebed0"][i]) wall_front(i);
        color(["#6a6248", "#7c7356", "#a09572"][i]) wall_rear(i);
    }
    color("#fafafa") wall_front_1_text();
    for (r = [0 : 1]) {
        color(["#4d6b4d", "#6a8a6a"][r]) wall_left(r);
        color(["#6b4d4d", "#8a6a6a"][r]) wall_right(r);
    }
}

echo(str("feet front0 ", front_foot_centers(0)));
echo(str("feet front1 ", front_foot_centers(1)));
echo(str("feet front2 ", front_foot_centers(2)));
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
else if (show == "rear0") wall_rear(0);
else if (show == "rear1") wall_rear(1);
else if (show == "rear2") wall_rear(2);
else if (show == "left0") wall_left(0);
else if (show == "left1") wall_left(1);
else if (show == "right0") wall_right(0);
else if (show == "right1") wall_right(1);
