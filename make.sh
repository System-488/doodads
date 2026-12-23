#!/bin/bash
# Export every STL in this package from its source.
#
#   bash make.sh [item ...]     items: staple (default: all)
#
# parts/<item>/stl/       the prints, already turned the way they go on the printer
# parts/<item>/assembly/  each piece in place, for the 3D view and drawings
# parts/<item>/views/     pictures for the item's page
set -e
cd "$(dirname "$0")"
O="openscad"
command -v openscad > /dev/null || O="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
S="$O --backend=manifold --export-format=binstl"

out() {
  local f=$1 src=$2; shift 2
  mkdir -p "$(dirname "$f")"
  ( $S -o "$f" "$@" "$src" 2>&1 | grep -iE '^error|warning:' | sed "s#^#$f: #" || true; echo "$f" ) &
}

# A picture: out_png file.png source.scad camera(tx,ty,tz,rx,ry,rz,dist) -D ...
out_png() {
  local f=$1 src=$2 cam=$3; shift 3
  mkdir -p "$(dirname "$f")"
  ( $O --backend=manifold --render -o "$f" --imgsize=1200,900 --camera="$cam" --projection=ortho \
      --colorscheme=Tomorrow "$@" "$src" 2>&1 | grep -iE '^error|warning:' | sed "s#^#$f: #" || true; echo "$f" ) &
}

for item in ${*:-staple}; do case $item in
staple)
  d=parts/cable-staple; src=$d/src/cable_staple.scad
  out $d/stl/cable_staple.stl $src -D 'part="print"'
  for c in staple pins plate cable; do out $d/assembly/$c.stl $src -D "part=\"$c\""; done
  out_png $d/views/cable_staple_in_use.png $src 0,0,2,62,0,28,95 -D 'part="demo"'
  out_png $d/views/cable_staple_print.png $src 0,0,5,50,0,20,70 -D 'part="print"' ;;
*) echo "unknown item $item" >&2; exit 1 ;;
esac; done
wait
