// =============================================================================
// Lid <-> Case Wall-Rail Dovetail Fit Test Coupon
// Cut straight from the real right side wall (male tenon + 45° brace) and the right lid half
// (L-skirt + female mortise), over a 24 mm stretch of the middle locking segment, so the fit
// matches the printed parts exactly at lid_rail_tol (config.scad).
// Slide the lid piece onto the wall piece from either end along the rail.
// The clearance is cut entirely into the lid mortise, so the wall piece (male, labelled "M") is the
// same at every lid_rail_tol; the lid piece (female) carries a label tab stamped with its clearance.
// -D 'show="male"' or -D 'show="female"' exports one piece on its own; -D lid_rail_tol=0.15 etc. sets the fit.
// The right side is used because the left-wall rail sits beside the lid's HDD cage capture rib.
// =============================================================================

include <../config.scad>
use <chassis.scad>
use <lid.scad>

cp_y0   = lid_seg_start + 2 * lid_seg_slide + 3;  // 75: inside locking segment 1 (Y 72..102)
cp_len  = 24.0;                                  // Rail length (Y)
cp_xw   = 24.0;                                  // Width taken in from the outer wall face (X)
cp_z0   = lid_seat_z - 18.0;                      // Wall piece bottom (below the 45° brace)
foot_t  = 3.0;                                    // Wall piece foot plate (keeps the thin wall slice upright)
foot_w  = 16.0;                                   // Foot reach in from the outer wall face
gap     = 8.0;                                    // Spacing between the two pieces on the plate
tab_w   = 10.0;                                   // Lid piece label tab, past the cut edge (X)
show    = "all";                                  // "all", "male" (wall piece) or "female" (lid piece)

// Two-decimal label text (str(0.10) would print "0.1")
function fmt2(x) = let(c = round(x * 100)) str(floor(c / 100), ".", (c % 100 < 10) ? "0" : "", c % 100);

// Wall piece, mirrored so the outer wall face is at X = 0 and the case interior is +X;
// rail along Y from 0, foot bottom on Z = 0.
module wall_piece() {
    translate([0, 0, foot_t])
        mirror([1, 0, 0])
            translate([-case_w, -cp_y0, -cp_z0])
                intersection() {
                    chassis_half("right");
                    translate([case_w - cp_xw, cp_y0, cp_z0])
                        cube([cp_xw + 1, cp_len, lid_seat_z - cp_z0 + 1]);
                }
    difference() {
        cube([foot_w, cp_len, foot_t + 0.01]);
        // Debossed "M" label on the foot top, inside the wall (the male doesn't depend on lid_rail_tol)
        translate([wall_t + (foot_w - wall_t) / 2 + 1.5, cp_len / 2, foot_t - 0.6])
            rotate([0, 0, 90])
                linear_extrude(height = 1.0)
                    text("M", size = 3.5, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold");
    }
}

// Lid piece, flipped so the lid's top face is on the bed (as the lid prints), same X convention.
module lid_piece() {
    translate([0, cp_len, lid_t])
        rotate([180, 0, 0])
            mirror([1, 0, 0])
                translate([-case_w, -cp_y0, 0])
                    intersection() {
                        lid_half("right");
                        translate([case_w - cp_xw, cp_y0, -20])
                            cube([cp_xw + 1, cp_len, lid_t + 21]);
                    }
    // Label tab continuing the lid plate past the cut edge, clear of the skirt and mortise
    difference() {
        translate([cp_xw - 0.01, 0, 0]) cube([tab_w + 0.01, cp_len, lid_t]);
        translate([cp_xw + tab_w / 2, cp_len / 2, lid_t - 0.6])
            rotate([0, 0, 90])
                linear_extrude(height = 1.0)
                    text(fmt2(lid_rail_tol), size = 3.5, halign = "center", valign = "center",
                         font = "Liberation Sans:style=Bold");
    }
}

if (show != "female") wall_piece();
if (show != "male") translate([show == "all" ? cp_xw + gap : 0, 0, 0]) lid_piece();
