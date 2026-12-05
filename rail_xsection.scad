// Cross-section helper for lid↔chassis wall-rail previews (used by render.sh).
include <config.scad>
use <parts/chassis.scad>
use <parts/lid.scad>

which = "both"; // "chassis", "lid", "both"

module slab() {
    translate([-3, 22, lid_seat_z - 14])
        cube([24, 0.5, 22]);
}

if (which == "chassis") {
    intersection() { chassis_half("left"); slab(); }
} else if (which == "lid") {
    intersection() { translate([0, 0, lid_seat_z]) lid_half("left"); slab(); }
} else {
    intersection() {
        union() {
            chassis_half("left");
            translate([0, 0, lid_seat_z]) lid_half("left");
        }
        slab();
    }
}
