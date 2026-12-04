// =============================================================================
// Hinged Perforated Front Drive Bay Door
// Covers recessed 4-bay HDD sleds & front SATA data/power connectors
// Uses a 1.75mm filament or M3 hinge pin on the left + snap-catch on the right
// =============================================================================

include <../config.scad>
use <../lib/primitives.scad>

door_w = cage_w - 2 * cage_wall + 8.0;   // 142.0 mm (overlaps front cutout slightly)
door_h = cage_h + 14.0;                  // 125.6 mm
door_t = 3.2;

module hdd_door() {
    difference() {
        union() {
            // Main door panel (origin at left hinge axis X=0, Y=0, Z=0)
            translate([0, -door_t, 0])
                rbox(door_w, door_t, door_h, r = 2.0);

            // Left hinge knuckles (2x knuckles, mate with chassis hinge bosses)
            for (hz = [16, door_h - 32]) {
                translate([0, -door_t / 2, hz])
                    cylinder(h = 16.0, d = 6.5);
            }

            // Right-side finger pull lip
            translate([door_w - 6.0, -door_t - 6.0, door_h / 2 - 20.0])
                rbox(6.0, 7.0, 40.0, r = 1.5);

            // Right-side friction snap-catch nub (engages front wall edge)
            translate([door_w - 5.0, 0, door_h / 2 - 8.0])
                cube([3.0, 4.5, 16.0]);
        }

        // Perforated vertical airflow vents across the door
        translate([door_w / 2, -door_t / 2, door_h / 2])
            rotate([90, 0, 0])
                slot_vent(door_w - 22, door_h - 24, slot_w = 5.0, pitch = 9.0, depth = door_t + 4);

        // Hinge pin bore (2.2mm for 1.75mm filament or M2/M3 pin)
        translate([0, -door_t / 2, -1])
            cylinder(h = door_h + 2, d = 2.2);
    }
}
