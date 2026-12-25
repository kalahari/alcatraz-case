// Interference helper: intersection of two assembly part groups (used by check_interference.sh).
// a / b: any full_assembly(only = ...) group, or "chassis" (base + walls) / "lid" (all lid tiles).
// "sweep0".."sweep3": the volume swept by that bay's sled + drive as it is pulled straight out along -Y.
// "door_entry": the door raised to its push-in entry position (hooks through the wall notches).
// "above": a device standing on the lid, as wide as the case and reaching forward to the rack ear face.
// "cage_drop": the whole HDD cage at 2 mm steps along its straight drop from above the walls to its seat.
// "bosses": the floor M4 insert bosses (shelf_inserts), base flare included.
// lid_dz raises the lid above its seat, to check positions along the straight drop-in from above.
include <config.scad>
use <assembly.scad>
use <parts/hdd_cage.scad>

a = "cage";
b = "chassis";
lid_dz = 0;

module grp(n) {
    if (n == "chassis") { full_assembly("base"); full_assembly("walls"); }
    else if (n == "lid") translate([0, 0, lid_dz]) { full_assembly("lid_l"); full_assembly("lid_r"); }
    else if (n == "door_entry") translate([0, 0, door_entry_lift]) full_assembly("door");
    else if (n == "above") translate([0, shelf_y0, case_h]) cube([case_w, case_d, 44]);
    else if (n == "bosses") insert_bosses();
    else if (n == "cage_drop") cage_drop_sweep();
    else if (len(n) == 6 && str(n[0], n[1], n[2], n[3], n[4]) == "sweep") sled_sweep(ord(n[5]) - 48);
    else full_assembly(n);
}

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

module cage_drop_sweep() {
    for (dz = [0 : 2 : case_h])
        translate([cage_x, cage_y, floor_t + dz]) hdd_cage();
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
