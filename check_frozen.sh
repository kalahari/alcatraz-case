#!/usr/bin/env bash
# Fail if the current source would change any frozen (already printed) part.
# Each frozen part is re-exported from the working tree and compared byte-for-byte with its STL
# at that part's baseline commit, so the check still works after export_stls.sh has overwritten stl/.
# Frozen parts (part:stl:baseline):
#   HDD cage and drive sleds   printed since 2026-12-07, baseline a9ea4b1
#   Lid halves                 printed since 2026-12-12, baseline 715824f (left half de4db65: tenons trimmed one layer
#                              for future reprints; the printed left half is sanded to fit)
# Set FROZEN_REF to compare every part against one commit instead.
set -uo pipefail

OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FROZEN="cage:hdd_cage.stl:a9ea4b1 sled:hdd_sled.stl:a9ea4b1
lid_l:lid_left.stl:de4db65 lid_r:lid_right.stl:715824f"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fail=0
for f in $FROZEN; do
  IFS=: read -r part stl ref <<< "$f"
  ref="${FROZEN_REF:-$ref}"
  if ! git -C "$SCRIPT_DIR" show "$ref:stl/$stl" > "$TMP/ref_$stl" 2>/dev/null; then
    echo "  ERROR $stl: not found at $ref"; fail=1; continue
  fi
  "$OPENSCAD" --backend=Manifold -D "part=\"$part\"" -o "$TMP/$stl" "$SCRIPT_DIR/assembly.scad" >/dev/null 2>&1
  if cmp -s "$TMP/ref_$stl" "$TMP/$stl"; then
    echo "  ok    $stl unchanged since $ref"
  else
    echo "  FAIL  $stl differs from $ref (frozen part changed)"; fail=1
  fi
done
exit $fail
