# Model files and sources

Which files describe the shape of a part, and how to check them. Where the files go in an item directory is in the [package format](package-format.md).

## Summary

| File | Rule |
|---|---|
| STL | **Required** for every printed piece |
| OpenSCAD source | **Recommended** |
| STEP | **Optional** with OpenSCAD source; the accepted alternative without it |
| Other sources (FreeCAD, build123d, CadQuery, Onshape and so on) | **Optional**, as an addition |

An item with only STL files can be published. It is harder for anyone, person or agent, to change.

## STL

- **Required:** one STL for every piece to be printed, committed to the package, with dimensions in millimetres.
- **Required:** every STL passes the [checks](#checking-an-stl) below, whatever made it.
- **Recommended:** binary STL, which is several times smaller than text STL.
- **Recommended:** curves within 0.02 mm of the true shape (proposed).

## OpenSCAD source

OpenSCAD is preferred because the source is plain text that states how the shape is made, it is free, it builds quickly, and an agent can read, change and rebuild it.

- **Required**, if OpenSCAD source is included: it builds the committed STL files using only files in the package.
- **Recommended:** name the dimensions at the top of the file, in millimetres, instead of repeating numbers.
- **Recommended:** say in a comment what a shape is meant to be when the code does not show it, such as `// round top edge, r1` above a `hull()`. An agent converting or changing the part depends on this.

### Libraries

- **Optional:** use the BOSL2 library where it makes a shape clearer, such as a rounded edge. Plain OpenSCAD is enough for simple parts.
- **Required**, for any library: put a copy in the package, with its licence, and state its exact version or commit in `DESIGN.md`. Libraries change, and the source will not build without the right one.

## STEP

A STEP file holds the finished shape as exact faces and edges. It does not hold the steps that made it, so it is easy to measure and to open in other CAD programs, but harder than OpenSCAD source to change.

- **Optional:** include a STEP file alongside OpenSCAD source. An agent can make one when somebody needs it, so authors need not.
- **Recommended**, if there is no OpenSCAD source: include a STEP file.
- **Required**, if a STEP file is included: it matches the STL, by the comparison below.

## Checking an STL

**Required** before publishing. Check the STL file itself. A CAD program can report a part as valid when its shape is wrong or its surface is not closed.

| Check | Passes when |
|---|---|
| Closed surface | The mesh is watertight: every edge is shared by exactly two faces |
| Number of bodies | It equals the number intended, normally 1 for a single piece |
| Size | The width, depth and height are the intended ones, within 0.05 mm (proposed) |

These checks do not prove the shape is right: a missing hole passes all three.

- **Recommended:** also compare the STL with the written description, feature by feature: each hole's position, diameter and depth, and each face that mates with something.
- **Recommended:** write the intended size and number of bodies in `DESIGN.md`, so that the checks can be repeated.

## Converting between formats

**Required** when one model file is made by converting another, for example OpenSCAD to STEP: export the result as an STL and compare it with the original STL. Both must pass the checks above, and no point on either surface may be more than 0.05 mm from the other (proposed).

Conversions fail without an error often enough that the comparison cannot be skipped. `hull()`, `minkowski()`, text and rounded edges need the most care, because other CAD programs have no direct equivalent or draw them differently.
