# Printing labels for the tag hat

How to print the AprilTag label that goes on a [tag hat](README.md). It is written so that a person or an agent who has seen nothing else can do it.

![A finished label, turned upright](views/label.png)

## What you need to know first

For each label, get two things from whoever is asking. Don't make either one up.

| What | Example | Rule |
|---|---|---|
| Tag ID | 7 | A whole number from 0 to 586, in the family 36h11. Two robots seen by the same camera can't share one |
| Robot name | Rover | The name of the robot, not of the controller board inside it |

You also need a label printer of at least 300 dpi with 2 1/8 × 4 in labels (54 × 102 mm): Dymo 30323 or 99014.

## Make the PDF

Use [src/label.py](src/label.py). It needs [uv](https://docs.astral.sh/uv/), and nothing has to be downloaded first. Give it one `ID:NAME` for each label:

```bash
uv run https://raw.githubusercontent.com/System-488/doodads/main/parts/tag-hat/src/label.py 7:Rover 8:Dash -o labels.pdf --png first.png
```

The PDF has one label to a page. `--png` also saves a picture of the first label, turned upright. Put quotes around a name with a space in it: `"9:Big Red"`.

From a copy of this repo, the same thing is `uv run parts/tag-hat/src/label.py 7:Rover -o labels.pdf`.

[labels/example.pdf](labels/example.pdf) is tag 7, "Rover". It is only an example.

## Print it

Print at 100 %, on the 30323 page size. Don't let anything fit, scale or rotate the page.

On a Mac or Linux computer with a Dymo LabelWriter 450:

```bash
lp -d DYMO_LabelWriter_450 -o PageSize=w154h286 -o print-scaling=none labels.pdf
```

- `DYMO_LabelWriter_450` is the name of the print queue. `lpstat -p` lists the queues on your computer.
- `w154h286` is the Dymo driver's name for a 30323. Always give it: the driver's own default is a wider label, 2 5/16 in.
- From a print window, choose the paper size "30323 Shipping" and a scale of 100 %.

Print one label and check it before you print the rest.

## Check it

1. The black square is 48 mm across (1 7/8 in), give or take 0.5 mm. If it isn't, the page was scaled.
2. The white above and below the square is even, about 3 mm each. If it isn't, the page size or the labels in the printer are wrong.
3. The ID and the name are the ones you were asked for.
4. The dots at the centre can be seen, white on black as well as black on white.
5. An AprilTag detector set to 36h11 reads the right ID.

## Put it on the hat

Cut along the two dashed lines, which leaves 70.6 mm. Stick the label on the hat with its long edges on the two long grooves. The arrow points to the top of the tag, so turn the hat the way the robot's tags are meant to face.

## The label in numbers

You only need this to make the label without `label.py`, or to check a change to it. `label.py` is the exact version; if the two differ, it is right.

Positions are in millimetres from the centre of the label, with the tag upright: x to the right, y up.

| Part | Value |
|---|---|
| Label | 100.8 wide × 54.0 high (285.84 × 153.12 pt), the Dymo driver's size for a 30323 |
| PDF page | The same, turned: 54.0 wide × 100.8 high, with the top of the tag toward the page's left edge |
| Tag | AprilTag 36h11, centred. The black square is 48 × 48: 8 × 8 cells of 6 |
| White around the tag | At least 3 above and below. At the sides, a full cell, 6 |
| Left lettering | `36h11  ID: 7`, Helvetica Bold 11 pt, centred on x = −32.3, y = 0 |
| Right lettering | The robot's name, Helvetica Bold 14 pt, centred on x = 32.3, y = 0 |
| Direction of the lettering | Both lines read from the bottom of the tag to its top |
| Long lettering | Made smaller until it is no more than 50 long |
| Arrow | On x = −32.3, from y = 15 to its point at y = 24, toward the top of the tag. Line 0.6 thick, head 3.2 × 3.2 |
| Cut lines | Dashed, x = −35.3 and x = 35.3, the full height. Line 0.2, dash 2, gap 1.5 |

### The marks for the centre

These let a person measure to the middle of the tag. They are fine square dots, because a label printer has no grey. Black dots are 0.2 across and white ones 0.3.

| Where | Dots |
|---|---|
| On the tag | One at the centre and 5 along each of the four arms, 1 apart |
| Above and below the tag | At y = ±24.7 and ±25.4 |
| At the sides | 7 on each side, from x = ±24.7 to ±28.9, 0.7 apart |

The centre lines run between cells, so a dot can lie half on black and half on white. Each part of it is the opposite of the cell it lies on. The dots change no cell by more than 2 %, so a detector reads the tag as if they weren't there. Don't make them bigger or join them into lines.
