# Cable staple: design

## What it is for

Holding cables down on a robot. It attaches to any two pin holes 2 units apart, with two 2-unit friction pins.

## Where the shape comes from

A staple that was already printed, in red ([photos/](photos/): `original-side.jpg`, `original-sockets.jpg`, `original-top.jpg`, taken 21 December 2026). There is nothing in the photos to give the scale, so the dimensions are from the League's Tinkercad design ["Cable Staples"](https://www.tinkercad.com/things/1Wsksr2g6g8), exported 15 December 2026.

That design holds six pieces. The photos show the first, the tall staple: in the side view the sockets below the bar are 0.35 of the staple's length. In the tall staple that is 0.34, in the short one 0.17. The second is the short staple. Both are modelled here, and each one alone is kept in [src/tinkercad/](src/tinkercad/) (`cable_staple_tall.stl`, `cable_staple_short.stl`), moved to the centre but not turned or scaled.

The other four pieces are not modelled here: flat pieces, 15.6 × 7.6 × 3.6 mm.

## Dimensions

| What | Tall | Short |
|---|---|---|
| Under the bar | 8 mm, 1 unit | 4 mm, half a unit |
| Height | 11.6 mm | 8.6 mm |
| Bar | 3.6 mm thick | 4.6 mm thick |
| Socket bore, 4.95 mm across | 10.6 mm deep | 8 mm deep |
| Solid bar left over the bore | 1 mm | 0.6 mm |

The same for both: the sockets are 16 mm (2 units) apart, centre to centre; the outside is 23.6 × 7.6 mm; the opening is 8.4 mm wide; the counterbore at the socket's mouth, for the pin's collar, is 6.4 mm across and 0.89 mm deep; each print is one body.

The bore and counterbore are the printed pin hole in `lib/lego.scad` (`pd_blind_pin_hole`), which has the same dimensions as the Tinkercad staples'.

The short staple differs from the Tinkercad one in one way. The original's sockets are 7.6 mm deep, with 1 mm of solid bar over them, but half a 2-unit friction pin is 8 mm, so the pins could stop the staple about 0.4 mm above the plate. Here the sockets are 8 mm deep and the solid part is 0.6 mm, three layers of 0.2 mm. The outside is the same.

## Constraints

- Prints bar down, sockets up, with nothing overhanging. So the pin holes' usual taper, which is there for a counterbore on the bed, is left out.
- A socket has to take half a 2-unit friction pin, 8 mm. The source stops with an error if a change makes it shallower.

`size` (`"tall"` or `"short"`) at the top of the source picks the staple. `span` sets the width of both; `leg_h`, `bar_t` and `cap` give each one its opening, bar and solid part.

## How the files are made

`bash make.sh staple` exports the two prints (`part = "print"`), each piece in place (`"staple"`, `"staple_short"`, `"pins"`, `"plate"`, `"cable"`, `"cable_thin"`) and the pictures.

`uv run parts/cable-staple/src/check.py` checks both prints: closed, one body, the size, the room under the bar and the socket depth above, and compared with the Tinkercad staples. On 30 December 2026 both passed, with a largest gap of 0.019 mm between the surfaces, leaving out the floor of the short one's sockets.

## Printed

30 December 2026: 16 tall and 16 short, four of each on each of four printers (three Bambu Lab A1, one P1P), in PLA with 0.2 mm layers and no support. All 32 finished, and Eric's verdict was "they're all good". On his word the staple is no longer a draft.

## Prompts

21 December 2026, to Claude Code: make a model of the cable staple in the photos, "for stapling down cables", in a new folder for bits and pieces, so it can be printed.

30 December 2026: "there are actually two staples: one's a tall one and a short one. The short one is a half unit under the bridge, and the tall one is one unit under the bridge."

## What did not work

The bar was first an extruded 2D outline (`linear_extrude` of a `hull` of circles). Its round ends and the sockets share a surface, but their corners differed in the last digits, and the exported STL had 240 zero-area triangles and was not closed. OpenSCAD reported no error. Making the bar as a hull of the same cylinders fixed it.

## Open

- The staple in the photos was not printed from these files.
- `group: robots` in `system488.yaml` is the nearest of the site's groups. None is for small general parts.
