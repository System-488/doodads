#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["fpdf2", "numpy", "opencv-contrib-python-headless", "pypdfium2", "pillow"]
# ///
"""Make labels for the tag hat: a PDF with one label to a page.

    uv run parts/tag-hat/src/label.py 7:Rover 8:Dash -o labels.pdf

Each label is an AprilTag 36h11 with its family, its ID and an arrow to the tag's
top down one side, and the robot's name down the other. The tag's up direction is
across the label, so the label lies the long way over the hat. Fine dots mark the
tag's centre: a cross on the tag, and a line in from the middle of each side. For 2 1/8 x 4 in labels (Dymo 30323 or
99014). Print at 100 %, then cut along the two dashed lines.

--png also saves a picture of the first label, turned upright.
"""
import argparse
import io
from pathlib import Path

import cv2
import numpy as np
from fpdf import FPDF

PT = 25.4 / 72
W, L = 153.12 * PT, 285.84 * PT   # the label as the Dymo driver has it: 54.0 x 100.8 mm
TAG = 48.0                        # the black square: 8 cells of 6 mm
CUT = 35.3                        # the cut lines, each side of the middle: 0.5 mm inside the hat's edge
TEXT = 32.3                       # the middle of the lettering, each side; a 6 mm cell of white stays around the tag
ROOM = 50.0                       # the longest a line of lettering may be
CAPTION_PT, NAME_PT = 11, 14
ARROW = (15.0, 24.0)              # from the middle toward the tag's top
DOTS = 1.0                        # the marks for the centre are fine dots, this far apart
BLACK_DOT, WHITE_DOT = 0.2, 0.3   # black on white, and white on black: white ones fill in a little in print
CROSS = 5                         # dots in each arm of the cross
CAP = 0.718                       # height of a capital, Helvetica


def tag_image(tag_id):
    d = cv2.aruco.getPredefinedDictionary(cv2.aruco.DICT_APRILTAG_36h11)
    if not 0 <= tag_id < d.bytesList.shape[0]:
        raise SystemExit(f"36h11 has no ID {tag_id}: use 0 to {d.bytesList.shape[0] - 1}")
    return cv2.aruco.generateImageMarker(d, tag_id, 960)


def marks(tag_id):
    """The marks for the centre, as (x, y, wide, high, white), from the tag's middle, y up.
    The centre lines run between cells, so each half of a dot takes the opposite of its own cell."""
    d = cv2.aruco.getPredefinedDictionary(cv2.aruco.DICT_APRILTAG_36h11)
    cells = cv2.aruco.generateImageMarker(d, tag_id, 8)
    out = []

    def dot(x, y):
        for sx in (-1, 1):
            for sy in (-1, 1):
                ex, ey = x + sx * 0.01, y + sy * 0.01
                on_tag = max(abs(ex), abs(ey)) < TAG / 2
                white = on_tag and cells[int((TAG / 2 - ey) // (TAG / 8)), int((ex + TAG / 2) // (TAG / 8))] < 128
                s = (WHITE_DOT if white else BLACK_DOT) / 2
                out.append((x + min(0, sx * s), y + min(0, sy * s), s, s, white))

    steps = [i * DOTS for i in range(1, CROSS + 1)]
    dot(0, 0)
    for a in steps + [TAG / 2 + 0.7, TAG / 2 + 1.4]:                       # above and below: 3 mm of white
        dot(0, a), dot(0, -a)
    for a in steps + [TAG / 2 + 0.7 * i for i in range(1, 8)]:             # at the sides, as far as the lettering
        dot(a, 0), dot(-a, 0)
    return out


def add_label(pdf, tag_id, name):
    """Drawn on an upright page, 54 wide. The tag's up is toward the page's left edge."""
    pdf.add_page()
    cx, cy = W / 2, L / 2
    ok, png = cv2.imencode(".png", np.rot90(tag_image(tag_id)))   # a quarter turn to the left
    pdf.image(io.BytesIO(png.tobytes()), x=cx - TAG / 2, y=cy - TAG / 2, w=TAG, h=TAG)

    # With the tag upright, the family is on its left (the bottom of the page) and the name on
    # its right (the top). The lettering runs along the page's width.
    for text, size, y in ((f"36h11  ID: {tag_id}", CAPTION_PT, cy + TEXT), (name, NAME_PT, cy - TEXT)):
        pdf.set_font("Helvetica", "B", size)
        if (w := pdf.get_string_width(text)) > ROOM:
            size *= ROOM / w
            pdf.set_font("Helvetica", "B", size)
            w = pdf.get_string_width(text)
        base = y + size * PT * CAP / 2
        with pdf.rotation(180, cx, y):      # both read the same way up: from the tag's bottom to its top
            pdf.text(cx - w / 2, base, text)

    # On the page, the tag's right is up and its top is to the left.
    at = lambda x, y: (cx - y, cy - x)
    a, b = ARROW
    pdf.set_line_width(0.6)
    pdf.line(*at(-TEXT, a), *at(-TEXT, b - 2.5))
    pdf.polygon([at(-TEXT, b), at(-TEXT - 1.6, b - 3.2), at(-TEXT + 1.6, b - 3.2)], style="F")
    for x, y, w, h, white in marks(tag_id):
        pdf.set_fill_color(255 if white else 0)
        px, py = at(x + w, y + h)
        pdf.rect(px, py, h, w, style="F")
    pdf.set_fill_color(0)

    pdf.set_line_width(0.2)
    pdf.set_dash_pattern(dash=2, gap=1.5)
    for y in (cy - CUT, cy + CUT):
        pdf.line(0, y, W, y)
    pdf.set_dash_pattern()


def picture(pdf_path, dpi=300, page=0):
    """A page as a picture, turned so the tag is upright."""
    import pypdfium2
    im = pypdfium2.PdfDocument(str(pdf_path))[page].render(scale=dpi / 72).to_pil().convert("L")
    return im.rotate(-90, expand=True)


def make(labels, out):
    pdf = FPDF(unit="mm", format=(W, L))
    pdf.set_auto_page_break(False)
    pdf.set_margin(0)
    for tag_id, name in labels:
        add_label(pdf, tag_id, name)
    out.parent.mkdir(parents=True, exist_ok=True)
    pdf.output(str(out))


def label_arg(s):
    tag_id, sep, name = s.partition(":")
    if not (tag_id.isdigit() and sep and name.strip()):
        raise argparse.ArgumentTypeError(f"{s!r} is not ID:NAME, such as 7:Rover")
    return int(tag_id), name.strip()


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("labels", nargs="+", type=label_arg, metavar="ID:NAME")
    ap.add_argument("-o", "--out", type=Path, default=Path("labels.pdf"))
    ap.add_argument("--png", type=Path)
    a = ap.parse_args()
    make(a.labels, a.out)
    print(a.out)
    if a.png:
        a.png.parent.mkdir(parents=True, exist_ok=True)
        picture(a.out).save(a.png)
        print(a.png)
