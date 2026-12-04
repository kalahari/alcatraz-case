// =============================================================================
// Alcatraz Case - Master Assembly & Part Export Entrypoint (4U Compact)
//
// CLI Export examples:
//   openscad -D 'part="left"'  -o stl/chassis_left.stl assembly.scad
//   openscad -D 'part="right"' -o stl/chassis_right.stl assembly.scad
//   openscad -D 'part="sled"'  -o stl/hdd_sled.stl assembly.scad
// =============================================================================

include <config.scad>
use <lib/components.scad>
use <parts/chassis.scad>
use <parts/hdd_sled.scad>
use <parts/hdd_door.scad>
use <parts/lid.scad>
use <parts/hdd_cage.scad>

// --- Selector ---
// "assembly", "left", "right", "sled", "door", "lid_l", "lid_r", "cage"
part = "assembly";

// --- Assembly Display Toggles ---
show_components = true;
show_lid        = true;
show_sleds      = true;
show_door       = true;
show_cage       = true;
door_open_angle = 0;    // Swing front HDD door open (0 = closed, 110 = open)
pull_sled_0     = 0;    // Pull out drive bay 0 by N mm to show removability
explode         = 0;    // Explode distance (mm)

module full_assembly() {
    // 2 Chassis Halves (Left + Right)
    color("#424242")
    translate([-explode, 0, 0])
        chassis_half("left");

    color("#4a4a4a")
    translate([explode, 0, 0])
        chassis_half("right");

    // 4 Front-Removable 3.5" HDD Sleds + Mock Drives
    if (show_sleds) {
        for (i = [0 : hdd_count - 1]) {
            pull = (i == 0) ? pull_sled_0 : 0;
            bx = cage_x + cage_wall + i * sled_pitch + (sled_pitch - (hdd_w + 2*sled_gap + 2*sled_wall)) / 2;
            translate([bx, cage_y - pull, floor_t + cage_base_z + 1.0]) {
                color("#1976d2")
                    hdd_sled();
                if (show_components) {
                    translate([sled_wall + sled_gap, 2.0, sled_rail_h])
                        mock_hdd_35();
                }
            }
        }
    }

    // Mock Internal Components
    if (show_components) {
        // Radxa ROCK 5 ITX
        translate([itx_x, itx_y, floor_t + itx_standoff_h])
            mock_rock5_itx();

        // ASRock CL-550B ATX PSU (Vertical, Front-Right)
        translate([psu_x, psu_y, floor_t + psu_pad_h])
            mock_asrock_cl550b();

        // 2x Rear 120mm Exhaust Fans
        translate([cage_x + cage_w / 2, case_d - wall_t - fan_thickness / 2 - 1, floor_t + inner_h / 2])
            mock_fan_120();
        translate([itx_x + itx_w / 2, case_d - wall_t - fan_thickness / 2 - 1, floor_t + inner_h / 2])
            mock_fan_120();
    }

    // Separate 4-Bay HDD cage (feet on the floor, captured by the lid)
    if (show_cage) {
        color("#5d4037")
        translate([cage_x, cage_y, floor_t])
            hdd_cage();
    }

    // Hinged Front Drive Bay Door
    if (show_door) {
        color("#37474f")
        translate([cage_x + cage_wall - 4.0 - explode, 0, floor_t])
            rotate([0, 0, -door_open_angle])
                hdd_door();
    }

    // Removable Vented Top Lid
    if (show_lid) {
        translate([0, 0, case_h - lid_t + explode * 1.5]) {
            color("#616161", 0.92)
            translate([-explode, 0, 0])
                lid_half("left");
            color("#686868", 0.92)
            translate([explode, 0, 0])
                lid_half("right");
        }
    }
}

// --- Dispatch ---
if (part == "assembly") {
    full_assembly();
} else if (part == "left") {
    chassis_half("left");
} else if (part == "right") {
    chassis_half("right");
} else if (part == "sled") {
    hdd_sled();
} else if (part == "door") {
    hdd_door();
} else if (part == "lid_l") {
    lid_half("left");
} else if (part == "lid_r") {
    lid_half("right");
} else if (part == "cage") {
    hdd_cage();
}
