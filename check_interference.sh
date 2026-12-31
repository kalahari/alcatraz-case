#!/usr/bin/env bash
# Report volumetric overlaps between assembled part groups (see interference.scad for the group names).
# Exits 1 if any pair overlaps by more than TOL mm^3 (touching faces give ~0), if OpenSCAD reports any error
# or warning, if a group is empty or its name is unknown, or if any case gives no result.
#
#   ./check_interference.sh                       every pair below
#   ./check_interference.sh door:lid psu:chassis  only these pairs
#   JOBS=2 ./check_interference.sh                fewer cases at a time (default: CPU cores less 2, at most 6)
#
# Lid pairs are also checked raised by each LID_LIFTS height, stepping along the straight drop-in from above
# (its ribs hang 17 mm). sweepN:chassis checks that drive sled N (with its drive) can be pulled straight out
# along -Y through the front wall without hitting it (door removed). door_entry is the door raised to its
# push-in entry position, hooks passing through the front-wall notches. above is a device standing on the lid.
# shelf is the VEVOR rack shelf reference model the case sits on. bosses are the floor M4 insert bosses.
# cage_drop is the whole HDD cage stepped along its straight drop from above the walls; the PSU, ITX board,
# serial adapter and lid beam may already be in. psu_out is the PSU on its way out past the wall-top lips.
# The cage_drop steps are split over DROP_RUNS runs.
set -uo pipefail

OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export TOL="${TOL:-0.5}"

# --- One case (the script calls itself): --case kind a b lid_dz drop_k drop_n. Prints one result line. ---
# kind "pair": a and b must not overlap. kind "group": a must not be empty.
if [[ "${1:-}" == --case ]]; then
  kind=$2 a=$3 b=$4 dz=$5 k=$6 n=$7
  label="$a vs $b"
  [[ $kind == group ]] && label="$a is not empty"
  [[ $dz != 0 ]] && label+=" (lid raised $dz)"
  [[ $n != 1 && $kind == pair ]] && label+=" (steps $((k + 1))/$n)"
  out="$CASE_TMP/$kind.$a.$b.$dz.$k.stl"; log="$out.log"
  "$OPENSCAD" --backend=Manifold -D "a=\"$a\"" -D "b=\"$b\"" -D "lid_dz=$dz" -D "drop_k=$k" -D "drop_n=$n" \
    -o "$out" "$SCRIPT_DIR/interference.scad" > "$log" 2>&1
  status=$?
  if problem=$(grep -m1 -E '^(ERROR|WARNING|TRACE)' "$log"); then
    echo "  ERROR $label: $problem"; exit 0
  fi
  # No overlap at all: OpenSCAD writes no file, says so and exits 1. Any other failure is an error.
  if [[ $status -ne 0 ]]; then
    if [[ $status -ne 1 || -e "$out" ]] || ! grep -q '^Current top level object is empty' "$log"; then
      echo "  ERROR $label: OpenSCAD exited $status: $(tail -n 1 "$log")"
    elif [[ $kind == group ]]; then
      echo "  FAIL  $a is empty, so its checks mean nothing"
    else
      echo "  ok    $label"
    fi
    exit 0
  fi
  python3 - "$out" "$label" "$TOL" "$kind" <<'PY' || echo "  ERROR $label: could not read OpenSCAD's output"
import sys, re
path, label, tol, kind = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4]
pts = [tuple(map(float, m.groups()))
       for m in re.finditer(r'vertex\s+(\S+)\s+(\S+)\s+(\S+)', open(path).read())]
if not pts or len(pts) % 3:
    sys.exit(1)
vol = 0.0
for i in range(0, len(pts), 3):
    a, b, c = pts[i:i + 3]
    vol += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0])
            + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
vol = abs(vol)
if kind == "group":
    print(f"  ok    {label}" if vol > tol else f"  FAIL  {label}: only {vol:.1f} mm^3")
elif vol <= tol:
    print(f"  ok    {label}")
else:
    xs, ys, zs = zip(*pts)
    print(f"  FAIL  {label}: {vol:.1f} mm^3 in x[{min(xs):.1f}, {max(xs):.1f}] "
          f"y[{min(ys):.1f}, {max(ys):.1f}] z[{min(zs):.1f}, {max(zs):.1f}]")
PY
  exit 0
fi

PAIRS="cage:chassis cage:lid cage:sleds cage:hdds cage:itx cage:door cage:psu cage:fans cage:serial
sleds:chassis sleds:lid sleds:door sleds:hdds sleds:itx sleds:serial
hdds:chassis hdds:door hdds:itx hdds:serial
door:chassis door:lid door:itx door:serial
door_entry:chassis door_entry:lid door_entry:above door_entry:cage door_entry:sleds door_entry:hdds
itx:chassis itx:lid itx:psu itx:fans
psu:chassis psu:lid psu:fans
serial:chassis serial:lid serial:itx serial:psu serial:fans shelf:serial
fans:chassis fans:lid lid:chassis
keys:chassis keys:lid keys:psu keys:cage keys:fans
beam:chassis beam:lid beam:keys beam:cage beam:sleds beam:hdds beam:door beam:door_entry beam:itx beam:psu beam:serial beam:fans
sensor:chassis sensor:lid sensor:beam sensor:keys sensor:cage sensor:itx sensor:psu sensor:serial sensor:fans
sweep0:chassis sweep1:chassis sweep2:chassis sweep3:chassis
shelf:chassis shelf:lid shelf:door shelf:door_entry shelf:sleds shelf:hdds shelf:beam
bosses:cage bosses:itx bosses:psu bosses:fans bosses:sleds bosses:hdds
cage_drop:chassis cage_drop:psu cage_drop:itx cage_drop:serial cage_drop:keys cage_drop:beam cage_drop:sensor cage_drop:seam_clip
psu_out:chassis psu_out:keys psu_out:beam psu_out:itx psu_out:serial psu_out:fans psu_out:cage psu_out:sensor
seam_clip:chassis seam_clip:lid seam_clip:keys seam_clip:door seam_clip:door_entry seam_clip:cage seam_clip:sleds seam_clip:hdds seam_clip:itx seam_clip:beam seam_clip:serial
walls:base
wall_front_0:wall_front_1 wall_front_1:wall_front_2 wall_rear_0:wall_rear_1 wall_rear_1:wall_rear_2
wall_left_0:wall_left_1 wall_right_0:wall_right_1
wall_front_0:wall_left_0 wall_front_2:wall_right_0 wall_rear_0:wall_left_1 wall_rear_2:wall_right_1"
# Neighbouring base and lid tiles
for t in base lid; do
  for c in 0 1 2 3; do
    PAIRS+=" ${t}_c${c}_r0:${t}_c${c}_r1"
    [[ $c -lt 3 ]] && for r in 0 1; do PAIRS+=" ${t}_c${c}_r${r}:${t}_c$((c + 1))_r${r}"; done
  done
done

LID_LIFTS="0.5 2 5 8 12 16"
DROP_RUNS=6

if [[ $# -gt 0 ]]; then
  PAIRS="$*"
  for p in $PAIRS; do
    [[ "$p" =~ ^[a-z0-9_]+:[a-z0-9_]+$ ]] || { echo "  ERROR \"$p\" is not a group:group pair"; exit 1; }
  done
fi

if [[ -z "${JOBS:-}" ]]; then
  JOBS=$(( $(getconf _NPROCESSORS_ONLN) - 2 ))
  (( JOBS > 6 )) && JOBS=6
  (( JOBS < 1 )) && JOBS=1
fi

export CASE_TMP="$(mktemp -d)"
trap 'rm -rf "$CASE_TMP"' EXIT

{
  # The slowest cases first, so they don't run on alone at the end
  for p in $PAIRS; do
    a=${p%%:*}; b=${p##*:}
    if [[ $a == cage_drop ]]; then
      for ((k = 0; k < DROP_RUNS; k++)); do echo "pair $a $b 0 $k $DROP_RUNS"; done
    fi
  done
  for g in $(tr ': ' '\n\n' <<< "$PAIRS" | sort -u); do
    # One cage is enough to show the drop isn't empty
    if [[ $g == cage_drop ]]; then echo "group $g $g 0 0 1000"; else echo "group $g $g 0 0 1"; fi
  done
  for p in $PAIRS; do
    a=${p%%:*}; b=${p##*:}
    [[ $a == cage_drop ]] && continue
    offsets="0"; [[ $a == lid || $b == lid ]] && offsets="0 $LID_LIFTS"
    for dz in $offsets; do echo "pair $a $b $dz 0 1"; done
  done
} > "$CASE_TMP/cases"

xargs -P "$JOBS" -L 1 "$BASH" "$SCRIPT_DIR/check_interference.sh" --case < "$CASE_TMP/cases" | tee "$CASE_TMP/results"

# Judge by the results alone: every case must have reported ok.
cases=$(grep -c . "$CASE_TMP/cases")
ok=$(grep -c '^  ok ' "$CASE_TMP/results")
if [[ $cases -gt 0 && $ok -eq $cases && $(grep -c . "$CASE_TMP/results") -eq $cases ]]; then
  echo "All $cases cases ok"
else
  echo "FAILED: $ok of $cases cases ok"
  grep -v '^  ok ' "$CASE_TMP/results"
  exit 1
fi
