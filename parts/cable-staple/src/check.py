#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["trimesh", "numpy", "scipy", "rtree", "networkx"]
# ///
"""Check the cable staple's print (reference/sources.md, "Checking an STL").

    uv run parts/cable-staple/src/check.py

The print must be a closed surface, one body, and the intended size. It is
then compared with the Tinkercad staple it was rebuilt from
(src/tinkercad/cable_staple_tall.stl): no point on either surface may be more
than 0.05 mm from the other.
"""
import sys
from pathlib import Path

import numpy as np
import trimesh

ITEM = Path(__file__).resolve().parent.parent
SIZE = (23.6, 7.6, 11.6)      # mm: length, width, height as printed
BODIES = 1
TOL_SIZE = 0.05               # mm
TOL_SURFACE = 0.05            # mm


def gap(a, b, n=40000):
    """Largest distance from a's surface (its corners and n points spread over it) to b's surface."""
    pts = np.vstack([a.vertices, a.sample(n)])
    return float(trimesh.proximity.ProximityQuery(b).on_surface(pts)[1].max())


def main():
    ok = True

    def report(what, value, passed):
        nonlocal ok
        ok = ok and passed
        print(f"{'ok  ' if passed else 'FAIL'} {what}: {value}")

    np.random.seed(1)
    m = trimesh.load_mesh(ITEM / "stl/cable_staple.stl")
    report("closed surface", m.is_watertight, bool(m.is_watertight))
    report("bodies", len(m.split(only_watertight=False)), len(m.split(only_watertight=False)) == BODIES)
    size = m.extents
    report("size, mm", " x ".join(f"{s:.3f}" for s in size),
           all(abs(s - want) <= TOL_SIZE for s, want in zip(size, SIZE)))
    print(f"     volume {m.volume:.1f} mm3, {len(m.faces)} triangles")

    ref = trimesh.load_mesh(ITEM / "src/tinkercad/cable_staple_tall.stl")
    there, back = gap(m, ref), gap(ref, m)
    report("largest gap from the Tinkercad staple, mm", f"{there:.3f} (print to original), {back:.3f} (original to print)",
           max(there, back) <= TOL_SURFACE)
    print(f"     original: volume {ref.volume:.1f} mm3")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
