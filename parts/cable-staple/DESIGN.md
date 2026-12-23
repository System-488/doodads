# Cable staple: design

## What it is for

Holding cables down on a robot. It attaches to any two pin holes 2 units apart, with two 2-unit friction pins.

## Where the shape comes from

A staple that was already printed, in red ([photos/](photos/): `original-side.jpg`, `original-sockets.jpg`, `original-top.jpg`, taken 21 December 2026). There is nothing in the photos to give the scale, so the dimensions are from the League's Tinkercad design ["Cable Staples"](https://www.tinkercad.com/things/1Wsksr2g6g8), exported 15 December 2026.

That design holds six pieces. The photos show the first, the tall staple: in the side view the sockets below the bar are 0.35 of the staple's length. In the tall staple that is 0.34, in the short one 0.17. The tall staple alone is kept in [src/tinkercad/cable_staple_tall.stl](src/tinkercad/cable_staple_tall.stl), moved to the centre but not turned or scaled.

The other five pieces are not modelled here: a shorter staple (8.6 mm high, a 4.6 mm bar, 4 mm of room for the cable) and four flat pieces, 15.6 × 7.6 × 3.6 mm.

## Dimensions

| What | Value |
|---|---|
| Between the sockets, centre to centre | 16 mm, 2 units |
| Outside | 23.6 × 7.6 mm, 11.6 mm high |
| Bar | 3.6 mm thick |
| Opening for the cable | 8.4 mm wide, 8 mm high |
| Socket bore | 4.95 mm across, 10.6 mm deep; 1 mm of solid bar left over it |
| Counterbore at the socket's mouth | 6.4 mm across, 0.89 mm deep, for the pin's collar |
| Bodies in the print | 1 |

The bore and counterbore are the printed pin hole in `lib/lego.scad` (`pd_blind_pin_hole`), which has the same dimensions as the Tinkercad staple's.

## Constraints

- Prints bar down, sockets up, with nothing overhanging. So the pin holes' usual taper, which is there for a counterbore on the bed, is left out.
- A socket has to take half a 2-unit friction pin, 8 mm. The source stops with an error if a change makes it shallower.

`span`, `bar_t` and `leg_h` at the top of the source set the width, the bar and the height.

## How the files are made

`bash make.sh staple` exports the print (`part = "print"`), each piece in place (`"staple"`, `"pins"`, `"plate"`, `"cable"`) and the pictures.

`uv run parts/cable-staple/src/check.py` checks the print: closed, one body, the size above, and compared with the Tinkercad staple. On 21 December 2026 it passed, with a largest gap of 0.019 mm between the two surfaces.

## Prompts

21 December 2026, to Claude Code: make a model of the cable staple in the photos, "for stapling down cables", in a new folder for bits and pieces, so it can be printed.

## What did not work

The bar was first an extruded 2D outline (`linear_extrude` of a `hull` of circles). Its round ends and the sockets share a surface, but their corners differed in the last digits, and the exported STL had 240 zero-area triangles and was not closed. OpenSCAD reported no error. Making the bar as a hull of the same cylinders fixed it.

## Open

- Print this file and try it on two pins, with a photo, to call it proven. The staple in the photos was not printed from this file.
- `group: robots` in `system488.yaml` is the nearest of the site's groups. None is for small general parts.
