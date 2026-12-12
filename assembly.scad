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
door_lift       = 0;    // Raise front door N mm (0 = locked, door_entry_lift = pushed-in entry position)
pull_sled_0     = 0;    // Pull out drive bay 0 by N mm to show removability
explode         = 0;    // Explode distance (mm)
show_shelf      = false; // Show the VEVOR rack shelf reference model

// only = "all" or one group: "chassis_l", "chassis_r", "sleds", "hdds", "itx", "psu", "serial", "fans",
//        "cage", "door", "lid_l", "lid_r", "shelf" (used by section_xz.scad to color each part's cut profile)
// sled_i = -1 for all bays, or a bay index to emit only that sled / drive (used by interference.scad)
module full_assembly(only = "all", sled_i = -1) {
    function want(g) = only == "all" || only == g;
    // 2 Chassis Halves (Left + Right)
    if (want("chassis_l"))
    color("#424242")
    translate([-explode, 0, 0])
        chassis_half("left");

    if (want("chassis_r"))
    color("#4a4a4a")
    translate([explode, 0, 0])
        chassis_half("right");

    // 4 Front-Removable 3.5" HDD Sleds + Mock Drives (live in the left half → follow left explode)
    if (show_sleds) {
        for (i = [0 : hdd_count - 1]) if (sled_i < 0 || sled_i == i) {
            pull = (i == 0) ? pull_sled_0 : 0;
            bx = cage_x + cage_wall + i * sled_pitch + (sled_pitch - (hdd_w + 2*sled_gap + 2*sled_wall)) / 2;
            translate([-explode + bx, cage_y - pull, floor_t + cage_base_z]) {
                if (want("sleds"))
                color("#1976d2")
                    hdd_sled();
                if (show_components && want("hdds")) {
                    translate([sled_wall + sled_gap, 0, sled_rail_h])
                        mock_hdd_35();
                }
            }
        }
    }

    // Mock Internal Components
    if (show_components) {
        // Radxa ROCK 5 ITX (straddles the seam; keep world-fixed during explode)
        if (want("itx"))
        translate([itx_x, itx_y, floor_t + itx_standoff_h])
            mock_rock5_itx();

        // ASRock CL-550B ATX PSU (Vertical, Front-Right → follow right explode)
        if (want("psu"))
        translate([explode + psu_x, psu_y, floor_t + psu_pad_h])
            mock_asrock_cl550b();

        // Adafruit FT232H serial console adapter on its front-right mount (right half)
        if (want("serial"))
        translate([explode + ser_pcb_x0, ser_pcb_y0, ser_pcb_z0])
            mock_ft232h();

        // 2x Rear 120mm Exhaust Fans (left fan with left half, right fan with right half)
        if (want("fans")) {
        translate([-explode + cage_x + cage_w / 2, case_d - wall_t - fan_thickness / 2 - 1, floor_t + inner_h / 2])
            mock_fan_120();
        translate([explode + rear_fan2_cx, case_d - wall_t - fan_thickness / 2 - 1, floor_t + inner_h / 2 - rear_fan2_drop])
            mock_fan_120();
        }
    }

    // Separate 4-Bay HDD cage (lives in the left half → follow left explode)
    if (show_cage && want("cage")) {
        color("#5d4037")
        translate([-explode + cage_x, cage_y, floor_t])
            hdd_cage();
    }

    // VEVOR rack shelf reference (shown with show_shelf, or when requested by name)
    if ((show_shelf && only == "all") || only == "shelf")
        translate([case_w / 2 - shelf_inner_w / 2, shelf_y0, 0])
            mock_vevor_shelf();

    // Front Drive Bay Door (stepped hooks behind the front wall lugs)
    if (show_door && want("door")) {
        color("#37474f")
        translate([door_x0 - explode, 0, door_z0 + door_lift])
            hdd_door();
    }

    // Removable Top Lid (small Z lift when exploded so inverted lid rails stay readable)
    if (show_lid) {
        translate([0, 0, case_h - lid_t + (explode > 0 ? 12 : 0)]) {
            if (want("lid_l"))
            color("#616161")
            translate([-explode, 0, 0])
                lid_half("left");
            if (want("lid_r"))
            color("#686868")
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
