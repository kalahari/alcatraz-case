// X/Z-plane section of the full assembly through the front-right HDD cage foot.
// mode = "slab"    -> flat profile at cut_y, each part in its own color
// mode = "cutaway" -> everything in front of cut_y removed (3D, view from the front)
include <config.scad>
use <assembly.scad>

mode  = "slab";
foot  = 12.0;
cut_y = cage_y + cage_fr_dy + foot / 2;   // Mid-depth of the front-right foot (world Y ≈ 48.7)

// [group, slab color] (groups match full_assembly(only = ...))
groups = [
    ["base",      "#9e9e9e"],
    ["walls",     "#bdbdbd"],
    ["keys",      "#ef6c00"],
    ["beam",      "#c0a000"],
    ["lid_l",     "#757575"],
    ["lid_r",     "#8a8a8a"],
    ["cage",      "#d84315"],
    ["sleds",     "#1976d2"],
    ["hdds",      "#455a64"],
    ["door",      "#00897b"],
    ["itx",       "#2e7d32"],
    ["psu",       "#6a1b9a"],
    ["fans",      "#f9a825"],
];

// Flat profile at cut_y, re-extruded as a thin XZ slab so each part keeps its own color
module profile() {
    translate([0, cut_y, 0]) rotate([90, 0, 0]) linear_extrude(height = 0.5, center = true)
        projection(cut = true) rotate([-90, 0, 0]) translate([0, -cut_y, 0]) children();
}

if (mode == "slab") {
    for (g = groups) color(g[1]) profile() full_assembly(only = g[0]);
} else {
    intersection() {
        full_assembly();
        translate([-50, cut_y, -50]) cube([case_w + 100, case_d + 100, case_h + 100]);
    }
}
