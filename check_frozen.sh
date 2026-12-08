#!/usr/bin/env bash
# Fail if the current source would change any frozen (already printed) part.
# Each frozen part is re-exported from the working tree and compared byte-for-byte with its STL
# at FROZEN_REF, so the check still works after export_stls.sh has overwritten stl/.
# Frozen since 2026-12-07: the HDD cage and drive sleds.
set -uo pipefail

OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FROZEN_REF="${FROZEN_REF:-a9ea4b1}"
FROZEN="cage:hdd_cage.stl sled:hdd_sled.stl"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fail=0
for f in $FROZEN; do
  part=${f%%:*}; stl=${f##*:}
  if ! git -C "$SCRIPT_DIR" show "$FROZEN_REF:stl/$stl" > "$TMP/ref_$stl" 2>/dev/null; then
    echo "  ERROR $stl: not found at $FROZEN_REF"; fail=1; continue
  fi
  "$OPENSCAD" --backend=Manifold -D "part=\"$part\"" -o "$TMP/$stl" "$SCRIPT_DIR/assembly.scad" >/dev/null 2>&1
  if cmp -s "$TMP/ref_$stl" "$TMP/$stl"; then
    echo "  ok    $stl unchanged since $FROZEN_REF"
  else
    echo "  FAIL  $stl differs from $FROZEN_REF (frozen part changed)"; fail=1
  fi
done
exit $fail
