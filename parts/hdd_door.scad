// =============================================================================
// Front Drive Bay Door (Perforated, Stepped Hook Attachment)
// Covers recessed 4-bay HDD sleds & front SATA data/power connectors.
// Three 25 mm hook segments on each side edge hook behind matching lugs on the
// inside of the front wall (see parts/chassis.scad). Raise the door to the entry
// position, push it in through the wall notches, then lower it so each hook head
// sits behind its lug. A foot on the bottom edge rests on the sill.
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

// Hook geometry in door-local X (door left edge = 0)
hook_stem_t = 1.6;                                        // Hook stem thickness (X)
hook_stem_l = sled_open_x0 - door_x0;                     // Left stem, opening side (3.5)
hook_head_l = sled_open_x0 - door_lug_w - door_x0;        // Left head outer edge, over the lug (0.5)
hook_stem_r = sled_open_x1 - hook_stem_t - door_x0;       // Right stem, opening side (136.9)
hook_out_r  = sled_open_x1 - door_x0;                     // Right stem outer edge (138.5)
hook_head_r = sled_open_x1 + door_lug_w - door_x0;        // Right head outer edge, over the lug (141.5)

module hdd_door() {
    vent_margin = 11.0;                                       // Solid margin on outer left/right edges
    spine_w     = door_handle_tip + 3.0;                      // Solid center spine backing the dovetail handle (17 mm)
    vent_half_w = (door_w - 2 * vent_margin - spine_w) / 2;   // Width of each vent bank (51.5 mm)

    union() {
        // Perforated panel (origin: left edge X=0, inside face Y=0)
        difference() {
            // Main door panel (outer face at Y = -door_t, inside face at Y = 0).
            // Corner radius must stay below half the panel thickness (door_t / 2 = 1.6) or rrect() overshoots.
            translate([0, -door_t, 0])
                rbox(door_w, door_t, door_h, r = 1.0);

            // Perforated vertical airflow vents on either side of the center handle spine
            for (sx = [-1, 1]) {
                translate([door_w / 2 + sx * (spine_w / 2 + vent_half_w / 2), -door_t / 2, door_h / 2])
                    rotate([90, 0, 0])
                        slot_vent(vent_half_w, door_h - 24, slot_w = 5.0, pitch = 9.0, depth = door_t + 4);
            }
        }

        // Full-height center dovetail handle on the outer face (matches lid rail dovetail profile)
        translate([door_w / 2, -door_t, 0])
            linear_extrude(height = door_h)
                rotate([0, 0, -90])
                    dovetail_2d(neck = door_handle_neck, tip = door_handle_tip, depth = door_handle_d);

        // Foot on the bottom edge, inside the sled opening; rests on the sill when locked
        translate([hook_stem_l, 0, 0])
            cube([sled_open_x1 - sled_open_x0, door_t, door_foot_h]);

        // Hook segments on both side edges. Added after the vents so the vent cuts never reach them.
        for (lz = door_seg_local) {
            // Left hook: stem through the opening, head reaching inside the case over the left lug
            translate([0, 0, lz])
                linear_extrude(height = door_seg_len)
                    polygon([
                        [hook_stem_l,                0],
                        [hook_stem_l + hook_stem_t,  0],
                        [hook_stem_l + hook_stem_t,  door_head_y1],
                        [hook_head_l,                door_head_y1],
                        [hook_head_l,                door_head_y0],
                        [hook_stem_l,                door_head_y0]
                    ]);

            // Right hook: mirror image over the right lug
            translate([0, 0, lz])
                linear_extrude(height = door_seg_len)
                    polygon([
                        [hook_stem_r,  0],
                        [hook_out_r,   0],
                        [hook_out_r,   door_head_y0],
                        [hook_head_r,  door_head_y0],
                        [hook_head_r,  door_head_y1],
                        [hook_stem_r,  door_head_y1]
                    ]);
        }
    }
}
