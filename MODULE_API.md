# Grid joint MODULE API (phase 1)

Seams: `grid_seam_xs = [108, 216, 324]`, `grid_seam_ys = [117.5]`.
Seated section: `dt_neck` / `dt_tip` / `dt_depth`. `dt_keystone` (0.15) per side at leading end only.
No stops on new joints.

Origin for every joint module = seated neck centre (wide mouth). Narrow tip lies `length` along `axis`.
`protrude` = neck-to-tip direction. Both are `+x`/`-x`/`+y`/`-y`/`+z`/`-z` and must be perpendicular.
`expand` grows the section for a female.

| Module | Role |
|---|---|
| `dovetail_keystone(length, neck, tip, depth, keystone, expand, axis, protrude)` | Keystoned solid |
| `dt_male_tab(length=dt_tab_len, ..., keystone=dt_keystone, axis, protrude)` | Male (`expand`=0) |
| `dt_female_pocket(length, ..., expand=dt_tol, through=0.4, end_clear=dt_end_clear, axis, protrude)` | Female cutter |
| `dt_female_post(length=dt_post_len, ..., expand, skin=dt_post_skin, back=dt_post_back, end_clear, axis, protrude)` | Post with pocket; neck face = open slot |
| `dt_frame(axis, protrude)` | Orientation helper |

Placement:
- Tile grids: `+X`/`+Y` edges → `dt_male_tab`; neighbour `-X`/`-Y` → `dt_female_pocket`. Column seams `protrude="+x"`; row seams `protrude="+y"`. Press `axis="-z"` or `"+z"`.
- Wall mid-seams (front/rear/side splits): male on the **higher index** panel, `protrude` toward the lower index. Left mid-seam uses a compact section to clear the cage; right mid-seam only has a tab above the PSU.
- Side-wall front/rear edges → `dt_female_post`. Front/rear wall ends → `dt_male_tab`. Insertion along Y.
- Every wall bottom has males; base perimeter has females (`wall_front_foot_xs` / `wall_side_foot_ys` in config). Assemble wall frame, then press `axis="-z"` into base.
- Lid beads only on the **side** skirts (Y-slide lock). Front/rear walls have no grooves.

Lid stubs (XY: `x=0` wall outer face, `+x` toward skirt, `y` up):
- `lid_bead_xz` / `lid_groove_xz(tol=lid_bead_tol)`
- `lid_bead_segment(y0,y1,...)` / `lid_groove_segment(y0,y1,...)`
- Gaps `lid_seg_slide` (32); lock length `lid_bead_seg` (30).
