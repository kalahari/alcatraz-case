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

// Rectangle with 45-deg chamfered corners (leg c)
module crect(w, d, c) {
    polygon([[c, 0], [w - c, 0], [w, c], [w, d - c], [w - c, d], [c, d], [0, d - c], [0, c]]);
}

// Box with 45-deg chamfered vertical edges (leg c)
module cbox(w, d, h, c) {
    linear_extrude(height = h) crect(w, d, c);
}

// Material to remove for a 45-deg chamfer (leg c) along the perimeter edge of a
// w×d footprint at height z. up = false chamfers a bottom edge (part above z);
// up = true a top edge (part below z). corner is the vertical-corner chamfer
// leg on that footprint (0 = square corners). Anything outside the footprint
// within c of z goes too.
module cbox_edge_chamfer_cut(w, d, c, z, up = false, corner = c) {
    difference() {
        translate([-1, -1, up ? z - c - 0.5 : z - 0.5])
            cube([w + 2, d + 2, c + 1]);
        hull() {
            translate([0, 0, up ? z : z - 1])
                linear_extrude(height = 1)
                    offset(delta = -c)
                        if (corner > 0) crect(w, d, corner);
                        else square([w, d]);
            translate([0, 0, up ? z - c - 1 : z + c])
                linear_extrude(height = 1)
                    if (corner > 0) crect(w, d, corner);
                    else square([w, d]);
        }
    }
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
    // Extra zip-tie holes above the top row and below the bottom row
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
// dt_stop_h / lid_stop_h / dt_stop_trim are not read.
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

module lid_rail_wall_shell_xz(expand = 0, inner = undef) {
    // L-shaped female: outer skirt flush with lid edge + inner jaw with 45° gusset to the lid.
    // inner: offset of the jaw's mortise-side face from the neck (defaults to expand). Entry-notch
    // cutters pass a smaller value so the notch also clears that face (expand grows it the wrong way).
    T   = lid_rail_tip;
    N   = lid_rail_neck;
    D   = lid_rail_d;
    hw  = lid_rail_house;
    lip = lid_rail_lip;
    e   = expand;
    n1  = (T + N) / 2;
    ni  = n1 + (is_undef(inner) ? e : inner);
    jaw_z = D + lip + e;                 // hanging depth of the inner jaw
    jaw_x = T + hw + e;                  // jaw tip (case-side of mortise wall)
    // Outer face at -wall_t → world x = 0 / case_w (flush with lid); do not expand past the lid
    // Inner face: 45° from jaw tip up to the lid (run = rise) for strength
    polygon([
        [-wall_t,            0.2],
        [ jaw_x + jaw_z,     0.2],                 // top of 45° gusset at lid underside
        [ jaw_x,            -jaw_z],               // jaw tip
        [ ni,               -jaw_z],
        [ ni,               -D],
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
        lid_rail_wall_shell_xz(expand = expand, inner = lid_rail_tol - (expand - lid_rail_tol));
}

// Rear-wall entry cutter matching the centre capture-block outer profile (jaws + 45° gussets).
module lid_rail_ctr_entry_notch_y(xc, y0, y1, expand = lid_rail_tol + 0.2) {
    translate([xc, y1, lid_seat_z])
        rotate([90, 0, 0])
            linear_extrude(height = y1 - y0)
                lid_rail_ctr_shell_xz(expand = expand);
}

// Trim the lid skirts' rear outer corners to the case's 45-deg vertical corner chamfers (leg edge_chamfer).
module lid_rear_corner_chamfer_cut(z0 = -lid_rail_d - lid_rail_lip - 1, h = lid_rail_d + lid_rail_lip + lid_t + 2) {
    c = edge_chamfer;
    for (m = [0, 1])
        translate([m * case_w, 0, z0])
            mirror([m, 0, 0])
                linear_extrude(height = h)
                    polygon([[-1, case_d - c - 1], [c + 1, case_d + 1], [-1, case_d + 1]]);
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
    // Tenon only; the chassis supports it with a 45° gusset back to the wall (lid_rail_ctr_gusset_y)
    lid_rail_ctr_tenon_xz(expand);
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

// 45° gusset under a freestanding centre male, neck-wide, from its free end (y_free, neck height)
// back down to the inner wall face (y_wall). Prints support-free with the chassis floor-down.
// drop: how far the gusset reaches down the wall (default = run, i.e. 45°; smaller = shallower slope).
// tie_d > 0: zip-tie hole through the gusset (along X) near its base, teardrop-peaked so it prints
// support-free, with tie_web of material to the wall and to the sloped underside.
// through: carry the gusset this far past y_wall (e.g. wall_t to fill the wall's entry notch under the neck).
module lid_rail_ctr_gusset_y(xc, y_free, y_wall, drop = undef, tie_d = 0, tie_web = 2.0, through = 0) {
    L  = is_undef(drop) ? abs(y_wall - y_free) : drop;
    s  = sign(y_wall - y_free);
    zt = lid_seat_z - lid_rail_d + 0.05;     // overlaps the tenon neck slightly
    r  = tie_d / 2;
    // Hole centre: tie_web + r off the wall, tie_web + r clear of the underside slope (run L over |y_wall - y_free|)
    run = abs(y_wall - y_free);
    hy  = y_wall - s * (tie_web + r);
    hz  = (zt - L) + (tie_web + r) * L / run + (tie_web + r) * sqrt(1 + pow(L / run, 2));
    difference() {
        translate([xc - lid_ctr_neck / 2, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = lid_ctr_neck)
                    polygon([
                        [y_free,               zt],
                        [y_wall + s * max(0.5, through), zt],
                        [y_wall + s * max(0.5, through), zt - L],
                        [y_wall,               zt - L]   // bottom edge slopes from (y_free, zt) to here
                    ]);
        if (tie_d > 0)
            translate([xc - lid_ctr_neck / 2 - 1, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = lid_ctr_neck + 2)
                        translate([hy, hz]) {
                            circle(r = r, $fn = 32);
                            rotate(45) square(r);    // 45° peak on top (teardrop)
                        }
    }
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

// =============================================================================
// Lid skirt bead / wall outer-face groove (stubs).
// The lid agent extrudes segments; this is the profile only. Drop the beads
// through the gaps, then slide lid_seg_slide so they enter the grooves.
//
// 2D profile is in the XY plane: x = 0 at the wall outer face, +x toward the
// skirt, y = up (centred). The groove cuts into the wall (negative x).
// expand=0 is the male bead (roots 0.4 mm into the skirt). expand>0 is the
// groove cutter (same bulb, grown, opened through the outer face).
// lid_bead_segment / lid_groove_segment extrude it along Y from y0 to y1
// (y1 > y0), centreline at world Z = z. Same rotate as dovetail_run_y.
// =============================================================================

module lid_bead_xz(expand = 0) {
    n = lid_bead_neck / 2 + expand;
    t = lid_bead_tip / 2 + expand;
    d = lid_bead_depth + expand;
    polygon([
        [ 0.4, -n],
        [-d,   -t],
        [-d,    t],
        [ 0.4,  n]
    ]);
}

module lid_groove_xz(tol = lid_bead_tol) {
    lid_bead_xz(expand = tol);
}

module lid_bead_segment(y0, y1, z = 0, expand = 0) {
    translate([0, y1, z])
        rotate([90, 0, 0])
            linear_extrude(height = y1 - y0)
                lid_bead_xz(expand);
}

module lid_groove_segment(y0, y1, z = 0, tol = lid_bead_tol) {
    lid_bead_segment(y0, y1, z = z, expand = tol);
}
