# Grid joint MODULE API (phase 1)

Seams: `grid_seam_xs = [108, 216, 324]`, `grid_seam_ys = [117.5]`. Front wall panels: `wall_front_seam_xs = [153.9, 332]`; rear: `wall_rear_seam_xs = [157, 296]`.
Seated section: `dt_neck` / `dt_tip` / `dt_depth`. `dt_keystone` (0.15) per side at leading end only.
No stops on new joints.

Origin for every joint module = seated neck centre (wide mouth). Narrow tip lies `length` along `axis`.
`protrude` = neck-to-tip direction. Both are `+x`/`-x`/`+y`/`-y`/`+z`/`-z` and must be perpendicular.
`expand` grows the section for a female.

| Module | Role |
|---|---|
| `dovetail_keystone(length, neck, tip, depth, keystone, expand, axis, protrude)` | Keystoned solid |
| `dt_male_tab(length=dt_tab_len, ..., keystone=dt_keystone, axis, protrude)` | Male (`expand`=0) |
| `dt_female_pocket(length, ..., expand=dt_tol, through=0.4, end_clear=dt_end_clear, axis, protrude)` | Female cutter. `end_clear` is optional; `0` or `false` leaves the pocket at `length` |
| `dt_female_post(length=dt_post_len, ..., expand, skin=dt_post_skin, back=dt_post_back, end_clear, axis, protrude)` | Post with pocket; neck face = open slot |
| `dt_frame(axis, protrude)` | Orientation helper |

Placement:
- Tile grids: `+X`/`+Y` edges → `dt_male_tab`; neighbour `-X`/`-Y` → `dt_female_pocket`. Column seams `protrude="+x"`; row seams `protrude="+y"`. Press `axis="-z"` or `"+z"`.
- Lid drops straight down: its rim rests on the wall tops and its thicker core sits inside the wall-top lips. Gravity holds it; there is no latch. Lid tabs are the full slab thickness (`lid_t + lid_core_drop`). The row seam and the X=324 seam use `axis="+z"` (pocket tile slides down over the male), X=108 and X=216 use `"-z"`, so every tile hangs from the lift-ear tiles.

### Wall joints (implemented — see also `SEAM_CONTRACT.md`)

Ground truth: `parts/wall.scad` header, `wall_mid_joint`, corner joints, feet; matching base pockets in `parts/base.scad`. Walls print **outer-face-down**; seated bottoms hang into the base. Frozen: cage/sled @ `a9ea4b1`, `cage_x = 10.2` unchanged; base tiles @ `c163bdb`, so the feet must keep fitting the printed pockets.

**1) Flat mid-seams** (`front_0|1`, `front_1|2` at `wall_front_seam_xs`; `rear_0|1`, `rear_1|2` at `wall_rear_seam_xs`; `left_0|1`, `right_0|1`):
- Insertion `axis` = **wall normal** through the plate (`length = wall_mid_len = wall_t`): front `"+y"` from `Y=0`, rear `"-y"` from `Y=case_d`, left `"+x"` from `X=0`, right `"-x"` from `X=case_w`.
- `protrude` = **across the seam** toward the lower-index panel (e.g. front `protrude="-x"`), with `depth = wall_mid_tab_depth(tip)` (`6`, or `5` for the small tabs beside the door). The outline lies flat on the bed on both panels, so the depth isn't tied to `wall_t`. Do **not** set both `axis` and `protrude` to the wall normal.
- Male on the **higher-index** panel. The front `X = 153.9` seam has one tab above the door and a small one in the `7.4 mm` sill below it; `side_left_seam_tabs` and `side_right_seam_tabs` now run the full wall height.
- Through-thickness only — **no** inward pads. Left clears frozen `cage_x = 10.2`; left mid-seam pockets use `end_clear = 0` so they stop at the inner face. Right mid-seam stays in the plate, clear of the PSU.

**2) Corners** (front/rear × left/right) — side males into front/rear sockets:
- `corner_male_tab(side, rear, zc)` on each side-panel front/rear end; `corner_female_pocket(...)` in the matching front/rear end. Own snap section (`corner_*` in `parts/wall.scad`): 14° slope, no keystone, `corner_tol = 0.10`, mouth `corner_snap = 0.15` narrower per side.
- Left `axis="+x"` from `X=0`; right `axis="-x"` from `X=case_w` (press toward centre). `protrude` through the front/rear thickness toward the outer face (`"-y"` front / `"+y"` rear). `depth = wall_t`; `length = wall_t`. Corner sockets run `corner_end` (0.4) deeper than the side-wall thickness.
- Side plates stop at the front/rear inner faces. Z centres: `corner_tab_zs`. Door-lug clearance at front-left; PSU clearance at rear-right.
- Every outside edge is chamfered by `case_chamfer`: each shell part is intersected with `case_envelope()` (the lid with `lid_envelope()`, which adds the ears).

**Wall-top keys** (`parts/wall_key.scad`): `wall_key(kind)` is one key as printed (`"mid"`, `"corner_a"`, `"corner_b"`), `wall_keys()` all ten seated, `wall_key_pads(side)` the thicker lip, `wall_key_pockets()` every pocket cutter. See `SEAM_CONTRACT.md` §4.

**Seam clip** (`parts/seam_clip.scad`): `seam_clip(width)` is one clip as printed, `seam_clip_seated(width)` the same clip above the drive door, `seam_clip_set()` every width in `clip_widths`.

**Lid support beam** (`parts/lid_beam.scad`): `lid_beam()` seated, `lid_beam_print()` as printed, `beam_socket_pad(side)` the thicker lip, `beam_socket(side)` the socket cutter (`side` = `"front"` / `"rear"`). See `SEAM_CONTRACT.md` §5.

**3) Wall → base feet:**
- `dt_male_tab`, `axis="-z"`, `length=base_t`, `depth=wall_foot_depth` (**≤ `wall_t`**). Neck on the **outer** face; tip at/near the inner face — no interior-floor bite past the inner wall face.
- Press the assembled wall frame into the base on **`axis="-z"`**. Centres: `wall_front_foot_xs` / `wall_rear_foot_xs` / `wall_side_foot_ys`. Each side half uses four centres on a `24 mm` pitch.
- Base perimeter females (`wall_pocket`) match `wall_foot_depth` exactly; the feet are `wall_foot_tol` narrower per side.

**Assembly markings** (`lib/markings.scad`): `mark_base(c, r)`, `mark_lid(c, r)`, `mark_wall_front(i)`, `mark_wall_rear(i)`, `mark_wall_left(r)`, `mark_wall_right(r)` and `mark_beam()` are cutters in each part's own coordinates, `mark_d` deep. `logo_pocket(x, z)` and `logo_inlay(x, z)` are the front lettering's cutter and the solid that fills it, `logo_d` deep; `wall.scad` places them (`logo_x`, `logo_z`) and exposes the inlay as `wall_front_1_text()`. Positions are set by hand, so check them after moving a vent, boss or rib.
