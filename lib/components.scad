// =============================================================================
// Component Ghost / Fit-Check Models (4U Compact-Depth Layout)
// Radxa ROCK 5 ITX, ASRock CL-550B PSU (vertical), 3.5" SATA HDDs, 120mm Fans, VEVOR rack shelf
// =============================================================================

include <../config.scad>
use <primitives.scad>

module mock_rock5_itx() {
    // PCB
    color("#1b5e20", 0.9)
    cube([itx_w, itx_d, itx_pcb_t]);

    // Rear I/O block (facing FRONT): connector faces 0.445" from the ATX datum, 1.14 mm past the board edge,
    // within the aperture and the board's width
    color("#b0bec5", 0.9)
    translate([max(io_cutout_x_offset + 2, 0), itx_holes[1][1] - 0.445 * atx_in, itx_pcb_t])
        cube([min(io_cutout_x_offset + io_cutout_w - 2, itx_w) - max(io_cutout_x_offset + 2, 0), 24, 38]);

    // RK3588 CPU + Active Heatsink
    color("#37474f", 0.9)
    translate([65, 55, itx_pcb_t])
        cube([65, 65, 32]);

    // 4x SATA connectors (rear/left area)
    color("#212121", 0.9)
    translate([10, 125, itx_pcb_t])
        cube([16, 36, 12]);

    // 24-pin ATX power header
    color("#eceff1", 0.9)
    translate([152, 85, itx_pcb_t])
        cube([12, 52, 14]);
}

module mock_asrock_cl550b() {
    // Vertical PSU body: 86mm (X) x 140mm (Y) x 150mm (Z)
    color("#263238", 0.85)
    cube([psu_w, psu_d, psu_h]);

    // Raised AC socket and switch on the REAR face (+Y)
    color("#111111", 0.95)
    translate([(psu_w - psu_ac_w) / 2, psu_d - 0.01, psu_ac_z0])
        cube([psu_ac_w, psu_ac_proud, psu_ac_z1 - psu_ac_z0]);

    // 120mm intake fan on the LEFT face (-X), drawing case air (PSU rotated 180 deg about Y)
    color("#455a64", 0.9)
    translate([-0.01, psu_d / 2, psu_h / 2])   // flush with the face
        rotate([0, 90, 0])
            cylinder(h = 1, d = 120);

    // Non-modular cable bundle exiting FRONT (-Y) into open front-right bay. Centred where the ATX12V design guide
    // puts the harness: 33 mm from the fan face, 16 mm from the bottom with the fan facing left.
    color("#ff6f00", 0.6)
    translate([33 - 12, -35, 16 - 10])
        cube([24, 35, 20]);
}

module mock_hdd_35() {
    // Vertical 3.5" HDD: 26.1 (X) x 147 (Y) x 101.6 (Z)
    color("#546e7a", 0.85)
    cube([hdd_w, hdd_l, hdd_h]);

    // SATA data + power connector block facing FRONT (-Y) for tool-less front access!
    color("#212121", 0.95)
    translate([4, -14, 10])
        cube([12, 14, 46]);
}

module mock_fan_120() {
    color("#37474f", 0.75)
    difference() {
        cube([fan_size, fan_thickness, fan_size], center = true);
        rotate([90, 0, 0])
            cylinder(h = fan_thickness + 2, d = fan_bore_d, center = true);
    }
}

// VEVOR 2U 14" rack shelf (reference only; mounting holes not modelled).
// The rack ears are flush with the front lip and span the side wall height (ear holes not modelled).
// Origin: front edge of the shelf, inner left side wall face, top of the shelf surface (Z = 0).
// The curled front lip is modelled as a solid block of its outer envelope.
module mock_vevor_shelf() {
    color("#9e9e9e", 0.6) {
        // Shelf floor (below the surface the case sits on) with its 8 groups of front-to-back slots
        difference() {
            translate([-shelf_t, 0, -shelf_t])
                cube([shelf_inner_w + 2 * shelf_t, shelf_d, shelf_t]);
            for (g = [0, 1], k = [0 : shelf_slot_n - 1], y0 = shelf_slot_y0)
                translate([shelf_slot_cx(g, k) - shelf_x0, y0 + shelf_slot_l / 2, -shelf_t / 2])
                    rbox(shelf_slot_w, shelf_slot_l, shelf_t + 2, r = shelf_slot_w / 2 - 0.1, center = true);
        }
        // Front curled lip envelope
        cube([shelf_inner_w, shelf_lip_d, shelf_lip_h]);
        // Rear straight lip
        translate([0, shelf_d - shelf_t, 0])
            cube([shelf_inner_w, shelf_t, shelf_rear_lip_h]);
        // Rack ears: front face flush with the lip, reaching shelf_ear_w out from each side wall's inner face
        for (ex = [-shelf_ear_w, shelf_inner_w])
            translate([ex, 0, -shelf_t])
                cube([shelf_ear_w, shelf_t, shelf_side_h + shelf_t]);
        // Side walls: full height for the front section, sloping down to the back, rounded rear top corner
        for (sx = [-shelf_t, shelf_inner_w])
            translate([sx, 0, 0])
                rotate([90, 0, 90])   // profile (depth, height) -> (Y, Z), extruded along +X
                    linear_extrude(height = shelf_t)
                        hull() {
                            polygon([[0, 0], [shelf_d, 0], [0, shelf_side_h], [shelf_side_flat_d, shelf_side_h]]);
                            translate([shelf_d - shelf_side_r, shelf_side_h_rear - shelf_side_r])
                                circle(r = shelf_side_r);
                        }
    }
}

// Adafruit FT232H breakout (#2264, USB-C), on edge: PCB in the YZ plane, back face at X = 0, USB edge at Y = 0,
// bottom edge at Z = 0, components on +X. The receptacle face sits ser_usb_overhang in front of the edge.
module mock_ft232h() {
    color("#0d47a1", 0.9)
        cube([ser_pcb_t, ser_pcb_l, ser_pcb_w]);
    color("#cfd8dc", 0.95)
        translate([ser_pcb_t, -ser_usb_overhang, (ser_pcb_w - ser_usb_w) / 2])
            cube([ser_usb_h, ser_usb_l, ser_usb_w]);
    // FT232H chip, I2C switch and Stemma QT connector envelope
    color("#212121", 0.9)
        translate([ser_pcb_t, 12, 4])
            cube([4.5, ser_pcb_l - 13, ser_pcb_w - 8]);
}

// Space for a USB temperature sensor or probe strapped to the lid beam's right side, in world coordinates
module mock_temp_sensor() {
    color("#e53935", 0.8)
    translate([beam_x + beam_w / 2, (tsens_ys[0] + tsens_ys[1] - tsens_l) / 2, tsens_z - tsens_gap / 2])
        cube([tsens_out, tsens_l, tsens_gap]);
}
