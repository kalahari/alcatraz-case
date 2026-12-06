# Alcatraz Case

A 3D-printable, fully enclosed **4U compact-depth rack-server case** designed in parametric OpenSCAD. It sits on a **VEVOR 2U 14" 19" rack shelf** and is engineered to print on a **Bambu Lab X2D** with hardwareless dovetail joinery, front-accessible I/O and drives, and front-to-back cooling.

![Front 3/4 Isometric View](renders/preview_front_iso.png)

---

## Target Hardware

| Component | Model / Spec | Placement & Orientation |
| :--- | :--- | :--- |
| **Motherboard** | Radxa ROCK 5 ITX (Mini-ITX, 170 × 170 mm) | Front-center on 10 mm M3 standoffs; I/O shield flush with the front wall |
| **Power Supply** | ASRock Challenger CL-550B (ATX, 86 × 140 × 150 mm) | Rear-right, standing vertically on a `1 mm` cradle; AC inlet on the rear, cables exit forward, 120 mm intake faces the right-wall vent |
| **Storage** | 4 × 3.5" SATA HDDs | Front-left in a standalone elevated cage with tool-less front-removable pinch-latch sleds behind a sliding perforated door |
| **Cooling** | 2 × 120 mm × 25 mm fans | Rear exhaust (M4 mounting holes + outer zip-tie holes) |
| **Front Control** | 16 mm momentary power button | Front panel |
| **Rack Mount** | VEVOR 2U 14" 19" rack shelf | Case rests on the shelf; another device sits directly on top of the lid |

---

## Bill of Materials

The printed case, lid, cage, sleds, and door assemble **without fasteners**. The items below are everything else needed to complete the server.

### Target electronics
| Qty | Item | Notes |
| ---: | :--- | :--- |
| 1 | Radxa ROCK 5 ITX (Mini-ITX) | Mounts on 4× M3 standoffs; I/O faces front |
| 1 | ASRock Challenger CL-550B ATX PSU (or equivalent 86 × 140 × 150 mm ATX) | Vertical, rear-facing AC inlet |
| 4 | 3.5" SATA HDDs | Side-mount in the sleds |
| 4 | SATA data cables | Board has 4× SATA |
| — | SATA power from PSU | Typically via PSU SATA power leads / breakout |

### Cooling & front panel
| Qty | Item | Notes |
| ---: | :--- | :--- |
| 2 | 120 × 120 × 25 mm case fans | Rear exhaust; M4 holes + outer zip-tie holes |
| 1 | 16 mm momentary metal panel-mount power button with LED ring | e.g. NOYITO 16 mm; LED rated 3–6 V / ≤20 mA. Wire `POWER SW` to `PWR_ON`/`PWR_GND` and `POWER LED±` to `PWR_LED±` on the ROCK 5 ITX `F_PANEL` header |
| 1 *(optional)* | 3 mm status LED + resistor/leads | Front panel has a 3 mm hole; board also exposes `HDD_LED±` on `F_PANEL` if you want drive-activity indication |

### Fasteners
| Qty | Item | Notes |
| ---: | :--- | :--- |
| 4 | M3 heat-set inserts (`≈4.6 mm OD × 6 mm`) | Press into the Mini-ITX floor standoffs |
| 4 | M3 × 6–8 mm screws | Motherboard to standoffs |
| 16 | `#6-32 × 1/4" (≈6 mm)` low-profile HDD screws | 4 per drive through the right-side `2.4 mm` sled flanges (left side is open); keep heads low (only `2.6 mm` sled-to-sled clearance) |
| 4 | `#6-32 × 1/4" (≈6 mm)` PSU screws | Through the `3.2 mm` rear wall into the ATX PSU; `#6-32 × 5/16" (≈8 mm)` also fine |
| 8 | M4 fan screws *(or zip-ties)* | 4 per 120 mm fan; zip-tie holes are provided as an alternative |
| up to 8 *(optional)* | M4 bolts + washers + nuts | Bolt the case to the VEVOR shelf through the bottom slots |

### Cable management & rack
| Qty | Item | Notes |
| ---: | :--- | :--- |
| 1 pack | Zip ties (`≈3.6–4.8 mm` wide) | 10 front-wall anchor loops + rear fan zip-tie holes |
| 1 *(optional)* | Fan splitter / hub | If the board lacks enough fan headers |
| 1 | VEVOR 2U 14" 19" rack shelf | Case sits on the shelf |

---

## Renders

### Open-Lid Interior Layout
Shows the recessed 4-bay HDD cage on the left, front-facing Mini-ITX board in the center, vertical ATX PSU at rear-right, and dual 120 mm rear exhaust fans.

![Open-Lid Interior Layout](renders/preview_interior.png)

### Exploded Dovetail Joinery
Shows the two-half split (`X = 216 mm`), floor and lid stopped Z-slide dovetails, full-height vertical seam tongue-and-groove, and the segmented wall-anchored lid rails (outer skirts continuous; mortises only at locking segments).

![Exploded Dovetail Seam View](renders/preview_dovetails.png)

### Wall-Rail Cross-Section
Support-free lid↔chassis lock: inverted dovetail tenon on the chassis with a 45° brace solid into the wall; lid female is an outer skirt + mortise with a 45° inner gusset (`tip = 10`, `neck = 6`, `depth = 5`).

| Chassis Male | Lid Female | Mated |
| :---: | :---: | :---: |
| ![Rail Male](renders/preview_rail_male.png) | ![Rail Female](renders/preview_rail_female.png) | ![Rail Profile](renders/preview_rail_profile.png) |

### Front-Removable HDD Sled & Dovetail Tolerance Coupon

| Tool-less Pinch-Latch Sled | Dovetail Fit Test Coupon |
| :---: | :---: |
| ![HDD Sled](renders/preview_sled.png) | ![Dovetail Test Coupon](renders/preview_dovetail_test.png) |

---

## Design Constraints & Key Decisions

### 1. Envelope & Rack Constraints
- **Outer dimensions:** `432.0 mm (W) × 235.0 mm (D) × 170.0 mm (H)` — fits inside the ~435–440 mm inner width of a 19" rack shelf and stays under the **4U limit (177.8 mm)**.
- **Solid lid:** Another rack device sits directly on top of the case, so the lid (`3.2 mm` thick with underside stiffening ribs) is completely solid with no top vents or protruding fasteners.
- **Wall & floor thickness:** `3.2 mm` walls (8 × 0.4 mm perimeters) and `3.6 mm` floor for rigidity under drive and PSU weight.
- **Front-first access:** Motherboard I/O, power button, and all four 3.5" drive bays face the front. Only the PSU AC inlet/switch and the two 120 mm exhaust fans are on the rear.

### 2. Two-Half Split & Hardwareless Joinery
To fit the **Bambu Lab X2D** build volume without gluing or metal brackets along the center seam, the chassis and lid are each split down the middle at `X = 216.0 mm` (`216 × 235 × 170 mm` per half):

- **Chassis floor dovetails:** 9 stopped vertical Z-slide dovetails evenly spaced at a `24.0 mm` pitch along the floor seam (`dt_neck = 12 mm`, `dt_tip = 18 mm`, `dt_depth = 10 mm`, `dt_tol = 0.05 mm`). A `2.0 mm` positive Z-stop floor on the right half prevents over-insertion when sliding the left half straight down.
- **Full-height vertical tongue-and-groove:** Both the front and rear walls carry a full-height tongue (`1.6 mm` wide × `3.0 mm` deep) on the left half mating into a groove on the right half. Running it full height keeps the two halves aligned vertically without interfering with the Z-slide assembly. The front upper vent is a single hex-hole field that skips any hole within `2 mm` of the seam tongue/groove, leaving a solid strip down the seam.
- **Lid seam dovetails:** 7 stopped Z-slide dovetails at a `32.0 mm` pitch with a `1.2 mm` top Z-stop cap, contained entirely within the `3.2 mm` lid plate so they never interfere with the wall rails or drop-in motion.
- **Tolerance test coupon:** `parts/dovetail_test.scad` generates a small calibration print to dial in `dt_tol` for your filament and printer before committing to the full chassis halves.

### 3. Drop-In Sliding Lid Lock
The lid locks onto the chassis without screws using **wall-anchored inverted dovetail rails** (`lid_rail_tol = 0.10 mm`) — no inner ledges, and printable without tree supports:
- **Chassis male:** Side walls are lowered by the dovetail depth (`lid_rail_d = 5 mm`) so the wall top sits at the tenon neck (`wall_top_z`). An inverted dovetail tenon (`tip = 10 mm` at the top, `neck = 6 mm` at the wall top) sits on a full-length 45° brace that is solid-filled into the wall. Tenons are **segmented** (3 interior locks of `30 mm` with `32 mm` gaps for drop-in, plus a rear-edge lock from `Y = 206 mm`) so the lid can drop between them.
- **Lid female:** Continuous outer skirts hang down outside the lowered side walls (rear corners filleted to match the lid plate). Segmented mortise sockets with a 45° inner gusset catch the tenons at the locking segments; gaps between sockets are the drop-in slots.
- **Assembly motion:** Hold the lid offset `+32 mm` toward the rear, drop it straight down onto the chassis rim, then slide it `32 mm` forward until it locks and hits the front stop. Profile-matched notches in the rear wall clear the capture blocks during the slide-on.
- **Center locking rails:** Short freestanding front and rear inverted-dovetail males (same tip/neck, 45° flanks, no ledge) sit `±20 mm` from the `X = 216 mm` seam.
  - The **front center males** end at `Y = 36 mm` so the front center sockets drop over open air.
  - The **rear center males** are extended by `4 mm` (`26 mm` total) and start at `Y = 201.5 mm` for extra rear-seam strength while clearing the lid's underside ribs at the `+32 mm` drop.
- **Front & rear wall top stiffening lips:** A `6 × 6 mm` triangular lip (`wall_top_lip`) runs along the inside top edge of both the front and back walls (flat top flush with `lid_seat_z`, 45° bottom slope for support-free printing). The right lid's transverse underside ribs are shortened by `wall_top_lip` so they clear the rear lip at the `+32 mm` drop-in offset.
- **Clearance retunes for the rail envelope:** PSU cradle lowered to `1 mm`, HDD cage stack shortened (`cage_h` / `cage_pad_h`), and `cage_x` inset past the lid capture gussets.

### 4. Standalone Elevated HDD Cage, Sleds & Door
Printing the 4-bay HDD cage integrated into the left chassis half would have required heavy internal supports and risked a failed full-half print. Instead, the cage is a **separate printable part** (`parts/hdd_cage.scad`):
- **Elevated `11 mm` on four corner feet:** Lifting the drive bays off the floor makes gripping and removing the lower sled latches much easier. The base plate sits above the `10 mm` Mini-ITX standoffs so the cage can slide past them.
- **Front-right foot set back `9.5 mm`:** The front-right foot, its rear bevel, and its chassis pocket are offset toward the rear (`cage_fr_dy` in `config.scad`) so the foot clears ITX standoff C.
- **Support-free cage orientation:** Designed to print with the **rear face on the build plate**; the front legs have 45° bevels on their rear faces so they print cleanly without supports.
- **Hex-lattice cage vents:** The side walls, drive-bay shelf, base plate (one panel per bay between the guide ribs, clear of the feet and front-leg bevels), the three riser walls, and the top capture plate (between the risers, kept clear of the right lid capture rib) use the same `6 mm` holes on a `7.5 mm` hex lattice as the sleds. Long slots made the walls/shelf tall and spindly in the rear-face-down print orientation and printed unevenly near the front (top of the print); the lattice keeps short webs in every direction.
- **Center riser reinforcement, rear backstop lips & right-wall spacer:** A full-depth `3.2 mm` vertical wall at the cage center (`X = cage_w / 2`) ties the drive-bay shelf to the top capture plate directly under the center lid capture rib. Top and bottom `10 mm` tall × `6.5 mm` deep backstop lips flush with the rear face stop the sleds `0.5 mm` behind their locked depth (`151.0 mm`) while leaving the middle open for airflow and printing support-free on the build plate. Bays are pitched at `sled_pitch = 34.5 mm` (`+0.6 mm` clearance between `2.0 mm` guide ribs, `2.6 mm` sled-to-sled in the screw-head zone), and the cage is widened by one spacer (`cage_guide_w = 2.0 mm`, `cage_w = 146.4 mm`) with a 4th set of top/bottom guide ribs along the inside of the right wall.
- **Tool-less retention inside the case:**
  - **Bottom:** Four raised pockets on the left chassis floor (`10.7 mm` deep, `0.3 mm` clear of the `11 mm` base) locate the cage in X and Y. Each pocket is open on its right (`+X`) side so the cage can slide in from the right, and its left (`-X`) wall stops the cage. The front pockets are also open toward the rear (`+Y`) to clear the bevel.
  - **Insertion:** Drop the cage onto the floor pockets from the right, then slide it left against the left-wall stays. The Mini-ITX board and PSU must be installed after the cage.
  - **Sides / Fore-Aft:** Stays on the inside of the left wall (`0.2 mm` gap) keep the top of the cage from shifting forward or back, extending up to just below the wall-rail 45° brace (`cage_stay_z1`). The stays extend down with a **45° bottom bevel** that meets the wall at the drive-bay shelf height so they print without supports. The cage itself sits at `cage_x = wall_t + lid_rail_clear_x + 1.5` to clear the left-wall rail sockets.
  - **Top / Right:** Three full-depth `4.0 mm` capture ribs on the underside of the left lid (`Y = 33.2–191.2 mm`) lock the cage in place once the lid slides forward: two shorter ribs hold the top capture plate down (`0.3 mm` clearance), and a taller rib drops down along the right side of the cage (`0.3 mm` gap) to prevent rightward movement. All three ribs have `4.0 mm` filleted ends so they glide over the cage without catching during the `+32 mm` lid slide.
- **Recessed front bays, open-front sleds & sliding door:** The cage is recessed `30 mm` behind the front wall to leave room for SATA data and power plugs. Each drive mounts in a tool-less **pinch-latch sled** (`parts/hdd_sled.scad`) designed to print lying on its **right face** (`0.4 mm` nozzle / `0.2 mm` layer):
  - **Open left / right C-channel:** Left side is fully open; the right side keeps `16 mm` top, bottom, and rear flanges (`sled_wall = 2.4 mm`) for drive screw mounts.
  - **Hex-staggered vents:** Rear wall and top/bottom rails use `6 mm` holes on a `7.5 mm` hex lattice (rail vents pulled in one row at each end for strength at the latch bases and rear corners).
  - **Pinch latches:** Top and bottom tabs are `3.2 mm` thick (`8 × 0.4 mm`) at the tip, extend `20 mm` past the cage catch bars (`Y = -25 mm`, `5 mm` clear of the front wall), and have the left rail wing removed with a `3.2 mm` right relief slot (support clearance when printing on the right face). Latch bases are halved to `1.6 mm` on the drive-facing side for easier pinch flex. Two 45° triangular grip teeth at the tip and a 45° catch tooth (`1.6 mm` tall) snap into matching `1.8 mm` deep 45° V-groove indents on the cage's front catch bars.
  - **Door:** The bays are concealed behind a **perforated front door** (`parts/hdd_door.scad`) with a full-height center dovetail handle matching the case/lid joint profile.
  - **Attachment:** The door's side edges carry three `25 mm` hook segments each (`3` sets per edge). Each hook has a stem through the sled opening and a head that reaches inside the case, behind a matching lug on the front wall's inside face (`3 mm` wide, `Y = 3.2–4.7 mm`).
  - **Locking:** Raise the door `25 mm` to the entry position, push it in through the `3 mm` notches in the wall beside the opening, then lower it. The hook heads sit behind the lugs, so the door can't pull outward. A foot on the bottom edge rests on the sill (`Z = 4.1 mm`) and sets the locked height. To remove it, raise the door and pull it off.
  - **Handle:** A single full-height center dovetail on the outer face (`8 mm` neck, `14 mm` tip, `8 mm` proud of the panel). The hex-hole vents are split into two banks either side of a `17 mm` solid spine that backs the handle.
  - **Clearance:** `lid_rail_tol = 0.10 mm` between the hook heads and the lugs. The sled opening and door top out just below the wall-rail brace (`sled_open_z1`). The lugs sit at `Z ≈ 7–32 mm`, `57–82 mm` and `107–132 mm`, and the entry notches at `Z ≈ 32–57 mm`, `82–107 mm` and `132–157 mm`.

### 5. Airflow, Fans & Printability Trade-offs
- **Front-to-back cooling:** Intake enters through the perforated HDD door and front upper vents, flows across the drives and Mini-ITX board, and exhausts through two 120 mm rear fans. The PSU has its own dedicated intake vent on the right wall.
- **Rear fan placement:** The right-side 120 mm fan is positioned at `X = 280.0 mm` so its bore clears both the `X = 216 mm` chassis seam and the PSU cutout on the right.
- **Zip-tie fan mounting:** In addition to standard `105 mm`-spaced M4 holes, extra zip-tie holes sit `14 mm` above the top row and `14 mm` below the bottom row (outside the 120 mm fan frame).
- **Front-wall cable zip-tie anchors:** Ten support-free zip-tie loops (`7.5 × 3.2 mm` horizontal pass-through tunnel, 45° bottom bevel and peaked roof) line the inside of the front wall above and below the front-center upper vent (`X = 180, 252 mm`), power button/LED (`X = 307.6 mm`), and front-right intake vent (`X = 366, 398 mm`).
- **Support-friendly vents, grilles & lid rails:**
  - Every vent and grille (front upper and front-right intakes, right-wall PSU intake, both rear fan grilles, and the HDD door) uses the same `6 mm` holes on a `7.5 mm` hex lattice as the sleds and cage. Round holes in the upright walls print cleanly without supports or long bridges, and the lattice has no tall, unsupported slats. Fan grilles keep only whole holes that sit inside the `116 mm` bore.
  - The wall-anchored lid rails replace the old flat inner ledges: every overhang on the male brace and female gusset is ≤45°, so the chassis and lid halves print **without tree supports** for the lid lock.

---

## Project Structure

```text
alcatraz-case/
├── config.scad              # All parametric dimensions, clearances, and positions
├── assembly.scad            # Full assembly view & single-part export router
├── lib/
│   ├── primitives.scad      # Rounded boxes, dovetails, fan grilles, hex vents, standoffs
│   └── components.scad      # Reference models (ITX board, PSU, HDDs, fans)
├── parts/
│   ├── chassis.scad         # Left & right chassis halves, seam tongue/groove, stays, pockets
│   ├── lid.scad             # Left & right lid halves, drop-in rails, ribs, cage capture pads
│   ├── hdd_cage.scad        # Standalone elevated 4-bay HDD cage
│   ├── hdd_sled.scad        # Tool-less pinch-latch 3.5" drive sled (print 4x)
│   ├── hdd_door.scad        # Perforated front drive bay door (stepped side hooks, full-height dovetail handle)
│   └── dovetail_test.scad   # Tolerance calibration coupon
├── renders/                 # Generated preview PNGs
├── stl/                     # Exported STL files ready for slicing
├── rail_xsection.scad       # Wall-rail XZ cross-section helper (used by render.sh)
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
- `dovetail_test_females_0.10-0.05.stl`

### Regenerate preview renders
```bash
./render.sh
```
Outputs `preview_front_iso.png`, `preview_interior.png`, `preview_dovetails.png`, and the wall-rail cross-sections (`preview_rail_male.png`, `preview_rail_female.png`, `preview_rail_profile.png`) to `renders/`.
