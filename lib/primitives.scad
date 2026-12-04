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
