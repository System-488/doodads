# Tag hat: design

## What it is for

Holding a printed AprilTag label flat on top of a robot, and staying there. The label also says which tag it is and which robot it is on.

## What changed from the first hat

The first hat was drawn on 17 December 2026 and printed on 23 December. It fits the robot. Its pin holes went right through, and its label sat between them.

| Change | Why |
|---|---|
| 2 mm taller, 9.6 mm, with a roof over the holes | The label is turned a quarter turn, so it now lies over the holes |
| The long grooves run the full width | They guide the label's long edges |
| Outer corners 2 mm, not 3.8 mm | The cut label's corners stay on the hat |

`raise = 0` in the source brings back the open holes.

## Dimensions

| What | Value |
|---|---|
| Outside | 71.6 × 55.6 × 9.6 mm |
| Rows of holes | 7 holes each, 64 mm apart (8 units) |
| Holes | 8.2 mm deep, roof 1.4 mm |
| Flat | 56 mm wide, 4 mm thick, 5.6 mm clear under it |
| Grooves | 0.5 mm wide, 0.2 mm deep, 53.975 mm (2 1/8 in) apart both ways |

The holes are the printed pin hole in `lib/lego.scad`, with the upper recess carried up to 8.2 mm. A pin still clicks into it, and half a 2-unit pin (8 mm) doesn't touch the roof.

## The label

| What | Value |
|---|---|
| Page | 54.0 × 100.8 mm, the Dymo driver's size for a 30323 |
| Tag | 36h11, black square 48 mm: 8 cells of 6 mm |
| White around it | 3 mm above and below, 6 mm at the sides |
| Cut lines | 35.3 mm each side of the middle, 0.5 mm inside the hat's edge |
| Tag's up | Across the label |
| Lettering | The family, the ID and an arrow to the tag's top on its left; the robot's name on its right. Both read from the tag's bottom to its top. A long name is made smaller to fit |
| Marks for the centre | A cross of dots on the tag, 5 mm each way, and a dotted line in the white on each side. Black dots are 0.2 mm, white ones 0.3 mm, 1 mm apart on the tag |

A label printer has no grey, so the marks are fine dots: black on white cells, white on black ones. They change no cell by more than 2 %, so a tag detector reads the tag as if they weren't there.

## How the files are made

`bash make.sh tag_hat` exports the print, each piece in place, the example label and the pictures.

`uv run parts/tag-hat/src/check.py` checks the print: closed, one body, its size, and every hole open below and closed on top. It also makes labels, cuts them and reads the tags back, with and without the marks, at camera sizes from 24 to 320 pixels.

## Prints so far

| Date | Version | Prints | Result |
|---|---|---|---|
| 23 December 2026 | First hat, open holes | 1, green PLA, 36 minutes, 12 g | Fits the robot |
| 30 December 2026 | This one, roofed holes | 3, PLA, 45 minutes and 14 g each: 0.20 mm layers, no brim, no supports | 2 tried so far: they fit really well. The label is the right size, with its dotted lines right on the edges |
