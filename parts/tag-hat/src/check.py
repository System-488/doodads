#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["trimesh", "numpy", "scipy", "networkx", "rtree", "shapely", "manifold3d", "fpdf2", "opencv-contrib-python-headless", "pypdfium2", "pillow"]
# ///
"""Check the tag hat and its label (reference/sources.md, "Checking an STL").

    uv run parts/tag-hat/src/check.py

The print must be a closed surface, one body and the intended size, with 14 holes
that are open below and closed on top. The label, printed at the label printer's
300 dpi and cut, must still read as the right tag, the right way up.
"""
import sys
import tempfile
from pathlib import Path

import cv2
import numpy as np
import trimesh

import label

ITEM = Path(__file__).resolve().parent.parent
H, ROOF, FLAT = 9.6, 1.4, 4.0
ok = True


def report(what, value, passed):
    global ok
    ok = ok and bool(passed)
    print(f"{'ok  ' if passed else 'FAIL'} {what}: {value}")


m = trimesh.load_mesh(ITEM / "stl/tag_hat.stl")     # label face on the bed, z = 0
report("closed surface", m.is_watertight, m.is_watertight)
n = len(m.split(only_watertight=False))
report("bodies", n, n == 1)
report("size, mm", " x ".join(f"{s:.3f}" for s in m.extents), np.allclose(m.extents, (71.6, 55.6, H), atol=0.05))
report("volume, cm3", f"{m.volume / 1000:.2f}", True)

at = [(x, y) for x in (-32, 32) for y in range(-24, 25, 8)]
inside = lambda z: m.contains([(x, y, z) for x, y in at])
report("holes open from below", f"{sum(~inside(ROOF + 0.05) & ~inside(H / 2) & ~inside(H - 0.05))} of {len(at)}",
       not (inside(ROOF + 0.05) | inside(H / 2) | inside(H - 0.05)).any())
report("holes roofed", f"{sum(inside(ROOF - 0.05) & inside(0.3))} of {len(at)}", (inside(ROOF - 0.05) & inside(0.3)).all())
g = [(x, y) for x in range(-24, 25, 8) for y in range(-24, 25, 8)]
report("flat, mm thick", FLAT, m.contains([(x, y, FLAT - 0.05) for x, y in g]).all() and not m.contains([(x, y, FLAT + 0.05) for x, y in g]).any())

hat, pins, plate = (trimesh.load_mesh(ITEM / f"assembly/{p}.stl") for p in ("hat", "pins", "plate"))
report("the hat in place is the print, mm3", f"{hat.volume:.1f} and {m.volume:.1f}", abs(hat.volume - m.volume) < 1)
for name, o in (("pins", trimesh.boolean.union(pins.split(only_watertight=False), engine="manifold")), ("plate", plate)):
    v = trimesh.boolean.intersection([hat, o], engine="manifold").volume
    report(f"hat into the {name}, mm3", f"{v:.2f}", v < 0.5)

# the label: made, printed, cut, laid on a hat of any shade
detector = cv2.aruco.ArucoDetector(cv2.aruco.getPredefinedDictionary(cv2.aruco.DICT_APRILTAG_36h11))
labels = [(0, "A"), (7, "Rover"), (123, "A robot with a very long name indeed"), (586, "gypq")]
MM = 300 / 25.4
with tempfile.TemporaryDirectory() as tmp:
    pdf = Path(tmp) / "labels.pdf"
    label.make(labels, pdf)
    for i, (tag_id, name) in enumerate(labels):
        im = np.array(label.picture(pdf, page=i))
        cx, cut = im.shape[1] / 2, label.CUT * MM
        im = im[:, round(cx - cut) + 3: round(cx + cut) - 3]           # cut, just inside the dashed lines
        got = []
        for shade in (0, 90, 200):
            c, ids, _ = detector.detectMarkers(cv2.copyMakeBorder(im, 200, 200, 200, 200, cv2.BORDER_CONSTANT, value=shade))
            got.append(ids is not None and ids.ravel().tolist() == [tag_id])
        p = c[0][0]                                                    # top left, top right, bottom right, bottom left
        side = np.linalg.norm(p[1] - p[0]) / MM
        upright = p[0][1] < p[3][1] and p[0][0] < p[1][0]
        report(f"label {tag_id}", f"read on dark, middling and light {got}, upright {upright}, black square {side:.2f} mm",
               all(got) and upright and abs(side - 48) < 0.2)
        # white all round the tag, and lettering clear of the cut lines
        mid = im.shape[1] / 2
        dark = np.where((im < 128).any(axis=0))[0]
        d = np.abs(dark - mid) / MM
        beside, last = d[d > 29.2].min(), d.max()                     # past the marks for the centre
        report("  lettering, mm from the middle", f"{beside:.1f} to {last:.1f}, cut at {label.CUT}", beside > 29 and last < label.CUT - 0.2)

    # the marks for the centre: the detector must not notice them, near or far
    marks = label.marks
    label.marks = lambda tag_id: []
    plain = Path(tmp) / "plain.pdf"
    label.make(labels, plain)
    label.marks = marks
    for i, (tag_id, _) in enumerate(labels):
        a, b = (np.array(label.picture(p, page=i)).astype(float) for p in (pdf, plain))
        cy, cx = (s // 2 for s in a.shape)
        r, cell = round(24 * MM), 6 * MM
        diff = [np.abs(a - b)[round(cy - r + j * cell):round(cy - r + (j + 1) * cell), round(cx - r + k * cell):round(cx - r + (k + 1) * cell)].mean() / 255
                for j in range(8) for k in range(8)]
        worst, shift = 0, []
        for px in (24, 32, 48, 80, 160, 320):                          # the black square, in camera pixels
            f = px / (48 * MM)
            size = (round(a.shape[1] * f), round(a.shape[0] * f))
            read = []
            for im in (a, b):
                im = cv2.copyMakeBorder(cv2.resize(im.astype(np.uint8), size, interpolation=cv2.INTER_AREA), 20, 20, 20, 20, cv2.BORDER_CONSTANT, value=90)
                c, ids, _ = detector.detectMarkers(im)
                read.append(c[0][0] if ids is not None and ids.ravel().tolist() == [tag_id] else None)
            if (read[0] is None) != (read[1] is None):
                worst = px
            elif read[0] is not None:
                shift.append(np.linalg.norm(read[0] - read[1], axis=1).max())
        report(f"marks on label {tag_id}", f"change a cell by at most {max(diff):.1%}; read as without them at {len(shift)} of 6 sizes, corners move {max(shift):.2f} px at most",
               max(diff) < 0.02 and not worst and len(shift) >= 5 and max(shift) < 0.25)

sys.exit(0 if ok else 1)
