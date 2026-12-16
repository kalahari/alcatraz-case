// Cross-section helper for lid bead ↔ wall groove previews (used by render.sh).
include <config.scad>
use <parts/wall.scad>
use <parts/lid.scad>

which = "both"; // "wall", "lid", "both"

// Thin slab through the left side lock, mid-depth of the case.
module slab() {
    translate([-8, case_d / 2 - 0.25, lid_seat_z - 10])
        cube([20, 0.5, 16]);
}

if (which == "wall") {
    intersection() { wall_left(0); slab(); }
} else if (which == "lid") {
    intersection() {
        translate([0, 0, lid_seat_z]) lid_tile(0, 0);
        slab();
    }
} else {
    intersection() {
        union() {
            wall_left(0);
            translate([0, 0, lid_seat_z]) lid_tile(0, 0);
        }
        slab();
    }
}
