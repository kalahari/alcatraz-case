// =============================================================================
// Lid beam hook test coupons: short ends of the beam, to try in the slots of the printed wall_front_1 and
// wall_rear_1. Both ends of the beam have the same hook, so each piece fits either wall.
//
// The walls print outer face down, so the ridge's outboard face is an unsupported bridge (16.4 mm) and can sag
// into the space the tooth needs. Each piece has a thinner tooth than the last. Its outer face stays flush with
// the wall; the clearance opens up on the ridge side only.
//
// The number is the clearance between tooth and ridge as drawn, in tenths of a mm. 03 is the beam as designed,
// and fitted best in the printed walls (2026-12-30).
// Prints like the beam: on its side, number up, with the beam's settings.
// =============================================================================

include <../config.scad>
use <lid_beam.scad>

gaps     = [0.3, 0.6, 0.9, 1.2];
stub_n   = 32;       // inner end of the stub, in from the wall's outer face
label_d  = 0.8;
spacing  = 14;       // between parts

ridge_n  = beam_tooth_t + beam_gap;              // the printed walls' ridge: fixed
end_n    = wall_t + wall_top_lip + beam_gap;     // the beam's end face

function label(g) = let(n = round(g * 10)) n < 10 ? str("0", n) : str(n);

// Outline [n, z], as in lid_beam.scad
module beam_stub_2d(gap) {
    polygon(beam_hook_pts(ridge_n - gap));
    translate([end_n, beam_end_z]) square([stub_n - end_n, beam_z1 - beam_end_z]);
}

module beam_stub_print(gap) {
    difference() {
        translate([0, -beam_end_z, 0]) linear_extrude(height = beam_w) beam_stub_2d(gap);
        translate([(end_n + stub_n) / 2, (beam_z1 - beam_end_z) / 2, beam_w - label_d])
            linear_extrude(height = label_d + 1)
                text(label(gap), size = 8,
                     halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }
}

// Seated in a wall, in world coordinates (for checks)
module beam_stub(gap, rear = false) {
    translate([0, rear ? case_d : 0, 0]) mirror([0, rear ? 1 : 0, 0])
        multmatrix([[0, 0, 1, beam_x - beam_w / 2], [1, 0, 0, 0], [0, 1, 0, beam_end_z], [0, 0, 0, 1]])
            beam_stub_print(gap);
}

for (i = [0 : len(gaps) - 1])
    translate([(i % 2) * (stub_n + spacing), floor(i / 2) * (beam_arm_z1 - beam_end_z + spacing), 0])
        beam_stub_print(gaps[i]);
