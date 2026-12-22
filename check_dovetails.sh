#!/usr/bin/env bash
# Fail if any two dovetails in the same part overlap or sit closer than dt_min_gap (config.scad).
# Covers the base and lid tile seams, wall feet, wall corners and wall mid-seams. See check_dovetails.scad.
set -uo pipefail

OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GROUPS_EXPECTED=6
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if ! "$OPENSCAD" --backend=Manifold -o "$TMP/out.stl" "$SCRIPT_DIR/check_dovetails.scad" > "$TMP/log" 2>&1; then
  cat "$TMP/log"; echo "  ERROR check_dovetails.scad did not run"; exit 1
fi
sed -n 's/^ECHO: "DT \(.*\)"$/  \1/p' "$TMP/log"
# Every group must have reported ok, so a missing or unparsed line also fails.
[[ $(grep -c '^ECHO: "DT ok ' "$TMP/log") -eq $GROUPS_EXPECTED ]]
