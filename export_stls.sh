#!/usr/bin/env bash
set -euo pipefail

OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="${SCRIPT_DIR}/stl"

mkdir -p "$OUT_DIR"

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
for i in 0 1 2 3; do
  export_part "wall_front_${i}" "wall_front_${i}.stl"
  export_part "wall_rear_${i}"  "wall_rear_${i}.stl"
done
for r in 0 1; do
  export_part "wall_left_${r}"  "wall_left_${r}.stl"
  export_part "wall_right_${r}" "wall_right_${r}.stl"
done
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

export_coupon lid_rail_test.scad "lid_rail_test_male.stl" -D 'show="male"'
for t in 0.10 0.15 0.20; do
  export_coupon lid_rail_test.scad "lid_rail_test_female_${t}.stl" -D 'show="female"' -D "lid_rail_tol=${t}"
done

echo ""
echo "All STLs exported to ${OUT_DIR}/:"
ls -lh "${OUT_DIR}"/*.stl

echo ""
echo "Checking frozen parts..."
"${SCRIPT_DIR}/check_frozen.sh" || echo "WARNING: a frozen (already printed) part has changed -- see above"
