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

export_part "left"  "chassis_left.stl"
export_part "right" "chassis_right.stl"
export_part "lid_l" "lid_left.stl"
export_part "lid_r" "lid_right.stl"
export_part "sled"  "hdd_sled.stl"
export_part "door"  "hdd_door.stl"
export_part "cage"  "hdd_cage.stl"

echo "Exporting dovetail_test_females_0.10-0.05.stl..."
"$OPENSCAD" --backend=Manifold \
  -D "show_male=false" \
  -o "${OUT_DIR}/dovetail_test_females_0.10-0.05.stl" \
  "${SCRIPT_DIR}/parts/dovetail_test.scad"

echo "Exporting dovetail_test_0.05.stl..."
"$OPENSCAD" --backend=Manifold \
  -D "tols=[0.05]" \
  -o "${OUT_DIR}/dovetail_test_0.05.stl" \
  "${SCRIPT_DIR}/parts/dovetail_test.scad"

echo "Exporting lid_rail_test_0.10.stl..."
"$OPENSCAD" --backend=Manifold \
  -o "${OUT_DIR}/lid_rail_test_0.10.stl" \
  "${SCRIPT_DIR}/parts/lid_rail_test.scad"

echo ""
echo "All STLs exported to ${OUT_DIR}/:"
ls -lh "${OUT_DIR}"/*.stl

echo ""
echo "Checking frozen parts..."
"${SCRIPT_DIR}/check_frozen.sh" || echo "WARNING: a frozen (already printed) part has changed -- see above"
