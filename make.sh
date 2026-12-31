#!/bin/bash
# Export every STL in this package from its source.
#
#   bash make.sh [item ...]     items: staple riser tag_hat (default: all)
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

for item in ${*:-staple riser tag_hat}; do case $item in
staple)
  d=parts/cable-staple; src=$d/src/cable_staple.scad
  out $d/stl/cable_staple.stl $src -D 'part="print"'
  out $d/stl/cable_staple_short.stl $src -D 'part="print"' -D 'size="short"'
  for c in staple staple_short pins plate cable cable_thin; do out $d/assembly/$c.stl $src -D "part=\"$c\""; done
  out_png $d/views/cable_staple_in_use.png $src 16,0,2,62,0,28,135 -D 'part="demo"'
  out_png $d/views/cable_staple_print.png $src 0,0,5,50,0,20,70 -D 'part="print"'
  out_png $d/views/cable_staple_short_print.png $src 0,0,5,50,0,20,70 -D 'part="print"' -D 'size="short"' ;;
riser)
  d=parts/plate-riser; src=$d/src/plate_riser.scad
  for h in 7 8; do
    out $d/stl/plate_riser_$h.stl $src -D 'part="print"' -D height=$h
    out $d/stl/plate_riser_${h}_all_up.stl $src -D 'part="print"' -D height=$h -D 'top="up"'
    out $d/stl/hinge_frame_$h.stl $src -D 'part="hinge_print"' -D height=$h
  done
  out $d/stl/hinge_bar.stl $src -D 'part="bar_print"'
  for c in riser frame bar axles pins stubs lower upper brick; do out $d/assembly/$c.stl $src -D "part=\"$c\""; done
  for c in bar upper; do out $d/assembly/${c}_open.stl $src -D "part=\"$c\"" -D open=95; done
  out_png $d/views/plate_riser_shut.png $src 0,76,28,68,0,40,420 -D 'part="demo"'
  out_png $d/views/plate_riser_open.png $src 0,95,84,72,0,55,780 -D 'part="demo"' -D open=95
  out_png $d/views/plate_riser_print.png $src 0,32,8,48,0,20,290 -D 'part="print"'
  out_png $d/views/plate_riser_all_up_print.png $src 0,32,8,48,0,20,290 -D 'part="print"' -D 'top="up"'
  out_png $d/views/hinge_frame_print.png $src 0,32,8,48,0,20,290 -D 'part="hinge_print"'
  out_png $d/views/hinge_bar_print.png $src 0,0,4,48,0,20,200 -D 'part="bar_print"' ;;
tag_hat)
  d=parts/tag-hat; src=$d/src/tag_hat.scad
  out $d/stl/tag_hat.stl $src -D 'part="print"'
  for c in hat label ink pins plate; do out $d/assembly/$c.stl $src -D "part=\"$c\""; done
  uv run $d/src/label.py 7:Rover -o $d/labels/example.pdf --png $d/views/label.png
  out_png $d/views/tag_hat_on_robot.png $src 0,0,4,48,0,-28,230 -D 'part="demo"'
  out_png $d/views/tag_hat_label_going_on.png $src 0,0,14,62,0,-28,260 -D 'part="demo"' -D lift=28
  out_png $d/views/tag_hat_print.png $src 0,0,4,48,0,-28,210 -D 'part="print"' ;;
*) echo "unknown item $item" >&2; exit 1 ;;
esac; done
wait
