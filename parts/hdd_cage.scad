// =============================================================================
// 4-Bay Vertical 3.5" HDD Cage (Recessed Behind Front Door)
// Features top & bottom catch notches for tool-less pinch-latch sleds
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

// Standalone cage part. Local origin = bottom of the feet (sits on the chassis floor at floor_t).
// Stack (bottom to top): 4 feet -> base plate -> drive bays -> riser walls -> capture plate.
// The capture plate is pressed on by pads hanging from the lid, so the cage is held in place by the top.
module hdd_cage() {
    riser_h = cage_cap_top - (cage_base_z + cage_h);
    union() {
        // Feet (elevate the cage so drives can be pulled out easily)
        // Front-right foot is set back by cage_fr_dy to clear ITX standoff C
        for (fx = [0, cage_w - 12.0], fy = [0, cage_d - 12.0]) {
            fy_eff = (fx == cage_w - 12.0 && fy == 0) ? cage_fr_dy : fy;
            translate([fx, fy_eff, 0]) cube([12.0, 12.0, cage_lift]);
        }
        // 45-deg bevel on the rear of the front legs so they print support-free with the rear on the build plate
        for (fx = [0, cage_w - 12.0]) {
            translate([fx, (fx == cage_w - 12.0) ? cage_fr_dy : 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = 12.0)
                        polygon([
                            [11.5, 0],
                            [12.0, 0],
                            [12.0 + cage_lift, cage_lift],
                            [12.0 + cage_lift, cage_lift + 0.5],
                            [11.5, cage_lift + 0.5]
                        ]);
        }
        // Base plate
        translate([0, 0, cage_lift]) cube([cage_w, cage_d, cage_wall]);
        // Drive bays
        translate([0, 0, cage_base_z]) hdd_bay();
        // Riser side walls + center reinforcement wall up to the capture plate
        for (sx = [0, (cage_w - cage_wall) / 2, cage_w - cage_wall]) {
            translate([sx, 0, cage_base_z + cage_h - 0.5]) cube([cage_wall, cage_d, riser_h + 0.5]);
        }
        // Capture plate (lid pads press on its top surface)
        translate([0, 0, cage_cap_top - cage_wall]) cube([cage_w, cage_d, cage_wall]);
    }
}

// Drive bay body (sled slots, rails, catch notches, vents)
module hdd_bay() {
    bay_w = sled_pitch;
    rail_guide_h = 3.0;

    difference() {
        union() {
            // Left and Right outer cage walls
            cube([cage_wall, cage_d, cage_h]);
            translate([cage_w - cage_wall, 0, 0])
                cube([cage_wall, cage_d, cage_h]);

            // Top plate (with airflow cutouts)
            translate([0, 0, cage_h - cage_wall])
                cube([cage_w, cage_d, cage_wall]);

            // Internal guide ribs on floor and ceiling between each bay + 4th set on inside of right wall
            for (gx = [for (i = [1 : hdd_count - 1]) cage_wall + i * bay_w - cage_guide_w / 2,
                       cage_w - cage_wall - cage_guide_w]) {
                // Bottom guide rib
                translate([gx, 0, 0])
                    cube([cage_guide_w, cage_d, rail_guide_h]);
                // Top guide rib
                translate([gx, 0, cage_h - cage_wall - rail_guide_h])
                    cube([cage_guide_w, cage_d, rail_guide_h]);
            }

            // Front top & bottom catch bars for pinch-latch teeth
            translate([0, -5.0, cage_h - cage_wall])
                cube([cage_w, 5.0, cage_wall]);
            translate([0, -5.0, -cage_wall])
                cube([cage_w, 5.0, cage_wall]);

            // Rear top & bottom backstop lips (flush with rear face for support-free printing;
            // stops sleds at Y = 151.5 mm, 0.5 mm behind their locked 151.0 mm depth)
            stop_d = cage_d - (hdd_l + 4.0) - 0.5;
            stop_h = 10.0;
            translate([0, cage_d - stop_d, 0])
                cube([cage_w, stop_d, stop_h]);
            translate([0, cage_d - stop_d, cage_h - cage_wall - stop_h])
                cube([cage_w, stop_d, stop_h]);
        }

        // Top airflow vents
        for (i = [0 : hdd_count - 1]) {
            bx = cage_wall + i * bay_w + bay_w / 2;
            translate([bx, cage_d / 2, cage_h - cage_wall / 2])
                slot_vent(bay_w - 8, cage_d - 28, slot_w = 4.0, pitch = 7.5, depth = cage_wall + 4);
        }

        // Side wall airflow cutouts
        for (sx = [0, cage_w - cage_wall]) {
            translate([sx + cage_wall / 2, cage_d / 2, cage_h / 2])
                rotate([0, 90, 0])
                    slot_vent(cage_h - 28, cage_d - 36, slot_w = 6.0, pitch = 11.0, depth = cage_wall + 4);
        }

        // Pinch-latch catch indents (45-deg V-grooves matching the sled's triangular teeth)
        indent_h  = sled_rail_h / 2 + 0.2; // 1.8 mm deep (0.2 mm clearance over 1.6 mm tooth)
        indent_cy = -2.5;                  // Centered on the 5 mm catch bar (matches sled tooth Y = -2.5)
        for (i = [0 : hdd_count - 1]) {
            bx = cage_wall + i * bay_w + bay_w / 2;
            // Top indent (cut upward into underside of top catch bar)
            translate([bx - 6.0, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = 12.0)
                        polygon([
                            [indent_cy - indent_h, cage_h - cage_wall - 0.1],
                            [indent_cy + indent_h, cage_h - cage_wall - 0.1],
                            [indent_cy + indent_h, cage_h - cage_wall],
                            [indent_cy,            cage_h - cage_wall + indent_h],
                            [indent_cy - indent_h, cage_h - cage_wall]
                        ]);
            // Bottom indent (cut downward into top of bottom catch bar)
            translate([bx - 6.0, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = 12.0)
                        polygon([
                            [indent_cy - indent_h, 0.1],
                            [indent_cy + indent_h, 0.1],
                            [indent_cy + indent_h, 0],
                            [indent_cy,            -indent_h],
                            [indent_cy - indent_h, 0]
                        ]);
        }
    }
}
