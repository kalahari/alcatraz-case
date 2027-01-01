# Alcatraz Case

A 3D-printable, fully enclosed **4U compact-depth rack-server case** designed in parametric OpenSCAD. It sits on a **VEVOR 2U 14" 19" rack shelf** and is engineered to print on a **Bambu Lab X2D** as a **2×4 grid of base and lid tiles plus ten wall panels**, ten small wall-top keys and a lid support beam, with keystoned hardwareless dovetails, front-accessible I/O and drives, and front-to-back cooling.

![Front 3/4 Isometric View](renders/preview_front_iso.png)

---

## Target Hardware

| Component | Model / Spec | Placement & Orientation |
| :--- | :--- | :--- |
| **Motherboard** | Radxa ROCK 5 ITX (Mini-ITX, 170 × 170 mm) | Front-center on M3 standoffs, `11 mm` above the floor; its standard I/O shield presses into an ATX-spec aperture in the front wall from inside the case |
| **Power Supply** | ASRock Challenger CL-550B (ATX, 86 × 140 × 150 mm) | Rear-right, standing vertically on the floor between stops; AC inlet on the rear, cables exit forward, 120 mm intake faces left, into the case |
| **Storage** | 4 × 3.5" SATA HDDs | Front-left in a standalone elevated cage with tool-less front-removable pinch-latch sleds behind a sliding perforated door |
| **Cooling** | 2 × 120 mm × 25 mm fans | Rear exhaust (zip-tied, or M4 screws and nuts) |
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
| 2 | 120 × 120 × 25 mm case fans | Rear exhaust; zip-tied to the rear wall, or M4 screws and nuts |
| 1 | 16 mm momentary metal panel-mount power button with LED ring | e.g. NOYITO 16 mm; LED rated 3–6 V / ≤20 mA. Wire `POWER SW` to `PWR_ON`/`PWR_GND` and `POWER LED±` to `PWR_LED±` on the ROCK 5 ITX `F_PANEL` header |
| 1 *(optional)* | 3 mm status LED + resistor/leads | Front panel has a 3 mm hole; board also exposes `HDD_LED±` on `F_PANEL` if you want drive-activity indication |
| 1 | Adafruit FT232H breakout, USB-C version (#2264) | Serial console on the front panel (the video console doesn't work on the current kernel). Solder 3 leads to a 3-pin 2.54 mm female housing for the ROCK 5 ITX `DEBUG UART` header: header GND → `GND`, header TX (pin 2) → `D1` (RX), header RX (pin 3) → `D0` (TX). Leave the `I2C Mode` switch **off** and don't connect 5 V. Open it at `1500000 8N1`, no flow control |

### Fasteners
| Qty | Item | Notes |
| ---: | :--- | :--- |
| 4 | M3 heat-set inserts, `4.5 mm` OD × `6 mm` long (`4.3 mm` hole) | Press into the Mini-ITX floor standoffs, flush with the top. The holes are `9.5 mm` deep (`m3_hole_h`), so there is room below for the screw's end and melted plastic |
| 4 | M3 × 8 mm screws | Motherboard to standoffs. `6 mm` and `10 mm` also fit |
| 4 | M2 heat-set inserts, `3.0 mm` OD × `4 mm` long (`2.8 mm` hole, `4.3 mm` deep) + M2 × 6 mm screws | FT232H breakout to its standoff ribs. Press the inserts in from the **back** (plate) face before fitting the ITX board, until each bottoms on the web in front of it. Screws longer than `7 mm` poke out of the back of the plate toward the ITX board edge (`2 mm` gap). 2 diagonal screws are enough |
| 16 | `#6-32 × 1/4" (≈6 mm)` low-profile HDD screws | *Optional* — the sled's capture tabs hold the drive without them. 4 per drive through the right-side `2.4 mm` sled flanges into the drive's bottom-face holes; keep heads low (only `2.6 mm` sled-to-sled clearance) |
| 4 | `#6-32 × 1/4" (≈6 mm)` PSU screws | Through the `3.2 mm` rear wall into the ATX PSU; `#6-32 × 5/16" (≈8 mm)` also fine |
| 8 *(alternative)* | M4 × 35 mm machine screws + nuts | Only if the fans aren't zip-tied (see below). 4 per 120 mm fan, from outside through the `3.2 mm` wall and the full `25 mm` fan, with the nut on the inside. Self-tapping fan screws don't grip in the wall's `4.4 mm` holes |
| 6 *(optional)* | M4 heat-set inserts, `5.5 mm` OD × `8 mm` long (`5.3 mm` hole) | Press into the floor bosses from inside the case, before fitting the HDD cage, ITX board and PSU. Adjust `shelf_insert_d` to your insert's recommended hole |
| 6 *(optional)* | M4 × 10 mm screws + washers | Bolt the case to the VEVOR shelf from underneath, up through the shelf's `7.5 mm` slots into the inserts. Use a washer under each head, which can otherwise slip through the slot |

### Cable management & rack
| Qty | Item | Notes |
| ---: | :--- | :--- |
| 8 | Zip ties, up to `3.6 mm` wide, at least `150 mm` long | Hold the rear fans, 4 per fan. Wider ties don't fit the `4.4 mm` holes |
| 1 pack | Zip ties (`≈3.6–4.8 mm` wide) | Cables, on the front-wall anchor loops |
| 1 *(optional)* | Fan splitter / hub | If the board lacks enough fan headers |
| 1 *(optional)* | USB temperature sensor (Linux on ARM64), 9-pin USB header to USB-A adapter | Air temperature under the lid; straps to the lid beam with 2 zip ties |
| 1 | VEVOR 2U 14" 19" rack shelf | Case sits on the shelf |

### Filament
Weights are for solid parts (100% infill), so real prints use less. The table suits a warm rack or a lid with equipment standing on it; for a cool room and an unloaded lid, see [All-PLA option](#all-pla-option).

| Part | Material | Up to | Why |
| :--- | :--- | ---: | :--- |
| Base (8 tiles) | PLA | `960 g` | Coolest part of the shell, lying on the steel shelf; stiff and prints flat |
| Drive door | PLA | `75 g` | In the intake air, with almost no load |
| HDD cage | PLA | `385 g` | In the intake air; the drives' weight presses straight down through its legs |
| Drive sleds (4) | PLA or PETG | `220 g` | PLA works; PETG suits the flexing latches and tabs better |
| Walls and wall-top keys | PETG | `710 g` | The rear wall sees the warm exhaust, and the walls carry the lid |
| Lid beam | PETG | `125 g` | Under constant load in the warmest air |
| Lid (8 tiles) | ABS | `725 g` | Heat collects here, and another device may stand on it |

- **Heat:** PLA softens at about `55–60 °C` and can sag slowly under constant load from about `45–50 °C`, so keep it out of the lid, beam and rear wall unless the all-PLA conditions below are met. If PETG runs short, the front walls are the best ones to print in PLA.
- **Joint fit:** `dt_tol = 0.05` has only been tested with PLA in PLA. Print the dovetail coupons first for the other pairs: PLA with PETG (base to walls), PETG with PETG (walls) and ABS with ABS (lid).
- **ABS shrinkage:** ABS shrinks about `0.5–0.7%`, or `0.6–0.8 mm` across a tile. Print one lid tile, measure it and set the slicer's shrinkage compensation before printing the rest. Keep the printer closed, use a brim and ventilate the room. An all-ABS shell isn't recommended, because the base and wall joints are too tight for that shrinkage.
- **Drive temperatures:** with a PLA cage and sleds, set a drive temperature alert at about `50 °C` and a shutdown at about `55 °C`, in case a fan stops. If the drives regularly run hotter than `50 °C`, reprint the sleds in PETG, then the cage.
- **Bay order:** put the two 16 TB Seagates (`ST16000NE000`) in the outer bays and the two 4 TB WD Reds (`WD40EFRX`) between them, so the hottest drives don't heat each other. If only some sleds are PETG, use those for the Seagates.

| Drives | Reading on 2026-12-26 | Early warning | Alert | Shutdown |
| :--- | ---: | ---: | ---: | ---: |
| WD Reds | `27–29 °C` | `40 °C` | `50 °C` | `55 °C` |
| Seagates | `34–38 °C` | `48 °C` | `50 °C` | `55 °C` |

The readings were taken before the move into this case, with the coolest sensor (an NVMe drive) at `20 °C`. The hottest Seagate ran about `18 °C` above that, so it could reach about `48 °C` in a `30 °C` room. Compare again in this case, both idle and during a scrub or rebuild. If a Seagate passes `45 °C` in a cool room, check the airflow.

#### All-PLA option
Every part can be PLA (about `3.2 kg` solid) if all of these hold:
- The rack is in a cool room, away from hot equipment directly above or below the case.
- Nothing heavier than a few ounces stands on the lid.
- Drive temperature alerts and a shutdown are set up as above. The ROCK 5 ITX doesn't support fan tach, so rising temperatures are the only sign of a stopped fan.

It also keeps every joint PLA in PLA, the only pair tested at `dt_tol = 0.05`, and avoids ABS shrinkage. After assembly:
- **Check the air temperature:** put a thermometer just under the lid near the rear during a long, heavy load. Below about `40 °C` is comfortable. If it stays above `45 °C`, replace the beam, lid and rear wall with the materials in the table.
- **Recheck after a month:** look for sag in the lid and beam, and check the PSU screws. PLA relaxes under screw pressure, so tighten them snugly, not hard.
- **Optional upgrades:** the lid beam and any sleds not yet printed are the parts that gain most from PETG. Neither uses the shell's dovetails, so the joint fit isn't affected.

### Print Settings
The shell is drawn in multiples of `0.8 mm`, so print it with a `0.8 mm` nozzle. A `0.6 mm` nozzle doesn't divide evenly into the `3.2 mm` walls or the `1.6 mm` webs between vent holes.

| Part | Nozzle / layer | Wall loops | Top / bottom layers | Infill |
| :--- | :--- | ---: | :--- | :--- |
| Base (8 tiles) | `0.8` / `0.4 mm` | 3 | 4 / 4 | 20% |
| Walls | `0.8` / `0.4 mm` | 3 | 4 / 4 | None left to fill: the `3.2 mm` walls are 8 layers, all solid |
| Lid beam | `0.8` / `0.4 mm` | 4 | 4 / 4 | 25% |
| Lid (8 tiles) | `0.8` / `0.4 mm` | 3 | 4 / 4 | 25% |
| Wall-top keys | `0.4` / `0.2 mm` | 4 | 5 / 5 | 100% |
| Drive door and sleds | `0.4` / `0.2 mm` | 4 | 5 / 5 | 25% |

- **Bambu Studio projects:** nozzle size is set per project, so there are two. `stl/alcatraz-case-0.8.3mf` is for the `0.8 mm` nozzle (cage, base, walls, lid, lid beam, seam clips and their coupons), and `stl/alcatraz-case-0.4.3mf` is for the `0.4 mm` nozzle (drive sled, drive door, wall-top keys, seam clips and their coupons).
- **Infill pattern:** gyroid. A 45° grid also works, but its lines cross within each layer, where the nozzle can catch on them, and its long straight lines pull more on large ABS tiles. For more strength, add loops or shell layers before infill.
- **Line width:** set `0.80 mm` for the walls. At Bambu Studio's default of `0.82 mm`, two lines are slightly too wide for the `1.6 mm` webs.
- **Front lettering:** keep the wall generator on Classic for `wall_front_1`. Sliced at `0.80 mm`, Classic fills the letters slightly better than Arachne, which leaves a hole in the middle of the `t`. Place the prime tower clear of the panel, for example with the panel toward the front of the bed and the tower behind it; slicing fails if they overlap. If the two colors print from separate nozzles, both need to be `0.8 mm`.
- **Base layers:** add a height range modifier with `0.2 mm` layers from `7.6 mm` up. The cage pads (`8.6 mm`) and motherboard standoffs (`18.6 mm`) end halfway through a `0.4 mm` layer and could otherwise print `0.2 mm` high or low, and the cage has only `0.3 mm` of clearance under the lid.
- **Lid beam:** don't use a full brim, which would fill the gaps in the hooks. The **Lid Beam** plate of `stl/alcatraz-case-0.8.3mf` has a `7 mm` radius brim ear at each end instead, on the hook's outer top corner, and lays the beam at 45° to keep its ends away from the bed edges. Trim the ears flush, because the end shows on the outside of the wall and the top sits just under the lid.
- **Drive door:** print it standing on its bottom edge, as exported, with tree supports from the bed under the upper three hooks on each side. The **HDD Door** plate of `stl/alcatraz-case-0.4.3mf` is set up this way, with a `7 mm` radius brim ear at each end. The ears sit on the outside corners, clear of the gap behind the panel that the wall lugs slide into.
- **Wall-top keys:** the **Wall Keys** plate of `stl/alcatraz-case-0.4.3mf` has all ten, wide end down and without a brim. The two corner types are mirror images and unmarked, so keep them apart: with the plate seen from the front, the front row is two `corner_a` on the left and two `corner_b` on the right.
- **Key above the drive door:** that seam has only one small dovetail above the opening, and a standard mid key wedges it open. `wall_key_mid_10` and `wall_key_mid_15` are looser mid keys to try there instead, with `0.10` and `0.15 mm` clearance per side. The **Mid Key Fits** plate prints one of each. The `10` has one dimple in its narrow end and the `15` has two.
- **Seam clips:** print `seam_clip.stl` base down with the keys' settings, without a brim or supports, on either nozzle. Both Bambu Studio projects have a **Seam Clips** plate. The `0.8 mm` one takes about `11 min`, but its width marks may be harder to read; the clips run from narrowest to widest, left to right. Pick the width from clips printed with the nozzle you'll use, because the fit can differ a little between the two. Each plate has four clips with inside widths from `13.7` to `14.0 mm`, marked on the base. Use the tightest one that pushes fully on.
- **Coupons:** print the dovetail coupons with the same nozzle, loops and line width as the parts they stand for.

### Heat-Set Inserts
All the inserts go into the base tiles, before anything is mounted on them. For PLA, aim for a tip at about `200–225 °C`. An iron without a temperature readout has to be set by feel: on a Weller WLC100, whose 1–5 dial sets power rather than temperature, start at about 2 (an estimate, not a Weller figure). Let it warm up for about 10 minutes, and wait a few minutes after each change.

Practice first on scrap PLA with a hole of the right size, such as a failed base tile. The insert should sink under light pressure in roughly 5–10 seconds. If you have to push, turn the iron up a little. If the insert drops in at once, or the plastic strings, bubbles or smokes, turn it down.

| Insert | Where | Hole | Press until |
| :--- | :--- | :--- | :--- |
| M4 × 8 mm (6, optional) | Floor bosses, from inside the case | `5.3 mm` | Flush with the top |
| M3 × 6 mm (4) | Motherboard standoffs | `4.3 mm` | Flush with the top |
| M2 × 4 mm (4) | Serial board ribs, from the back (plate) face | `2.8 mm` | It bottoms, then stop: only a thin web is in front of it |

- **Order:** work down the table. The M4 bosses are the sturdiest, and those inserts may need a slightly hotter iron. The M2 inserts heat almost instantly, so use a light touch.
- **Finish:** stop just short of full depth, take the iron away, and press the insert level with something flat and metal for a few seconds while the plastic sets.
- **Tip:** clean off any solder first. A conical tip can wedge in an insert and pull it back out, so use an insert tip if one fits your iron.
- **Safety:** ventilate the room, and let the inserts cool before touching them.

---

## Renders

### Open-Lid Interior Layout
Shows the recessed 4-bay HDD cage on the left, front-facing Mini-ITX board in the center, vertical ATX PSU at rear-right, and dual 120 mm rear exhaust fans. The orange pieces along the wall tops are the drop-in keys, and the amber bar is the lid support beam.

![Open-Lid Interior Layout](renders/preview_interior.png)

### On the Rack Shelf
The case seated on the VEVOR shelf reference model, `0.5 mm` behind the front lip and centered between the side walls. The rack ears are flush with the lip.

![Case on the Rack Shelf](renders/preview_shelf.png)

### Exploded Grid Joinery
Each base tile, wall panel, and lid tile separates so the keystoned seams, wall corners, and wall-to-base feet are visible.

![Exploded Grid Joinery](renders/preview_dovetails.png)

### HDD Cage Foot Section (Full Assembly)
X/Z section of the full assembly through the middle of the set-back front-right cage foot (`Y ≈ 48.7 mm`), generated by `section_xz.scad`. Each part's cut profile is drawn in its own color: base (grey), walls (light grey), lid (dark grey), lid beam (gold), cage (rust), sleds (blue), drives (slate), and ITX board (green). The close-up shows the foot in its floor pocket: `0.3 mm` clear of the left pocket wall and the base-plate underside, and `0.5 mm` clear of the right one.

![Full-Width Section](renders/section_xz_full.png)

| Foot Close-Up | 3D Cutaway |
| :---: | :---: |
| ![Foot Section](renders/section_xz_fr_foot.png) | ![Cutaway](renders/section_xz_fr_foot_cutaway.png) |

### Front-Removable HDD Sled & Fit Test Coupons

| Tool-less Pinch-Latch Sled | Keystone Dovetail Coupon |
| :---: | :---: |
| ![HDD Sled](renders/preview_sled.png) | ![Dovetail Test Coupon](renders/preview_dovetail_test.png) |

---

## Design Constraints & Key Decisions

### 1. Envelope & Rack Constraints
- **Outer dimensions:** `432.0 mm (W) × 235.0 mm (D) × 175.0 mm (H)` — not counting the door and the lid's two lift ears, which stick out `12 mm` at the front and rear; fits inside the `436.3 mm` inner width of the VEVOR rack shelf (`2.15 mm` per side) and stays under the **4U limit (177.8 mm)**. On the shelf's `1.35 mm` sheet the top is at `176.35 mm`, which leaves about `1.45 mm` if the underside of the shelf is level with the bottom of its 4U space; measure yours before printing.
- **Rack shelf fit:** The shelf is modelled from measurements (`mock_vevor_shelf()`, `shelf_*` in `config.scad`): `439 mm` outside / `436.3 mm` inside width, `355 mm` deep, `1.35 mm` sheet, `8.63 mm` tall × `8.75 mm` deep curled front lip, `9.2 mm` rear lip, side walls `88.8 mm` tall for the first `135 mm` then sloping to `40 mm` at the back, and ears flush with the lip reaching `23 mm` out from each side wall (`481 mm` across). The case front wall sits `9.25 mm` behind the ear face, so the door handle stands about `2.45 mm` proud of it. The floor has 8 groups of 9 front-to-back `39 × 7.5 mm` slots at a `20 mm` pitch, `16.3 mm` in from each side wall's outer face, with rows starting `37, 116, 196, 276 mm` back from the lip.
- **Chamfered edges:** Every outside edge of the case has a `1 mm` 45° chamfer (`case_chamfer`): the base's bottom edges, the lid's top edges, the four vertical corners, and the lift ears top and bottom. All shell parts are cut by one shared envelope (`case_envelope()`), so the chamfers line up across the seams. With the case centred there is `2.15 mm` per side to the shelf's side walls, so the base sits flat as long as the shelf's inside bend radius is no larger than about `3.1 mm`.
- **Shelf mounting inserts:** Six `11 mm` bosses on the floor (four corners plus two rear centre, none under the ITX board) take `8 mm` M4 heat-set inserts pressed in from inside, so tightening a screw from under the shelf pulls each insert against its boss rather than out of it. Each boss rises to `10 mm` above the case bottom (`2.4 mm` above the floor) with a `2 mm` flare at its base, and sits over the centre of a shelf slot: about `±1.5 mm` of side-to-side play in the `7.5 mm` slot, with the `39 mm` slot length covering front-to-back. Positions are `shelf_inserts` in `config.scad`.
- **Solid lid:** Another rack device sits directly on top of the case, so each lid tile is a solid `7.2 mm` slab: no stiffening ribs, no top vents and no protruding fasteners. Only the outer rim is thinner (`3.2 mm`), where it rests on the walls. It drops straight down onto the walls (section 3).
- **Wall & floor thickness:** `3.2 mm` walls. The floor is a solid `7.6 mm` slab (`base_t`) with no ribs. The walls stand on it, with tabs that reach right through to the case bottom. The case is split into tiles and wall panels so each part fits the X2D bed; cage, sleds and the door stay on a `0.4 mm` nozzle.
- **Wall-top lips:** A square lip (`6 mm` deep × `3.2 mm` thick, `wall_top_lip` / `wall_top_lip_t`) stiffens the top inside edge of all four walls. On the left it ends `1 mm` short of the HDD cage, so the cage still drops in from above. The PSU sits under the rear and right lips, so it can't lift straight out; it slides clear of them first (see PSU removal in section 2).
- **Front-first access:** Motherboard I/O, power button, serial console, and all four 3.5" drive bays face the front. Only the PSU AC inlet/switch and the two 120 mm exhaust fans are on the rear.
- **ATX I/O shield aperture:** The `158.75 × 44.45 mm` aperture is placed per ATX Specification 2.03 (Figures 3 and 4), which dimensions it from the ATX "Datum 0,0" mounting hole. Mini-ITX hole F sits `4.9"` from that datum and hole C at `(11.1", 0.9")`, so the aperture spans board `X = -2.44 … 156.31 mm` (world `X = 160.16–318.91 mm`; it overhangs the hole-C board edge by `2.44 mm`), and its bottom edge is `0.088"` (`2.24 mm`) below the board's underside (world `Z = 16.36 mm`). A standard shield clips into a `0.94–1.32 mm` steel panel whose inside face is `0.483"` from the datum, `2.11 mm` in front of the board edge. The board can't move to suit the `3.2 mm` wall (`itx_y` also sets the frozen HDD cage's front-right foot offset), so a `0.61 mm` pocket in the wall's inside face, reaching `3 mm` beyond the aperture, puts the shield flange at the spec position. The shield presses in from inside the case and the outside face is flat, leaving the panel `2.59 mm` thick at the aperture. The pocket has square edges and stays clear of the door hook lugs and the zip-tie anchors.

### 2. Grid panels & keystoned joints
The case body is a **2×4 grid** so each piece fits the X2D bed:

- **Base and lid:** eight tiles each, `base_c0_r0`…`base_c3_r1` and `lid_c0_r0`…`lid_c3_r1`. Columns are X `[0,108)`, `[108,216)`, `[216,324)`, `[324,432]`. Rows are Y `[0,117.5)`, `[117.5,235)`.
- **Walls:** three front, three rear, two left, two right (`wall_front_0`…`2`, `wall_rear_0`…`2`, `wall_left_0`/`1`, `wall_right_0`/`1`). The front and rear walls don't split on the base's columns. Front seams (`wall_front_seam_xs`): `X = 153.9`, up the right side of the drive door opening, and `X = 332`, clear of the power button and its nut. Rear seams (`wall_rear_seam_xs`): `X = 157`, between the fans, and `X = 296`, between the right fan and the PSU cutout, which makes the three panels `157`, `139` and `136 mm` wide. Apart from the front seam beside the door, which has one small dovetail in the sill and one above the opening, each runs through solid wall and has a row of `6 mm` deep dovetails: seven, or six at `X = 332`, which skips the power button's nut.

Joints use the keystoned dovetail (`dt_neck = 12`, `dt_tip = 18`, `dt_depth = 10`, `dt_keystone = 0.15` per side at the leading end only, `dt_tol = 0.05`). There is no Z-stop. On every tile seam the tile's **+X / +Y** edge carries the male and the neighbour carries the female. Tabs point along `+X` on column seams and `+Y` on the row seam, and all slide together vertically: `axis="-z"` in the base, and per seam in the lid (section 3). Every internal edge of a base or lid tile has three evenly spaced dovetails. Base tiles use the lid's spacing, except on the `X = 324` seam and the row seam of `base_c3_*`, where the tabs work around the ITX standoffs and the PSU's left stop so nothing stands over a pocket (`col_seam_ys` / `row_seam_xs` in `parts/base.scad`). Base tile dovetails run through the full `7.6 mm`.

Wall corners snap together: each side wall carries male tabs that extend through the front/rear thickness, and the front/rear walls carry the matching sockets. Tabs are `16.4 mm` wide at the inner face and `18 mm` at the outer face, a gentle 14° slope, because sloped sides that rise off the bed print as small stairs. Instead of a keystone, each side is `0.15 mm` narrower at the mouth (`corner_snap`), so the tabs snap in and resist backing out. Clearance is `0.10 mm` per side (`corner_tol`), chosen from the test coupons. The left wall seats by pressing `+X` toward the centre; the right wall seats by pressing `−X`. Side plates stop at the front/rear inner faces. The vertical outside corners are chamfered `1 mm`, across the side walls' tabs too.

Every wall bottom has male tabs (`axis="-z"`, length = the `7.6 mm` floor, neck on the **outer** face, `depth = wall_foot_depth` ≤ `wall_t`). The base perimeter has matching female pockets at the same depth. The feet are `0.20 mm` narrower per side (`wall_foot_tol`), because their sloped sides rise off the bed and print as small stairs; the coupons confirmed that fit in the printed base. Centres are shared in `config.scad` as `wall_front_foot_xs` / `wall_rear_foot_xs` / `wall_side_foot_ys` (front panel 0 `22.5, 46.5, 70.5, 94.5, 119.5, 143`; panel 1 `172, 198, 234, 260, 286, 312`; panel 2 `352, 382, 412`; rear panel 0 `22.5, 46.5, 70.5, 94.5, 122, 146`; panel 1 `170, 199, 231, 258, 285`; panel 2 `312, 358, 386, 414`; sides row 0 `24, 48, 72, 96`; row 1 `139, 163, 187, 211`). Each side-wall half carries four tabs on a `24 mm` pitch, mirrored about the mid-seam. Front and rear tabs are spaced about `24–30 mm` apart (`32–36 mm` across the base seam at `X = 216`, `46 mm` on the rear wall across the one at `X = 324`) so the tabs and the notches between them are similar widths.

Wall mid-seams are **through-thickness**: insertion along the wall normal (`length = wall_t`), bite across the seam toward the lower-index panel (`depth = wall_mid_depth`), male on the **higher-index** panel. No inward pads. Tabs are `6 mm` deep and `12 mm` wide at the tip, with `dt_tol` clearance (`5 mm` and `4.2 mm` in the narrow strips above and below the door). Both side mid-seams run a full-height tab row (`mid_tops`): the joint stays in the wall, clear of the frozen cage on the left (`cage_x = 10.2`) and `2 mm` outboard of the PSU on the right. Left pockets stop at the inner face so they do not cut the anti-tilt rib.

**Wall-top keys** (`parts/wall_key.scad`, `key_*` in `config.scad`) stop the panel tops moving in or out relative to each other. Ten small loose keys drop in from above, one across each mid-seam (6 × `wall_key_mid`) and each corner (2 × `wall_key_corner_a` at front-left and rear-right, 2 × `wall_key_corner_b` at front-right and rear-left). The lip is thickened to `6.8 mm` around each one, still `2.4 mm` above the PSU. Keys use the dovetails' `dt_tol` and `dt_keystone`, and seat `0.4 mm` below the wall top, where the lid's rim covers them. Each pocket's inner side slopes at 45° so it prints without support with the wall outer face down. To take a key out, lift the walls off the base and push a `2 mm` pin up through the hole in the pocket floor. The top mid-seam dovetails stop at `Z = 165`, below the pockets.

**Seam clip** (`parts/seam_clip.scad`): an optional U-shaped piece that holds the seam above the drive door closed, where there is only room for one small dovetail. It grips both sides of the thickened lip around the key, below the lip itself, and pulls the two panels together. Its base sits under that block and its back stops `0.4 mm` below the lid's core. It pushes on from inside the case or up from below, with or without the key in place, and only friction holds it. Pull it off before pushing the key out, because it covers the key's push-out hole.

**Assembly markings** (`lib/markings.scad`): every base tile, wall panel and lid tile, and the beam, has its name debossed `0.8 mm` deep in the face that is inside the assembled case. That face is up on the print bed, so the marks need no support. The names match the STL files, so `BASE C1 R0` is `base_c1_r0` and `REAR 2` is `wall_rear_2`. The base, lid, side walls and beam also have an arrow to the front of the case. Columns count from the left and rows from the front, as seen from the front of the case:

| | C0 | C1 | C2 | C3 |
| :--- | :---: | :---: | :---: | :---: |
| **Rear** | C0 R1 | C1 R1 | C2 R1 | C3 R1 |
| **Front** | C0 R0 | C1 R0 | C2 R0 | C3 R0 |

`FRONT 0`–`2` and `REAR 0`–`2` also run left to right as seen from the front. `LEFT 0` and `RIGHT 0` are the front halves of the side walls. The lid's marks are on its underside, so its columns run right to left while it is upside down with its front towards you. The wall-top keys are too small to mark.

**Front lettering** (`logo_*` in `lib/markings.scad`): "Alcatraz" is a flush inlay in the outside of `wall_front_1`, centered above the middle intake vent, for printing in a second color. It is `0.8 mm` deep (two layers), and it is a separate STL, `wall_front_1_text`, that fills a matching pocket in the panel. In Bambu Studio, import `wall_front_1.stl` and `wall_front_1_text.stl` together and choose to load them as one object with multiple parts, so they stay aligned. Give the text part its own filament, of the same material as the panel, then turn the object outer face down. The pocket needs its inlay: there is no gap between them, so they have to be printed together.

**Assembly order:** a dovetail's leading end is `0.3 mm` narrower than the rest, so each joint goes together in one direction only. Left and right are as seen from the front of the case.

*Base*, on a flat surface, bottom down. The tabs are on each tile's right and rear edges, so every tile is pressed straight down onto the neighbours to its right and rear:
1. `C3 R1`, then `C3 R0`
2. `C2 R1`, then `C2 R0`
3. `C1 R1`, then `C1 R0`
4. `C0 R1`, then `C0 R0`

Start all of a tile's tabs together and keep it level. The dovetails have no stop, so press until the bottoms are flush. To undo a joint, lift the tabbed tile straight up.

*Walls*
1. Join each wall's panels with their outer faces down, highest number first, pressing each next panel down onto the last: `FRONT 2`, `1`, `0`; `REAR 2`, `1`, `0`; `LEFT 1`, `0`; `RIGHT 1`, `0`.
2. Stand the front and rear walls up and press the side walls inward into their sockets.
3. Press the ten keys into the wall tops, wide end up. The wide end is the face that was on the print bed. Above the drive door, use a looser mid key if the standard one pushes the seam open (see [Print Settings](#print-settings)).
4. Stand the PSU between its stops on the base. They leave `1 mm` in front of it and `0.5 mm` on its left (`psu_gap_front` / `psu_gap_left`); its four screws hold it against the rear wall. The PSU can also go in after the walls, by the removal path below in reverse.
5. Press the closed frame straight down into the base, around the PSU.

*Lid:* join the lid tiles in the order given in section 3. Drop the lid support beam (section 3) into the wall tops last, then put the lid on.

**Print orientation:** Base tiles print as modeled, bottom on the bed. Wall panels print **outer face down**, so the bottom tabs lie on the bed; in `wall_front_1` and `wall_rear_1` the ridge behind the lid beam's slot is a `16.4 mm` bridge. Lid tiles are flipped so the top face is on the bed.

**PSU removal:** the walls can stay in place. The PSU's floor stops are only `5.5 mm` high (`psu_stop_h`), so it can slide out from under the rear and right wall-top lips:
1. Take off the lid, unplug the PSU's cables and remove its four rear screws.
2. Raise the PSU about `6 mm`, over its stops. There is `7.4 mm` of headroom under the wall-top keys' pads.
3. Slide it `12.5 mm` forward (far enough for the raised AC socket to clear the rear lip, `psu_ac_proud`) and `5 mm` left, then lift it straight out.

The lid beam, Mini-ITX board, fans and HDD cage can all stay in, and there is room for a wire guard up to `5 mm` thick on the PSU's fan (`psu_guard_t`).

`parts/dovetail_test.scad` is the keystone section coupon. `parts/wall_test.scad` has the wall joint coupons (feet, corners and flat seams); the **Corner Coupons 2** plate of `stl/alcatraz-case-0.8.3mf` prints the corner set with the walls' settings and brim. The walls use its **B10** fit. `parts/beam_test.scad` has short ends of the lid beam to try in the slots of printed front and rear walls, with four clearances behind the tooth, where the slot's bridge can sag; the **03** fit, which the beam uses, was the best; the **Beam Coupons** plate prints them with the beam's settings and no brim, which would fill the hooks. `parts/key_test.scad` has mid and corner wall-top keys on labelled grips at five clearances, on the **Key Coupons** plate of `stl/alcatraz-case-0.4.3mf`; print them with the nozzle the real keys will use. The **05** fit, which the keys use, was the best for both types. `MODULE_API.md` and `GRID_FEATURE_MAP.md` document the joint helpers and feature→tile assignments.

### 3. Lid seat
The lid **drops straight down from above**, and its `3.2 mm` rim sits on the wall tops. Inside the wall-top lips the lid is `4 mm` thicker (`lid_core_drop`), and that core drops between the lips with `0.3 mm` clearance per side (`lid_inset_gap`), which locates the lid front to back and side to side. **Gravity holds it in place**, by design: there is no latch, and it only comes off straight up. Before moving or tipping the case, take the drives out or strap the lid down, since the lid also keeps the HDD cage in its floor pockets. Lift the case from underneath, not by the lid's ears. To lift the lid off, grip the two **lift ears** (`lid_ear_*`), one in the middle of the front edge and one in the middle of the rear edge. Each is `90 mm` wide, sticks out `12 mm` past the wall and is `3.2 mm` thick, flush with the lid's top face so a device can still sit on it. The outer corners and the inside corners where it meets the case edge share a `4 mm` radius (`lid_ear_r`). They are split across `lid_c1_*` and `lid_c2_*`, and the front one clears the drive door when it is raised. Tile dovetails run through the full `7.2 mm`, three evenly spaced along each tile edge.

**Lid assembly order:** the tapers are set so every tile hangs from the four centre tiles that carry the ears, and none can drop out when the lid is lifted. With the lid top face up:
1. In each of the four columns, slide the rear tile (`_r1`) down onto the front tile (`_r0`).
2. Slide the left centre column (`lid_c1_*`) down onto the right centre column (`lid_c2_*`).
3. Slide each edge column (`lid_c0_*`, `lid_c3_*`) down onto the centre section.

Cage capture ribs and corner braces hang from the left four tiles (`lid_c0_*` and `lid_c1_*`), at the frozen cage's X centres and Y extent, with the ribs split at the row seam. The rear tiles' ribs start `11.5 mm` behind the seam, clear of its dovetails. `part=lid_l` / `lid_r` build left/right grouping (columns 0–1 and 2–3) for preview; the exported parts are the eight tiles.

**Lid support beam** (`parts/lid_beam.scad`, `beam_*` in `config.scad`): the tapers that let every tile hang from the ears leave `lid_c2_r0` with no tile under it, so a loose beam carries the middle of the lid when something stands on the case. It runs front to back at `X = 216`, under the seam where the four centre tiles meet, with its top `0.2 mm` below the lid. It is `16 mm` wide and `30 mm` deep, stepping up at 45° to `16.2 mm` at both ends: over the right rear fan, and at the front, where a cable bundle up to `14 mm` thick tied to the front wall's upper zip loops can pass under it. The rear step is longer, so the beam only fits one way round. Each end is a hook that drops into a slot in the top of `wall_front_1` / `wall_rear_1`. Its arm rests on a `4.7 mm` thick ridge in the wall lip, and its `4.2 mm` thick tooth hangs `6 mm` down behind that ridge, so the front and rear walls can't spread apart. The slots go right through the wall, so the teeth show flush with the outside face, just under the lid. The beam is one flat outline, so it prints on its side without supports and its layers run round the hooks. Drop it in after the Mini-ITX board, before the lid, and run any cables that cross the case underneath it. It lifts straight out for access, and the HDD cage can go in or out with it in place.

**Temperature sensor mount** (`tsens_*` in `config.scad`): two pairs of zip-tie slots go through the beam at `Y = 155` and `180 mm`, for an optional USB temperature sensor or probe on its right side (the side marked `BEAM`). The sensor sits about `15 mm` below the lid, in the warm air heading for the right rear fan. Lay it along the beam between the slots and pass each tie (up to `4.8 mm` wide) round the back. It fits anything up to `14 mm` tall, with `60 × 20 mm` (length × reach out from the beam) kept clear for it. Strap it on before dropping the beam in, and leave enough slack in its cable to lift the beam out. The ROCK 5 ITX has no temperature sensor header, so plug the sensor into its internal `F_USB` header through a 9-pin to USB-A adapter. Check that the sensor supports Linux on ARM64.

### 4. Standalone Elevated HDD Cage, Sleds & Door
Printing the 4-bay HDD cage integrated into the case body would have required heavy internal supports and risked a failed large print. Instead, the cage is a **separate printable part** (`parts/hdd_cage.scad`):
- **Bay height follows the sled:** `cage_h = sled_outer_h + sled_clear_z + cage_wall`, so each bay clears the `108 mm` sled body by `0.4 mm`.
- **Elevated `21 mm` on four corner feet (`cage_lift`):** Lifting the drive bays off the floor centres the sleds vertically in the door opening, leaving about `16 mm` between each pinch latch and the opening's top or bottom edge for gripping. The top capture plate stays fixed under the lid, so the riser walls between the bays and the plate are `20 mm` tall. The base plate sits well above the Mini-ITX standoffs.
- **Front-right foot set back `9.5 mm`:** The front-right foot, its rear bevel, and its chassis pocket are offset toward the rear (`cage_fr_dy` in `config.scad`) so the foot stands behind ITX standoff C. It was set for the original slide-in installation and is fixed by the printed cage.
- **Support-free cage orientation:** Designed to print with the **rear face on the build plate**; the front legs have 45° bevels on their rear faces so they print cleanly without supports.
- **Hex-lattice cage vents:** The side walls, drive-bay shelf, base plate (one panel per bay between the guide ribs, clear of the feet and front-leg bevels), the three riser walls, and the top capture plate (between the risers, kept clear of the left and right lid capture ribs) use the same `6 mm` holes on a `7.5 mm` hex lattice as the sleds. Long slots made the walls/shelf tall and spindly in the rear-face-down print orientation and printed unevenly near the front (top of the print); the lattice keeps short webs in every direction.
- **Center riser reinforcement, rear backstop lips & right-wall spacer:** A full-depth `3.2 mm` vertical wall at the cage center (`X = cage_w / 2`) ties the drive-bay shelf to the top capture plate directly under the center lid capture rib. Top and bottom `10 mm` tall × `6.5 mm` deep backstop lips flush with the rear face stop the sleds `0.5 mm` behind their locked depth (`151.0 mm`) while leaving the middle open for airflow and printing support-free on the build plate. Bays are pitched at `sled_pitch = 34.5 mm` (`+0.6 mm` clearance between `2.0 mm` guide ribs, `2.6 mm` sled-to-sled in the screw-head zone), and the cage is widened by one spacer (`cage_guide_w = 2.0 mm`, `cage_w = 146.4 mm`) with a 4th set of top/bottom guide ribs along the inside of the right wall.
- **Tool-less retention inside the case:**
  - **Bottom:** Four pockets on the left chassis floor (`20.7 mm` deep, `0.3 mm` clear of the `21 mm` base) locate the cage in X and Y. The feet stand `8.6 mm` above the case bottom (`cage_z0`), on solid pads `1 mm` above the floor. The printed cage's height is set by the distance from there to the lid, so `cage_z0` and `case_h` have to change together. Every pocket has walls on both its left and right sides, with `0.5 mm` clearance on the right so the four can't bind on small differences in foot spacing. Triangular gussets (`2.4 mm` thick, full pocket height, `5 mm` reach along the floor, `pkt_gus_run`) brace the outside of each pocket's left, right and front walls, and the back wall of the rear pockets; they stay below the cage base plate. The left-side gussets reach the case's left wall, tying the pockets to it. The front pockets are also open toward the rear (`+Y`) to clear the bevel.
  - **Insertion:** With the lid off, drop the cage straight down into its floor pockets. The PSU is already in place by then (see Assembly). The Mini-ITX board can go in before or after the cage.
  - **Sides / Rear:** A stay on the inside of the left wall (`0.2 mm` gap, `cage_stay_*`) keeps the rear of the cage's top from shifting back. It runs from just above the drive bays to the top of the cage and is braced on its outer side by a `3.2 mm` thick gusset, like those on the lid's corner braces. A square horizontal anti-tilt rib (`3.2 mm` thick) runs along the left wall level with the cage's top catch bar. It stands `6.8 mm` off the wall to within `0.2 mm` of the cage's left face so the top of the cage cannot lean left. The rib spans `wall_left_0` and `wall_left_1`; the stay is on `wall_left_1`. Nothing on the walls holds the front of the cage, so it can drop straight in; the lid's front braces stop it moving forward. The cage itself sits at `cage_x = 10.2 mm`, `7 mm` inside the left wall.
  - **Top / Corners:** Three full-depth `4.0 mm` capture ribs on the underside of the left lid tiles (`lid_c0_*` / `lid_c1_*`, `Y = 33.2–191.2 mm`, split at the row seam) hold the top capture plate down (`0.3 mm` clearance) over the left side, center riser and right side of the cage. Each of those four tiles also carries a **corner brace** (`cage_brace_*`) that reaches `10 mm` down past the cage's top with a `0.3 mm` gap and a flared lead-in, and every leg has a gusset on its outside. The right corners get L-shaped braces on the right and front/rear faces. The left corners are held on the front/rear faces only, because the wall is too close for a leg beside the cage; the anti-tilt rib and floor pockets stop leftward movement.
- **Recessed front bays, open-front sleds & sliding door:** The cage is recessed `30 mm` behind the front wall to leave room for SATA data and power plugs. Each drive mounts in a tool-less **pinch-latch sled** (`parts/hdd_sled.scad`) designed to print lying on its **right face** (`0.4 mm` nozzle / `0.2 mm` layer):
  - **Open left / right C-channel:** Left side is open apart from the capture tabs below; the right side keeps `16 mm` top, bottom, and rear flanges (`sled_wall = 2.4 mm`) for drive screw mounts. The inner front corner of each flange is rounded with a `12 mm` radius (`flange_fillet_r`) for extra SATA plug clearance.
  - **Drive screw holes:** The drive stands on edge, so its **bottom** face sits against the right flanges. The flanges carry the SFF-8301 bottom-hole pattern (`3.8 mm` clearance for `#6-32`), measured from the connector end at the sled front: `41.28 mm` (required pair on every drive), `85.73 mm` (`+44.45`) and `117.48 mm` (`+76.20`), each `3.18 mm` in from the drive's top and bottom edges. Drives carry the first pair plus at least one of the other two, so screw into the first pair and whichever other pair your drive has.
  - **Hex-staggered vents:** Rear wall and top/bottom rails use `6 mm` holes on a `7.5 mm` hex lattice (rail vents pulled in one row at each end for strength at the latch bases and rear corners).
  - **Pinch latches:** Top and bottom tabs are `3.2 mm` thick (`8 × 0.4 mm`) at the tip, extend `20 mm` past the cage catch bars (`Y = -25 mm`, `5 mm` clear of the front wall), and sit between two `3.2 mm` relief slots (support clearance when printing on the right face). The latches are off-centre to the right (`sled_latch_dx = 4.85 mm`, their right slot ending at the right flange) to leave room for the front capture tabs; the cage's catch indents follow the same offset. Latch bases are thinned to `2.4 mm` (`latch_flex_t`) on the drive-facing side for pinch flex. Two 45° triangular grip teeth at the tip and a 45° catch tooth (`1.6 mm` tall) snap into matching `1.8 mm` deep 45° V-groove indents on the cage's front catch bars.
  - **Hardware-free capture tabs:** The drive can be held without screws. Rear-left corner tabs (`16 × 16 mm`, `2.4 mm` thick, top and bottom) stop the drive's rear end moving left. At the front, a flexing capture tab left of each latch (`≈12.1 mm` wide, same `20 mm` free length and `2.4 mm` thinned flex section as the latches) ends in a hook that reaches `5 mm` across the drive's connector end (`0.3 mm` clearance, `1 mm` tip flat) with a 45° lead-in ramp on its front face, so the drive pushes the tabs apart as it slides in from the front and they snap closed behind it. A `16 mm` side tab (`ftab_side_l`) runs back from each hook along the drive's left face to stop the front moving left; it joins only the hook, clearing the flex arm by `0.8 mm`, so the tab still flexes. To remove the drive, pull both front tabs outward and slide it out the front. The rear and side tabs are the top layer when printing on the right face and need supports (keep the support out of the `0.8 mm` gap under the side tabs).
  - **Door:** The bays are concealed behind a **perforated front door** (`parts/hdd_door.scad`) with a full-height center dovetail handle matching the case/lid joint profile.
  - **Attachment:** The door's side edges carry four `12.5 mm` hook segments each. Each hook has a stem through the sled opening and a head that reaches inside the case, behind a matching lug on the front wall's inside face (`3 mm` wide, `Y = 3.2–4.7 mm`).
  - **Locking:** Raise the door about `13 mm` to the entry position, push it in through the `3 mm` notches in the wall beside the opening, then lower it. The hook heads sit behind the lugs, so the door can't pull outward. A foot on the bottom edge rests on the `7.4 mm` tall sill (`Z = 15.0 mm`) and sets the locked height. The sill and door bottom sit `6.37 mm` above the rack shelf's `8.63 mm` front lip (`shelf_lip_h`), so the door clears the lip and can be lifted off with the case on the shelf. To remove it, raise the door and pull it off. At the entry position its top is `3.15 mm` below the lid's top face, so it comes off with another device standing on the lid.
  - **Handle:** A single full-height center dovetail on the outer face (`8 mm` neck, `14 mm` tip, `8 mm` proud of the panel). The hex-hole vents are split into two banks either side of a `17 mm` solid spine that backs the handle.
  - **Clearance:** `door_tol = 0.10 mm` between the hook heads and the lugs. The sled opening and door top out at `sled_open_z1`. The lugs start at `Z ≈ 15`, `54`, `93` and `133 mm`, with a `13 mm` entry notch (`door_notch_len`) directly above each. The notches are `0.5 mm` longer than the hooks, so the door goes in without binding, and the top ones end level with the top of the sled opening.
  - **Tight fit as printed:** the first printed door went into the notches but would not slide down behind the lugs. The `0.10 mm` is lost in printing: the walls print flat in `0.4 mm` layers, so the `4.7 mm` lugs come out `4.8 mm` tall, right where the hook heads start. The hook stems and the foot also have no side clearance, since they span the full width of the opening. If the door binds, clean any support residue off the hooks, then sand about `0.2 mm` off the lugs' inside faces. If the sides still rub, sand the lug edges facing the opening, or the stems' outer faces and the ends of the foot.

### 5. Airflow, Fans & Printability Trade-offs
- **Front-to-back cooling:** Intake enters through the perforated HDD door and front upper vents, flows across the drives and Mini-ITX board, and exhausts through two 120 mm rear fans. The PSU is mounted fan-left (rotated 180° about the front-to-back axis from the usual fan-right orientation), so it draws case air and exhausts it through its rear grille as a third exhaust. A right-wall intake would be about half covered by the rack shelf's side wall, which runs `2.15 mm` from the case, so the right wall is solid.
- **PSU rear opening:** The screw holes follow the ATX pattern for a fan-left PSU: seen from behind, the pair `138 mm` apart is on the right (fan side), and the AC socket and switch are at the bottom. A `40 mm` wide notch (`psu_ac_relief_w`) takes the opening down to `5 mm` from the PSU's bottom (`psu_ac_relief_z`), so the socket's raised frame doesn't stop the PSU sitting flush. The socket's position (`psu_ac_*` in `config.scad`) is estimated from a photo of the CL-550B, to about `±2 mm`; measure yours before printing `wall_rear_2`.
- **Rear fan placement:** The right-side 120 mm fan is centred on its wall panel at `X = 226.5 mm` (`rear_fan2_cx`). Its left and right hole columns fall either side of the lid beam's slot, and its frame stands `54.3 mm` clear of the PSU, so it doesn't block the PSU's fan or a wire guard on it. Both fans are centred vertically.
- **Zip-tie fan mounting:** The fans are meant to be zip-tied. In addition to standard `105 mm`-spaced M4 holes, extra zip-tie holes sit `14 mm` above the top row and `14 mm` below the bottom row (outside the 120 mm fan frame). At each corner, run a tie through the wall's M4 hole and the fan's corner hole, around the fan's edge and back out through the extra hole. M4 machine screws with nuts on the inside also work.
- **Front-wall cable zip-tie anchors:** Half-round zip-tie arches (`7.5 mm` wide × `3.75 mm` high opening, `2.4 mm` band, `10 mm` long) stand on the wall face with their openings facing up and down, so a tie wraps around cables running horizontally. They print support-free with the panel face down. They sit on the inside of the front wall panels: at `X = 180`, `252` and the power-button column `X ≈ 314.6` (`wall_front_1`), and `366, 398` (`wall_front_2`). Both front vents sit between their upper and lower anchor rows. The power button leaves a `24 mm` clearance circle for its M16 retention nut, at least `2 mm` below the anchor above it, and the 3 mm LED hole sits `23 mm` below the button.
- **Front-panel serial console:** The ROCK 5 ITX's video console doesn't work on the current kernel, so its 3-pin `DEBUG UART` header (`1500000 8N1`) is brought to the front through an Adafruit FT232H breakout (`ser_*` in `config.scad`). The breakout stands on edge on `base_c3_r0` (PCB vertical, components facing `+X`) in the gap between the ITX board edge and the front-right intake vent. Its flat back sits on two full-height standoff ribs on a `2.4 mm` plate. The USB-C opening is in `wall_front_2` (`9.4 × 15.4 mm`, centre `X ≈ 343.7`, `Z = 40 mm`).
- **Support-friendly vents & grilles:**
  - Every vent and grille (front upper and front-right intakes, both rear fan grilles, and the HDD door) uses the same `7.5 mm` hex lattice as the sleds and cage. Case vents and fan grilles use `5.9 mm` holes (`case_vent_hole_d`), leaving `1.6 mm` webs; the door, sleds and cage keep `6 mm` holes.
  - Wall panels print outer-face-down, so the lips, lugs, stays and zip-tie arches build straight up from the inside face. The I/O opening needs no breakaway braces.

---

## Project Structure

```text
alcatraz-case/
├── config.scad              # All parametric dimensions, clearances, and positions
├── assembly.scad            # Full assembly view & single-part export router
├── lib/
│   ├── primitives.scad      # Rounded boxes, dovetails, fan grilles, hex vents, standoffs
│   ├── markings.scad        # Part names and front arrows debossed inside the shell parts, and the front lettering
│   └── components.scad      # Reference models (ITX board, PSU, HDDs, fans, VEVOR rack shelf)
├── parts/
│   ├── base.scad            # 2×4 floor tiles, keystoned seams, wall-bottom pockets
│   ├── wall.scad            # 3 front + 3 rear + 2 left + 2 right wall panels
│   ├── wall_key.scad        # Drop-in keys across the wall-top seams and corners, and their pockets
│   ├── lid_beam.scad        # Support beam under the lid's centre seam, and its wall sockets
│   ├── lid.scad             # 2×4 lid tiles, cage capture ribs and corner braces
│   ├── hdd_cage.scad        # Standalone elevated 4-bay HDD cage
│   ├── hdd_sled.scad        # Tool-less pinch-latch 3.5" drive sled (print 4x)
│   ├── hdd_door.scad        # Perforated front drive bay door (stepped side hooks, full-height dovetail handle)
│   ├── dovetail_test.scad   # Keystone dovetail tolerance coupon
│   ├── key_test.scad        # Wall-top key clearance coupons
│   ├── seam_clip.scad       # Friction clip that holds the seam above the drive door closed, in four widths
│   ├── beam_test.scad       # Lid beam hook coupons for the front / rear wall slots
│   └── wall_test.scad       # Wall joint coupons: feet, corners and flat seams
├── MODULE_API.md            # Keystone joint module contract
├── GRID_FEATURE_MAP.md      # Feature → tile assignment map
├── renders/                 # Generated preview PNGs
├── stl/                     # Exported STL files ready for slicing, and the Bambu Studio projects (alcatraz-case-0.8.3mf, alcatraz-case-0.4.3mf)
├── section_xz.scad          # Full-assembly XZ section through the cage front-right foot (used by render.sh)
├── interference.scad        # Intersection of two assembly part groups / sled pull-out and cage drop-in sweeps (used by check_interference.sh)
├── check_interference.sh    # Report overlapping parts in the assembled case
├── check_dovetails.scad     # Lists every dovetail footprint and the gaps between them (used by check_dovetails.sh)
├── check_dovetails.sh       # Fail if any dovetails overlap or sit too close together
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
- `base_c0_r0.stl` … `base_c3_r1.stl` (8 floor tiles; print bottom-down)
- `wall_front_0.stl` … `wall_front_2.stl`, `wall_rear_0.stl` … `wall_rear_2.stl`, `wall_left_0.stl` / `wall_left_1.stl`, `wall_right_0.stl` / `wall_right_1.stl` (print outer face down)
- `wall_front_1_text.stl` (second-color lettering; print together with `wall_front_1.stl`, as parts of one object)
- `wall_key_mid.stl` (print 6×), `wall_key_corner_a.stl` (2×), `wall_key_corner_b.stl` (2×) (as exported, wide end on the bed)
- `wall_key_mid_10.stl`, `wall_key_mid_15.stl` (looser mid keys to try above the drive door, as exported)
- `seam_clip.stl` (four widths of the clip for the seam above the drive door; use one, base on the bed)
- `lid_beam.stl` (as exported, on its side; `235 mm` long)
- `lid_c0_r0.stl` … `lid_c3_r1.stl` (8 lid tiles; flip so the top face is on the bed)
- `hdd_cage.stl`
- `hdd_sled.stl` (print 4×)
- `hdd_door.stl`
- `dovetail_test_male.stl`, `dovetail_test_female_0.10.stl`, `dovetail_test_female_0.05.stl`
- `wall_test_foot.stl`, `wall_test_corner.stl`, `wall_test_mid.stl`, `wall_test_small.stl` (wall joint coupons, as exported)
- `beam_test.stl` (four lid beam hook coupons, as exported, on their sides)
- `key_test.stl` (mid and corner wall-top key coupons, as exported, grips on the bed)

`part=lid_l` / `lid_r` build left/right lid groupings from the tiles for previews; the exported lid parts are the eight tiles.

### Regenerate preview renders
```bash
./render.sh
```
Outputs `preview_front_iso.png`, `preview_interior.png`, `preview_shelf.png`, `preview_dovetails.png`, the single sled (`preview_sled.png`), the cage-foot assembly sections (`section_xz_full.png`, `section_xz_fr_foot.png`, `section_xz_fr_foot_cutaway.png`), and the keystone coupon (`preview_dovetail_test.png`) to `renders/`.

### Check for part interference
```bash
./check_interference.sh
```
Intersects every relevant pair of assembled part groups (the case body — base tiles plus the wall frame — lid, lid beam, wall-top keys, cage, sleds, drives, door, ITX board, PSU, serial adapter, temperature sensor, fans) and reports any overlap over `TOL` (default `0.5 mm³`) with its bounding box. The script still calls that body `chassis`. Neighbouring base tiles, lid tiles and wall panels are checked against each other too, and the walls against the base. Lid pairs are checked seated and at several heights along the straight drop-in from above, and the door both locked and raised to its push-in entry position (`door_entry`), where it must also clear a device standing on the lid (`above`). Each drive sled (with its drive) is also checked for a straight pull-out along `-Y`: its front-view silhouette is extruded from the cage front (`Y = 33.2 mm`) to outside the case and intersected with the chassis, so the front wall, opening edges and door lugs must all clear it (door removed). The VEVOR rack shelf reference model (`mock_vevor_shelf()` in `lib/components.scad`, dimensions under `shelf_*` in `config.scad`; show it in the assembly with `-D show_shelf=true`) is checked against the chassis, lid, door, sleds, drives and serial adapter with the case seated `0.5 mm` behind the shelf's front lip. The `cage_drop` group steps the whole HDD cage down its straight drop-in path and checks it against the chassis, keys, lid beam, PSU, ITX board and serial adapter. The `psu_out` group moves the PSU, with its raised AC socket and a fan guard, along its way out past the wall-top lips. The `bosses` group (the floor M4 insert bosses) is checked against the cage, ITX board, PSU, fans, sleds and drives. Cases run in parallel (`JOBS`, by default the number of CPU cores less 2, at most 6), and it takes about a minute. Name pairs to check only those, for example `./check_interference.sh door:lid psu:chassis`.

Exits non-zero if anything overlaps, and also if OpenSCAD gives an error or warning, a group name is unknown, a group turns out empty, or a case gives no result, so a broken model can't pass.

### Check dovetail spacing
```bash
./check_dovetails.sh
```
Compares every pair of dovetails within the base, the lid and each wall (tile seams, wall feet, corners and wall mid-seams) at their widest, and exits non-zero if any two overlap or sit closer than `dt_min_gap` (`1.6 mm`). Overlapping pockets merge and cut the floor or wall between them loose. `export_stls.sh` runs it first and stops if it fails.

### Check frozen parts
```bash
./check_frozen.sh
```
These parts are **frozen** because they have already been printed, so the rest of the design has to fit them as they are:

- HDD cage and drive sleds: printed since 2026-12-07, baseline commit `a9ea4b1`
- Base tiles (all 8): printed by 2026-12-28 and fit together well, baseline commit `c163bdb`

The script re-exports each frozen part from the current source and compares it byte-for-byte with its STL at that part's baseline commit. It exits non-zero if any of them would change, including changes that only reach them through shared `config.scad` values (for example the lid's rim thickness `lid_t`, which sets the cage height, or a wall foot position, which moves a base pocket). `export_stls.sh` runs it at the end, after writing the STLs, and exits non-zero if it fails. If a frozen part is deliberately changed and reprinted, update its baseline in the `FROZEN` list in the script. Setting `FROZEN_REF` compares every part against that one commit instead.

### Custom section views
`section_xz.scad` cuts the full assembly on an X/Z plane. `mode="slab"` draws a flat, per-part-colored profile; `mode="cutaway"` removes everything in front of the plane. Override the cut with `-D 'cut_y=<mm>'` and aim the camera at the same Y:
```bash
/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD --backend=Manifold --render --imgsize=1600,800 \
  --camera=216,120,85,90,0,0,560 --projection=ortho \
  -D 'mode="slab"' -D 'cut_y=120' -o renders/section_y120.png section_xz.scad
```
`full_assembly(only = "<group>")` in `assembly.scad` renders a single part group (`base`, `walls`, `keys`, `beam`, `lid_l`, `lid_r`, `cage`, `sleds`, `hdds`, `door`, `itx`, `psu`, `fans`, `serial`, `sensor`, `shelf`) at its assembled position.
