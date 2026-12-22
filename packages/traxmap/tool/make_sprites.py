"""Draws the map symbols and packs them into one sprite sheet per palette:
assets/sprites/light@2x.png/.json and dark@2x.png/.json (MapLibre sprite
format). Rerun after editing a symbol or a palette:

    python3 tool/make_sprites.py assets/sprites

Needs rsvg-convert (librsvg2-bin), and Pillow to centre the park icons'
glyphs. Light styles use the light
sheet and dark styles the dark one; both hold the same names.

Symbols follow US Chart No. 1 (buoys lean, a small circle marks the
position), simplified to read on a phone. Each family shares one box and
one position point, so a layer can pick any name in the family with an
expression and still sit on the feature: see layout() for the style side.
"""
import json
import math
import os
import subprocess
import sys

RATIO = 2
GUTTER = 2  # logical px between symbols, so filtering never reaches a neighbour
SHEET_WIDTH = 256  # logical px

# OSM peak colours (make_styles.py MODERN and DARK "peak").
PEAK = {"light": "#7a5a3a", "dark": "#d8b98a"}
# Wrecks and other hazards keep the colours the circles had.
HAZARD = {"light": {"ink": "#222222", "wreck": "#7a1f5c"},
          "dark": {"ink": "#e0e0e0", "wreck": "#e05aa8"}}

# Buoy, beacon and daymark fills: S-57 colours (top to bottom for bands) and
# pattern. The style maps a feature's `colours` and `colour_pattern` to one
# of these, and anything else to its first colour.
SOLID = ["red", "green", "yellow", "white", "black", "orange", "other"]
SCHEMES = {
    "grg": (["green", "red", "green"], "horizontal_stripes"),
    "rgr": (["red", "green", "red"], "horizontal_stripes"),
    "brb": (["black", "red", "black"], "horizontal_stripes"),
    "by": (["black", "yellow"], "horizontal_stripes"),
    "yb": (["yellow", "black"], "horizontal_stripes"),
    "byb": (["black", "yellow", "black"], "horizontal_stripes"),
    "yby": (["yellow", "black", "yellow"], "horizontal_stripes"),
    "wo": (["white", "orange"], "horizontal_stripes"),
    "wow": (["white", "orange", "white"], "horizontal_stripes"),
    "rw": (["red", "white"], "horizontal_stripes"),
    "wr": (["white", "red"], "horizontal_stripes"),
    "rwv": (["red", "white"], "vertical_stripes"),
}
SCHEMES.update({c: ([c], None) for c in SOLID})

BUOY_SHAPES = ["conical", "can", "spherical", "pillar", "spar", "barrel"]
DAY_SHAPES = ["square", "triangle", "rhombus"]
TOPMARKS = ["cone_point_up", "cone_point_down", "two_cones_up", "two_cones_down",
            "two_cones_point_to_point", "two_cones_base_to_base", "sphere", "two_spheres",
            "x_shape", "upright_cross", "cylinder", "square", "rhombus",
            "triangle_point_up", "triangle_point_down", "flag"]
LANDMARKS = ["generic", "tower", "windmotor", "chimney", "mast", "church", "flagstaff", "dome"]

# (box width, box height, x, y of the point drawn around) in logical px.
FAMILIES = {
    "buoy": (16, 18, 7, 15),
    "day": (12, 12, 6, 6),
    "beacon": (12, 17, 6, 14),
    "top": (10, 12, 5, 12),
    "light": (15, 15, 1.5, 13.5),
    "hazard": (18, 18, 9, 9),
    "anchor": (18, 18, 9, 9),
    "arrow": (12, 26, 6, 13),
    "landmark": (14, 18, 7, 15),
    "peak": (11, 10, 5.5, 5),
    "poi": (18, 18, 9, 9),
}
# Where that point goes relative to the feature, when it isn't on it:
# topmarks sit above the buoy or beacon they belong to.
SHIFT = {"top": (3, -14)}
LEAN = 15  # degrees, as on US charts


def layout(family):
    """The style's icon-anchor and icon-offset that put a family's point on
    the feature (or SHIFT from it), at any icon-size and rotation."""
    _, _, x, y = FAMILIES[family]
    dx, dy = SHIFT.get(family, (0, 0))
    return {"icon-anchor": "top-left", "icon-offset": [dx - x, dy - y]}


def palette(name):
    # Here, not at the top: make_chart_layers imports this module's tables.
    from make_chart_layers import DARK, LIGHT
    P = LIGHT if name == "light" else DARK
    day = dict(P["day"])
    return {
        "name": name, "day": day, "magenta": P["magenta"], "ink": P["ink"], "halo": P["halo"],
        "water": P["water_text"], "edge": "#222222" if name == "light" else "#0c1e30",
        # The position circle: hollow on light charts, ringed in ink on dark ones.
        "pos_fill": "#ffffff" if name == "light" else "#0c1e30",
        "pos_stroke": "#222222" if name == "light" else P["ink"],
        "peak": PEAK[name], **HAZARD[name],
        "poi": POI_COLOURS[name], "poi_ring": "#ffffff" if name == "light" else "#1c2026",
        "shield_white": "#ffffff" if name == "light" else "#dfe3e8",
        "shield_edge": "#222222" if name == "light" else "#1c2026",
        "shield_yellow": "#f0c900" if name == "light" else "#d4b000",
    }


# --- buoys, beacons and daymarks -------------------------------------------

def buoy_body(shape):
    """Upright outline with its base centred on the origin (y up is
    negative), and its width and height, which the stripes and bands divide."""
    return {
        "conical": ("M-4.5,0 L0,-13 L4.5,0 Z", 9, 13),
        "can": ("M-4,0 L-4,-10 L4,-10 L4,0 Z", 8, 10),
        "spherical": ("M-5,0 A5,5 0 0 1 5,0 Z", 10, 5),
        "pillar": ("M-4,0 L-1.6,-14 L1.6,-14 L4,0 Z", 8, 14),
        "spar": ("M-1.4,0 L-1.4,-14 L1.4,-14 L1.4,0 Z", 2.8, 14),
        "barrel": ("M-5,0 C-6.6,-1 -6.6,-5.5 -5,-6.5 L5,-6.5 C6.6,-5.5 6.6,-1 5,0 Z", 13, 6.5),
    }[shape]


def day_body(shape):
    return {
        "square": "M-3.8,-3.8 L3.8,-3.8 L3.8,3.8 L-3.8,3.8 Z",
        "triangle": "M-4.6,3.6 L0,-4.4 L4.6,3.6 Z",
        "rhombus": "M0,-5 L4,0 L0,5 L-4,0 Z",
    }[shape]


def filled(d, scheme, P, box, clip_id):
    """Path d filled with a scheme's colours, outlined. box = (x0, y0, x1, y1)
    of the shape in its own frame, for the bands."""
    colours, pattern = SCHEMES[scheme]
    fills = [P["day"][c] if c in P["day"] else P["day"]["other"] for c in colours]
    x0, y0, x1, y1 = box
    out = [f'<clipPath id="{clip_id}"><path d="{d}"/></clipPath>']
    if pattern == "horizontal_stripes":
        h = (y1 - y0) / len(fills)
        for i, f in enumerate(fills):
            out.append(f'<rect x="{x0}" y="{y0 + i * h:.3f}" width="{x1 - x0}" height="{h + 0.05:.3f}" '
                       f'fill="{f}" clip-path="url(#{clip_id})"/>')
    elif pattern == "vertical_stripes":
        stripes = fills * 2 if len(fills) == 2 else fills
        w = (x1 - x0) / len(stripes)
        for i, f in enumerate(stripes):
            out.append(f'<rect x="{x0 + i * w:.3f}" y="{y0}" width="{w + 0.05:.3f}" height="{y1 - y0}" '
                       f'fill="{f}" clip-path="url(#{clip_id})"/>')
    else:
        out.append(f'<path d="{d}" fill="{fills[0]}"/>')
    out.append(f'<path d="{d}" fill="none" stroke="{P["edge"]}" stroke-width="1" stroke-linejoin="round"/>')
    return "".join(out)


def position_circle(P, r=1.8):
    return (f'<circle r="{r}" fill="{P["pos_fill"]}" stroke="{P["pos_stroke"]}" '
            f'stroke-width="0.9"/>')


def buoy(shape, scheme, P, lean=LEAN, uid=""):
    d, width, height = buoy_body(shape)
    body = filled(d, scheme, P, (-width / 2, -height, width / 2, 0), f"b{uid}")
    return f'<g transform="rotate({lean})">{body}</g>{position_circle(P)}'


def day(shape, scheme, P, uid=""):
    return filled(day_body(shape), scheme, P, (-5, -5, 5, 5), f"d{uid}")


# --- line symbols drawn twice: a halo, then the ink ----------------------------

def stroked(paths, colour, P, width=1.2, dots=(), fill_paths=()):
    """Line art with a halo underneath. paths: SVG path data stroked in colour;
    dots: (x, y, r) filled; fill_paths: path data filled in colour."""
    out = []
    for c, extra in ((P["halo"], 2), (colour, 0)):
        for d in fill_paths:
            out.append(f'<path d="{d}" fill="{c}" stroke="{c}" stroke-width="{extra or 0.01}" '
                       f'stroke-linejoin="round"/>')
        for d in paths:
            out.append(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{width + extra}" '
                       f'stroke-linecap="round" stroke-linejoin="round"/>')
        for x, y, r in dots:
            out.append(f'<circle cx="{x}" cy="{y}" r="{r + extra / 2}" fill="{c}"/>')
    return "".join(out)


def beacon(shape, P):
    if shape == "tower":
        parts = ["M-2.6,-1.6 L-1.3,-12 L1.3,-12 L2.6,-1.6"]
    else:  # lattice
        parts = ["M-3,-1.6 L-1.3,-12 L1.3,-12 L3,-1.6", "M-2.6,-4.6 L1.9,-8.6 M2.6,-4.6 L-1.9,-8.6",
                 "M-1.9,-8.6 L1.9,-8.6 M-2.6,-4.6 L2.6,-4.6"]
    return stroked(parts, P["ink"], P, width=1) + position_circle(P)


def topmark(shape, P):
    """Solid figures in ink, drawn upright with their base on the origin."""
    cone_up = lambda y: f"M-3,{y} L0,{y - 4} L3,{y} Z"
    cone_down = lambda y: f"M-3,{y - 4} L3,{y - 4} L0,{y} Z"
    sphere = lambda y: f"M-2.2,{y - 2.2} a2.2,2.2 0 1 0 4.4,0 a2.2,2.2 0 1 0 -4.4,0 Z"
    fills = {
        "cone_point_up": [cone_up(0)],
        "cone_point_down": [cone_down(0)],
        "two_cones_up": [cone_up(-5), cone_up(0)],
        "two_cones_down": [cone_down(-5), cone_down(0)],
        "two_cones_point_to_point": [cone_down(-5), cone_up(0)],
        "two_cones_base_to_base": [cone_up(-5), cone_down(0)],
        "sphere": [sphere(0)],
        "two_spheres": [sphere(-5), sphere(0)],
        "cylinder": ["M-2.4,0 L-2.4,-5 L2.4,-5 L2.4,0 Z"],
        "square": ["M-2.6,0 L-2.6,-5.2 L2.6,-5.2 L2.6,0 Z"],
        "rhombus": ["M0,0 L2.8,-3.2 L0,-6.4 L-2.8,-3.2 Z"],
        "triangle_point_up": [cone_up(0)],
        "triangle_point_down": [cone_down(0)],
        "flag": ["M-1.5,-3 L-1.5,-7 L2.8,-5.8 Z"],
    }
    strokes = {
        "x_shape": ["M-2.6,-5.2 L2.6,0 M2.6,-5.2 L-2.6,0"],
        "upright_cross": ["M0,-6 L0,0 M-2.8,-3.6 L2.8,-3.6"],
        "flag": ["M-1.5,0 L-1.5,-7"],
    }
    return stroked(strokes.get(shape, []), P["ink"], P, width=1.1, fill_paths=fills.get(shape, []))


# --- lights, hazards, regulated areas, routes, landmarks ---------------------

def flare(colour, P):
    """Light flare: a teardrop from the position towards the north-east,
    long enough to clear the buoy it is drawn under."""
    d = "M0,0 C0.7,-4 2.5,-10 2.5,-13.2 A2.5,2.5 0 0 0 -2.5,-13.2 C-2.5,-10 -0.7,-4 0,0 Z"
    return (f'<g transform="rotate(45)"><path d="{d}" fill="{colour}" stroke="{P["edge"]}" '
            f'stroke-width="0.6" stroke-opacity="0.7"/></g>')


DOTTED_CIRCLE = [(6.6 * math.cos(a * math.pi / 7), 6.6 * math.sin(a * math.pi / 7), 0.55)
                 for a in range(14)]
WRECK = ["M-5.5,0 L5.5,0", "M-2.6,-2.2 L-2.6,2.2 M0,-2.6 L0,2.6 M2.6,-2.2 L2.6,2.2"]


def hazard(kind, P):
    ink, wreck = P["ink"], P["wreck"]
    if kind == "rock":  # underwater, depth unknown
        return stroked(["M-3.6,0 L3.6,0 M0,-3.6 L0,3.6"], ink, P, width=1.3)
    if kind == "rock-awash":
        return stroked(["M-3.6,0 L3.6,0 M0,-3.6 L0,3.6"], ink, P, width=1.3,
                       dots=[(2.4, 2.4, 0.8), (-2.4, 2.4, 0.8), (2.4, -2.4, 0.8), (-2.4, -2.4, 0.8)])
    if kind == "rock-covers":
        arms = " ".join(f"M{-3.8 * math.cos(a):.2f},{-3.8 * math.sin(a):.2f} "
                        f"L{3.8 * math.cos(a):.2f},{3.8 * math.sin(a):.2f}"
                        for a in (math.pi / 2, math.pi / 6, -math.pi / 6))
        return stroked([arms], ink, P, width=1.2)
    if kind == "wreck-dangerous":
        return (stroked([], wreck, P, dots=DOTTED_CIRCLE) +
                f'<g transform="scale(0.8)">{stroked(WRECK, wreck, P, width=1.4)}</g>')
    if kind == "wreck":
        return stroked(WRECK, wreck, P, width=1.2)
    if kind == "wreck-hull":
        return stroked([], wreck, P, fill_paths=["M-6,-0.5 L6,-0.5 L4,2.6 L-4.5,2.6 Z",
                                                  "M-1,-0.5 L-1,-2.6 L2.4,-2.6 L2.4,-0.5 Z"])
    if kind == "obstruction":
        return stroked([], ink, P, dots=DOTTED_CIRCLE)
    if kind == "foul":
        return stroked(["M-1.6,-4 L-1.6,4 M1.6,-4 L1.6,4 M-4,-1.6 L4,-1.6 M-4,1.6 L4,1.6"], ink, P,
                       width=1)
    raise ValueError(kind)


ANCHOR = ["M0,-3.4 L0,4.6", "M-2.8,-2.4 L2.8,-2.4", "M-4.2,1.4 Q-3.4,4.8 0,4.8 Q3.4,4.8 4.2,1.4",
          "M-4.9,2.4 L-4.2,1.4 L-3.1,1.8 M4.9,2.4 L4.2,1.4 L3.1,1.8"]
ANCHOR_RING = "M-1.2,-4.6 a1.2,1.2 0 1 0 2.4,0 a1.2,1.2 0 1 0 -2.4,0"


def regulated(kind, P):
    m = P["magenta"]
    if kind == "anchor":
        return stroked([*ANCHOR, ANCHOR_RING], m, P, width=1.2)
    if kind == "no-anchoring":
        return stroked([*ANCHOR, ANCHOR_RING, "M-5.5,5.5 L5.5,-5.5"], m, P, width=1.2)
    if kind == "anchor-berth":
        circle = "M-7.5,0 a7.5,7.5 0 1 0 15,0 a7.5,7.5 0 1 0 -15,0"
        return (stroked([circle], m, P, width=1) +
                f'<g transform="scale(0.8)">{stroked([*ANCHOR, ANCHOR_RING], m, P, width=1.3)}</g>')
    if kind == "caution":
        return stroked(["M0,-6.5 L6.6,5 L-6.6,5 Z", "M0,-2.4 L0,1.2"], m, P, width=1.2,
                       dots=[(0, 3.1, 0.8)])
    raise ValueError(kind)


def arrow(kind, P):
    """Pointing north, centred on the position, so icon-rotate is the bearing."""
    if kind == "lane":
        d = "M0,-12 L4.8,-4.5 L1.9,-4.5 L1.9,12 L-1.9,12 L-1.9,-4.5 L-4.8,-4.5 Z"
        return (stroked([d], P["magenta"], P, width=1) +
                f'<path d="{d}" fill="{P["magenta"]}" fill-opacity="0.18"/>')
    head = "M-3,-6 L0,-10.5 L3,-6"
    w = P["water"]
    if kind == "flood":
        return stroked(["M0,-10 L0,10", head, "M0,4 L-2.6,7 M0,7 L-2.6,10"], w, P, width=1.1)
    if kind == "ebb":
        return stroked(["M0,-10 L0,10", head], w, P, width=1.1)
    if kind == "current":
        return stroked(["M0,-10 C2,-6 -2,-3 0,0 C2,3 -2,6 0,10", head], w, P, width=1.1)
    if kind == "turbulence":
        wave = lambda y: f"M-4.5,{y} q1.1,-1.6 2.25,0 t2.25,0 t2.25,0 t2.25,0"
        return stroked([wave(-3), wave(0), wave(3)], w, P, width=1)
    raise ValueError(kind)


def landmark(kind, P):
    ink = P["ink"]
    art = {
        "generic": ([], [(0, 0, 0.9)]),
        "tower": (["M-2.4,-2 L-1.2,-12 L1.2,-12 L2.4,-2 M-1.6,-8.5 L1.6,-8.5"], []),
        "windmotor": (["M0,-2 L0,-9.5", "M0,-9.5 L0,-14 M0,-9.5 L3.9,-7.2 M0,-9.5 L-3.9,-7.2"],
                      [(0, -9.5, 0.9)]),
        "chimney": (["M-1.5,-2 L-1.5,-10 L1.5,-10 L1.5,-2", "M0.4,-11.5 q1.8,-1.8 4.2,-1"], []),
        "mast": (["M0,-2 L0,-14", "M-2.4,-2 L0,-9 L2.4,-2"], []),
        "church": (["M0,-2 L0,-12 M-2.8,-8.5 L2.8,-8.5"], []),
        "flagstaff": (["M0,-2 L0,-13"], []),
        "dome": (["M-3.4,-2.6 A3.4,3.4 0 0 1 3.4,-2.6 Z M0,-6 L0,-8"], []),
    }
    paths, dots = art[kind]
    fills = ["M0,-13 L3.8,-11.6 L0,-10.2 Z"] if kind == "flagstaff" else []
    ring = "M-1.9,0 a1.9,1.9 0 1 0 3.8,0 a1.9,1.9 0 1 0 -3.8,0"
    return stroked([*paths, ring], ink, P, width=1, dots=dots, fill_paths=fills)


def peak(P):
    return stroked([], P["peak"], P, fill_paths=["M0,-3.4 L4,3.4 L-4,3.4 Z"])


# --- park and trail features (OSM poi layer) ---------------------------------
# A white glyph on a disc in its category's colour (badges, Martin's choice
# over plain glyphs: they read on park fills and hill shading). Glyphs are
# drawn on a 24-unit grid.

POI_COLOURS = {
    "light": {"recreation": "#3f8a3a", "water": "#2f7fc4", "facility": "#5f6b78", "sight": "#a0522d"},
    "dark": {"recreation": "#5fb85a", "water": "#5aa6e8", "facility": "#8d98a5", "sight": "#d08a5f"},
}


def _star(cx, cy, r, inner):
    pts = [f"{cx + (r if i % 2 == 0 else r * inner) * math.cos(-math.pi / 2 + i * math.pi / 5):.2f},"
           f"{cy + (r if i % 2 == 0 else r * inner) * math.sin(-math.pi / 2 + i * math.pi / 5):.2f}"
           for i in range(10)]
    return f'<polygon points="{" ".join(pts)}"/>'


POIS = {  # name: (category, glyph)
    "campsite": ("recreation", '<path fill-rule="evenodd" d="M12 3.5 L21 19.5 H3 Z M12 11 L8.8 19.5 H15.2 Z"/>'),
    "picnic_site": ("recreation", '<rect x="4" y="7" width="16" height="2.6" rx="0.6"/>'
                    '<rect x="2.5" y="13" width="19" height="2.2" rx="0.6"/>'
                    '<path d="M8.6 9.4 L6 20 M15.4 9.4 L18 20" stroke-width="2.4" stroke-linecap="round" fill="none"/>'),
    "shelter": ("recreation", '<path d="M2.5 11.5 L12 4 L21.5 11.5" stroke-width="2.6" fill="none" '
                'stroke-linecap="round" stroke-linejoin="round"/>'
                '<rect x="5.6" y="10" width="2.4" height="10"/><rect x="16" y="10" width="2.4" height="10"/>'),
    "toilets": ("water", '<circle cx="7.5" cy="5" r="2.1"/><rect x="5.2" y="8" width="4.6" height="7" rx="1"/>'
                '<rect x="5.9" y="14" width="1.5" height="6"/><rect x="7.6" y="14" width="1.5" height="6"/>'
                '<circle cx="16.5" cy="5" r="2.1"/><path d="M16.5 7.8 L20.3 15.5 H12.7 Z"/>'
                '<rect x="14.9" y="15" width="1.4" height="5"/><rect x="16.7" y="15" width="1.4" height="5"/>'),
    "drinking_water": ("water", '<path d="M12 2.8 C9.5 7 6 10.8 6 14.6 A6 6 0 0 0 18 14.6 C18 10.8 14.5 7 12 2.8 Z"/>'),
    "parking": ("facility", '<path d="M8.5 20 V4.5 H13.6 A4.4 4.4 0 0 1 13.6 13.3 H8.5" stroke-width="3.2" '
                'fill="none" stroke-linejoin="round"/>'),
    "gate": ("facility", '<rect x="3" y="5" width="2.6" height="15"/><rect x="18.4" y="5" width="2.6" height="15"/>'
             '<path d="M5.6 8.5 H18.4 M5.6 15 H18.4 M5.6 15 L18.4 8.5" stroke-width="2" fill="none"/>'),
    "telephone": ("facility", '<path d="M6.6 10.8 c1.4 2.8 3.8 5.1 6.6 6.6 l2.2-2.2 c.3-.3.7-.4 1-.2 1.1.4 2.3.6 '
                  '3.6.6 .6 0 1 .4 1 1 V20 c0 .6-.4 1-1 1 C10.6 21 3 13.4 3 4 c0-.6.4-1 1-1 h3.5 c.6 0 1 .4 1 1 '
                  '0 1.2.2 2.4.6 3.6 .1.3 0 .7-.2 1 Z"/>'),
    "viewpoint": ("sight", '<circle cx="7.5" cy="15" r="4.2" stroke-width="2.4" fill="none"/>'
                  '<circle cx="16.5" cy="15" r="4.2" stroke-width="2.4" fill="none"/>'
                  '<rect x="4.6" y="5" width="4.6" height="7" rx="1"/><rect x="14.8" y="5" width="4.6" height="7" rx="1"/>'
                  '<rect x="9" y="8" width="6" height="3"/>'),
    "information": ("sight", '<circle cx="12" cy="5.2" r="2.2"/>'
                    '<path d="M9 9.5 H13.6 V18 H15.5 V20.5 H8.5 V18 H10.4 V12 H9 Z"/>'),
    "guidepost": ("sight", '<rect x="10.8" y="4" width="2.4" height="17"/><path d="M4 5.5 H16.5 L20 8.6 L16.5 11.7 H4 Z"/>'),
    "attraction": ("sight", _star(12, 12.5, 9, 0.45)),
}


POI_GLYPH = 9.5  # logical px, the larger side of every glyph in its 18 px badge


def _poi_fit(glyph, _cache={}):
    """The scale that gives [glyph] POI_GLYPH px on its larger side, and its
    optical centre in grid units: two thirds of the way from its box centre
    to its centre of mass, so a tent's heavy base doesn't sit low in the
    disc (all the way looks high; Martin found the box centre low)."""
    if glyph in _cache:
        return _cache[glyph]
    import io

    from PIL import Image
    px = 480
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{px}" height="{px}" viewBox="0 0 24 24">'
           f'<g fill="#000" stroke="#000">{glyph}</g></svg>')
    png = subprocess.run(["rsvg-convert"], input=svg.encode(), capture_output=True, check=True).stdout
    alpha = Image.open(io.BytesIO(png)).getchannel("A")
    x0, y0, x1, y1 = alpha.getbbox()
    w, data = alpha.size[0], alpha.getdata()
    total = sum(data)
    mx = sum(v * (i % w) for i, v in enumerate(data) if v) / total
    my = sum(v * (i // w) for i, v in enumerate(data) if v) / total
    unit = 24 / px
    bx, by = (x0 + x1) / 2, (y0 + y1) / 2
    centre = ((bx + (mx - bx) * 2 / 3) * unit, (by + (my - by) * 2 / 3) * unit)
    _cache[glyph] = (POI_GLYPH / (max(x1 - x0, y1 - y0) * unit), centre)
    return _cache[glyph]


def poi(kind, P):
    category, glyph = POIS[kind]
    scale, (cx, cy) = _poi_fit(glyph)
    return (f'<circle r="8.4" fill="{P["poi"][category]}" stroke="{P["poi_ring"]}" stroke-width="1.1"/>'
            f'<g transform="scale({scale:.4f}) translate({-cx:.3f},{-cy:.3f})" fill="#ffffff" '
            f'stroke="#ffffff">{glyph}</g>')


# --- road shields: the style prints the route number on them -----------------
# Drawn in their sign colours on both palettes. The renderer can't stretch an
# icon to its text, so each comes in two widths: up to two digits, and three.

SHIELDS = {"interstate": (18, 23, 18), "us": (18, 23, 18), "state": (18, 23, 14),
           "autobahn": (18, 23, 14), "bundesstrasse": (18, 23, 14)}  # w2, w3, h

# The US route marker's white shield (MUTCD M1-4, public domain), as drawn in
# Wikimedia Commons' US_66.svg (two digits, 580 square) and US_101.svg (three
# digits, 730 by 580), both from (10, 10).
# The Interstate shield (MUTCD M1-1) as drawn in Wikimedia Commons' I-5.svg
# (two digits, 600 square) and I-405.svg (three digits, 750 by 600): its
# white outline, blue body and red band, without the word INTERSTATE, which
# can't be read this small.
INTERSTATE_SHIELD = {
    2: (600,
        ("M80.75 0c34.68 10.58 71.48 16.28 109.62 16.28 38.14 0 74.95-5.69 109.62-16.28C334.68 10.58 "
         "371.48 16.28 409.62 16.28c38.14 0 74.95-5.69 109.62-16.28C569.81 63.91 600 144.68 600 232.5c0 "
         "181.42-128.83 332.75-300 367.5C128.83 565.25 0 413.92 0 232.5 0 144.68 30.19 63.91 80.75 0z"),
        ("M12.98 231.22c0-32.31 4.2-63.63 12.08-93.45h549.88c7.88 29.82 12.08 61.14 12.08 93.45 0 "
         "174.89-123.04 320.94-287.02 355.8-163.98-34.86-287.02-180.91-287.02-355.8z"),
        ("M27.95 125.29c12.41-40.29 31.43-77.61 55.77-110.66 33.52 9.38 68.82 14.39 105.28 14.39 38.54 0 "
         "75.79-5.6 111-16.04 35.21 10.44 72.46 16.04 111 16.04 36.46 0 71.76-5.01 105.28-14.39 24.34 "
         "33.05 43.36 70.38 55.77 110.66H27.95z"),
    ),
    3: (750,
        ("M 38.92,0 C 92.24,15.53 148.62,23.85 206.96,23.85 C 265.29,23.85 321.68,15.53 375,0 C "
         "428.32,15.53 484.71,23.85 543.04,23.85 C 601.38,23.85 657.76,15.53 711.08,0 C 736.06,54.12 "
         "750,114.39 750,177.91 C 750,395.72 586.16,575.25 375,600 C 163.84,575.25 0,395.72 0,177.91 C "
         "0,114.39 13.94,54.12 38.92,0 z"),
        ("M 15,177.91 C 15,165.13 15.58,152.48 16.73,140 L 733.27,140 C 734.42,152.48 735,165.13 "
         "735,177.91 C 735,387.42 577.86,560.23 375,584.89 C 172.14,560.23 15,387.42 15,177.91 z"),
        ("M 47.38,17.94 C 98.27,31.58 151.77,38.85 206.96,38.85 C 265.22,38.85 321.59,30.75 375,15.61 C "
         "428.41,30.75 484.78,38.85 543.04,38.85 C 598.23,38.85 651.73,31.58 702.62,17.94 C 716.88,51.57 "
         "726.79,87.49 731.62,125 L 18.38,125 C 23.21,87.49 33.12,51.57 47.38,17.94 z"),
    ),
}
US_SHIELD = {
    2: (580, "m 300,10 c 23.56,20.08 54.12,32.19 87.5,32.19 33.38,0 63.94,-12.12 87.5,-32.19 l 115,115 "
             "c -21.16,30.08 -33.59,66.75 -33.59,106.33 0,28.46 6.43,55.42 17.91,79.51 "
             "C 584.24,331.66 590,355.39 590,380 590,468.37 518.37,540 430,540 H 404.89 "
             "C 362.54,540 324.75,559.5 300,590 275.25,559.5 237.46,540 195.11,540 H 170 "
             "C 81.63,540 10,468.37 10,380 c 0,-24.61 5.76,-48.34 15.68,-69.16 "
             "11.48,-24.09 17.91,-51.05 17.91,-79.51 C 43.59,191.75 31.16,155.08 10,125 L 125,10 "
             "c 23.56,20.08 54.12,32.19 87.5,32.19 33.38,0 63.94,-12.12 87.5,-32.19 z"),
    3: (730, "M 375,10 C 338.67,32.47 295.85,45.43 250,45.43 204.15,45.43 161.33,32.46 125,10 L 10,125 "
             "c 21.16,30.08 33.59,66.75 33.59,106.33 0,28.56 -6.47,55.61 -18.03,79.76 "
             "C 15.58,331.96 10,355.33 10,380 10,468.37 81.63,540 170,540 H 270.12 "
             "C 312.46,540 350.25,559.49 375,590 399.75,559.49 437.54,540 479.88,540 H 580 "
             "c 88.37,0 160,-71.63 160,-160 0,-24.67 -5.58,-48.04 -15.56,-68.91 "
             "-11.56,-24.15 -18.03,-51.2 -18.03,-79.76 0,-39.58 12.42,-76.25 33.59,-106.33 L 625,10 "
             "c -36.33,22.46 -79.15,35.43 -125,35.43 -45.85,0 -88.67,-12.96 -125,-35.43 z"),
}


def shield(kind, w, h, P):
    white, edge = P["shield_white"], P["shield_edge"]
    if kind == "interstate":
        width, outline, blue, red = INTERSTATE_SHIELD[2 if w == SHIELDS["interstate"][0] else 3]
        scale = (h - 0.6) / 600
        x = (w - width * scale) / 2
        return (f'<g transform="translate({x:.3f},0.3) scale({scale:.5f})">'
                f'<path d="{outline}" fill="{white}" stroke="{edge}" stroke-width="{0.6 / scale:.2f}"/>'
                f'<path d="{blue}" fill="#003f87"/><path d="{red}" fill="#af1e2d"/></g>')
    if kind == "us":
        width, body = US_SHIELD[2 if w == SHIELDS["us"][0] else 3]
        scale = (h - 1) / 580
        x = (w - width * scale) / 2
        return (f'<g transform="translate({x:.3f},0.5) scale({scale:.5f}) translate(-10,-10)">'
                f'<path d="{body}" fill="{white}" stroke="{edge}" stroke-width="{1 / scale:.2f}"/></g>')
    if kind == "autobahn":
        # Germany's Zeichen 405: a blue stretched hexagon on a white sign.
        a, peak, side = 1.2, 1.0, 2.6
        return (f'<rect x="0.3" y="0.3" width="{w - 0.6}" height="{h - 0.6}" rx="1.6" '
                f'fill="{white}" stroke="{edge}" stroke-width="0.6"/>'
                f'<path d="M{a},{side} L{w / 2},{peak} L{w - a},{side} L{w - a},{h - side} '
                f'L{w / 2},{h - peak} L{a},{h - side} Z" fill="#154889"/>')
    if kind == "bundesstrasse":
        # Germany's Zeichen 401: yellow, with a black border set in from the edge.
        return (f'<rect width="{w}" height="{h}" rx="1.6" fill="{P["shield_yellow"]}"/>'
                f'<rect x="1" y="1" width="{w - 2}" height="{h - 2}" rx="1" fill="none" '
                f'stroke="#111111" stroke-width="0.8"/>')
    r = (h - 1.2) / 2
    return (f'<rect x="0.6" y="0.6" width="{w - 1.2}" height="{h - 1.2}" rx="{r}" '
            f'fill="{white}" stroke="{edge}" stroke-width="1"/>')


# --- line patterns: stamped along a line, one sprite per repeat --------------
# MapLibre line-pattern scales the sprite's height to the line width, so the
# style sets line-width to the pattern's height.

PATTERNS = {"restricted": (16, 8), "cable": (12, 6)}


def pattern(kind, P):
    m = P["magenta"]
    if kind == "restricted":
        # A dash with a T-tick: the stem points to the line's right, which is
        # the inside of a polygon ring (MVT rings run clockwise on screen).
        return (f'<path d="M1,4 L11,4 M6,4 L6,7.5" stroke="{m}" stroke-width="1.2" '
                f'stroke-linecap="round" fill="none"/>')
    if kind == "cable":
        return (f'<path d="M0,3 q1.5,-2.4 3,0 t3,0 t3,0 t3,0" stroke="{m}" stroke-width="1" '
                f'fill="none"/>')
    raise ValueError(kind)


# --- the sheet ---------------------------------------------------------------

def symbols(P):
    """(name, family or None, width, height, svg drawn around the position)."""
    out = []

    def add(name, family, svg, size=None):
        w, h = size or FAMILIES[family][:2]
        out.append((name, family, w, h, svg))

    for shape in BUOY_SHAPES:
        for scheme in SCHEMES:
            add(f"buoy-{shape}-{scheme}", "buoy", buoy(shape, scheme, P, uid=f"{shape}{scheme}"))
    for shape in DAY_SHAPES:
        for scheme in SCHEMES:
            add(f"day-{shape}-{scheme}", "day", day(shape, scheme, P, uid=f"{shape}{scheme}"))
    for shape in ("tower", "lattice"):
        add(f"beacon-{shape}", "beacon", beacon(shape, P))
    for shape in TOPMARKS:
        add(f"top-{shape}", "top", topmark(shape, P))
    # Magenta whatever the light's colour, as on paper charts: it stands out
    # from the buoy it is on, and the label gives the colour (Martin).
    add("light", "light", flare(P["magenta"], P))
    for kind in ("rock", "rock-awash", "rock-covers", "wreck-dangerous", "wreck", "wreck-hull",
                 "obstruction", "foul"):
        add(f"hazard-{kind}", "hazard", hazard(kind, P))
    for kind in ("anchor", "no-anchoring", "anchor-berth", "caution"):
        add(kind, "anchor", regulated(kind, P))
    for kind in ("lane", "flood", "ebb", "current", "turbulence"):
        add(f"arrow-{kind}", "arrow", arrow(kind, P))
    for kind in LANDMARKS:
        add(f"landmark-{kind}", "landmark", landmark(kind, P))
    add("peak", "peak", peak(P))
    for kind in POIS:
        add(f"poi-{kind}", "poi", poi(kind, P))
    for kind, (w2, w3, h) in SHIELDS.items():
        add(f"shield-{kind}-2", None, shield(kind, w2, h, P), (w2, h))
        add(f"shield-{kind}-3", None, shield(kind, w3, h, P), (w3, h))
    for kind, size in PATTERNS.items():
        add(f"pattern-{kind}", None, pattern(kind, P), size)
    return out


def pack(items):
    """Shelf packing, tallest first: {name: (x, y)} in logical px, and the sheet size."""
    order = sorted(items, key=lambda s: (-s[3], -s[2], s[0]))
    pos, x, y, row = {}, GUTTER, GUTTER, 0
    for name, _, w, h, _ in order:
        if x + w + GUTTER > SHEET_WIDTH:
            x, y, row = GUTTER, y + row + GUTTER, 0
        pos[name] = (x, y)
        x += w + GUTTER
        row = max(row, h)
    return pos, SHEET_WIDTH, y + row + GUTTER


def sheet_svg(items, pos, width, height):
    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width * RATIO}" '
             f'height="{height * RATIO}" viewBox="0 0 {width} {height}">']
    for name, family, w, h, svg in items:
        x, y = pos[name]
        px, py = (FAMILIES[family][2:] if family else (0, 0))
        # A nested <svg> clips each symbol to its own box.
        parts.append(f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="0 0 {w} {h}" '
                     f'overflow="hidden"><g transform="translate({px},{py})">{svg}</g></svg>')
    parts.append("</svg>")
    return "".join(parts)


def build(name, out_dir):
    P = palette(name)
    items = symbols(P)
    pos, width, height = pack(items)
    png = os.path.join(out_dir, f"{name}@2x.png")
    subprocess.run(["rsvg-convert", "-o", png], input=sheet_svg(items, pos, width, height).encode(),
                   check=True)
    index = {n: {"x": pos[n][0] * RATIO, "y": pos[n][1] * RATIO, "width": w * RATIO,
                 "height": h * RATIO, "pixelRatio": RATIO}
             for n, _, w, h, _ in sorted(items)}
    with open(os.path.join(out_dir, f"{name}@2x.json"), "w") as f:
        json.dump(index, f, indent=1, sort_keys=True)
        f.write("\n")
    print(name, len(items), "symbols,", f"{width * RATIO}x{height * RATIO} px")


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "assets/sprites"
    for p in ("light", "dark"):
        build(p, out)
