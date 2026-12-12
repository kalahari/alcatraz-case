# Alcatraz Case

A 3D-printable, fully enclosed **4U compact-depth rack-server case** designed in parametric OpenSCAD. It sits on a **VEVOR 2U 14" 19" rack shelf** and is engineered to print on a **Bambu Lab X2D** with hardwareless dovetail joinery, front-accessible I/O and drives, and front-to-back cooling.

![Front 3/4 Isometric View](renders/preview_front_iso.png)

---

## Target Hardware

| Component | Model / Spec | Placement & Orientation |
| :--- | :--- | :--- |
| **Motherboard** | Radxa ROCK 5 ITX (Mini-ITX, 170 × 170 mm) | Front-center on 10 mm M3 standoffs; its standard I/O shield clips into an ATX-spec aperture in the front wall |
| **Power Supply** | ASRock Challenger CL-550B (ATX, 86 × 140 × 150 mm) | Rear-right, standing vertically on a `1 mm` cradle; AC inlet on the rear, cables exit forward, 120 mm intake faces the right-wall vent |
| **Storage** | 4 × 3.5" SATA HDDs | Front-left in a standalone elevated cage with tool-less front-removable pinch-latch sleds behind a sliding perforated door |
| **Cooling** | 2 × 120 mm × 25 mm fans | Rear exhaust (M4 mounting holes + outer zip-tie holes) |
| **Front Control** | 16 mm momentary power button | Front panel |
| **Serial Console** | Adafruit FT232H breakout (#2264, USB-C) | Front-right, on edge behind a front-wall USB-C opening right of the ITX I/O; wired to the board's debug UART header |
| **Rack Mount** | VEVOR 2U 14" 19" rack shelf | Case rests on the shelf; another device sits directly on top of the lid |

---

## Bill of Materials

The printed case, lid, cage, sleds, and door assemble **without fasteners**. The items below are everything else needed to complete the server.

### Target electronics
| Qty | Item | Notes |
| ---: | :--- | :--- |
| 1 | Radxa ROCK 5 ITX (Mini-ITX) | Mounts on 4× M3 standoffs; I/O faces front. Fit its I/O shield from inside the case before the board |
| 1 | ASRock Challenger CL-550B ATX PSU (or equivalent 86 × 140 × 150 mm ATX) | Vertical, rear-facing AC inlet, fan facing into the case (left) |
| 4 | 3.5" SATA HDDs | Side-mount in the sleds (snap-in capture tabs; screws optional) |
| 4 | SATA data cables | Board has 4× SATA |
| — | SATA power from PSU | Typically via PSU SATA power leads / breakout |

### Cooling & front panel
| Qty | Item | Notes |
| ---: | :--- | :--- |
| 2 | 120 × 120 × 25 mm case fans | Rear exhaust; M4 holes + outer zip-tie holes |
| 1 | 16 mm momentary metal panel-mount power button with LED ring | e.g. NOYITO 16 mm; LED rated 3–6 V / ≤20 mA. Wire `POWER SW` to `PWR_ON`/`PWR_GND` and `POWER LED±` to `PWR_LED±` on the ROCK 5 ITX `F_PANEL` header |
| 1 *(optional)* | 3 mm status LED + resistor/leads | Front panel has a 3 mm hole; board also exposes `HDD_LED±` on `F_PANEL` if you want drive-activity indication |
| 1 | Adafruit FT232H breakout, USB-C version (#2264) | Serial console on the front panel (the video console doesn't work on the current kernel). Solder 3 leads to a 3-pin 2.54 mm female housing for the ROCK 5 ITX `DEBUG UART` header: header GND → `GND`, header TX (pin 2) → `D1` (RX), header RX (pin 3) → `D0` (TX). Leave the `I2C Mode` switch **off** and don't connect 5 V. Open it at `1500000 8N1`, no flow control |

### Fasteners
| Qty | Item | Notes |
| ---: | :--- | :--- |
| 4 | M3 heat-set inserts, `4.5 mm` OD × `6 mm` long (`4.3 mm` hole) | Press into the Mini-ITX floor standoffs |
| 4 | M3 × 6–8 mm screws | Motherboard to standoffs |
| 4 | M2 heat-set inserts, `3.0 mm` OD × `4 mm` long (`2.8 mm` hole, `4.3 mm` deep) + M2 × 6 mm screws | FT232H breakout to its standoff ribs. Press the inserts in from the **back** (plate) face before fitting the ITX board, until each bottoms on the web in front of it. Screws longer than `7 mm` poke out of the back of the plate toward the ITX board edge (`2 mm` gap). 2 diagonal screws are enough |
| 16 | `#6-32 × 1/4" (≈6 mm)` low-profile HDD screws | *Optional* — the sled's capture tabs hold the drive without them. 4 per drive through the right-side `2.4 mm` sled flanges into the drive's bottom-face holes; keep heads low (only `2.6 mm` sled-to-sled clearance) |
| 4 | `#6-32 × 1/4" (≈6 mm)` PSU screws | Through the `3.2 mm` rear wall into the ATX PSU; `#6-32 × 5/16" (≈8 mm)` also fine |
| 8 | M4 fan screws *(or zip-ties)* | 4 per 120 mm fan; zip-tie holes are provided as an alternative |
| 6 *(optional)* | M4 heat-set inserts, `5.5 mm` OD × `8 mm` long (`5.3 mm` hole) | Press into the floor bosses from inside the case, before fitting the HDD cage, ITX board and PSU. Adjust `shelf_insert_d` to your insert's recommended hole |
| 6 *(optional)* | M4 × 10 mm screws + washers | Bolt the case to the VEVOR shelf from underneath, up through the shelf's `7.5 mm` slots into the inserts. Use a washer under each head, which can otherwise slip through the slot |

### Cable management & rack
| Qty | Item | Notes |
| ---: | :--- | :--- |
| 1 pack | Zip ties (`≈3.6–4.8 mm` wide) | 8 front-wall anchor loops, 4 centre-rail gusset holes + rear fan zip-tie holes |
| 1 *(optional)* | Fan splitter / hub | If the board lacks enough fan headers |
| 1 | VEVOR 2U 14" 19" rack shelf | Case sits on the shelf |

---

## Renders

### Open-Lid Interior Layout
Shows the recessed 4-bay HDD cage on the left, front-facing Mini-ITX board in the center, vertical ATX PSU at rear-right, and dual 120 mm rear exhaust fans.

![Open-Lid Interior Layout](renders/preview_interior.png)

### On the Rack Shelf
The case seated on the VEVOR shelf reference model, `0.5 mm` behind the front lip and centered between the side walls. The rack ears are flush with the lip.

![Case on the Rack Shelf](renders/preview_shelf.png)

### Exploded Dovetail Joinery
Shows the two-half split (`X = 214 mm`), floor and lid stopped Z-slide dovetails, vertical seam tongue-and-groove, and the segmented wall-anchored lid rails (outer skirts continuous; mortises only at locking segments).

![Exploded Dovetail Seam View](renders/preview_dovetails.png)

### Wall-Rail Cross-Section
Support-free lid↔chassis lock: inverted dovetail tenon on the chassis with a 45° brace solid into the wall; lid female is an outer skirt + mortise with a 45° inner gusset (`tip = 10`, `neck = 6`, `depth = 5.2`).

| Chassis Male | Lid Female | Mated |
| :---: | :---: | :---: |
| ![Rail Male](renders/preview_rail_male.png) | ![Rail Female](renders/preview_rail_female.png) | ![Rail Profile](renders/preview_rail_profile.png) |

### HDD Cage Foot Section (Full Assembly)
X/Z section of the full assembly through the middle of the set-back front-right cage foot (`Y ≈ 48.7 mm`), generated by `section_xz.scad`. Each part's cut profile is drawn in its own color: chassis (grey), lid (dark grey), cage (rust), sleds (blue), drives (slate), and ITX board (green). The close-up shows the foot in its floor pocket: `0.3 mm` clear of the `-X` pocket wall and the base-plate underside, open on the `+X` side for slide-in.

![Full-Width Section](renders/section_xz_full.png)

| Foot Close-Up | 3D Cutaway |
| :---: | :---: |
| ![Foot Section](renders/section_xz_fr_foot.png) | ![Cutaway](renders/section_xz_fr_foot_cutaway.png) |

### Front-Removable HDD Sled & Fit Test Coupons

| Tool-less Pinch-Latch Sled | Dovetail Fit Test Coupon | Lid Rail Fit Test Coupon |
| :---: | :---: | :---: |
| ![HDD Sled](renders/preview_sled.png) | ![Dovetail Test Coupon](renders/preview_dovetail_test.png) | ![Lid Rail Test Coupon](renders/preview_lid_rail_test.png) |

---

## Design Constraints & Key Decisions

### 1. Envelope & Rack Constraints
- **Outer dimensions:** `432.0 mm (W) × 235.0 mm (D) × 170.0 mm (H)` — fits inside the `436.3 mm` inner width of the VEVOR rack shelf (`2.15 mm` per side) and stays under the **4U limit (177.8 mm)**.
- **Rack shelf fit:** The shelf is modelled from measurements (`mock_vevor_shelf()`, `shelf_*` in `config.scad`): `439 mm` outside / `436.3 mm` inside width, `355 mm` deep, `1.35 mm` sheet, `8.63 mm` tall × `8.75 mm` deep curled front lip, `9.2 mm` rear lip, side walls `88.8 mm` tall for the first `135 mm` then sloping to `40 mm` at the back, and ears flush with the lip reaching `23 mm` out from each side wall (`481 mm` across). The case front wall sits `9.25 mm` behind the ear face, so the door handle stands about `2.45 mm` proud of it. The floor has 8 groups of 9 front-to-back `39 × 7.5 mm` slots at a `20 mm` pitch, `16.3 mm` in from each side wall's outer face, with rows starting `37, 116, 196, 276 mm` back from the lip.
- **Edge chamfers:** The four vertical outside corners, all four bottom edges of the chassis and all four top edges of the lid carry the same `2 mm` 45° chamfer (`edge_chamfer`), meeting at each corner as flat faces. The bottom chamfers clear the shelf's base-to-side-wall bends (any inside bend radius up to `≈3.4 mm`, even with the case pushed against one side wall), and both print without supports.
- **Shelf mounting inserts:** Six `11 mm` bosses on the floor (four corners plus two rear centre, none under the ITX board) take `8 mm` M4 heat-set inserts pressed in from inside, so tightening a screw from under the shelf pulls each insert against its boss rather than out of it. Each boss rises to `10 mm` above the case bottom (`6.4 mm` above the floor) with a `2 mm` flare at its base, and sits over the centre of a shelf slot: about `±1.5 mm` of side-to-side play in the `7.5 mm` slot, with the `39 mm` slot length covering front-to-back. The front-left boss sits `12 mm` behind its slot's middle so the 45° rear bevel on the HDD cage's front-left foot passes `2.1 mm` in front of it as the cage slides in from the right. Its base flare joins the floor rib behind it. Positions are `shelf_inserts` in `config.scad`.
- **Solid lid:** Another rack device sits directly on top of the case, so the lid (`3.2 mm` thick with underside stiffening ribs) is completely solid with no top vents or protruding fasteners. The underside cross ribs run into the seam rib (see Lid seam dovetails).
- **Wall & floor thickness:** `3.2 mm` walls (8 × 0.4 mm or 4 × 0.8 mm perimeters) and `3.6 mm` floor for rigidity under drive and PSU weight. The chassis and lid halves are meant to print with a `0.8 mm` nozzle (the other parts with `0.4 mm`); the walls and the seam tongue/groove are whole multiples of `0.8 mm`.
- **Floor ribs & corner gussets:** `3 mm` floor stiffening ribs stop `1 mm` short of the PSU (which sits on a `1 mm` cradle), and the rear-right inner corner gusset is omitted because the PSU fills that corner.
- **Front-first access:** Motherboard I/O, power button, serial console, and all four 3.5" drive bays face the front. Only the PSU AC inlet/switch and the two 120 mm exhaust fans are on the rear.
- **ATX I/O shield aperture:** The `158.75 × 44.45 mm` aperture is placed per ATX Specification 2.03 (Figures 3 and 4), which dimensions it from the ATX "Datum 0,0" mounting hole. Mini-ITX hole F sits `4.9"` from that datum and hole C at `(11.1", 0.9")`, so the aperture spans board `X = -2.44 … 156.31 mm` (world `X = 160.16–318.91 mm`; it overhangs the hole-C board edge by `2.44 mm`), and its bottom edge is `0.088"` (`2.24 mm`) below the board's underside (world `Z = 11.36 mm`). A standard shield clips into a `0.94–1.32 mm` steel panel whose inside face is `0.483"` from the datum, `2.11 mm` in front of the board edge. The board can't move to suit the `3.2 mm` wall (`itx_y` also sets the frozen HDD cage's front-right foot offset), so the wall is thinned around the aperture to a `1.2 mm` skin (`io_panel_t`) at the spec position: a `1.39 mm` recess in the outside face reaching the spec's `2.54 mm` clip keepout beyond the aperture, and a `0.61 mm` pocket in the inside face reaching `3 mm` beyond it for the shield flange. Both have 45° sloped tops so they print without supports, and they stay clear of the HDD door and its hook lugs, the zip-tie anchors and the front seam pad, which now starts above the pocket.

### 2. Two-Half Split & Hardwareless Joinery
To fit the **Bambu Lab X2D** build volume without gluing or metal brackets along the center seam, the chassis and lid are each split `2 mm` left of centre at `X = 214.0 mm` (`214` / `218 × 235 × 170 mm` halves), so the rear seam pad clears the right rear fan:

- **Chassis floor dovetails:** 9 stopped vertical Z-slide dovetails evenly spaced at a `24.0 mm` pitch along the floor seam (`dt_neck = 12 mm`, `dt_tip = 18 mm`, `dt_depth = 10 mm`, `dt_tol = 0.05 mm`). The right half's pockets are closed by a `2.0 mm` floor. The left half's tenons start one `0.4 mm` layer above it (`Z = 2.45 mm`, `dt_stop_trim`), leaving a `0.45 mm` gap, so the halves seat on their bottom faces, flush on a flat surface, rather than on the tenon ends. The printed lid's seam showed the need for this, and the lid's tenons get the same trim (below).
- **Vertical tongue-and-groove:** At the seam, the front and rear walls are thickened to `6.4 mm` by an inside pad (`X = 210–218.65`, a `1.6 mm` end wall past the groove; the right rear fan frame sits `1.35 mm` beyond it), and a tongue (`3.2 mm` wide × `3.0 mm` deep) on the left half mates into a groove on the right half, giving a `1.6 | 3.2 | 1.6` profile that prints cleanly with a `0.8 mm` nozzle. The rear tongue runs from `Z = 2.4 mm` (one layer above the `2 mm` bottom-edge chamfer, which would otherwise thin the groove's outer skin to `0.35 mm` on the first layer) to the top; the front pad and tongue start above the ITX I/O cutout (the board edge sits inside the pad footprint below it), with a 45° bevel under the pad. The tongue is open at the top, so it doesn't interfere with the Z-slide assembly. The front upper vent is a single hex-hole field that skips any hole within `2 mm` of the seam pad, leaving a solid strip down the seam.
- **Lid seam dovetails:** 7 stopped Z-slide dovetails at a `32.0 mm` pitch with a `1.2 mm` top Z-stop cap on the right half; the left half slides up into the right half from underneath. A `4 mm` seam rib (`lid_seam_rib_*` in `config.scad`) under the seam runs from just behind the front wall-top lip (`Y = 10.2 mm`) to the rear edge, so the plate is `7.2 mm` thick at the seam and the tenons are `5.55 mm` tall (vs `1.55 mm` in the plate alone). The left half's tenons stop one `0.4 mm` layer (`dt_stop_trim`) short of the cap, a `0.45 mm` gap, so the halves seat on their top faces rather than on the tenon ends; the lid halves printed from `715824f` predate this and are sanded to fit. The rib spans `X = 203.32–228 mm`: its left bottom edge lands on the 45° outer face of the left centre capture blocks (`lid_seam_rib_x0` is derived from their profile), and its right edge stays `1 mm` clear of the right centre sockets and the chassis centre males. A matching entry notch in the chassis rear wall (below) lets it pass during the `+32 mm` slide-on.
- **Tolerance test coupons:** `parts/dovetail_test.scad` generates a small calibration print of the floor seam dovetail to dial in `dt_tol` for your filament and printer before committing to the full chassis halves (each part is its own STL: `dovetail_test_male.stl` plus one `dovetail_test_female_<tol>.stl` per clearance). `parts/lid_rail_test.scad` is the lid-to-case wall rail, cut directly from the right side wall (tenon + 45° brace, on a `3 mm` foot) and the right lid half (skirt + mortise, printed top-down like the lid), so it matches the real parts; slide the lid piece onto the wall piece along the rail. The clearance is cut entirely into the lid socket, so one wall piece (`lid_rail_test_male.stl`, stamped `M`) mates with every `lid_rail_test_female_<tol>.stl` socket (`0.10`, `0.15`, `0.20 mm`; with the 0.8 mm nozzle the `0.10` fit printed too tight and `0.20` slid correctly, so the case uses `0.20`). Each socket has a label tab stamped with its clearance.

### 3. Drop-In Sliding Lid Lock
The lid locks onto the chassis without screws using **wall-anchored inverted dovetail rails** (`lid_rail_tol = 0.20 mm`, set from the coupon prints) — no inner ledges, and printable without tree supports:
- **Chassis male:** Side walls are lowered by the dovetail depth (`lid_rail_d = 5.2 mm`) so the wall top sits at the tenon neck (`wall_top_z = 161.6 mm`). `5.2` puts the wall top and the lid skirt's bottom edge on the `0.4 mm` layer grid, so the slicer can't round one up and the other down. An inverted dovetail tenon (`tip = 10 mm` at the top, `neck = 6 mm` at the wall top) sits on a full-length 45° brace that is solid-filled into the wall. Tenons are **segmented** (3 interior locks of `30 mm` with `32 mm` gaps for drop-in, plus a rear-edge lock from `Y = 206 mm`) so the lid can drop between them.
- **Lid female:** Continuous outer skirts hang down outside the lowered side walls (rear corners chamfered to match the lid plate). Segmented mortise sockets with a 45° inner gusset catch the tenons at the locking segments; gaps between sockets are the drop-in slots.
- **Assembly motion:** Hold the lid offset `+32 mm` toward the rear, drop it straight down onto the chassis rim, then slide it `32 mm` forward until it locks and hits the front stop. Profile-matched notches in the rear wall clear the capture blocks during the slide-on, and a rectangular notch at the seam (`lid_seam_rib_h + 0.3 mm` deep, `0.3 mm` clear each side, `lid_seam_notch_tol`) clears the lid seam rib; it cuts through the rear wall-top lip, the seam pad and the rear wall, removing the top `4.3 mm` of the rear tongue/groove, and the seated rib fills it.
- **Center locking rails:** Short front and rear inverted-dovetail males (same tip/neck) sit `±20 mm` from the `X = 214 mm` seam. Each is carried by a neck-wide (`6 mm`) 45° gusset that runs from the male's free end back down to the front or rear wall (`lid_rail_ctr_gusset_y()` in `lib/primitives.scad`), so nothing under the rail is printed over open air. The front gussets reach about `33 mm` down the wall and the rear gussets about `27.5 mm`.
  - All four gussets have a `6 mm` teardrop zip-tie hole through them near the wall (`2 mm` of material to the wall and to the sloped underside). On the front wall these replace the upper anchors that used to sit beside the gussets.
  - The **rear gussets** continue through the rear wall, filling the entry notch under each male's neck so the rear face has no hole below the dovetail once the lid is on.
  - The **front center males** end at `Y = 36 mm` so the front center sockets drop over open air.
  - The **rear center males** are extended by `4 mm` (`26 mm` total) and start at `Y = 201.5 mm` for extra rear-seam strength while clearing the lid's underside ribs at the `+32 mm` drop.
- **Front & rear wall top stiffening lips:** A `6 × 6 mm` triangular lip (`wall_top_lip`) runs along the inside top edge of both the front and back walls (flat top flush with `lid_seat_z`, 45° bottom slope for support-free printing). The right lid's transverse underside ribs are shortened by `wall_top_lip` so they clear the rear lip at the `+32 mm` drop-in offset. Both lips are relieved where the lid's capture blocks reach them: the rear lip by the rear-wall entry notches, and the front lip by matching notches cut through the lip only (front side-rail sockets and front center sockets). The entry-notch cutters are opened `0.2 mm` past every face of the lid capture blocks, including the jaw's mortise-side face.
- **Clearance retunes for the rail envelope:** PSU cradle lowered to `1 mm` and lid capture pads shortened (`cage_pad_h`). The lid's rail jaws and gussets only reach down to `Z ≈ 160.6 mm`, above the cage capture plate (`Z 159.5 mm`), so the cage does not need to be inset past them.

### 4. Standalone Elevated HDD Cage, Sleds & Door
Printing the 4-bay HDD cage integrated into the left chassis half would have required heavy internal supports and risked a failed full-half print. Instead, the cage is a **separate printable part** (`parts/hdd_cage.scad`):
- **Bay height follows the sled:** `cage_h = sled_outer_h + sled_clear_z + cage_wall`, so each bay clears the `108 mm` sled body by `0.4 mm`.
- **Elevated `21 mm` on four corner feet (`cage_lift`):** Lifting the drive bays off the floor centres the sleds vertically in the door opening, leaving about `16 mm` between each pinch latch and the opening's top or bottom edge for gripping. The top capture plate stays fixed under the lid, so the riser walls between the bays and the plate are `20 mm` tall. The base plate sits above the `10 mm` Mini-ITX standoffs so the cage can slide past them.
- **Front-right foot set back `9.5 mm`:** The front-right foot, its rear bevel, and its chassis pocket are offset toward the rear (`cage_fr_dy` in `config.scad`) so the foot passes behind ITX standoff C as the cage slides in from the right.
- **Support-free cage orientation:** Designed to print with the **rear face on the build plate**; the front legs have 45° bevels on their rear faces so they print cleanly without supports.
- **Hex-lattice cage vents:** The side walls, drive-bay shelf, base plate (one panel per bay between the guide ribs, clear of the feet and front-leg bevels), the three riser walls, and the top capture plate (between the risers, kept clear of the left and right lid capture ribs) use the same `6 mm` holes on a `7.5 mm` hex lattice as the sleds. Long slots made the walls/shelf tall and spindly in the rear-face-down print orientation and printed unevenly near the front (top of the print); the lattice keeps short webs in every direction.
- **Center riser reinforcement, rear backstop lips & right-wall spacer:** A full-depth `3.2 mm` vertical wall at the cage center (`X = cage_w / 2`) ties the drive-bay shelf to the top capture plate directly under the center lid capture rib. Top and bottom `10 mm` tall × `6.5 mm` deep backstop lips flush with the rear face stop the sleds `0.5 mm` behind their locked depth (`151.0 mm`) while leaving the middle open for airflow and printing support-free on the build plate. Bays are pitched at `sled_pitch = 34.5 mm` (`+0.6 mm` clearance between `2.0 mm` guide ribs, `2.6 mm` sled-to-sled in the screw-head zone), and the cage is widened by one spacer (`cage_guide_w = 2.0 mm`, `cage_w = 146.4 mm`) with a 4th set of top/bottom guide ribs along the inside of the right wall.
- **Tool-less retention inside the case:**
  - **Bottom:** Four raised pockets on the left chassis floor (`20.7 mm` deep, `0.3 mm` clear of the `21 mm` base) locate the cage in X and Y. Each pocket is open on its right (`+X`) side so the cage can slide in from the right, and its left (`-X`) wall stops the cage. Triangular gussets (`2.4 mm` thick, full pocket height, `5 mm` reach along the floor, `pkt_gus_run`) brace the outside of each pocket's left and front walls, and the back wall of the rear pockets; they stay out of each foot's slide-in path and below the cage base plate. The left-side gussets reach the case's left wall, tying the pockets to it. The front pockets are also open toward the rear (`+Y`) to clear the bevel.
  - **Insertion:** Drop the cage onto the floor pockets from the right, then slide it left against the left-wall stays. The Mini-ITX board and PSU must be installed after the cage.
  - **Sides / Fore-Aft:** Stays on the inside of the left wall (`0.2 mm` gap) keep the top of the cage from shifting forward or back, extending up to just below the wall-rail 45° brace (`cage_stay_z1`). The stays extend down with a **45° bottom bevel** so they print without supports. The bevel meets the wall `7 mm` below the top of the drive bays (`cage_stay_z0`), as low as it can go while passing `0.2 mm` above the cage's front top catch bar, which slides under the front stay as the cage goes in. Each stay is braced to the wall on its outer face (the front of the front stay, the rear of the rear stay) by a 45° gusset as wide as the stay (`11.5 mm`), whose underside follows the same 45° bevel. Between the two stays, a horizontal anti-tilt rib runs along the left wall level with the cage's top catch bar (the top `3.2 mm` of the drive bays). It stands `6.8 mm` off the wall to within `0.2 mm` of the cage's left face so the top of the cage cannot lean left, and its underside is a 45° slope back to the wall for support-free printing. The cage itself sits at `cage_x = wall_t + side_rib_d + 1.0` (`10.2 mm`), `1 mm` clear of the left-wall stiffening ribs; this leaves a `6 mm` gap to the Mini-ITX board and about `8 mm` between the board and the PSU.
  - **Top / Right:** Four full-depth `4.0 mm` capture ribs on the underside of the left lid (`Y = 33.2–191.2 mm`) lock the cage in place once the lid slides forward: three shorter ribs hold the top capture plate down (`0.3 mm` clearance) over the left side, center riser and right side of the cage (the left and right ribs both `cage_cap_rib_in = 6 mm` in from the cage edges), and a taller rib drops down along the right side of the cage (`0.3 mm` gap) to prevent rightward movement. The left lid's three cross ribs run out to the left capture rib and join it. All four ribs have `4.0 mm` filleted ends so they glide over the cage without catching during the `+32 mm` lid slide.
- **Recessed front bays, open-front sleds & sliding door:** The cage is recessed `30 mm` behind the front wall to leave room for SATA data and power plugs. Each drive mounts in a tool-less **pinch-latch sled** (`parts/hdd_sled.scad`) designed to print lying on its **right face** (`0.4 mm` nozzle / `0.2 mm` layer):
  - **Open left / right C-channel:** Left side is open apart from the capture tabs below; the right side keeps `16 mm` top, bottom, and rear flanges (`sled_wall = 2.4 mm`) for drive screw mounts. The inner front corner of each flange is rounded with a `12 mm` radius (`flange_fillet_r`) for extra SATA plug clearance.
  - **Drive screw holes:** The drive stands on edge, so its **bottom** face sits against the right flanges. The flanges carry the SFF-8301 bottom-hole pattern (`3.8 mm` clearance for `#6-32`), measured from the connector end at the sled front: `41.28 mm` (required pair on every drive), `85.73 mm` (`+44.45`) and `117.48 mm` (`+76.20`), each `3.18 mm` in from the drive's top and bottom edges. Drives carry the first pair plus at least one of the other two, so screw into the first pair and whichever other pair your drive has.
  - **Hex-staggered vents:** Rear wall and top/bottom rails use `6 mm` holes on a `7.5 mm` hex lattice (rail vents pulled in one row at each end for strength at the latch bases and rear corners).
  - **Pinch latches:** Top and bottom tabs are `3.2 mm` thick (`8 × 0.4 mm`) at the tip, extend `20 mm` past the cage catch bars (`Y = -25 mm`, `5 mm` clear of the front wall), and sit between two `3.2 mm` relief slots (support clearance when printing on the right face). The latches are off-centre to the right (`sled_latch_dx = 4.85 mm`, their right slot ending at the right flange) to leave room for the front capture tabs; the cage's catch indents follow the same offset. Latch bases are thinned to `2.4 mm` (`latch_flex_t`) on the drive-facing side for pinch flex. Two 45° triangular grip teeth at the tip and a 45° catch tooth (`1.6 mm` tall) snap into matching `1.8 mm` deep 45° V-groove indents on the cage's front catch bars.
  - **Hardware-free capture tabs:** The drive can be held without screws. Rear-left corner tabs (`16 × 16 mm`, `2.4 mm` thick, top and bottom) stop the drive's rear end moving left. At the front, a flexing capture tab left of each latch (`≈12.1 mm` wide, same `20 mm` free length and `2.4 mm` thinned flex section as the latches) ends in a hook that reaches `5 mm` across the drive's connector end (`0.3 mm` clearance, `1 mm` tip flat) with a 45° lead-in ramp on its front face, so the drive pushes the tabs apart as it slides in from the front and they snap closed behind it. A `16 mm` side tab (`ftab_side_l`) runs back from each hook along the drive's left face to stop the front moving left; it joins only the hook, clearing the flex arm by `0.8 mm`, so the tab still flexes. To remove the drive, pull both front tabs outward and slide it out the front. The rear and side tabs are the top layer when printing on the right face and need supports (keep the support out of the `0.8 mm` gap under the side tabs).
  - **Door:** The bays are concealed behind a **perforated front door** (`parts/hdd_door.scad`) with a full-height center dovetail handle matching the case/lid joint profile.
  - **Attachment:** The door's side edges carry three `25 mm` hook segments each (`3` sets per edge). Each hook has a stem through the sled opening and a head that reaches inside the case, behind a matching lug on the front wall's inside face (`3 mm` wide, `Y = 3.2–4.7 mm`).
  - **Locking:** Raise the door `25 mm` to the entry position, push it in through the `3 mm` notches in the wall beside the opening, then lower it. The hook heads sit behind the lugs, so the door can't pull outward. A foot on the bottom edge rests on the sill (`Z = 10.0 mm`) and sets the locked height. The sill and door bottom sit `1.37 mm` above the rack shelf's `8.63 mm` front lip (`shelf_lip_h`), so the door clears the lip and can be lifted off with the case on the shelf. To remove it, raise the door and pull it off.
  - **Handle:** A single full-height center dovetail on the outer face (`8 mm` neck, `14 mm` tip, `8 mm` proud of the panel). The hex-hole vents are split into two banks either side of a `17 mm` solid spine that backs the handle.
  - **Clearance:** `door_tol = 0.10 mm` (separate from the lid rails' `0.20`) between the hook heads and the lugs. The sled opening and door top out just below the wall-rail brace (`sled_open_z1`). The lugs sit at `Z ≈ 10–35 mm`, `60–85 mm` and `110–135 mm`, and the entry notches at `Z ≈ 35–60 mm`, `85–110 mm` and `135–160 mm` (below the `160.8 mm` wall-top lip). Each notch is `4.7 mm` wide, covering the hook head and its stem, because the top stems rise above the sled opening at the entry position.

### 5. Airflow, Fans & Printability Trade-offs
- **Front-to-back cooling:** Intake enters through the perforated HDD door and front upper vents, flows across the drives and Mini-ITX board, and exhausts through two 120 mm rear fans. The PSU is mounted fan-left (rotated 180° about the front-to-back axis from the usual fan-right orientation), so it draws case air and exhausts it through its rear grille as a third exhaust. A right-wall intake would be about half covered by the rack shelf's side wall, which runs `2.15 mm` from the case, so the right wall is solid. The right-rear case fan's frame covers about 8% of the PSU fan's face.
- **Rear fan placement:** The right-side 120 mm fan is positioned at `X = 280.0 mm` (`rear_fan2_cx`) so its frame clears the rear seam pad by `1.35 mm` and its bore clears the PSU cutout on the right. It also sits `12 mm` below centre (`rear_fan2_drop`) so the rear-right centre-rail gusset clears its frame by `1 mm`; the PSU's left-rear floor retention stop is moved `7 mm` forward to clear the lowered fan. The left fan stays centred.
- **Zip-tie fan mounting:** In addition to standard `105 mm`-spaced M4 holes, extra zip-tie holes sit `14 mm` above the top row and `14 mm` below the bottom row (outside the 120 mm fan frame). On the lowered right fan the bottom pair is only about `1.5 mm` above the inside of the floor.
- **Front-wall cable zip-tie anchors:** Eight support-free zip-tie loops (`7.5 × 3.2 mm` horizontal pass-through tunnel, 45° bottom bevel and peaked roof) line the inside of the front wall: below the front-center upper vent (`X = 180, 252 mm`), above and below the power button/LED (`X = 314.6 mm`), and above and below the front-right intake vent (`X = 366, 398 mm`). Above the front-center vent, the zip-tie holes in the front centre-rail gussets take the place of anchors. Both front vents are centred vertically between their upper and lower anchor rows (`zip_gap_mid()` in `parts/chassis.scad`), leaving `~2.3 mm` (front-center) and `~2.9 mm` (front-right) of solid wall between the holes and the anchors. The power button sits as high as it can while a `24 mm` clearance circle for its M16 retention nut stays `2 mm` below the anchor above it (button centre `Z ≈ 114 mm`, `pwr_btn_nut_d` / `pwr_btn_nut_clear` in `config.scad`); the 3 mm LED hole follows `23 mm` below it.
- **Front-panel serial console:** The ROCK 5 ITX's video console doesn't work on the current kernel, so its 3-pin `DEBUG UART` header (`1500000 8N1`) is brought to the front through an Adafruit FT232H breakout (`ser_*` in `config.scad`, `serial_adapter_mount()` in `parts/chassis.scad`). The breakout stands on edge (PCB vertical, components facing `+X`) in the gap between the ITX board edge and the front-right intake vent. Its flat back sits on two full-height standoff ribs (`3.5 mm` proud, `7 mm` wide) on a `2.4 mm` plate that rises from the floor and joins the front wall, so the whole mount prints support-free. M2 screws go into M2 heat-set inserts pressed into the ribs from the back (plate) face before the ITX board is fitted, so screw tension pulls each insert against the `1.6 mm` web in front of it rather than out of its pocket. The USB-C receptacle (`9.1 mm` wide, `3.2 mm` tall, its face `0.5 mm` past the PCB edge; measured on the board) sits `0.2 mm` behind a `9.4 × 15.4 mm` front-wall opening with `2.5 mm` corner radii (centre `X ≈ 343.7`, `Z = 35 mm`). A fully inserted plug's boot stops `2 mm` short of the receptacle face, about `1.4 mm` inside the `3.2 mm` wall, so the opening is sized for the boot (`6.4 × 12.4 mm` rounded rectangle, measured) with `1.5 mm` clearance all round (`ser_port_clear`) to leave room for bulkier cords.
- **Support-friendly vents, grilles & lid rails:**
  - Every vent and grille (front upper and front-right intakes, both rear fan grilles, and the HDD door) uses the same `7.5 mm` hex lattice as the sleds and cage. The chassis vents and fan grilles use `5.9 mm` holes (`case_vent_hole_d`), leaving `1.6 mm` webs (2 × `0.8 mm` lines); the door, sleds and cage keep `6 mm` holes. Round holes in the upright walls print cleanly without supports or long bridges, and the lattice has no tall, unsupported slats. Fan grilles keep only whole holes that sit inside the `116 mm` bore.
  - The wall-anchored lid rails replace the old flat inner ledges: every overhang on the male brace and female gusset is ≤45°, so the chassis and lid halves print **without tree supports** for the lid lock.

---

## Project Structure

```text
alcatraz-case/
├── config.scad              # All parametric dimensions, clearances, and positions
├── assembly.scad            # Full assembly view & single-part export router
├── lib/
│   ├── primitives.scad      # Rounded boxes, dovetails, fan grilles, hex vents, standoffs
│   └── components.scad      # Reference models (ITX board, PSU, HDDs, fans, VEVOR rack shelf)
├── parts/
│   ├── chassis.scad         # Left & right chassis halves, seam tongue/groove, stays, pockets
│   ├── lid.scad             # Left & right lid halves, drop-in rails, ribs, cage capture pads
│   ├── hdd_cage.scad        # Standalone elevated 4-bay HDD cage
│   ├── hdd_sled.scad        # Tool-less pinch-latch 3.5" drive sled (print 4x)
│   ├── hdd_door.scad        # Perforated front drive bay door (stepped side hooks, full-height dovetail handle)
│   ├── dovetail_test.scad   # Floor seam dovetail tolerance coupon
│   └── lid_rail_test.scad   # Lid-to-case wall rail fit coupon (cut from the real parts)
├── renders/                 # Generated preview PNGs
├── stl/                     # Exported STL files ready for slicing
├── rail_xsection.scad       # Wall-rail XZ cross-section helper (used by render.sh)
├── section_xz.scad          # Full-assembly XZ section through the cage front-right foot (used by render.sh)
├── interference.scad        # Intersection of two assembly part groups / sled pull-out and cage slide-in sweeps (used by check_interference.sh)
├── check_interference.sh    # Report overlapping parts in the assembled case
├── check_frozen.sh          # Fail if the source would change a frozen (already printed) part
├── render.sh                # Regenerate preview PNGs via OpenSCAD (Manifold)
└── export_stls.sh           # Export all printable STLs via OpenSCAD (Manifold)
```

---

## Building & Exporting

Requires [OpenSCAD](https://openscad.org/) with the **Manifold** backend (macOS path `/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD` is configured in the scripts).

### Export all STLs
```bash
./export_stls.sh
```
Outputs to `stl/`:
- `chassis_left.stl` / `chassis_right.stl`
- `lid_left.stl` / `lid_right.stl`
- `hdd_cage.stl`
- `hdd_sled.stl` (print 4×)
- `hdd_door.stl`
- `dovetail_test_male.stl`, `dovetail_test_female_0.10.stl`, `dovetail_test_female_0.05.stl`
- `lid_rail_test_male.stl` (wall rail), `lid_rail_test_female_0.10.stl` / `_0.15.stl` / `_0.20.stl` (lid sockets)

### Regenerate preview renders
```bash
./render.sh
```
Outputs `preview_front_iso.png`, `preview_interior.png`, `preview_shelf.png`, `preview_dovetails.png`, the wall-rail cross-sections (`preview_rail_male.png`, `preview_rail_female.png`, `preview_rail_profile.png`), the cage-foot assembly sections (`section_xz_full.png`, `section_xz_fr_foot.png`, `section_xz_fr_foot_cutaway.png`), and the lid rail coupon (`preview_lid_rail_test.png`) to `renders/`.

### Check for part interference
```bash
./check_interference.sh
```
Intersects every relevant pair of assembled part groups (chassis, lid, cage, sleds, drives, door, ITX board, PSU, serial adapter, fans) and reports any overlap over `TOL` (default `0.5 mm³`) with its bounding box. Lid pairs are checked both seated and at the `+32 mm` drop-in offset, and the door both locked and raised to its push-in entry position (`door_entry`). Each drive sled (with its drive) is also checked for a straight pull-out along `-Y`: its front-view silhouette is extruded from the cage front (`Y = 33.2 mm`) to outside the case and intersected with the chassis, so the front wall, opening edges and door lugs must all clear it (door removed). The VEVOR rack shelf reference model (`mock_vevor_shelf()` in `lib/components.scad`, dimensions under `shelf_*` in `config.scad`; show it in the assembly with `-D show_shelf=true`) is checked against the chassis, lid, door, sleds, drives and serial adapter with the case seated `0.5 mm` behind the shelf's front lip. The `cage_slide` group sweeps the HDD cage's feet (with the front feet's 45° rear bevels) and base plate from `cage_slide_d` (`40 mm`) right of the seat into the floor pockets and checks them against the chassis, so floor features such as the insert bosses stay out of the cage's slide-in path. The `bosses` group (the floor M4 insert bosses) is checked against the cage, ITX board, PSU, fans, sleds and drives. Exits non-zero if anything overlaps.

### Check frozen parts
```bash
./check_frozen.sh
```
These parts are **frozen** because they have already been printed, so the rest of the design has to fit them as they are:

- HDD cage and drive sleds: printed since 2026-12-07, baseline commit `a9ea4b1`
- Lid halves (`lid_left.stl`, `lid_right.stl`): printed since 2026-12-12, baseline commit `715824f`

The script re-exports each frozen part from the current source and compares it byte-for-byte with its STL at that part's baseline commit. It exits non-zero if any of them would change, including changes that only reach them through shared `config.scad` values (for example the lid thickness, which sets the cage height, or the lid rail and seam dovetail values, which shape the lid). `export_stls.sh` runs it at the end and prints a warning on failure. If a frozen part is deliberately changed and reprinted, update its baseline in the `FROZEN` list in the script. Setting `FROZEN_REF` compares every part against that one commit instead.

### Custom section views
`section_xz.scad` cuts the full assembly on an X/Z plane. `mode="slab"` draws a flat, per-part-colored profile; `mode="cutaway"` removes everything in front of the plane. Override the cut with `-D 'cut_y=<mm>'` and aim the camera at the same Y:
```bash
/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD --backend=Manifold --render --imgsize=1600,800 \
  --camera=216,120,85,90,0,0,560 --projection=ortho \
  -D 'mode="slab"' -D 'cut_y=120' -o renders/section_y120.png section_xz.scad
```
`full_assembly(only = "<group>")` in `assembly.scad` renders a single part group (`chassis_l`, `chassis_r`, `lid_l`, `lid_r`, `cage`, `sleds`, `hdds`, `door`, `itx`, `psu`, `fans`) at its assembled position.
