# Wall seam geometry contract

**Status:** mid-seams, corner joints, and wall→base feet implemented in `parts/wall.scad` / matching `parts/base.scad`.  
**Frozen:** `hdd_cage` / `hdd_sled` at `a9ea4b1`; do not change cage/sled geometry or `cage_x` (`10.2`). All eight `base_c*_r*` tiles at `c163bdb`; the wall feet have to match their pockets.  
**Print:** walls print **outer-face-down**; bottom males still hang into the base when seated.

Shared section params remain `dt_neck` / `dt_tip` / `dt_depth` / `dt_keystone` / `dt_tol`. Wall thickness `wall_t = 3.2`. Outside edges, vertical corners included, have a `case_chamfer` (1 mm) chamfer.

---

## 1. Flat mid-seams

Seams: front `0|1`, `1|2` at `X = wall_front_seam_xs` (`153.9`, `332`); rear `0|1`, `1|2` at `X = wall_rear_seam_xs` (`157`, `296`); left `0|1` and right `0|1` at `Y = grid_seam_ys[0]` (`117.5`).

| | **Before (legacy)** | **After (current)** |
|---|---|---|
| **Mating / insertion** | Vertical press `axis="-z"` | **Wall normal** through `wall_t` (`length = wall_mid_len = wall_t`) |
| **Front mid-seam** | Local pad inward (+Y); dovetail `axis="-z"`, `protrude` along seam | `axis="+y"` from `Y=0`; `protrude="-x"` across seam toward lower-index; `depth = wall_mid_depth` |
| **Rear mid-seam** | Same pattern, mirrored at `Y = case_d` | `axis="-y"` from `Y=case_d`; `protrude` across seam toward lower-index; same depth |
| **Left mid-seam** | Pad inward (+X); compact section; `axis="-z"` | `axis="+x"` from `X=0`; `protrude` across seam toward lower-index (−Y); no inward pad |
| **Right mid-seam** | Pad inward (−X); `axis="-z"` | `axis="-x"` from `X=case_w`; `protrude` across seam toward lower-index (−Y); no inward pad |
| **Male ownership** | Higher-index panel | **Unchanged** — male on higher-index panel |
| **Z bands** | `front_seam_tabs`, `rear_seam_tabs`, `side_left_seam_tabs`, `side_right_seam_tabs` | All tabs start above the `7.6 mm` floor; the front `X = 153.9` seam has two small tabs, in the sill and above the door; the `X = 332` seam skips the power button's nut; both side lists now run the full wall height |
| **Depth / pad** | Inward pad `wall_pad_reach() ≈ 21.3` (default); left compact ≈ `8.5` | Through-thickness: `wall_mid_depth` (6), or `wall_mid_small_depth` (5) in the strips above and below the door. **No** inward pads |
| **Through-thickness** | Tip wider than `wall_t` → pad into interior | Outline lies flat on the bed on both panels, so the depth isn't limited by `wall_t`; `dt_tol` fits |
| **Left clearance** | Compact section; pad ≤ `cage_x − 0.3` | Through-thickness mid-seam stays in the wall; the cage stay sits at the cage's rear end, so the tab row runs the full height. Left pockets use `end_clear = 0` so they do not cut the anti-tilt rib |
| **Right clearance** | Only tab above PSU (`side_right_seam_tabs`) | Through-thickness mid-seam stays in the wall; PSU is 2 mm inboard, so the tab row runs the full height |

### After: axis / protrude (mid-seam)

Convention: origin = seated neck centre on the seam at the **outer** face; `axis` = insertion (wall normal into the plate); `protrude` = neck→tip **across the seam** toward the lower-index panel (not the wall normal). `length = wall_t` (through thickness); `depth = wall_mid_depth`.

Local helper (`wall_mid_joint`): `axis="+y"`, `protrude="-x"`, then mapped to world per wall.

| Seam | Male panel | Female panel | `axis` (insertion = wall normal) | `protrude` (across seam → lower-index) | Depth |
|---|---|---|---|---|---|
| Front `i\|i+1` | `front_{i+1}` | `front_i` | `"+y"` from `Y=0` | `"-x"` | `wall_mid_depth` |
| Rear `i\|i+1` | `rear_{i+1}` | `rear_i` | `"-y"` from `Y=case_d` | across seam toward lower-index | same |
| Left `0\|1` | `left_1` | `left_0` | `"+x"` from `X=0` | across seam toward lower-index (−Y) | same; full-height tab row; pockets stop at `wall_t` |
| Right `0\|1` | `right_1` | `right_0` | `"-x"` from `X=case_w` | across seam toward lower-index (−Y) | same; full-height tab row |

Do **not** treat both `axis` and `protrude` as the wall normal: insertion is the normal; bite depth across the seam is `protrude`.

Assembly motion for mid-seams: after each wall’s own mid-panels are joined along the wall normal, the closed wall frame is still pressed into the base on `axis="-z"` (see §3).

---

## 2. Corners (front/rear × left/right)

**Snap joint (2026-12-28), fit B10 from the coupons in `parts/wall_test.scad`.** It has its own section, not `dt_neck` / `dt_tip`: `corner_tab_neck` 16.4 at the inner face, `corner_tab_tip` 18 at the outer face (14° slope, so the layer stairs stay small), no keystone. Each side is `corner_snap` (0.15) narrower at the mouth than at the inner end, on tab and socket alike; the socket adds `corner_tol` (0.10) per side. The tabs' last layer is `corner_lead` (0.3) narrower per side to start them. The earlier keystoned 43° dovetail was too tight at `dt_tol` and backed out when loosened.

Side walls carry the males. Front/rear walls carry the sockets. Each side wall seats by pressing in from the outside toward the case centre.

| | **Previous (reset)** | **Now** |
|---|---|---|
| **Male** | None | `corner_male_tab` on each side-panel front/rear end |
| **Female** | None | `corner_female_pocket` in the front/rear end of `front_0`/`2` and `rear_0`/`2` |
| **Reach** | Plain plates | Male extends through the front/rear thickness (`depth = wall_t`); `length = wall_t` fills the side-wall thickness. The socket is `corner_end` (0.4) deeper |
| **Insertion** | Unjoined | Left `axis="+x"`; right `axis="-x"` (press toward centre) |
| **Plates** | Both plates ran to the outer corner | Side plates stop at the front/rear inner faces; front/rear own the corner square |
| **Chamfer** | Full-height on both meeting panels | `case_chamfer` (1 mm) on every outside edge, cut by `case_envelope()` |

### Corner axis / protrude

Origin = seated neck centre on the front/rear **inner** face at the outer side. `axis` = insertion toward centre. `protrude` = neck→tip through the front/rear thickness toward the outer face. Width (`corner_tab_neck` / `corner_tab_tip`) is along Z. Centres: `corner_tab_zs`.

| Corner | Male | Female | Origin (neck) | `axis` | `protrude` |
|---|---|---|---|---|---|
| Front-left | `left_0` | `front_0` | `(0, wall_t, zc)` | `"+x"` | `"-y"` |
| Front-right | `right_0` | `front_2` | `(case_w, wall_t, zc)` | `"-x"` | `"-y"` |
| Rear-left | `left_1` | `rear_0` | `(0, case_d − wall_t, zc)` | `"+x"` | `"+y"` |
| Rear-right | `right_1` | `rear_2` | `(case_w, case_d − wall_t, zc)` | `"-x"` | `"+y"` |

Front-left sockets stay inside `X ≤ wall_t + corner_end` (3.6), clear of the door lug. Rear-right sockets stay in the rear-wall thickness, clear of the PSU.

---

## 3. Wall → base feet

| | **Before (legacy)** | **After (current)** |
|---|---|---|
| **Press** | Assembled frame → base, `axis="-z"` | **Unchanged** `axis="-z"` |
| **Neck** | On outer face; `protrude` inward (+y / −y / +x / −x) | **Unchanged** neck on outer face |
| **Depth** | Full `dt_depth` (10) — tip and heel reach past inner face into floor / outside | `wall_foot_depth` (**≤ `wall_t`**, currently `= wall_t`); tip at/near the inner face |
| **Interior** | Tabs / heels can extend past the inner wall face into the base interior | **Forbidden** — no strength from protruding into the base interior past the inner wall face |
| **Centres** | `wall_front_foot_xs` / `wall_rear_foot_xs` / `wall_side_foot_ys` in `config.scad` | Front and rear have one list per panel; each side half now has four tabs on a `24 mm` pitch |
| **Base** | `parts/base.scad` `wall_pocket(..., depth = dt_depth)` | Matches: `wall_pocket` / females use `depth = wall_foot_depth` |

### After: foot axis / protrude

| Wall | Origin (neck centre) | `axis` | `protrude` | Max depth |
|---|---|---|---|---|
| Front | `(x, 0, base_t)` | `"-z"` | `"+y"` | `wall_foot_depth` ≤ `wall_t` (3.2) |
| Rear | `(x, case_d, base_t)` | `"-z"` | `"-y"` | same |
| Left | `(0, y, base_t)` | `"-z"` | `"+x"` | same |
| Right | `(case_w, y, base_t)` | `"-z"` | `"-x"` | same |

Base perimeter females in `parts/base.scad` use the same `wall_foot_depth`. The feet are `wall_foot_tol` (0.20) narrower per side than the nominal section, because their slope rises off the bed and prints as stairs. Centres stay `wall_front_foot_xs` / `wall_rear_foot_xs` / `wall_side_foot_ys`.

---

## 4. Wall-top keys

Loose keys in `parts/wall_key.scad` drop in along `-z` across every mid-seam and corner, after the frame is joined. They stop movement along the wall normal at mid-seams, and movement of the side walls along `X` at corners, which are the directions those joints are inserted in.

- Plan frame: `u` along the wall, `n` in from the outer face. The keys span `n = key_n0 … key_n1`; the lip is `key_pad_t` thick around them.
- The pocket's inner side slopes at 45° in the side walls and at mid-seams (no print support). The corner key's tongue enters the front / rear lip.
- The same cutter is subtracted from both panels of a joint. Mid-seam tabs must stay `dt_min_gap` below the pockets (asserted in `parts/wall.scad`).

---

## 5. Lid support beam

`parts/lid_beam.scad`: one loose beam at `X = beam_x` (`216`), dropped in along `-z` after the frame is on the base.

- Hook ends, not dovetails. The arm rests on a ridge in the lip at `Z = beam_ridge_z`; the tooth (`beam_tooth_t` × `beam_tooth_h`) hangs outboard of the ridge, through the wall plate, and ends flush with the outside face. The tooth tip stays `beam_gap` off the slot floor so the ridge takes the load.
- `beam_gap` is also the clearance either side of the ridge; `beam_tol` is the side clearance along `X`.
- The slots sit in `wall_front_1` and `wall_rear_1`, clear of the key pockets, the rear fan and its zip-tie holes (asserted in `config.scad`).
- Walls print outer face down, so the ridge's outboard face is a `16.4 mm` bridge over the slot.

---

## Implementer checklist

1. [x] Retarget mid-seams to wall-normal insertion; delete inward pad blocks (`wall_pad_reach` / `side_left_pad_reach` pattern).
2. [x] Side-wall males into front/rear sockets; press toward centre; preserve FL door-lug and RR PSU clearances. Outside edges, vertical corners included, have a `case_chamfer` (1 mm) chamfer.
3. [x] Shorten wall feet to ≤ `wall_t` under the wall; mirror depth in base females.
4. [x] Do not touch frozen cage/sled or `cage_x`.
5. [x] Update this file’s “Before” column to legacy; “After” matches current solids.
