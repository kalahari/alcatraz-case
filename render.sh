#!/usr/bin/env bash
set -euo pipefail

OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
mkdir -p renders stl

echo "Rendering 4U compact assembly previews..."

# 1. Front 3/4 Isometric (closed lid, HDD door swung open 115 deg, drive 0 pulled partway out)
"$OPENSCAD" --backend=Manifold --imgsize=1400,900 \
  --camera=216,118,85,62,0,30,740 \
  -D 'part="assembly"' -D 'show_lid=true' -D 'show_components=true' -D 'door_open_angle=115' -D 'pull_sled_0=30' \
  -o renders/preview_front_iso.png assembly.scad

# 2. Open-lid Interior Top-Front Isometric (door closed, shows recessed sleds + cable bay)
"$OPENSCAD" --backend=Manifold --imgsize=1400,900 \
  --camera=216,118,85,46,0,26,720 \
  -D 'part="assembly"' -D 'show_lid=false' -D 'show_components=true' -D 'door_open_angle=0' -D 'pull_sled_0=0' \
  -o renders/preview_interior.png assembly.scad

# 3. Exploded Dovetail Seam View (shows hardwareless dovetails on chassis + lid)
"$OPENSCAD" --backend=Manifold --imgsize=1400,900 \
  --camera=216,118,85,42,0,18,760 \
  -D 'part="assembly"' -D 'show_lid=true' -D 'show_components=false' -D 'show_sleds=false' -D 'explode=24' \
  -o renders/preview_dovetails.png assembly.scad

echo "Done! Previews saved in renders/"
