// Interference helper: intersection of two assembly part groups (used by check_interference.sh).
// a / b: any full_assembly(only = ...) group, or "chassis" / "lid" for both halves.
// "sweep0".."sweep3": the volume swept by that bay's sled + drive as it is pulled straight out along -Y.
// "door_entry": the door raised to its push-in entry position (hooks through the wall notches).
// "bolts": washer clearance (case_bolt_washer_d) swept along each floor bolt slot, 4 mm tall on the floor.
// lid_dy shifts the lid toward the rear (e.g. 32 = drop-in position before the slide-forward lock).
include <config.scad>
use <assembly.scad>

a = "cage";
b = "chassis";
lid_dy = 0;

module grp(n) {
    if (n == "chassis") { full_assembly("chassis_l"); full_assembly("chassis_r"); }
    else if (n == "lid") translate([0, lid_dy, 0]) { full_assembly("lid_l"); full_assembly("lid_r"); }
    else if (n == "door_entry") translate([0, 0, door_entry_lift]) full_assembly("door");
    else if (n == "bolts") bolt_clearance();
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

module bolt_clearance() {
    for (s = case_bolt_slots) {
        p = case_bolt_pos(s);
        hull() for (dx = [-1, 1] * (case_bolt_slot_l - m4_hole_d) / 2)
            translate([p[0] + dx, p[1], floor_t]) cylinder(h = 4, d = case_bolt_washer_d);
    }
}
