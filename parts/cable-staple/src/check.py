#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["trimesh", "numpy", "scipy", "rtree", "networkx"]
# ///
"""Check the cable staple's two prints (reference/sources.md, "Checking an STL").

    uv run parts/cable-staple/src/check.py

Each print must be a closed surface, one body, and the intended size, with the
intended room under the bar and sockets deep enough for half a 2-unit friction
pin. It is then compared with the Tinkercad staple it was rebuilt from
(src/tinkercad/): no point on either surface may be more than 0.05 mm from the
other. The one intended difference is left out: the short staple's sockets go
0.4 mm deeper than the original's.
"""
import sys
from pathlib import Path

import numpy as np
import trimesh

ITEM = Path(__file__).resolve().parent.parent
# size: length, width, height as printed; room: under the bar; socket: depth from
# the mouth; floor: where the original's sockets end, if the print's go deeper
PRINTS = {
    "cable_staple": dict(size=(23.6, 7.6, 11.6), room=8, socket=10.6, ref="cable_staple_tall", floor=None),
    "cable_staple_short": dict(size=(23.6, 7.6, 8.6), room=4, socket=8, ref="cable_staple_short", floor=1.0),
}
BODIES = 1
TOL_SIZE = 0.05               # mm
TOL_SURFACE = 0.05            # mm


def gap(a, b, floor, n=40000):
    """Largest distance from a's surface (its corners and n points spread over it) to b's
    surface. With `floor`, points inside the sockets at or below that height don't count."""
    pts = np.vstack([a.vertices, a.sample(n)])
    if floor is not None:
        in_socket = np.hypot(np.abs(pts[:, 0]) - 8, pts[:, 1]) < 3.3
        pts = pts[~(in_socket & (pts[:, 2] > 0.1) & (pts[:, 2] < floor + 0.01))]
    return float(trimesh.proximity.ProximityQuery(b).on_surface(pts)[1].max())


def hit(m, x):
    """Height of the first surface met going down at (x, 0) from above the print."""
    return float(m.ray.intersects_location([[x, 0.03, 50]], [[0, 0, -1]])[0][:, 2].max())


def main():
    ok = True

    def report(what, value, passed):
        nonlocal ok
        ok = ok and passed
        print(f"{'ok  ' if passed else 'FAIL'} {what}: {value}")

    np.random.seed(1)
    for name, want in PRINTS.items():
        print(name)
        m = trimesh.load_mesh(ITEM / f"stl/{name}.stl")
        report("closed surface", m.is_watertight, bool(m.is_watertight))
        bodies = len(m.split(only_watertight=False))
        report("bodies", bodies, bodies == BODIES)
        report("size, mm", " x ".join(f"{s:.3f}" for s in m.extents),
               all(abs(s - w) <= TOL_SIZE for s, w in zip(m.extents, want["size"])))
        top = m.bounds[1][2]
        room = top - hit(m, 0)
        report("room under the bar, mm", f"{room:.3f}", abs(room - want["room"]) <= TOL_SIZE)
        depths = [top - hit(m, x) for x in (-8, 8)]
        report("socket depths, mm", ", ".join(f"{d:.3f}" for d in depths),
               all(abs(d - want["socket"]) <= TOL_SIZE for d in depths))
        print(f"     volume {m.volume:.1f} mm3, {len(m.faces)} triangles")

        ref = trimesh.load_mesh(ITEM / f"src/tinkercad/{want['ref']}.stl")
        there, back = gap(m, ref, want["floor"]), gap(ref, m, want["floor"])
        report("largest gap from the Tinkercad staple, mm",
               f"{there:.3f} (print to original), {back:.3f} (original to print)", max(there, back) <= TOL_SURFACE)
        print(f"     original: volume {ref.volume:.1f} mm3")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
