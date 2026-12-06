// =============================================================================
// Reusable Mechanical Primitives & Cutouts
// =============================================================================

include <../config.scad>

// 2D rounded rectangle centered at [0,0] or corner at [0,0]
module rrect(w, h, r = 2, center = false) {
    offset_v = center ? [-w/2, -h/2] : [0, 0];
    translate(offset_v)
    hull() {
        translate([r, r])         circle(r = r);
        translate([w - r, r])     circle(r = r);
        translate([r, h - r])     circle(r = r);
        translate([w - r, h - r]) circle(r = r);
    }
}

// 3D box with rounded vertical edges
module rbox(w, d, h, r = 2, center = false) {
    offset_z = center ? -h/2 : 0;
    translate([0, 0, offset_z])
    linear_extrude(height = h)
        rrect(w, d, r = r, center = center);
}

// Standoff boss with M3 heat-set insert hole
module m3_standoff(h = 10, od = 8.0) {
    difference() {
        cylinder(h = h, d = od);
        translate([0, 0, h - m3_insert_h])
            cylinder(h = m3_insert_h + 0.5, d = m3_insert_d);
    }
}

// Fan cutout (bore + 4x M4 mounting holes), oriented along Z axis (extrude through wall)
module fan_cutout(size = fan_size, spacing = fan_hole_spacing, bore_d = fan_bore_d, depth = 10) {
    // Center airflow bore with a cluster of vertical spars toward the centre.
    // Openings between spars have semicircular rounded tops & bottoms so they print without supports.
    spar_w     = 2.2;   // Spar width
    spar_pitch = 8.0;   // Spar spacing
    spar_span  = bore_d * 0.30; // Spars fill +/- this distance from the bore centre
    n_half     = floor(spar_span / spar_pitch); // 4 -> 9 spars, 8 gaps
    gap_w      = spar_pitch - spar_w;           // 5.8 mm opening width
    band_w     = 2 * (n_half * spar_pitch + spar_w / 2); // Width of the sparred centre band
    r          = bore_d / 2;

    linear_extrude(height = depth, center = true) {
        // Outer bore openings (left and right of the sparred centre band), corners rounded with the same radius
        offset(r = gap_w / 2)
            offset(r = -gap_w / 2)
                difference() {
                    circle(d = bore_d);
                    square([band_w, bore_d + 2], center = true);
                }
        // Rounded-end vertical slots between each pair of adjacent spars
        for (k = [-n_half : n_half - 1]) {
            gx      = (k + 0.5) * spar_pitch;
            x_outer = abs(gx) + gap_w / 2;
            y_end   = sqrt(r * r - x_outer * x_outer) - gap_w / 2;
            hull() {
                translate([gx,  y_end]) circle(d = gap_w);
                translate([gx, -y_end]) circle(d = gap_w);
            }
        }
    }
    // 4 mounting holes
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * spacing / 2, sy * spacing / 2, 0])
            cylinder(h = depth, d = m4_hole_d, center = true);
    }
    // Extra zip-tie holes above the top row and below the bottom row
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * spacing / 2, sy * (spacing / 2 + fan_zip_off), 0])
            cylinder(h = depth, d = m4_hole_d, center = true);
    }
}

// Hex-staggered vent holes in the XY plane, centred at the origin, extruded +Z.
module hex_vents(w, h, depth, hole_d = 6.0, hole_pitch = 7.5) {
    row_pitch = hole_pitch * sqrt(3) / 2;
    nx0 = floor((w - hole_d) / hole_pitch) + 1;
    ny  = floor((h - hole_d) / row_pitch) + 1;
    for (iy = [0 : ny - 1]) {
        odd = iy % 2;
        nx  = nx0 - odd;
        x0  = -(nx0 - 1) * hole_pitch / 2 + odd * hole_pitch / 2;
        y   = -(ny - 1) * row_pitch / 2 + iy * row_pitch;
        for (ix = [0 : nx - 1])
            translate([x0 + ix * hole_pitch, y, 0])
                cylinder(h = depth, d = hole_d);
    }
}

// Slotted vent array (centered at [0,0], cuts along Z)
module slot_vent(w, h, slot_w = 4.0, pitch = 7.5, depth = 10) {
    n = floor((w - slot_w) / pitch) + 1;
    start_x = -((n - 1) * pitch) / 2;
    for (i = [0 : n - 1]) {
        translate([start_x + i * pitch, 0, 0])
            rbox(slot_w, h, depth, r = slot_w / 2 - 0.1, center = true);
    }
}

// IEC C14 Panel-Mount Inlet Cutout (centered at [0,0], cuts along Z)
module iec_c14_cutout(depth = 10) {
    rbox(c14_cutout_w, c14_cutout_h, depth, r = 1.5, center = true);
    for (sx = [-1, 1]) {
        translate([sx * c14_hole_spacing / 2, 0, 0])
            cylinder(h = depth, d = m3_hole_d, center = true);
    }
}

// Standard ATX PSU rear exhaust + 4 mounting holes (150x86 face, centered at [0,0], cuts along Z)
module atx_psu_cutout(depth = 10) {
    // Exhaust opening (150mm along X, 86mm along Y before rotation)
    rbox(150 - 22, 86 - 18, depth, r = 4, center = true);
    // 4 standard ATX PSU screw holes on 150x86 face
    psu_holes = [
        [-150/2 + 6,  -86/2 + 6],
        [ 150/2 - 6,  -86/2 + 6],
        [-150/2 + 6,   86/2 - 16],
        [ 150/2 - 12,  86/2 - 6]
    ];
    for (p = psu_holes) {
        translate([p[0], p[1], 0])
            cylinder(h = depth, d = 3.8, center = true);
    }
}

// 2D Trapezoidal Dovetail Tenon protruding +X from X=0, centered on Y=0
module dovetail_2d(neck = dt_neck, tip = dt_tip, depth = dt_depth, expand = 0) {
    polygon([
        [-1, -(neck / 2 + expand)],
        [0, -(neck / 2 + expand)],
        [depth + expand, -(tip / 2 + expand)],
        [depth + expand,  (tip / 2 + expand)],
        [0,  (neck / 2 + expand)],
        [-1,  (neck / 2 + expand)]
    ]);
}

// Dovetail profile in the XZ plane: u = X offset from centre, v = Z.
// Neck at v = 0 widening to the tip at v = -depth. Extends to v = +1 for overlap.
module dovetail_profile_xz(neck = 8, tip = 14, depth = 8, expand = 0) {
    polygon([
        [-(neck / 2 + expand),  1],
        [ (neck / 2 + expand),  1],
        [ (neck / 2 + expand),  0],
        [ (tip / 2 + expand), -(depth + expand)],
        [-(tip / 2 + expand), -(depth + expand)],
        [-(neck / 2 + expand),  0]
    ]);
}

// Extrude an XZ dovetail profile along Y from y0 to y1, centred at X = xc, profile origin at Z = z0.
module dovetail_run_y(xc, z0, y0, y1, neck = 8, tip = 14, depth = 8, expand = 0) {
    translate([xc, y1, z0])
        rotate([90, 0, 0])
            linear_extrude(height = y1 - y0)
                dovetail_profile_xz(neck, tip, depth, expand);
}

// --- Wall rails per sketch: inverted dovetail tenon + 45° brace filled to wall ----------------
// Local XZ: x = 0 at the inner wall face (+X into the case), z = 0 at lid_seat.
// Side wall top is at z = -lid_rail_d. Lid outer skirt covers the wall from the outside.

module lid_rail_tenon_xz(expand = 0) {
    // Trapezoid: wide tip at z=0, narrow neck at z=-d (flush to inner wall, no setback).
    // When expand > 0 the cutter continues through the female lip so the mortise opens at the neck.
    T  = lid_rail_tip;
    N  = lid_rail_neck;
    D  = lid_rail_d;
    e  = expand;
    z0 = (e > 0) ? 0.2 : 0;
    z_neck = -(D + e);
    n0 = (T - N) / 2;
    n1 = (T + N) / 2;
    if (e > 0) {
        z_open = -(D + lid_rail_lip + e + 0.5);
        polygon([
            [-e,       z0],
            [T + e,    z0],
            [n1 + e,   z_neck],
            [n1 + e,   z_open],
            [n0 - e,   z_open],
            [n0 - e,   z_neck]
        ]);
    } else {
        polygon([
            [0,  z0],
            [T,  z0],
            [n1, z_neck],
            [n0, z_neck]
        ]);
    }
}

module lid_rail_brace_xz() {
    // 45° support under the wall top, solid to the wall (runs full wall length; no dovetail)
    T  = lid_rail_tip;
    N  = lid_rail_neck;
    D  = lid_rail_d;
    n0 = (T - N) / 2;
    n1 = (T + N) / 2;
    polygon([
        [n1,   -D],
        [n0,   -D],
        [0,    -D],              // along wall-top
        [-0.5, -D],
        [-0.5, -D - n1],
        [0,    -D - n1]          // ~45° back to n1
    ]);
}

module lid_rail_wall_male_xz(expand = 0) {
    // Dovetail tenon only (brace is a separate full-length run)
    if (expand > 0)
        lid_rail_tenon_xz(expand);
    else
        lid_rail_tenon_xz(0);
}

module lid_rail_wall_shell_xz(expand = 0) {
    // L-shaped female: outer skirt flush with lid edge + inner jaw with 45° gusset to the lid
    T   = lid_rail_tip;
    N   = lid_rail_neck;
    D   = lid_rail_d;
    hw  = lid_rail_house;
    lip = lid_rail_lip;
    e   = expand;
    n1  = (T + N) / 2;
    jaw_z = D + lip + e;                 // hanging depth of the inner jaw
    jaw_x = T + hw + e;                  // jaw tip (case-side of mortise wall)
    // Outer face at -wall_t → world x = 0 / case_w (flush with lid); do not expand past the lid
    // Inner face: 45° from jaw tip up to the lid (run = rise) for strength
    polygon([
        [-wall_t,            0.2],
        [ jaw_x + jaw_z,     0.2],                 // top of 45° gusset at lid underside
        [ jaw_x,            -jaw_z],               // jaw tip
        [ n1 + e,           -jaw_z],
        [ n1 + e,           -D],
        [-wall_t,           -D]
    ]);
}

// Extrude a left/right profile along Y. z0 = lid_seat_z for chassis, 0 for lid.
module lid_rail_wall_extrude_y(side = "left", y0, y1, z0 = lid_seat_z) {
    xwall = (side == "left") ? wall_t : (case_w - wall_t);
    translate([xwall, y1, z0])
        rotate([90, 0, 0])
            linear_extrude(height = y1 - y0)
                mirror([(side == "right") ? 1 : 0, 0, 0])
                    children();
}

module lid_rail_wall_male_y(side = "left", y0, y1, expand = 0) {
    lid_rail_wall_extrude_y(side, y0, y1)
        lid_rail_wall_male_xz(expand);
}

// Full-length 45° support under the side-wall top (with or without dovetail segments above)
module lid_rail_wall_brace_y(side = "left", y0, y1) {
    lid_rail_wall_extrude_y(side, y0, y1)
        lid_rail_brace_xz();
}

// Lid female socket: L-skirt + dovetail mortise (tenon cutter only).
module lid_rail_wall_socket_y(side = "left", y0, y1) {
    lid_rail_wall_extrude_y(side, y0, y1, z0 = 0)
        difference() {
            lid_rail_wall_shell_xz(expand = lid_rail_tol);
            lid_rail_tenon_xz(expand = lid_rail_tol);
        }
}

// Continuous outer skirt along a side (covers the lowered wall between socket segments).
module lid_rail_side_skirt_y(side = "left", y0, y1) {
    x0 = (side == "left") ? 0 : (case_w - wall_t);
    translate([x0, y0, -lid_rail_d])
        cube([wall_t, y1 - y0, lid_rail_d]);
}

// Rear-wall entry cutter matching the side capture-block outer profile (skirt + jaw + 45° gusset).
module lid_rail_wall_entry_notch_y(side = "left", y0, y1, expand = lid_rail_tol + 0.2) {
    lid_rail_wall_extrude_y(side, y0, y1, z0 = lid_seat_z)
        lid_rail_wall_shell_xz(expand = expand);
}

// Rear-wall entry cutter matching the centre capture-block outer profile (jaws + 45° gussets).
module lid_rail_ctr_entry_notch_y(xc, y0, y1, expand = lid_rail_tol + 0.2) {
    translate([xc, y1, lid_seat_z])
        rotate([90, 0, 0])
            linear_extrude(height = y1 - y0)
                lid_rail_ctr_shell_xz(expand = expand);
}

// Subtract the square overhang outside the lid's rear corner fillets (matches corner_r).
module lid_rear_corner_fillet_cut(z0 = -lid_rail_d - lid_rail_lip - 1, h = lid_rail_d + lid_rail_lip + lid_t + 2) {
    for (side = ["left", "right"]) {
        cx = (side == "left") ? corner_r : (case_w - corner_r);
        x0 = (side == "left") ? -1 : (case_w - corner_r);
        difference() {
            translate([x0, case_d - corner_r, z0])
                cube([corner_r + 1, corner_r + 1, h]);
            translate([cx, case_d - corner_r, z0])
                cylinder(h = h, r = corner_r);
        }
    }
}

// Freestanding centre rail: inverted dovetail + 45° flanks below the neck (no ledge).
module lid_rail_ctr_tenon_xz(expand = 0) {
    T = lid_ctr_tip;
    N = lid_ctr_neck;
    D = lid_rail_d;
    e = expand;
    z0 = (e > 0) ? 0.2 : 0;
    z_neck = -(D + e);
    if (e > 0) {
        z_open = -(D + lid_rail_lip + e + 0.5);
        polygon([
            [-(T / 2 + e), z0],
            [ (T / 2 + e), z0],
            [ (N / 2 + e), z_neck],
            [ (N / 2 + e), z_open],
            [-(N / 2 + e), z_open],
            [-(N / 2 + e), z_neck]
        ]);
    } else {
        polygon([
            [-T / 2, z0],
            [ T / 2, z0],
            [ N / 2, z_neck],
            [-N / 2, z_neck]
        ]);
    }
}

module lid_rail_ctr_male_xz(expand = 0) {
    N = lid_ctr_neck;
    D = lid_rail_d;
    if (expand > 0) {
        lid_rail_ctr_tenon_xz(expand);
    } else {
        union() {
            lid_rail_ctr_tenon_xz(0);
            // 45° flanks below the neck to a point (no flat shelf)
            polygon([
                [ N / 2, -D + 0.05],
                [-N / 2, -D + 0.05],
                [ 0,     -D - N / 2]
            ]);
        }
    }
}

module lid_rail_ctr_shell_xz(expand = 0) {
    // Centre capture block with 45° gussets from each jaw tip up to the lid
    T  = lid_ctr_tip;
    D  = lid_rail_d;
    hw = lid_rail_house;
    lip = lid_rail_lip;
    e  = expand;
    jaw_z = D + lip + e;
    jaw_x = T / 2 + hw + e;
    polygon([
        [-(jaw_x + jaw_z),  0.2],
        [ (jaw_x + jaw_z),  0.2],
        [ jaw_x,           -jaw_z],
        [-jaw_x,           -jaw_z]
    ]);
}

module lid_rail_ctr_male_y(xc, y0, y1, expand = 0) {
    translate([xc, y1, lid_seat_z])
        rotate([90, 0, 0])
            linear_extrude(height = y1 - y0)
                lid_rail_ctr_male_xz(expand);
}

module lid_rail_ctr_socket_y(xc, y0, y1) {
    translate([xc, y1, 0])
        rotate([90, 0, 0])
            linear_extrude(height = y1 - y0)
                difference() {
                    lid_rail_ctr_shell_xz(expand = lid_rail_tol);
                    lid_rail_ctr_tenon_xz(expand = lid_rail_tol);
                }
}


// 3D Stopped Dovetail Split Mask for the LEFT half
// Tenons only exist in [dt_z_min .. dt_z_max], leaving a positive Z-stop shelf on the right half!
// expand = 0 for left half (male), expand = dt_tol for right half subtraction (female)
module dovetail_left_mask(z_min = -5, z_max = case_h + 10, dt_z_min = dt_stop_h, dt_z_max = case_h + 10, expand = 0, y_list = dt_y_pos) {
    h = z_max - z_min;
    dt_h = dt_z_max - dt_z_min;
    union() {
        // Everything to the left of split_x (full height)
        translate([-10, -10, z_min])
            cube([split_x + 10 - (expand == 0 ? split_clearance/2 : -split_clearance/2), case_d + 20, h]);

        // Dovetail tenons protruding +X into the right half, stopped at dt_z_min / dt_z_max
        translate([0, 0, dt_z_min - (expand > 0 ? 0 : 0)])
        linear_extrude(height = dt_h) {
            for (yp = y_list) {
                translate([split_x, yp])
                    dovetail_2d(expand = expand);
            }
        }
    }
}
