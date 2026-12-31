// =============================================================================
// Alcatraz Case - Master Assembly & Part Export Entrypoint (4U Compact)
//
// The live case is the 2×4 grid: base tiles, ten wall panels, wall-top keys, lid beam, lid tiles.
//
// CLI export examples:
//   openscad -D 'part="base_c0_r0"'    -o stl/base_c0_r0.stl assembly.scad
//   openscad -D 'part="wall_front_0"'  -o stl/wall_front_0.stl assembly.scad
//   openscad -D 'part="lid_c0_r0"'     -o stl/lid_c0_r0.stl assembly.scad
//   openscad -D 'part="sled"'          -o stl/hdd_sled.stl assembly.scad
// =============================================================================

include <config.scad>
use <lib/components.scad>
use <parts/base.scad>
use <parts/wall.scad>
use <parts/wall_key.scad>
use <parts/lid_beam.scad>
use <parts/hdd_sled.scad>
use <parts/hdd_door.scad>
use <parts/lid.scad>
use <parts/hdd_cage.scad>

// --- Selector ---
// "assembly"
// "base_c0_r0" .. "base_c3_r1"
// "wall_front_0" .. "wall_front_2", "wall_rear_0" .. "wall_rear_2"
// "wall_front_1_text" (second-colour inlay, in the same coordinates as "wall_front_1")
// "wall_left_0", "wall_left_1", "wall_right_0", "wall_right_1"
// "lid_c0_r0" .. "lid_c3_r1", plus "lid_l" / "lid_r" preview groupings (lid_half)
// "wall_key_mid", "wall_key_corner_a", "wall_key_corner_b"
// "wall_key_mid_10", "wall_key_mid_15" (looser mid keys for the seam above the drive door)
// "lid_beam", "sled", "door", "cage"
part = "assembly";

// --- Assembly Display Toggles ---
show_components = true;
show_lid        = true;
show_sleds      = true;
show_door       = true;
show_cage       = true;
door_lift       = 0;    // Raise front door N mm (0 = locked, door_entry_lift = pushed-in entry position)
pull_sled_0     = 0;    // Pull out drive bay 0 by N mm to show removability
explode         = 0;    // Explode distance (mm). Separates each base/wall/lid tile.
show_shelf      = false; // Show the VEVOR rack shelf reference model

// only = "all" or one group: "base", "walls", "keys", "beam", "sleds", "hdds", "itx", "psu", "serial", "fans",
//        "sensor", "cage", "door", "lid_l", "lid_r", "shelf"
// "chassis" is not a group; interference.scad draws base + walls for that name.
// sled_i = -1 for all bays, or a bay index to emit only that sled / drive (used by interference.scad)
module full_assembly(only = "all", sled_i = -1) {
    function want(g) = only == "all" || only == g;
    // Per-tile offsets from grid centre so neighbouring seams open when explode > 0.
    // Wall faces step past the outermost base/lid tile so they stay outside the envelope.
    function ex_dx(c) = (c - (grid_nx - 1) / 2) * explode;
    function ex_dy(r) = (r - (grid_ny - 1) / 2) * explode;
    wall_out_x = ((grid_nx - 1) / 2 + 1) * explode;
    wall_out_y = ((grid_ny - 1) / 2 + 1) * explode;

    if (want("base"))
    for (c = [0 : grid_nx - 1], r = [0 : grid_ny - 1])
        color("#424242")
        translate([ex_dx(c), ex_dy(r), 0])
            base_tile(c, r);

    if (want("walls")) {
        for (i = [0 : 2]) {
            color(["#5f7f90", "#7494a6", "#9ebed0"][i])
            translate([(i - 1) * 1.5 * explode, -wall_out_y, 0])
                wall_front(i);
            color(["#6a6248", "#7c7356", "#a09572"][i])
            translate([(i - 1) * 1.5 * explode, wall_out_y, 0])
                wall_rear(i);
        }
        color("#fafafa")
        translate([0, -wall_out_y, 0])
            wall_front_1_text();
        for (r = [0 : 1]) {
            color(["#4d6b4d", "#6a8a6a"][r])
            translate([-wall_out_x, ex_dy(r), 0])
                wall_left(r);
            color(["#6b4d4d", "#8a6a6a"][r])
            translate([wall_out_x, ex_dy(r), 0])
                wall_right(r);
        }
    }

    // Wall-top keys. They span two panels, so an exploded view leaves them out.
    if (want("keys") && explode == 0)
        color("#ef6c00") wall_keys();

    // Beam under the lid's centre seam, resting in the front and rear wall lips
    if (want("beam"))
        color("#f9a825")
        translate([0, 0, explode / 2])
            lid_beam();

    // 4 Front-Removable 3.5" HDD Sleds + Mock Drives
    if (show_sleds) {
        for (i = [0 : hdd_count - 1]) if (sled_i < 0 || sled_i == i) {
            pull = (i == 0) ? pull_sled_0 : 0;
            bx = cage_x + cage_wall + i * sled_pitch + (sled_pitch - (hdd_w + 2*sled_gap + 2*sled_wall)) / 2;
            translate([bx, cage_y - pull, cage_z0 + cage_base_z]) {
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
        if (want("itx"))
        translate([itx_x, itx_y, itx_z0])
            mock_rock5_itx();

        if (want("psu"))
        translate([psu_x, psu_y, floor_t + psu_pad_h])
            mock_asrock_cl550b();

        if (want("serial"))
        translate([ser_pcb_x0, ser_pcb_y0, ser_pcb_z0])
            mock_ft232h();

        if (want("sensor"))
            translate([0, 0, explode / 2]) mock_temp_sensor();

        if (want("fans")) {
        translate([cage_x + cage_w / 2, case_d - wall_t - fan_thickness / 2 - 1, floor_t + inner_h / 2])
            mock_fan_120();
        translate([rear_fan2_cx, case_d - wall_t - fan_thickness / 2 - 1, floor_t + inner_h / 2])
            mock_fan_120();
        }
    }

    // Separate 4-Bay HDD cage
    if (show_cage && want("cage")) {
        color("#5d4037")
        translate([cage_x, cage_y, cage_z0])
            hdd_cage();
    }

    // VEVOR rack shelf reference (shown with show_shelf, or when requested by name)
    if ((show_shelf && only == "all") || only == "shelf")
        translate([case_w / 2 - shelf_inner_w / 2, shelf_y0, 0])
            mock_vevor_shelf();

    // Front Drive Bay Door (stepped hooks behind the front wall lugs)
    if (show_door && want("door")) {
        color("#37474f")
        translate([door_x0, 0, door_z0 + door_lift])
            hdd_door();
    }

    // Removable lid tiles. The rim's underside is z=0 in the lid file; seat it on lid_seat_z.
    // lid_l / lid_r group the left / right tiles (split at X=216) for section views.
    if (show_lid) {
        for (c = [0 : grid_nx - 1], r = [0 : grid_ny - 1]) {
            half = (c < 2) ? "lid_l" : "lid_r";
            if (want(half))
            color(["#616161", "#686868", "#707070", "#787878"][c])
            translate([ex_dx(c), ex_dy(r), lid_seat_z + explode])
                lid_tile(c, r);
        }
    }
}

// One grid part by its export name. Unknown names emit nothing.
module grid_part() {
    for (c = [0 : grid_nx - 1], r = [0 : grid_ny - 1]) {
        if (part == str("base_c", c, "_r", r))
            base_tile(c, r);
        if (part == str("lid_c", c, "_r", r))
            lid_tile(c, r);
    }
    for (i = [0 : 2]) {
        if (part == str("wall_front_", i))
            wall_front(i);
        if (part == str("wall_rear_", i))
            wall_rear(i);
    }
    for (r = [0 : 1]) {
        if (part == str("wall_left_", r))
            wall_left(r);
        if (part == str("wall_right_", r))
            wall_right(r);
    }
}

// --- Dispatch ---
if (part == "assembly") {
    full_assembly();
} else if (part == "sled") {
    hdd_sled();
} else if (part == "door") {
    hdd_door();
} else if (part == "lid_l") {
    lid_half("left");
} else if (part == "lid_r") {
    lid_half("right");
} else if (part == "wall_front_1_text") {
    wall_front_1_text();
} else if (part == "wall_key_mid") {
    wall_key("mid");
} else if (part == "wall_key_mid_10") {
    wall_key_loose(0.10, dots = 1);
} else if (part == "wall_key_mid_15") {
    wall_key_loose(0.15, dots = 2);
} else if (part == "wall_key_corner_a") {
    wall_key("corner_a");
} else if (part == "wall_key_corner_b") {
    wall_key("corner_b");
} else if (part == "lid_beam") {
    lid_beam_print();
} else if (part == "cage") {
    hdd_cage();
} else {
    grid_part();
}
