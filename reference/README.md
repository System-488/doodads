# Reference

The parts of the System 488 standard this package was made against, copied from the specification repository (`system488-spec`, commit d16b241, 15 December 2026). Only the links between the files were changed.

- [package-format.md](package-format.md): the package and item layout, and the fields of `system488.yaml`
- [sources.md](sources.md): which model files a part needs, and how to check an STL
- [glossary.md](glossary.md): terms

The physical standard (grid, pin holes, tolerances) is not written yet. Until it is, the geometry in [../lib/lego.scad](../lib/lego.scad) is the working definition: an 8 mm grid unit and printed pin holes 4.95 mm across with a 6.4 mm counterbore (`pd_pin_r`, `pd_cb_r`).
