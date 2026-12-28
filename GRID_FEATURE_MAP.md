# Alcatraz grid-panel feature → part map

**Grid:** cols `c0–c3` = X bands [0,108), [108,216), [216,324), [324,432); rows `r0/r1` = Y [0,117.5), [117.5,235). The front wall has its own bands: `wall_front_0` [0,153.9), `wall_front_1` [153.9,332), `wall_front_2` [332,432]. So does the rear wall: `wall_rear_0` [0,157), `wall_rear_1` [157,296), `wall_rear_2` [296,432].

## Frozen parts → tile constraints

| Frozen STL | World footprint (approx) | Constrained tiles |
|------------|-------------------------|-------------------|
| `hdd_cage.stl` | X 10.2–156.6, Y 33.2–191.2, feet on Z=cage_z0 (8.6, 1 mm above the 7.6 mm floor) | `base_c0_r0`, `base_c1_r0` (floor pockets); lid capture on left perimeter lid tiles |
| `hdd_sled.stl` | bays in cage local space | none on chassis grid |
| `base_c0_r0.stl` … `base_c3_r1.stl` | X 0–432, Y 0–235, floor Z 0–7.6 | every wall panel (feet must match the printed pockets: `wall_*_foot_xs` / `wall_side_foot_ys`, `wall_foot_depth`); PSU, ITX, serial and cage mounts |

## Joinery (locked)

| Feature | Host part(s) |
|---------|----------------|
| Keystoned tile dovetails, no Z-stops | Male on **+X / +Y** tile at each internal seam |
| Wall bottom males (−Z) | All `wall_*_*` |
| Base perimeter females | Perimeter `base_*_*` |
| Corner: side males; front/rear sockets; press toward centre | Males `wall_left_*` / `wall_right_*`; sockets `wall_front_0`/`2`, `wall_rear_0`/`2` |
| Wall-top keys: 6 × `wall_key_mid`, 2 × `wall_key_corner_a` (FL, RR), 2 × `wall_key_corner_b` (FR, RL) | Pockets in every `wall_*_*` |
| Lid support beam (`lid_beam`, X = 216) | Sockets in `wall_front_1` / `wall_rear_1` |
| Temperature sensor zip-tie slots | `lid_beam` (Y = 155 and 180) |
| Wall frame then press −Z into base | All walls → base |

## Chassis — structure & floor

| Feature | New part | Overlap / frozen |
|---------|----------|------------------|
| HDD cage floor pockets + gussets | `base_c0_r0` (FL); `base_c1_r0` (FR); `base_c0_r1` / `base_c1_r1` (rear feet at Y≈179–191) | Frozen cage feet |
| Cage rear wall stay + gusset | `wall_left_1` | — |
| Cage anti-tilt rib | `wall_left_0` | ~75 mm into `wall_left_1` |
| Shelf M4 bosses (6×) | FL→`base_c0_r0`; FR→`base_c3_r0`; rear→`base_c0_r1`…`base_c3_r1` | — |
| ITX M3 standoffs | `base_c1_r0`, `base_c1_r1`, `base_c3_r0`, `base_c3_r1` (one each) | Insert holes end inside the standoffs, above the floor |
| PSU stops | `base_c3_r0` / `base_c3_r1` | — |
| Door hook lugs | `wall_front_0`, `wall_front_1` | — |
| Wall-top lips | Every `wall_*_*` | Clear of the frozen cage's drop-in path; PSU slides forward and left to clear them |
| FT232H serial mount + inserts | `base_c3_r0` | mates `wall_front_2` USB |

## Front wall cutouts

| Feature | New part |
|---------|----------|
| Door notches / sled opening | opening in `wall_front_0`; right-hand notches in `wall_front_1` |
| ITX I/O aperture + inside shield pocket | `wall_front_1` |
| Front-centre vent | `wall_front_1` |
| Front lettering | pocket in `wall_front_1`; inlay `wall_front_1_text` |
| Power button + LED | `wall_front_1` (X≈314.6) |
| Serial USB-C + FR vent | `wall_front_2` |
| Zip anchors | `wall_front_1` (180, 252, pwr_btn); `wall_front_2` (366,398) |

## Rear wall & sides

| Feature | New part |
|---------|----------|
| Rear fan #1 (cx≈83.4) | `wall_rear_0` |
| Rear fan #2 (cx≈226.5) | `wall_rear_1` |
| PSU rear cutout | `wall_rear_2` |

## Lid

| Feature | New part |
|---------|----------|
| Plate tiles | `lid_c0_r0`…`lid_c3_r1` |
| Cage capture ribs (keep cage-compatible) | `lid_c0_*`, `lid_c1_*` (split at Y=117.5) |
| Cage corner braces | One each on `lid_c0_r0`, `lid_c0_r1`, `lid_c1_r0`, `lid_c1_r1` |
| Lift ears, front and rear (split at X=216) | `lid_c1_r0` + `lid_c2_r0`, `lid_c1_r1` + `lid_c2_r1` |
| Rim step (thin edge over the walls, core inside the lips) | Every `lid_*_*` |

## Implementer rules

1. One feature → one part name; straddlers assigned to the dominant / +index male tile.
2. Do not relocate cage feet pockets or capture-rib Y without unfreezing cage.
3. `base_c2_*` / `lid_c2_*` own the centre zone right of the X=216 seam.
