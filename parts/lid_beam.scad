// =============================================================================
// Lid support beam: one loose piece, front to back under the lid's X = 216 column
// seam, where the four centre tiles meet. The seam tapers let every tile hang from
// the lift ears, but leave lid_c2_r0 with nothing below it, so the beam carries the
// centre of the lid when something stands on the case.
//
// Each end is a hook, dropped in along -z:
//   arm    passes over a ridge in the wall-top lip and rests on it (beam_ridge_z)
//   tooth  hangs down outboard of the ridge, through the wall plate, and ends flush
//          with the outside face. The wall can't move outward past it.
// The beam's own end face stands just inside the lip, so the wall can't lean in.
//
// The whole beam is one outline in the Y-Z plane, beam_w thick. It prints on its
// side with no overhangs, and the layers run round the hooks and along the beam.
//
// The beam is beam_h deep in the middle. Both ends step up at 45 degrees: the rear to
// pass over the right rear fan, the front to let cables run along the front wall. The
// rear's shallow part is longer, so the beam only fits one way round.
//
// Two pairs of zip-tie slots in the rear half hold a USB temperature sensor (tsens_*).
//
// Hook section at the front wall, n = in from the outside face:
//
//      n=0      4.2     9.2
//       +----------------+          beam_arm_z1
//       |  arm           +--------  beam_z1 (under the lid's core)
//       |      +-----------+
//       |      | |ridge  | |        beam_ridge_z
//       | tooth| |       | | body
//       +------+ |       | |
// =============================================================================

include <../config.scad>
use <../lib/markings.scad>

beam_lip_n = wall_t + wall_top_lip;          // 9.2: the lip's inner edge, in from the wall's outer face
beam_end_n = beam_lip_n + beam_gap;          // 9.5: beam body starts here
beam_ridge_n = beam_tooth_t + beam_gap;      // 4.5: ridge's outboard face
beam_tooth_z0 = beam_ridge_z - beam_tooth_h; // 151: tooth tip
beam_slot_z0 = beam_tooth_z0 - beam_gap;     // 155.7: slot floor. The tooth never touches it

// Hook outline [n, z], one end, overlapping 2 mm into the body. tooth = tooth thickness (parts/beam_test.scad varies it)
function beam_hook_pts(tooth = beam_tooth_t) = let(c = beam_fillet, t = 0.6) [
    [beam_end_n + 2, beam_z1], [beam_lip_n, beam_z1], [beam_lip_n, beam_arm_z1], [0, beam_arm_z1],
    [0, beam_tooth_z0], [tooth - t, beam_tooth_z0], [tooth, beam_tooth_z0 + t],   // lead-in on the tip
    [tooth, beam_ridge_z - c], [tooth + c, beam_ridge_z],                         // filled corners beside the ridge
    [beam_end_n - c, beam_ridge_z], [beam_end_n, beam_ridge_z - c], [beam_end_n + 2, beam_ridge_z - c]
];

// Slot outline [n, z]: everything above and outboard of the ridge, open at the top and both faces
function beam_slot_pts() = let(c = beam_fillet + 0.2, top = lid_seat_z + 1) [
    [-1, top], [-1, beam_slot_z0], [beam_ridge_n, beam_slot_z0],
    [beam_ridge_n, beam_ridge_z - c], [beam_ridge_n + c, beam_ridge_z],
    [beam_lip_n - c, beam_ridge_z], [beam_lip_n, beam_ridge_z - c], [beam_lip_n + 1, beam_ridge_z - c],
    [beam_lip_n + 1, top]
];

// Extrude a [y, z] outline along X, w wide about the beam's centre
module beam_extrude(w) {
    translate([beam_x - w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = w) children();
}

// Map local [n, z] to one wall, still 2D [y, z]
module beam_end_2d(rear) {
    translate([rear ? case_d : 0, 0]) mirror([rear ? 1 : 0, 0]) children();
}

module lid_beam_2d() {
    z_deep = beam_z1 - beam_h;
    step = beam_end_z - z_deep;              // 45 degree step up at each end
    polygon([[beam_end_n, beam_z1], [beam_end_n, beam_end_z],
             [beam_front_y, beam_end_z], [beam_front_y + step, z_deep],
             [beam_step_y - step, z_deep], [beam_step_y, beam_end_z],
             [case_d - beam_end_n, beam_end_z], [case_d - beam_end_n, beam_z1]]);
    for (rear = [false, true]) beam_end_2d(rear) polygon(beam_hook_pts());
}

// Zip-tie slots for the temperature sensor, straight through along X (upright holes as printed)
module beam_sensor_slots() {
    for (y = tsens_ys, s = [-1, 1])
        translate([beam_x, y, tsens_z + s * (tsens_gap + tsens_slot_h) / 2])
            cube([beam_w + 2, tsens_slot_w, tsens_slot_h], center = true);
}

// Seated beam in world coordinates
module lid_beam() {
    difference() {
        beam_extrude(beam_w) lid_beam_2d();
        mark_beam();
        beam_sensor_slots();
    }
}

// Beam as printed: on its left side, marking up
module lid_beam_print() {
    multmatrix([[0, 1, 0, -case_d / 2], [0, 0, 1, -beam_z1], [1, 0, 0, beam_w / 2 - beam_x], [0, 0, 0, 1]]) lid_beam();
}

// Thicker lip around each slot, ridge included; union onto the front / rear wall
module beam_socket_pad(side) {
    beam_extrude(beam_w + 2 * (beam_tol + beam_pad_skin))
        beam_end_2d(side == "rear")
            translate([wall_t - 0.5, beam_slot_z0 - beam_floor_t])
                square([wall_top_lip + 0.5, lid_seat_z - beam_slot_z0 + beam_floor_t]);
}

// Slot cutter; subtract from the front / rear wall
module beam_socket(side) {
    beam_extrude(beam_w + 2 * beam_tol) beam_end_2d(side == "rear") polygon(beam_slot_pts());
}

lid_beam_print();
