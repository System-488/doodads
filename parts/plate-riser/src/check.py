#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["trimesh", "numpy", "scipy", "networkx", "rtree", "shapely", "manifold3d"]
# ///
"""Check the plate riser and its hinge (reference/sources.md, "Checking an STL").

    uv run parts/plate-riser/src/check.py

Each print must be a closed surface, one body and the intended size, with every hole where
DESIGN.md says it is, tapered where it opens on the bed. On the robot, the lid must swing without hitting anything, stop past
upright and lift off the axles at the front.
"""
import sys
from pathlib import Path

import numpy as np
import trimesh

ITEM = Path(__file__).resolve().parent.parent
U, T = 8, 7.6
TOL_SIZE, TOL_CLASH = 0.05, 0.5         # mm, mm3: pieces that touch may share a sliver
ok = True


def report(what, value, passed):
    global ok
    ok = ok and bool(passed)
    print(f"{'ok  ' if passed else 'FAIL'} {what}: {value}")


def load(name):
    m = trimesh.load_mesh(ITEM / f"{name}.stl")
    return m


def solid(name):
    """A file that may hold several closed bodies, as one solid."""
    return trimesh.boolean.union(load(name).split(only_watertight=False), engine="manifold")


def common(a, b):
    return trimesh.boolean.intersection([a, b], engine="manifold").volume


def cx(c):
    return (c - 6) * U


def check_holes(m, holes):
    """holes: (centre of the cell's hole at mid-depth, its axis 0/1/2). Open along the axis for
    3 mm each way, and walled 2.9 mm out from the centre on the four other sides."""
    bad = []
    for p, a in holes:
        p = np.array(p, float)
        along = np.eye(3)[a]
        others = [np.eye(3)[i] * s for i in range(3) if i != a for s in (-1, 1)]
        if m.contains([p + along * d for d in (-3, 0, 3)]).any() or not m.contains([p + o * 2.9 for o in others]).all():
            bad.append((p.round(1).tolist(), "xyz"[a]))
    report("holes in place", f"{len(holes) - len(bad)} of {len(holes)}" + (f", wrong: {bad}" if bad else ""), not bad)


def check_tapers(m):
    """A hole that opens on the bed goes from its wide mouth to the bore on a cone. A flat step
    there, 0.89 mm up, would print over nothing."""
    c, n = m.triangles_center, m.face_normals
    flat = m.area_faces[(n[:, 2] < -0.99) & (c[:, 2] > 0.3) & (c[:, 2] < 2)].sum()
    cone = m.area_faces[(n[:, 2] < -0.3) & (n[:, 2] > -0.99) & (c[:, 2] > 0.89) & (c[:, 2] < 1.89)].sum()
    report("holes on the bed tapered, flat step mm2", f"{flat:.1f}", flat < 0.5 and cone > 50)


# As printed: x across, y up the riser, z out from its back (0 on the bed)
def leg(h):
    out = []
    for x in (cx(1), cx(11)):
        out += [((x, 4, T / 2), 1), ((x, 11.8, T / 2 + U), 1), ((x, 3.8, T / 2 + 2 * U), 1)]          # under the leg, the steps
        out += [((x, (r - 0.5) * U - 0.2, T / 2), 2 if r % 2 else 0) for r in range(2, h)]             # face, side, face ...
    return out


for h in (7, 8):
    top = h * U - 0.4
    for name, up in ((f"plate_riser_{h}", (3, 5, 7, 9)), (f"plate_riser_{h}_all_up", range(2, 11))):
        print(name)
        m = load(f"stl/{name}")
        report("closed, one body", f"{m.is_watertight}, {len(m.split(only_watertight=False))}", m.is_watertight and len(m.split(only_watertight=False)) == 1)
        report("size, mm", m.extents.round(2).tolist(), np.allclose(m.extents, (87.6, top, 23.6), atol=TOL_SIZE))
        beam = [((cx(c), top - T / 2, T / 2), 1 if c in up else 2) for c in range(2, 11)]
        check_holes(m, leg(h) + beam + [((x, top - 4, T / 2), 1) for x in (cx(1), cx(11))])
        check_tapers(m)
        corners = [(sx * 43.7, y, z) for sx in (-1, 1) for y, z in ((0.1, 0.1), (top - 0.1, 0.1), (top - 0.1, T - 0.1), (0.1, 23.5), (T - 0.1, 23.5), (15.5, 15.5))]
        report("square corners", f"{m.contains(corners).sum()} of {len(corners)}", m.contains(corners).all())
        report("under the beam to the brick, mm", f"{top - T - 43.7:.1f}", top - T > 43.7)
    print(f"hinge_frame_{h}")
    m = load(f"stl/hinge_frame_{h}")
    axis = top - 4.3
    report("closed, one body", f"{m.is_watertight}, {len(m.split(only_watertight=False))}", m.is_watertight and len(m.split(only_watertight=False)) == 1)
    report("size, mm", m.extents.round(2).tolist(), np.allclose(m.extents, (87.6, axis + 3.9, 23.6), atol=TOL_SIZE))
    check_holes(m, leg(h) + [((cx(c), (r - 0.5) * U - 0.2, T / 2), 1 if c % 2 else 2) for r in (1, h - 2) for c in range(2, 11)] + [((x, axis, T / 2), 0) for x in (cx(1), cx(11))])
    check_tapers(m)

print("hinge_bar")
m = load("stl/hinge_bar")
report("closed, one body", f"{m.is_watertight}, {len(m.split(only_watertight=False))}", m.is_watertight and len(m.split(only_watertight=False)) == 1)
report("size, mm", m.extents.round(2).tolist(), np.allclose(m.extents, (71.6, 7.6, 7.6), atol=TOL_SIZE))
check_holes(m, [((cx(c), 0, T / 2), 2 if c % 2 else 1) for c in range(3, 10)])
check_tapers(m)

print("on the robot, 7 high")
P = {n: solid(f"assembly/{n}") for n in ("riser", "frame", "bar", "axles", "pins", "stubs", "lower", "upper", "brick")}
for a, b in (("riser", "lower"), ("riser", "upper"), ("riser", "brick"), ("frame", "lower"), ("frame", "upper"), ("frame", "brick"),
             ("frame", "bar"), ("frame", "axles"), ("bar", "axles"), ("bar", "upper"), ("riser", "pins"), ("frame", "pins"), ("riser", "stubs"),
             ("upper", "stubs"), ("upper", "pins"), ("lower", "pins"), ("bar", "pins")):
    v = common(P[a], P[b])
    report(f"{a} into {b}, mm3", f"{v:.2f}", v < TOL_CLASH)

# The lid (plate and bar) turning about the axis at y = 148, z = 51.3
lid = trimesh.boolean.union([P["upper"], P["bar"]], engine="manifold")


def turned(angle):
    m = lid.copy()
    m.apply_transform(trimesh.transformations.rotation_matrix(np.radians(-angle), (1, 0, 0), (0, 148, 51.3)))
    return m


swing = [common(turned(a), P["frame"]) for a in range(0, 96)]
report("lid into the frame, 0 to 95 degrees, most, mm3", f"{max(swing):.2f}", max(swing) < TOL_CLASH)
swing = [common(turned(a), trimesh.util.concatenate([P["riser"], P["brick"]])) if a else 0 for a in range(0, 96, 5)]
report("lid into the riser and brick, most, mm3", f"{max(swing):.2f}", max(swing) < TOL_CLASH)
stop = next((a for a in np.arange(95, 130, 0.25) if common(turned(a), P["frame"]) > 0.05), None)
report("lid stops at, degrees", stop, stop and 95 < stop < 105)
# The same with the frame turned round, so the lid opens over the side its feet are on
back = P["frame"].copy()
back.apply_translation((0, -148, 0))
back.apply_transform(np.diag([1, -1, 1, 1]))
back.apply_translation((0, 148, 0))
swing = [common(turned(a), back) for a in range(0, 96)]
report("lid the other way, into the frame, most, mm3", f"{max(swing):.2f}", max(swing) < TOL_CLASH)
stop = next((a for a in np.arange(95, 130, 0.25) if common(turned(a), back) > 0.05), None)
report("lid the other way stops at, degrees", stop, stop and 95 < stop < 105)

# Off the axles: the lid rises on an arc, so its holes push the axle stubs back a little
def push(angle):
    m = turned(angle)
    for d in np.arange(0, 1.01, 0.05):
        if common(m, P["stubs"]) < 0.01:
            return d
        m.apply_translation((0, -0.05, 0))       # the lid moves back as it rises
    return 9


pushes = {a: push(a) for a in np.arange(0, 5.01, 0.25)}
need = max(pushes.values())
report("front must give, as the lid lifts, mm", f"{need:.2f}", need <= 0.4)
last = max((a for a, d in pushes.items() if d > 0), default=0)
print(f"     and none after {last} degrees")
sys.exit(0 if ok else 1)
