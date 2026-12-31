# Instructions for agents

This folder is a System 488 package: small printed parts that are useful on any robot and don't belong to one kit or mechanism. Read [reference/package-format.md](reference/package-format.md) for what a package is and what goes in `system488.yaml`.

## Layout

| Path | What |
|---|---|
| `system488.yaml` | The package manifest |
| `parts/<item>/` | Printed items: `system488.yaml`, `README.md` (the page), `DESIGN.md`, `src/`, `stl/` (prints), `assembly/` (each piece in place), `views/`, `photos/` |
| `lib/lego.scad` | Pin holes and axle holes, from Technic.scad (`lib/Technic.scad/`, MIT). The same file as in the other System 488 packages |
| `make.sh` | Exports every STL and picture from the sources |

## Items

| Item | Kind | What |
|---|---|---|
| [parts/cable-staple](parts/cable-staple/) | part | Holds a cable down, on two friction pins |
| [parts/plate-riser](parts/plate-riser/) | part | Holds a second plate up over the brick, with a hinge so it opens like a lid |
| [parts/tag-hat](parts/tag-hat/) | part | Carries an AprilTag label on top of a robot; to print labels, follow its [LABELS.md](parts/tag-hat/LABELS.md) |

## When you change something

1. Change the source, never an STL by hand.
2. Run `bash make.sh <item>` (OpenSCAD 2026 or later, manifold backend).
3. Check the exported STL: `uv run parts/<item>/src/check.py`. OpenSCAD can write a surface that is not closed without reporting an error.
4. Update the item's `DESIGN.md` with what changed and why, and `README.md` and `system488.yaml` if what a builder sees changed.
5. Check that the site can import it: `uv run https://system488.org/tools/check.py`.

To add an item, make its folder in `parts/`, add a case to `make.sh`, and add it to the tables here and in `README.md`.

Write for builders: generic names for generic hardware (friction pin, axle, pin hole, grid unit), numbers with units. Remove location data from photos before adding them.
