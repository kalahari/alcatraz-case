#!/usr/bin/env bash
set -euo pipefail

OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
mkdir -p renders stl

echo "Rendering 4U compact assembly previews..."

# 1. Front 3/4 Isometric (closed lid, door raised to entry, drive 0 pulled partway out)
"$OPENSCAD" --backend=Manifold --render --imgsize=1400,900 \
  --camera=216,118,85,62,0,30,740 \
  -D 'part="assembly"' -D 'show_lid=true' -D 'show_components=true' -D 'door_lift=25' -D 'pull_sled_0=30' \
  -o renders/preview_front_iso.png assembly.scad

# 2. Open-lid Interior Top-Front Isometric (door locked, shows recessed sleds + cable bay)
"$OPENSCAD" --backend=Manifold --render --imgsize=1400,900 \
  --camera=216,118,85,46,0,26,720 \
  -D 'part="assembly"' -D 'show_lid=false' -D 'show_components=true' -D 'door_lift=0' -D 'pull_sled_0=0' \
  -o renders/preview_interior.png assembly.scad

# 2b. Case seated on the VEVOR rack shelf reference model (front 3/4, shows lip, ears and side walls)
"$OPENSCAD" --backend=Manifold --render --imgsize=1400,900 \
  --camera=216,150,40,62,0,30,960 \
  -D 'part="assembly"' -D 'show_shelf=true' -D 'show_components=true' \
  -o renders/preview_shelf.png assembly.scad

# 3. Exploded grid joinery (each base/wall/lid tile separates; shows keystoned seams + bead lock)
"$OPENSCAD" --backend=Manifold --render --imgsize=1400,900 \
  --camera=216,118,220,68,0,28,1050 \
  -D 'part="assembly"' -D 'show_lid=true' -D 'show_components=false' -D 'show_sleds=false' -D 'show_cage=false' -D 'show_door=false' -D 'explode=45' \
  -o renders/preview_dovetails.png assembly.scad

# 3b. Single HDD sled (right-face 3/4 view, shows the drive screw holes in the flanges)
"$OPENSCAD" --backend=Manifold --render --imgsize=900,700 \
  --camera=16,60,54,60,0,55,440 \
  -D 'part="sled"' \
  -o renders/preview_sled.png assembly.scad

# 4. Lid bead / wall groove XZ cross-sections (male / female / mated)
"$OPENSCAD" --backend=Manifold --render --imgsize=1100,850 \
  --camera=0,118,164,90,0,0,28 --projection=ortho \
  -D 'which="lid"' -o renders/preview_rail_male.png rail_xsection.scad
"$OPENSCAD" --backend=Manifold --render --imgsize=1100,850 \
  --camera=0,118,164,90,0,0,28 --projection=ortho \
  -D 'which="wall"' -o renders/preview_rail_female.png rail_xsection.scad
"$OPENSCAD" --backend=Manifold --render --imgsize=1200,900 \
  --camera=0,118,164,90,0,0,28 --projection=ortho \
  -D 'which="both"' -o renders/preview_rail_profile.png rail_xsection.scad

# 5. Full-assembly XZ section through the HDD cage front-right foot
#    (full-width profile, foot close-up profile, 3D cutaway)
"$OPENSCAD" --backend=Manifold --render --imgsize=1600,800 \
  --camera=216,48,85,90,0,0,560 --projection=ortho \
  -D 'mode="slab"' -o renders/section_xz_full.png section_xz.scad
"$OPENSCAD" --backend=Manifold --render --imgsize=1200,900 \
  --camera=151,48,15,90,0,0,110 --projection=ortho \
  -D 'mode="slab"' -o renders/section_xz_fr_foot.png section_xz.scad
"$OPENSCAD" --backend=Manifold --render --imgsize=1600,1000 \
  --camera=216,48,85,70,0,15,760 \
  -D 'mode="cutaway"' -o renders/section_xz_fr_foot_cutaway.png section_xz.scad

# 6. Keystone dovetail fit coupon
"$OPENSCAD" --backend=Manifold --render --imgsize=1200,800 \
  --camera=40,20,8,55,0,25,160 \
  -o renders/preview_dovetail_test.png parts/dovetail_test.scad

echo "Done! Previews saved in renders/"
