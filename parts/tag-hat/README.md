# Tag hat

Carries an AprilTag on top of a robot, so an overhead camera can follow it. It pins down, and the label covers the whole top: the tag in the middle, its number and an up arrow on one side, and the robot's name on the other.

![The label going onto the hat](views/tag_hat_label_going_on.png)

## How it works

The hat is 9 × 7 units, with a row of seven pin holes down each side. The holes open downward only. A roof closes them on top, so the label lies flat over them.

The flat between the rows is half a unit thick, with 5.6 mm clear under it.

Four shallow grooves on top guide the label. The two long ones are as far apart as the label is wide.

## Printing

Print it label face down, the way the file is turned. It needs no support.

![The hat as it prints](views/tag_hat_print.png)

## The label

The labels are 2 1/8 × 4 in (54 × 102 mm), Dymo 30323 or 99014. `src/label.py` makes a PDF with one label to a page. Give it each tag's ID and the robot's name:

```bash
uv run parts/tag-hat/src/label.py 7:Rover 8:Dash -o labels.pdf
```

![A label, turned upright](views/label.png)

Print it at 100 %, with the paper size set to 30323 Shipping. The black square comes out 48 mm across. [LABELS.md](LABELS.md) has the full instructions, and the label in numbers.

The arrow points to the top of the tag. Fine dots mark the tag's centre, for measuring: a small cross on the tag, and a dotted line in from the middle of each side.

## Putting it together

You need at least 4 friction pins, 2 units long.

1. Cut the label along its two dashed lines. It is longer than the hat.
2. Stick it on the hat, with its long edges on the two long grooves.
3. Push a pin halfway into each corner hole from below, then push the hat onto the robot.

![The hat on a plate](views/tag_hat_on_robot.png)
