// =============================================================================
// Reusable Mechanical Primitives & Cutouts
// =============================================================================

include <../config.scad>

// 2D rounded rectangle centered at [0,0] or corner at [0,0]
// Outer case envelope in world coordinates, every edge chamfered. Intersect each shell part with it,
// so the chamfers run straight across the seams between parts.
module case_envelope(c = case_chamfer) {
    hull() {
        translate([c, c, 0]) cube([case_w - 2 * c, case_d - 2 * c, case_h]);
        translate([c, 0, c]) cube([case_w - 2 * c, case_d, case_h - 2 * c]);
        translate([0, c, c]) cube([case_w, case_d - 2 * c, case_h - 2 * c]);
    }
}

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
module fan_cutout(size = fan_size, spacing = fan_hole_spacing, bore_d = fan_bore_d, depth = 10, hole_d = 6.0) {
    // Center airflow bore: 6 mm hex lattice (same as the drive sleds & cage), whole holes only inside the bore
    translate([0, 0, -depth / 2])
        hex_vents(bore_d, bore_d, depth, hole_d = hole_d, clip_r = bore_d / 2);
    // 4 mounting holes
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * spacing / 2, sy * spacing / 2, 0])
            cylinder(h = depth, d = m4_hole_d, center = true);
    }
    // Extra zip-tie holes above the top row and below the bottom row.
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * spacing / 2, sy * (spacing / 2 + fan_zip_off), 0])
            cylinder(h = depth, d = m4_hole_d, center = true);
    }
}

// Hex-staggered vent holes in the XY plane, centred at the origin, extruded +Z.
// clip_r > 0 keeps only holes that sit entirely inside a circle of that radius (fan bores).
// skip_x is a list of [x0, x1] bands (local X); any hole touching a band is left out (e.g. a seam).
module hex_vents(w, h, depth, hole_d = 6.0, hole_pitch = 7.5, clip_r = 0, skip_x = []) {
    row_pitch = hole_pitch * sqrt(3) / 2;
    nx0 = floor((w - hole_d) / hole_pitch) + 1;
    ny  = floor((h - hole_d) / row_pitch) + 1;
    for (iy = [0 : ny - 1]) {
        odd = iy % 2;
        nx  = nx0 - odd;
        x0  = -(nx0 - 1) * hole_pitch / 2 + odd * hole_pitch / 2;
        y   = -(ny - 1) * row_pitch / 2 + iy * row_pitch;
        for (ix = [0 : nx - 1]) {
            x = x0 + ix * hole_pitch;
            in_clip = clip_r <= 0 || sqrt(x * x + y * y) + hole_d / 2 <= clip_r;
            in_skip = len([for (b = skip_x) if (x + hole_d / 2 > b[0] && x - hole_d / 2 < b[1]) 1]) > 0;
            if (in_clip && !in_skip)
                translate([x, y, 0])
                    cylinder(h = depth, d = hole_d);
        }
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
// Hole pattern: ATX12V 2.0 design guide, Figures 8/9. The pair 138 mm apart (-Y here) is on the side
// opposite the fan; the fan-side pair (+Y) is 114 mm apart.
module atx_psu_cutout(depth = 10) {
    psu_holes = [
        [-150/2 + 6,  -86/2 + 6],
        [ 150/2 - 6,  -86/2 + 6],
        [-150/2 + 6,   86/2 - 16],
        [ 150/2 - 30,  86/2 - 6]
    ];
    // Exhaust opening (150mm along X, 86mm along Y before rotation). It keeps clear of each hole by
    // 3.1 mm so the screw heads have wall to clamp; only the last hole is close enough to notch it.
    difference() {
        rbox(150 - 22, 86 - 18, depth, r = 4, center = true);
        for (p = psu_holes)
            translate([p[0], p[1], 0])
                cylinder(h = depth + 1, d = 10, center = true);
    }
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

// =============================================================================
// Keystoned dovetail (live joint). No positive stop.
//
// Local frame, before dt_frame():
//   origin  = seated neck centre (wide section, the mouth plane)
//   +X      = protrusion, neck at x=0, tip at x=depth  (same as dovetail_2d)
//   Y       = width, centred
//   +Z      = insertion direction. z=0 is the seated/wide end (attached to the
//             parent). z=length is the leading tip, narrower by `keystone` on
//             each side. The male travels in +Z as it seats: the narrow tip
//             enters the wide mouth and finishes in the narrow end of the pocket.
//
// `axis` sends local +Z to that world direction. `protrude` sends local +X to
// the tenon direction. The two must be perpendicular principal axes
// ("+x"/"-x"/"+y"/"-y"/"+z"/"-z"; a leading "+" is optional on +x/+y/+z).
// expand=0 is the male. expand>0 grows neck, tip and depth for the female.
//
// Placement (base / wall / lid agents):
//   * Tile grid, base-to-base and lid-to-lid. +X and +Y edges carry males
//     (dt_male_tab). The neighbour's -X / -Y edge gets dt_female_pocket.
//     Column seams (grid_seam_xs): protrude="+x". Row seams (grid_seam_ys):
//     protrude="+y". Insertion is along Z: axis="-z" presses down, "+z" up.
//   * Wall corners: side-panel males into front/rear sockets; press toward
//     centre (see SEAM_CONTRACT.md). Mid-seams engage along the wall normal
//     through wall_t.
//   * Every wall bottom has males (depth ≤ wall_t). The base perimeter has
//     matching females. Build the wall frame first, then press into the base
//     with axis="-z".
// =============================================================================

function dt_axis_vec(axis) =
    axis == "+x" || axis == "x" ? [ 1, 0, 0] :
    axis == "-x"                 ? [-1, 0, 0] :
    axis == "+y" || axis == "y" ? [ 0, 1, 0] :
    axis == "-y"                 ? [ 0,-1, 0] :
    axis == "+z" || axis == "z" ? [ 0, 0, 1] :
    axis == "-z"                 ? [ 0, 0,-1] :
    [0, 0, 0];

function dt_cross(a, b) = [
    a[1] * b[2] - a[2] * b[1],
    a[2] * b[0] - a[0] * b[2],
    a[0] * b[1] - a[1] * b[0]
];

// Full width of the leading section. keystone comes off each side, and the
// tip is kept wider than the neck.
function dt_entry_neck(neck, keystone) = max(0.4, neck - 2 * keystone);
function dt_entry_tip(neck, tip, keystone) =
    max(dt_entry_neck(neck, keystone) + 0.4, tip - 2 * keystone);

// Rotate children so local +Z aligns with `axis` and local +X with `protrude`.
module dt_frame(axis = "+z", protrude = "+x") {
    az = dt_axis_vec(axis);
    ax = dt_axis_vec(protrude);
    ay = dt_cross(az, ax);
    assert(ax * ax > 0.5 && az * az > 0.5,
        "dt_frame: axis and protrude must be +x/-x/+y/-y/+z/-z");
    assert(abs(ax * az) < 1e-6,
        "dt_frame: protrude must be perpendicular to axis");
    multmatrix([
        [ax[0], ay[0], az[0], 0],
        [ax[1], ay[1], az[1], 0],
        [ax[2], ay[2], az[2], 0],
        [0,     0,     0,     1]
    ])
        children();
}

// Unoriented keystone solid (local frame above). Hull of the seated dovetail_2d
// at z=0 and the leading dovetail_2d at z=length.
module dovetail_keystone_local(length, neck = dt_neck, tip = dt_tip, depth = dt_depth,
                               keystone = dt_keystone, expand = 0) {
    eps = 0.02;
    if (length <= eps * 2)
        linear_extrude(height = max(length, eps))
            dovetail_2d(neck, tip, depth, expand);
    else
        hull() {
            linear_extrude(height = eps)
                dovetail_2d(neck, tip, depth, expand);
            translate([0, 0, length - eps])
                linear_extrude(height = eps)
                    dovetail_2d(dt_entry_neck(neck, keystone), dt_entry_tip(neck, tip, keystone),
                                depth, expand);
        }
}

// Oriented keystone solid. expand=0 male section; expand>0 matching female section
// (no mouth breakout -- use dt_female_pocket for the cutter).
module dovetail_keystone(length, neck = dt_neck, tip = dt_tip, depth = dt_depth,
                         keystone = dt_keystone, expand = 0,
                         axis = "+z", protrude = "+x") {
    dt_frame(axis, protrude)
        dovetail_keystone_local(length, neck, tip, depth, keystone, expand);
}

// Male tab. Origin = seated neck centre. Narrow tip lies `length` along `axis`.
module dt_male_tab(length = dt_tab_len, neck = dt_neck, tip = dt_tip, depth = dt_depth,
                   keystone = dt_keystone, axis = "+z", protrude = "+x") {
    dovetail_keystone(length, neck, tip, depth, keystone, expand = 0,
                      axis = axis, protrude = protrude);
}

// Optional extra length past the male's narrow end. false / 0 disables it.
function dt_end_clear_len(end_clear) =
    (end_clear == false) ? 0 : end_clear;

// Female cutter in the local frame. Wide mouth opened by `through` (opposite the
// insertion axis). Optional `end_clear` extends the narrow end so the tenon does
// not bottom; pass 0 or false to omit that extension.
module dt_female_pocket_local(length, neck = dt_neck, tip = dt_tip, depth = dt_depth,
                              keystone = dt_keystone, expand = dt_tol,
                              through = 0.4, end_clear = dt_end_clear) {
    clear = dt_end_clear_len(end_clear);
    union() {
        if (through > 0)
            translate([0, 0, -through])
                linear_extrude(height = through + 0.02)
                    dovetail_2d(neck, tip, depth, expand);
        dovetail_keystone_local(length, neck, tip, depth, keystone, expand);
        if (clear > 0)
            translate([0, 0, length - 0.02])
                linear_extrude(height = clear + 0.02)
                    dovetail_2d(dt_entry_neck(neck, keystone), dt_entry_tip(neck, tip, keystone),
                                depth, expand);
    }
}

// Female pocket cutter. Same origin, axis and protrude as the male it receives.
// Subtract from the female part. The neck face stays open (dovetail_2d cuts through x=0).
// end_clear is optional: default dt_end_clear; 0 or false leaves the pocket at `length`.
module dt_female_pocket(length = dt_tab_len, neck = dt_neck, tip = dt_tip, depth = dt_depth,
                        keystone = dt_keystone, expand = dt_tol,
                        through = 0.4, end_clear = dt_end_clear,
                        axis = "+z", protrude = "+x") {
    dt_frame(axis, protrude)
        dt_female_pocket_local(length, neck, tip, depth, keystone, expand, through, end_clear);
}

// Protruding female post: a bar from the neck plane past the tip, with the pocket
// subtracted. Both the wide mouth and the narrow end are open (no stop). The neck
// face is the open slot the male's parent passes through. Union onto a side-wall
// front/rear edge; the mouth (origin) faces the arriving front/rear wall.
module dt_female_post(length = dt_post_len, neck = dt_neck, tip = dt_tip, depth = dt_depth,
                      keystone = dt_keystone, expand = dt_tol,
                      skin = dt_post_skin, back = dt_post_back,
                      end_clear = dt_end_clear, axis = "+z", protrude = "+x") {
    y0 = -(tip / 2 + expand + skin);
    yw = tip + 2 * (expand + skin);
    xd = depth + expand + back;
    dt_frame(axis, protrude)
        difference() {
            translate([0, y0, 0])
                cube([xd, yw, length]);
            dt_female_pocket_local(length, neck, tip, depth, keystone, expand,
                                   through = 0.4, end_clear = end_clear);
        }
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
