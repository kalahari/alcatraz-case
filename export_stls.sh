#!/usr/bin/env bash
set -euo pipefail

OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="${SCRIPT_DIR}/stl"

mkdir -p "$OUT_DIR"

echo "Checking dovetail spacing..."
"${SCRIPT_DIR}/check_dovetails.sh"
echo ""

export_part() {
  local part_name="$1"
  local out_file="$2"
  echo "Exporting ${out_file}..."
  "$OPENSCAD" --backend=Manifold \
    -D "part=\"${part_name}\"" \
    -o "${OUT_DIR}/${out_file}" \
    "${SCRIPT_DIR}/assembly.scad"
}

for c in 0 1 2 3; do
  for r in 0 1; do
    export_part "base_c${c}_r${r}" "base_c${c}_r${r}.stl"
    export_part "lid_c${c}_r${r}"  "lid_c${c}_r${r}.stl"
  done
done
for i in 0 1 2; do
  export_part "wall_front_${i}" "wall_front_${i}.stl"
  export_part "wall_rear_${i}"  "wall_rear_${i}.stl"
done
export_part "wall_front_1_text" "wall_front_1_text.stl"
for r in 0 1; do
  export_part "wall_left_${r}"  "wall_left_${r}.stl"
  export_part "wall_right_${r}" "wall_right_${r}.stl"
done
for k in mid mid_10 mid_15 corner_a corner_b; do
  export_part "wall_key_${k}" "wall_key_${k}.stl"
done
export_part "lid_beam" "lid_beam.stl"
export_part "sled"  "hdd_sled.stl"
export_part "door"  "hdd_door.stl"
export_part "cage"  "hdd_cage.stl"

# Test coupons: one STL per part. The males don't depend on the clearance, so each has one file.
export_coupon() {
  local scad="$1" out_file="$2"; shift 2
  echo "Exporting ${out_file}..."
  "$OPENSCAD" --backend=Manifold "$@" -o "${OUT_DIR}/${out_file}" "${SCRIPT_DIR}/parts/${scad}"
}

export_coupon dovetail_test.scad "dovetail_test_male.stl" -D 'show="male"'
for t in 0.10 0.05; do
  export_coupon dovetail_test.scad "dovetail_test_female_${t}.stl" -D 'show="female"' -D "tols=[${t}]"
done
for s in foot corner mid small; do
  export_coupon wall_test.scad "wall_test_${s}.stl" -D "show=\"${s}\""
done
export_coupon beam_test.scad "beam_test.stl"
export_coupon key_test.scad "key_test.stl"
export_coupon seam_clip.scad "seam_clip.stl"

echo ""
echo "All STLs exported to ${OUT_DIR}/:"
ls -lh "${OUT_DIR}"/*.stl

echo ""
echo "Checking frozen parts..."
if ! "${SCRIPT_DIR}/check_frozen.sh"; then
  echo "ERROR: a frozen (already printed) part has changed, or could not be checked -- see above" >&2
  exit 1
fi
