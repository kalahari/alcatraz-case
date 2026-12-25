#!/usr/bin/env bash
# Report volumetric overlaps between assembled part groups. Exits 1 if any pair overlaps by more
# than TOL mm^3 (touching faces give ~0). Lid pairs are also checked raised by
# each LID_LIFTS height, stepping along the straight drop-in from above (its ribs hang 17 mm).
# sweepN:chassis checks that drive sled N (with its drive) can be pulled straight out along -Y
# through the front wall without hitting it (door removed). door_entry is the door raised to its
# push-in entry position, hooks passing through the front-wall notches. above is a device standing on the lid. shelf is the VEVOR rack shelf
# reference model the case sits on. bosses are the floor M4 insert bosses. cage_drop is the whole HDD cage
# stepped along its straight drop from above the walls; the PSU, ITX board and serial adapter may already be in.
set -uo pipefail

OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOL="${TOL:-0.5}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

PAIRS="cage:chassis cage:lid cage:sleds cage:hdds cage:itx cage:door
sleds:chassis sleds:lid sleds:door sleds:hdds hdds:chassis hdds:door
door:chassis door:lid door_entry:chassis door_entry:lid door_entry:above
itx:chassis itx:lid itx:psu itx:fans
psu:chassis psu:lid psu:fans
serial:chassis serial:lid serial:itx serial:psu shelf:serial
fans:chassis fans:lid lid:chassis
keys:chassis keys:lid keys:psu keys:cage keys:fans cage_drop:keys
beam:chassis beam:lid beam:keys beam:cage beam:sleds beam:hdds beam:door beam:door_entry beam:itx beam:psu beam:serial beam:fans cage_drop:beam
sweep0:chassis sweep1:chassis sweep2:chassis sweep3:chassis
shelf:chassis shelf:lid shelf:door shelf:door_entry shelf:sleds shelf:hdds
cage_drop:chassis cage_drop:psu cage_drop:itx cage_drop:serial bosses:cage bosses:itx bosses:psu bosses:fans bosses:sleds bosses:hdds"

LID_LIFTS="0.5 2 5 8 12 16"

fail=0
for p in $PAIRS; do
  a=${p%%:*}; b=${p##*:}
  offsets="0"; [[ "$a" == lid || "$b" == lid ]] && offsets="0 $LID_LIFTS"
  for dz in $offsets; do
    out="$TMP/${a}_${b}_${dz}.stl"
    "$OPENSCAD" --backend=Manifold -D "a=\"$a\"" -D "b=\"$b\"" -D "lid_dz=$dz" \
      -o "$out" "$SCRIPT_DIR/interference.scad" >/dev/null 2>&1
    python3 - "$out" "$a vs $b$([[ $dz != 0 ]] && echo " (lid raised $dz)")" "$TOL" <<'PY' || fail=1
import sys, os, re
path, label, tol = sys.argv[1], sys.argv[2], float(sys.argv[3])
pts = []
if os.path.exists(path):
    pts = [tuple(map(float, m.groups()))
           for m in re.finditer(r'vertex\s+(\S+)\s+(\S+)\s+(\S+)', open(path).read())]
vol = 0.0
for i in range(0, len(pts) - 2, 3):
    a, b, c = pts[i:i + 3]
    vol += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0])
            + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
vol = abs(vol)
if vol <= tol:
    print(f"  ok    {label}")
    sys.exit(0)
xs, ys, zs = zip(*pts)
print(f"  FAIL  {label}: {vol:.1f} mm^3 in x[{min(xs):.1f}, {max(xs):.1f}] "
      f"y[{min(ys):.1f}, {max(ys):.1f}] z[{min(zs):.1f}, {max(zs):.1f}]")
sys.exit(1)
PY
  done
done
exit $fail
