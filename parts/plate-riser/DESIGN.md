# Plate riser: design

## What it is for

Putting a second 11 × 19 plate over the brick on a two-plate Nezha robot, for a tag, a camera or a small computer. The brick must still be easy to switch on and off, without pulling at a camera's cable.

It replaces a printed riser, 11 units wide and 7 high, with rounded corners and holes by turns. That one is known only from three photos, taken on 30 December 2026. Its height was counted from its holes.

## What changed from the old riser

| Change | Why |
|---|---|
| An 8-unit version as well as the standard 7 | The old one, at 7, was tight over the brick |
| The beam's upward and sideways holes changed places | A plate's end row has its holes at the odd places, corners included. Now the riser's upward holes are there too |
| A version with every hole up | More places to pin things |
| Square corners everywhere | They line up with the plate's. It prints on its back, so the rounded corner beside the back hole of the foot was over nothing where it met the bed, and the hole came out deformed |

The holes in the legs are as they were.

## Where the holes go

Columns are 1 to 11 across. Rows are counted up from the plate.

| Place | Hole |
|---|---|
| Beam, odd columns | Up. Through the beam, but 8 mm deep above the legs |
| Beam, even columns | Through the face (up, in the all-up version) |
| Legs, even rows | Sideways |
| Legs, odd rows from 3 | Through the face |
| Foot | Three, up from the plate: 8 mm deep under the leg, then through the two steps |

A foot stands on column 1 or 11, with its leg on an odd row. There the plate has a hole under the first and last of the three.

## The hinge

The hinge takes the place of a riser at the end row. Its beam is a separate bar that turns between the two posts. The posts are joined at the bottom, along the plate, and by a crossbar near the top. There is one empty unit between the crossbar and the hinge bar, so the bar can turn. The crossbar has holes up and through the face by turns, like the riser's beam.

- **Axis:** 4.3 mm below the upper plate, in the middle of the end row. The tops of the posts stay within 4.22 mm of it, with the front and back edges cut at 45°, so the plate clears them whichever way it opens.
- **Axles:** each is 1 unit in the post, in a round hole, and 1 unit in the bar, in an axle hole. If one works its way out, use a 3-unit axle and put a bush on the outside.
- **Either way round:** the tops of the posts are the same front and back, so the lid can go on turned round and open over either side, by the same amount.
- **Stop:** the plate's end meets the posts at 98°. Its weight is then behind the axis, so it stays open.
- **At the end row only:** further in, the plate behind the axis would hit the posts.
- **The other end:** the plate lifts off the axle ends of two axle pins. It rises on an arc, so for the first 2.5° its holes push them back by up to 0.3 mm. The legs and pins have to give that much.

## Dimensions

| What | 7 units | 8 units |
|---|---|---|
| Riser, as printed | 87.6 × 55.6 × 23.6 mm | 87.6 × 63.6 × 23.6 mm |
| Hinge frame, as printed | 87.6 × 55.2 × 23.6 mm | 87.6 × 63.2 × 23.6 mm |
| Hinge bar | 71.6 × 7.6 × 7.6 mm | the same |
| Between the plates | 55.6 mm | 63.6 mm |
| Under the beam | 48 mm | 56 mm |
| Over a 43.7 mm brick | 4.3 mm | 12.3 mm |

Every print is one body. The holes are the printed pin holes and axle holes in `lib/lego.scad`.

## How the files are made

`bash make.sh riser` exports the prints, each piece in place and the pictures. `height` and `top` in `src/plate_riser.scad` choose the version.

`uv run parts/plate-riser/src/check.py` checks that each print is closed, one body and the right size, with every hole in its place. It then puts the 7-unit pieces together and turns the lid from 0° to 95° to see that it hits nothing.

## Printed

30 December 2026, in PLA with 0.2 mm layers and no support, on three Bambu Lab A1 printers and one P1P: three risers, five hinge frames and seven hinge bars, all 7 units high, finished with the printers' full start-up. The first two bars were made before the pin holes on the bed side got their cone. The same day, on Eric's word, the riser stopped being a draft.

## Open

- The first prints, on 30 December 2026, say nothing about the design. They were sliced with a stand-in start-up instead of the printer's own, so the nozzle was not wiped and the first layer was not set for the textured plate. Three of seven came loose or tangled, one stopped at Z homing, and the hinge that finished had a bad underside. Judge the parts from prints made with the printer's full start-up.
- The first bars printed with the full start-up had a good underside but a burr around the bottom edge, from the first layer squeezing out. A pair with that layer pulled in by 0.2 mm instead of 0.075 had it too: the slicer moved only the ends of the bar, not its long sides, where the wall beside a pin hole is 0.6 mm. Five test blocks with 100, 95, 90, 85 and 80% of the plastic in the first layer all had the burr too, and the last two had a rough underside and stray plastic in the holes. So too much plastic is not the cause. All of these came off one printer. The hinge frames, printed on two others of the same model with the normal settings, have no burr, but no bar has been printed there and Eric has since seen the burr on parts from other printers too. So it is probably not that one printer. The cause is not found.
- No result is written down here for the fit: pins in the holes and the grip of the 2-unit axles.
- Whether 4.3 mm over the brick is enough at 7 units.
- Whether the lid lifts off the axle pins easily, and whether 2-unit axles stay in the bar.
- How a camera's weight changes the way the lid rests when it is open.

## Changes

- 30 December 2026: the crossbar was added to the hinge frame. Until then the posts were joined only at the bottom, and stood free for the rest of their height.
- 30 December 2026: both top edges of the posts are cut, not only the back one, so that the top can be turned round.
- 30 December 2026: 7 units was chosen as the standard height. The 8-unit files are kept.
- 30 December 2026: the hinge bar's four upward holes got the cone on the bed side that the other prints already had. The first bars had a flat step there, which printed over nothing. `check.py` now looks for this on every print.

## Prompts

30 December 2026, to Claude Code, shortened:

1. A more general version of the red riser, "one unit taller", with "holes all the way across the top" as one version. In the other, "swap the upwards and sideways holes", so that it "lines up with a 19-by-11 plate on the edge". "Make all the corners on this square instead of rounded", because the back hole in the foot "tends to be deformed".
2. "I'm wondering if maybe we could have a hinge." A normal riser on one side with connectors that are a pin at one end and an axle at the other, and a hinge on the other side, "so you could just lift up the whole roof, get to the component underneath, and then turn your robot on and off."
3. "You're going to want another crossbar that's below the hinge bar. You're going to skip one down and then put that crossbar in."
4. "You're going to need to round both sides of the top because we might turn the top around. It could go either way."
