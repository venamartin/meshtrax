# /// script
# requires-python = ">=3.12"
# dependencies = ["fonttools", "pillow"]
# ///
"""Draws the TREX mark from the app icon's background: circles joined by
dashed lines.

    uv run tool/make_trex_icon.py

Writes
- assets/fonts/TrexIcons.ttf: the small icon (`trexIcon` in
  lib/helpers/trex_icon.dart), the app icon's first four circles as a zigzag;
- assets/map_layers/trex.webp: the layers sheet's TREX picture, the whole
  figure on black.
"""

import math
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.misc.timeTools import timestampFromString
from fontTools.pens.ttGlyphPen import TTGlyphPen
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

# The app icon's figure (mesh-icon.png, 1024 px): circle centres, the links
# between them, a circle's radius and a dash's width.
FULL = [(255, 282), (192, 543), (379, 513), (770, 280), (832, 544), (643, 513), (512, 760)]
FULL_LINKS = [(0, 1), (0, 2), (1, 2), (2, 3), (3, 5), (3, 4), (5, 4), (2, 6), (5, 6)]
FULL_R, FULL_W = 48, 14

# The small icon on a 24 x 24 grid: the figure's first four circles, drawn
# closer together and heavier so they read at menu size.
SMALL = [(4.7, 18.9), (8.8, 5.8), (15.0, 16.9), (19.3, 5.1)]
SMALL_LINKS = [(0, 1), (1, 2), (2, 3)]
SMALL_R, SMALL_W = 2.7, 1.5

HOLE = 0.48  # a circle's centre, as a share of its radius


def dashes(a, b, r, w, rhythm):
    """The dashes of the link from circle a to circle b: each one's two ends
    (the centres of its round caps). A dash and its gap take about
    w * rhythm."""
    dist = math.dist(a, b)
    ux, uy = (b[0] - a[0]) / dist, (b[1] - a[1]) / dist
    span = dist - 2 * r
    n = max(1, round(span / (w * rhythm)))
    unit = span / n
    core = max(unit * 0.56 - w, 0)
    for i in range(n):
        s = r + unit * i + (unit - core) / 2
        yield (a[0] + ux * s, a[1] + uy * s), (a[0] + ux * (s + core), a[1] + uy * (s + core))


def arc(pen, c, r, start, sweep):
    """Quadratic curves round c from angle start through sweep, 45 degrees
    at a time; the pen is already at the arc's first point."""
    steps = round(abs(sweep) / (math.pi / 4))
    step = sweep / steps
    k = r / math.cos(step / 2)
    for i in range(steps):
        mid = start + step * (i + 0.5)
        end = start + step * (i + 1)
        pen.qCurveTo(
            (round(c[0] + k * math.cos(mid)), round(c[1] + k * math.sin(mid))),
            (round(c[0] + r * math.cos(end)), round(c[1] + r * math.sin(end))),
        )


def font():
    em = 1000
    s = em / 24

    def at(p):  # grid (y down) to font units (y up)
        return (p[0] * s, (24 - p[1]) * s)

    nodes = [at(p) for p in SMALL]
    r, w = SMALL_R * s, SMALL_W * s
    pen = TTGlyphPen(None)
    for c in nodes:
        # Clockwise outside, counter-clockwise hole.
        for radius, sweep in ((r, -2 * math.pi), (r * HOLE, 2 * math.pi)):
            pen.moveTo((round(c[0] + radius), round(c[1])))
            arc(pen, c, radius, 0, sweep)
            pen.closePath()
    for a, b in SMALL_LINKS:
        for p, q in dashes(nodes[a], nodes[b], r, w, 2.6):
            t = math.atan2(q[1] - p[1], q[0] - p[0])
            h = w / 2
            left = t + math.pi / 2
            pen.moveTo((round(p[0] + h * math.cos(left)), round(p[1] + h * math.sin(left))))
            pen.lineTo((round(q[0] + h * math.cos(left)), round(q[1] + h * math.sin(left))))
            arc(pen, q, h, left, -math.pi)
            pen.lineTo((round(p[0] - h * math.cos(left)), round(p[1] - h * math.sin(left))))
            arc(pen, p, h, left - math.pi, -math.pi)
            pen.closePath()

    fb = FontBuilder(unitsPerEm=em, isTTF=True)
    fb.setupGlyphOrder([".notdef", "trex"])
    fb.setupCharacterMap({0xE900: "trex"})
    fb.setupGlyf({".notdef": TTGlyphPen(None).glyph(), "trex": pen.glyph()})
    fb.setupHorizontalMetrics(
        {name: (em, fb.font["glyf"][name].xMin if name == "trex" else 0) for name in (".notdef", "trex")}
    )
    # As Material Icons: the glyph's box is the whole em, nothing below it.
    fb.setupHorizontalHeader(ascent=em, descent=0)
    fb.setupNameTable(
        {
            "familyName": "TrexIcons",
            "styleName": "Regular",
            "uniqueFontIdentifier": "TrexIcons-Regular",
            "fullName": "TrexIcons Regular",
            "psName": "TrexIcons-Regular",
            "version": "Version 1.0",
        }
    )
    fb.setupOS2(sTypoAscender=em, sTypoDescender=0, sTypoLineGap=0, usWinAscent=em, usWinDescent=0)
    fb.setupPost()
    # The same bytes on every run.
    fb.font["head"].created = fb.font["head"].modified = timestampFromString("Sat Dec  5 00:00:00 2026")
    fb.save(ROOT / "assets/fonts/TrexIcons.ttf")


def picture():
    size, inset, ss = 216, 14, 6
    xs = [p[0] for p in FULL]
    ys = [p[1] for p in FULL]
    k = (size - 2 * inset) * ss / (max(xs) - min(xs) + 2 * FULL_R)
    ox = size * ss / 2 - (max(xs) + min(xs)) / 2 * k
    oy = size * ss / 2 - (max(ys) + min(ys)) / 2 * k
    nodes = [(x * k + ox, y * k + oy) for x, y in FULL]
    r, w = FULL_R * k, FULL_W * k

    im = Image.new("RGB", (size * ss, size * ss), (20, 20, 20))
    d = ImageDraw.Draw(im)

    def disc(c, radius, fill):
        d.ellipse([c[0] - radius, c[1] - radius, c[0] + radius, c[1] + radius], fill=fill)

    for a, b in FULL_LINKS:
        for p, q in dashes(nodes[a], nodes[b], r, w, 4.3):
            d.line([p, q], fill="white", width=round(w))
            disc(p, w / 2, "white")
            disc(q, w / 2, "white")
    for c in nodes:
        disc(c, r, "white")
        disc(c, r * HOLE, (150, 150, 150))
    im.resize((size, size), Image.LANCZOS).save(
        ROOT / "assets/map_layers/trex.webp", lossless=True, method=6
    )


if __name__ == "__main__":
    font()
    picture()
