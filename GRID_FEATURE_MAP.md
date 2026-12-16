# Alcatraz grid-panel feature → part map

**Grid:** cols `c0–c3` = X bands [0,108), [108,216), [216,324), [324,432); rows `r0/r1` = Y [0,117.5), [117.5,235).
**Legacy seam:** old left/right split at X≈214; new vertical mates at **X=216** (`c1|c2`).

## Frozen parts → tile constraints

| Frozen STL | World footprint (approx) | Constrained tiles |
|------------|-------------------------|-------------------|
| `hdd_cage.stl` | X 10.2–156.6, Y 33.2–191.2, feet on Z=floor_t | `base_c0_r0`, `base_c1_r0` (floor pockets); lid capture on left perimeter lid tiles |
| `hdd_sled.stl` | bays in cage local space | none on chassis grid |
| Lid (being redesigned / unfrozen) | — | Cage capture rib YZ must stay compatible with frozen cage |

## Joinery (locked)

| Feature | Host part(s) |
|---------|----------------|
| Keystoned tile dovetails, no Z-stops | Male on **+X / +Y** tile at each internal seam |
| Wall bottom males (−Z) | All `wall_*_*` |
| Base perimeter females | Perimeter `base_*_*` |
| Corner: side female posts; front/rear end males; front −Y / rear +Y | `wall_left_*` / `wall_right_*` posts + `wall_front_*` / `wall_rear_*` males |
| Wall frame then press −Z into base | All walls → base |
| Lid skirt male beads / wall outer female grooves | Perimeter lid tiles + side (and front/rear as needed) walls |

## Chassis — structure & floor

| Feature | New part | Overlap / frozen |
|---------|----------|------------------|
| Bottom edge chamfer | All outer `base_*_*` | — |
| HDD cage floor pockets + gussets | `base_c0_r0` (FL+FR front); `base_c0_r1` / `base_c1_r1` (rear feet at Y≈179–185) | Frozen cage feet |
| Cage wall stays + gussets | `wall_left_0` | ~85 mm into `wall_left_1` |
| Cage anti-tilt rib | `wall_left_0` | ~75 mm into `wall_left_1` |
| Shelf M4 bosses (6×) | FL→`base_c0_r0`; FR→`base_c3_r0`; rear→`base_c0_r1`…`base_c3_r1` | — |
| ITX M3 standoffs | `base_c2_r0` (centroid) | spans into c1/c3/r1 |
| PSU cradle + stops | `base_c3_r0` / `base_c3_r1` | — |
| Door hook lugs | `wall_front_0`, `wall_front_1` | — |
| Front/rear wall-top lips | Each `wall_front_*` / `wall_rear_*` | — |
| Floor stiffening ribs Y=65/130/195 | `base_c1_r0`, `base_c2_r0`, `base_c2_r1` | long X span |
| Left wall vertical ribs Y=55/118/180 | `wall_left_0` (55,118); `wall_left_1` (180) | — |
| Corner cubes FL/FR/RL | `wall_left_0`, `wall_right_0`, `wall_left_1` | — |
| FT232H serial mount + inserts | `base_c3_r0` | mates `wall_front_3` USB |

## Front wall cutouts

| Feature | New part |
|---------|----------|
| Door notches / sled opening | `wall_front_0` + `wall_front_1` (opening dominant on `wall_front_1`) |
| ITX I/O aperture + braces | `wall_front_2` |
| Front-centre vent | `wall_front_2` |
| Power button + LED | `wall_front_2` (X≈314.6) |
| Serial USB-C + FR vent | `wall_front_3` |
| Zip anchors | `wall_front_1` (180); `wall_front_2` (252, pwr_btn); `wall_front_3` (366,398) |

## Rear wall & sides

| Feature | New part |
|---------|----------|
| Rear fan #1 (cx≈83.4) | `wall_rear_0` |
| Rear fan #2 (cx≈280) | `wall_rear_2` |
| PSU rear cutout | `wall_rear_3` |
| Side lid grooves (new lock) | `wall_left_*`, `wall_right_*` |

## Lid (redesign; unfreeze)

| Feature | New part |
|---------|----------|
| Plate tiles | `lid_c0_r0`…`lid_c3_r1` |
| Cage capture ribs (keep cage-compatible) | `lid_c0_r0`, `lid_c1_r0` |
| Outer skirts + male beads | `lid_c0_*` (left), `lid_c3_*` (right); front/rear perimeter as needed |
| Underside ribs | per-tile short ribs at seams |

## Implementer rules

1. One feature → one part name; straddlers assigned to the dominant / +index male tile.
2. Do not relocate cage feet pockets or capture-rib Y without unfreezing cage.
3. Unfreeze lid in `check_frozen.sh` when lid tiles land.
4. `wall_front_2` / `base_c2_*` / `lid_c2_*` own the old ~214 mm centre zone (now seam at 216).
