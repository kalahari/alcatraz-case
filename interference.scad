// Interference helper: intersection of two assembly part groups (used by check_interference.sh).
// a / b: any full_assembly(only = ...) group, or "chassis" (base + walls) / "lid" (all lid tiles).
// "sweep0".."sweep3": the volume swept by that bay's sled + drive as it is pulled straight out along -Y.
// "door_entry": the door raised to its push-in entry position (hooks through the wall notches).
// "above": a device standing on the lid, as wide as the case and reaching forward to the rack ear face.
// "cage_drop" (a only): the whole HDD cage at 2 mm steps along its straight drop from above the walls to its
//   seat. drop_k / drop_n split the steps between runs: run k of n takes every n-th step.
// "seam_clip": the clip on the key pad above the drive door, at the pad's drawn width.
// "bosses": the floor M4 insert bosses (shelf_inserts), base flare included.
// "psu_out": the PSU, with its raised AC socket and a psu_guard_t thick fan guard, at steps along its way out past the wall-top lips:
//   up over its stops, forward and left, then straight up.
// "base_c0_r0", "lid_c0_r0", "wall_front_0", "wall_left_0" ..: one shell part, for checks against its neighbours.
// a == b gives the group itself, which check_interference.sh uses to confirm that no group is empty.
// Any other name stops with an error.
// lid_dz raises the lid above its seat, to check positions along the straight drop-in from above.
include <config.scad>
use <assembly.scad>
use <parts/hdd_cage.scad>
use <parts/base.scad>
use <parts/wall.scad>
use <parts/lid.scad>
use <parts/seam_clip.scad>

a = "cage";
b = "chassis";
lid_dz = 0;
drop_k = 0;
drop_n = 1;

assembly_groups = ["base", "walls", "keys", "beam", "lid_l", "lid_r", "cage", "sleds", "hdds", "door",
                   "itx", "psu", "serial", "fans", "sensor", "shelf"];
shell_parts = concat(
    [for (t = ["base", "lid"], c = [0 : grid_nx - 1], r = [0 : grid_ny - 1]) str(t, "_c", c, "_r", r)],
    [for (s = ["front", "rear"], i = [0 : 2]) str("wall_", s, "_", i)],
    [for (s = ["left", "right"], i = [0 : 1]) str("wall_", s, "_", i)]);
special_groups = ["chassis", "lid", "seam_clip", "door_entry", "above", "bosses", "cage_drop", "psu_out", "sweep0", "sweep1", "sweep2", "sweep3"];

function has(list, n) = len([for (g = list) if (g == n) 1]) > 0;
for (n = [a, b])
    assert(has(concat(assembly_groups, shell_parts, special_groups), n), str("unknown part group \"", n, "\""));
assert(b != "cage_drop" || a == b, "cage_drop must be a, not b");

module grp(n) {
    if (n == "chassis") { full_assembly("base"); full_assembly("walls"); }
    else if (n == "lid") translate([0, 0, lid_dz]) { full_assembly("lid_l"); full_assembly("lid_r"); }
    else if (n == "door_entry") translate([0, 0, door_entry_lift]) full_assembly("door");
    else if (n == "above") translate([0, shelf_y0, case_h]) cube([case_w, case_d, 44]);
    else if (n == "seam_clip") seam_clip_seated();
    else if (n == "bosses") insert_bosses();
    else if (n == "psu_out") psu_out_path();
    else if (len(n) == 6 && str(n[0], n[1], n[2], n[3], n[4]) == "sweep") sled_sweep(ord(n[5]) - 48);
    else if (has(shell_parts, n)) shell_part(n);
    else full_assembly(n);
}

module shell_part(n) {
    for (c = [0 : grid_nx - 1], r = [0 : grid_ny - 1]) {
        if (n == str("base_c", c, "_r", r)) base_tile(c, r);
        if (n == str("lid_c", c, "_r", r)) translate([0, 0, lid_seat_z]) lid_tile(c, r);
    }
    for (i = [0 : 2]) {
        if (n == str("wall_front_", i)) wall_front(i);
        if (n == str("wall_rear_", i)) wall_rear(i);
    }
    for (i = [0 : 1]) {
        if (n == str("wall_left_", i)) wall_left(i);
        if (n == str("wall_right_", i)) wall_right(i);
    }
}

if (a == "cage_drop")
    // Each step is intersected on its own: merging all the cages first takes minutes.
    for (dz = [2 * drop_k : 2 * drop_n : case_h])
        intersection() {
            translate([cage_x, cage_y, cage_z0 + dz]) hdd_cage();
            if (b != a) grp(b); else translate([0, 0, -1]) cube([case_w, case_d, 3 * case_h]);
        }
else
    intersection() { grp(a); grp(b); }

// Every cross-section of a sled passes through every Y in front of the seated sled when it is pulled
// out, so the swept volume there is the sled's XZ silhouette extruded from the cage front (cage_y)
// to just outside the case (Y = -1). The door is assumed removed first.
module sled_sweep(i) {
    rotate([90, 0, 0]) translate([0, 0, -cage_y]) linear_extrude(height = cage_y + 1)
        projection() rotate([-90, 0, 0]) {
            full_assembly("sleds", i);
            full_assembly("hdds", i);
        }
}

module psu_out_path() {
    steps = concat(
        [for (z = [0.5 : 0.5 : psu_out_up]) [0, 0, z]],
        [for (i = [1 : 8]) [-psu_out_left * i / 8, -psu_out_fwd * i / 8, psu_out_up]],
        [for (z = [psu_out_up + 2 : 4 : case_h]) [-psu_out_left, -psu_out_fwd, z]]);
    for (d = steps)
        translate(d) translate([psu_x, psu_y, floor_t + psu_pad_h]) {
            cube([psu_w, psu_d, psu_h]);
            translate([(psu_w - psu_ac_w) / 2, psu_d - 0.1, psu_ac_z0])
                cube([psu_ac_w, psu_ac_proud + 0.1, psu_ac_z1 - psu_ac_z0]);
            translate([-psu_guard_t, psu_d / 2, psu_h / 2]) rotate([0, 90, 0]) cylinder(h = psu_guard_t + 0.1, d = 124);
        }
}

module insert_bosses() {
    for (s = shelf_inserts) {
        p = shelf_insert_pos(s);
        translate([p[0], p[1], floor_t]) {
            cylinder(h = shelf_insert_boss_z - floor_t, d = shelf_insert_boss_d);
            cylinder(h = 2, d1 = shelf_insert_boss_d + 4, d2 = shelf_insert_boss_d);
        }
    }
}
