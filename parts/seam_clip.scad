// =============================================================================
// Seam clip: a loose U-shaped piece that holds a wall-top mid-seam closed from inside the case.
//
// Made for the seam above the drive door's right corner (wall_front_0 / wall_front_1), where there is only room for
// one small dovetail. It fits any mid-seam with the same key pad, if nothing else is in the way.
//
// The key pad is the thickened block of wall-top lip around a mid key. It is split down the middle by the seam, so
// a clip gripping both of its sides pulls the two panels together along the wall:
//   base   under the pad
//   sides  up both ends of the pad, stopping below the lip
//   back   across the pad's inner face, stopping below the lid's core
// It slides on from inside the case or up from below, and only friction holds it, so the fit matters. The inside
// width is marked on the base. The pad is key_pad_mid (13.8) wide as drawn.
//
// Prints base down without supports; the layers run round the U.
// =============================================================================

include <../config.scad>
use <wall_key.scad>

clip_widths  = [13.7, 13.8, 13.9, 14.0];   // Inside widths on offer
clip_side_t  = 4.0;    // Side thickness (X)
clip_back_t  = 3.2;    // Back thickness
clip_base_t  = 4.0;    // Base thickness
clip_wall_gap = 0.2;   // Short of the wall plate
clip_lip_gap = 0.4;    // Sides stop this far below the lip, so the base can seat against the pad
clip_lid_gap = 0.4;    // Back stops this far below the lid's core
clip_lead    = 0.4;    // Lead-in chamfers on the gripping faces, at the open front and the top
clip_label_d = 0.6;

clip_n0   = wall_t + clip_wall_gap;                    // 3.4: open front, in from the wall's outer face
clip_n1   = wall_t + wall_top_lip;                     // 9.2: pad's inner face
clip_side_h = key_pad_t - wall_top_lip_t - clip_lip_gap;   // 3.2: sides above the base
clip_back_h = key_pad_t - lid_core_drop - clip_lid_gap;    // 2.4: back above the base
assert(clip_side_h > 2 && clip_back_h > 2, "no room for the seam clip under the lip and lid");
// The pad's underside is lid_seat_z - key_pad_t. The drive door's opening must stay clear below the base.
assert(lid_seat_z - key_pad_t - clip_base_t >= sled_open_z1 + 1, "seam clip must stay above the drive door opening");

// u along the wall from the seam, n in from the wall's outer face, z = 0 at the bed (underside of the base)
module seam_clip(width) {
    w = width / 2;
    e = 0.01;
    difference() {
        union() {
            translate([-w - clip_side_t, clip_n0, 0])
                cube([width + 2 * clip_side_t, clip_n1 + clip_back_t - clip_n0, clip_base_t + clip_back_h]);
            for (s = [0, 1]) mirror([s, 0, 0])
                translate([w, clip_n0, 0]) cube([clip_side_t, clip_n1 - clip_n0, clip_base_t + clip_side_h]);
        }
        // Space for the pad
        translate([-w, clip_n0 - 1, clip_base_t]) cube([width, clip_n1 - clip_n0 + 1, 10]);
        // Lead-ins: open front, then top
        translate([0, 0, clip_base_t]) linear_extrude(height = 10)
            polygon([[-w - clip_lead - e, clip_n0 - e], [w + clip_lead + e, clip_n0 - e], [w, clip_n0 + clip_lead], [-w, clip_n0 + clip_lead]]);
        translate([0, clip_n1, clip_base_t + clip_side_h]) rotate([90, 0, 0]) linear_extrude(height = clip_n1 - clip_n0 + 1)
            polygon([[-w, -clip_lead], [w, -clip_lead], [w + clip_lead + e, e], [-w - clip_lead - e, e]]);
        translate([0, (clip_n0 + clip_n1) / 2, clip_base_t - clip_label_d]) linear_extrude(height = clip_label_d + 1)
            text(str(width, width == floor(width) ? ".0" : ""), size = 4, halign = "center", valign = "center",
                 font = "Liberation Sans:style=Bold");
    }
}

// Seated above the drive door, in world coordinates (for checks)
module seam_clip_seated(width = key_pad_mid) {
    key_frame(["mid", "front", wall_front_seam_xs[0], false])
        translate([0, 0, -key_pad_t - clip_base_t]) seam_clip(width);
}

module seam_clip_set() {
    for (i = [0 : len(clip_widths) - 1])
        translate([(i - (len(clip_widths) - 1) / 2) * 32, -(clip_n0 + clip_n1 + clip_back_t) / 2, 0]) seam_clip(clip_widths[i]);
}

seam_clip_set();
