// Interference helper: intersection of two assembly part groups (used by check_interference.sh).
// a / b: any full_assembly(only = ...) group, or "chassis" (base + walls) / "lid" (both lid halves).
// "sweep0".."sweep3": the volume swept by that bay's sled + drive as it is pulled straight out along -Y.
// "door_entry": the door raised to its push-in entry position (hooks through the wall notches).
// "cage_slide": the volume swept by the HDD cage's feet (with the front feet's 45° rear bevels) and base plate as
//   the cage slides left from cage_slide_d right of its seat into the floor pockets. Each foot and the base plate
//   are convex, so hulling them at both ends of the slide gives the exact swept volume. The upper cage is not swept.
// "bosses": the floor M4 insert bosses (shelf_inserts), base flare included.
// lid_dy shifts the lid toward the rear (e.g. 32 = drop-in position before the slide-forward lock).
include <config.scad>
use <assembly.scad>
use <parts/hdd_cage.scad>

a = "cage";
b = "chassis";
lid_dy = 0;

module grp(n) {
    if (n == "chassis") { full_assembly("base"); full_assembly("walls"); }
    else if (n == "lid") translate([0, lid_dy, 0]) { full_assembly("lid_l"); full_assembly("lid_r"); }
    else if (n == "door_entry") translate([0, 0, door_entry_lift]) full_assembly("door");
    else if (n == "bosses") insert_bosses();
    else if (n == "cage_slide") cage_slide_sweep();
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

module cage_slide_sweep() {
    feet = [for (fx = [0, cage_w - 12.0], fy = [0, cage_d - 12.0])
                [fx, (fx == cage_w - 12.0 && fy == 0) ? cage_fr_dy : fy, fy == 0 ? 12.0 + cage_lift : 12.0]];
    translate([cage_x, cage_y, floor_t]) {
        for (f = feet)
            hull() for (dx = [0, cage_slide_d]) translate([dx, 0, 0])
                intersection() {
                    hdd_cage();
                    translate([f[0], f[1], 0]) cube([12.0, f[2], cage_lift]);
                }
        hull() for (dx = [0, cage_slide_d]) translate([dx, 0, cage_lift])
            cube([cage_w, cage_d, cage_wall]);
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
