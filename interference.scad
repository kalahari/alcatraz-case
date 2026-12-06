// Interference helper: intersection of two assembly part groups (used by check_interference.sh).
// a / b: any full_assembly(only = ...) group, or "chassis" / "lid" for both halves.
// lid_dy shifts the lid toward the rear (e.g. 32 = drop-in position before the slide-forward lock).
include <config.scad>
use <assembly.scad>

a = "cage";
b = "chassis";
lid_dy = 0;

module grp(n) {
    if (n == "chassis") { full_assembly("chassis_l"); full_assembly("chassis_r"); }
    else if (n == "lid") translate([0, lid_dy, 0]) { full_assembly("lid_l"); full_assembly("lid_r"); }
    else full_assembly(n);
}

intersection() { grp(a); grp(b); }
