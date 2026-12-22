// Spacing of neighbouring dovetails (run by check_dovetails.sh).
// Each part lists its joint footprints at their widest (tip width, full depth). Any two in the same
// part must be at least dt_min_gap apart: overlapping pockets merge and cut the floor or wall between
// them loose. Echoes one DT line per group, plus one per pair that is too close.
include <config.scad>
use <parts/base.scad>
use <parts/lid.scad>
use <parts/wall.scad>

groups = [
    ["base",       base_dt_boxes()],
    ["lid",        lid_dt_boxes()],
    ["wall_front", wall_dt_boxes("front")],
    ["wall_rear",  wall_dt_boxes("rear")],
    ["wall_left",  wall_dt_boxes("left")],
    ["wall_right", wall_dt_boxes("right")]
];

// Clear distance between two boxes along whichever axis separates them; negative = overlap.
function box_gap(a, b) = max(max(a[1], b[1]) - min(a[2], b[2]), max(a[3], b[3]) - min(a[4], b[4]));

for (g = groups) {
    b = g[1];
    assert(len(b) > 1, str(g[0], " lists no dovetails"));
    gaps = [for (i = [0 : len(b) - 2], j = [i + 1 : len(b) - 1]) [box_gap(b[i], b[j]), b[i][0], b[j][0]]];
    bad = [for (p = gaps) if (p[0] < dt_min_gap - 0.001) p];
    for (p = bad)
        echo(str("DT   ", g[0], ": ", p[1], " / ", p[2], p[0] < 0 ? " overlap" : str(" are only ", p[0], " mm apart")));
    echo(str("DT ", len(bad) == 0 ? "ok" : "FAIL", " ", g[0], ": ", len(b), " dovetails, ", let(m = min([for (p = gaps) p[0]])) m < 0 ? "some overlap" : str("smallest gap ", m, " mm")));
}
cube(1);   // something to export
