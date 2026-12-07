# /// script
# requires-python = ">=3.12"
# dependencies = ["pyshp"]
# ///
"""Shrinks Natural Earth's states and provinces into the file WorldPlaces
reads (lib/src/packs/world_places.dart): which state and country a point is
in. It is bundled beside the base map, which is made from the same Natural
Earth data.

    uv run tool/make_world_places.py <folder>

<folder> holds ne_10m_admin_1_states_provinces.shp and its .dbf, unzipped from
https://naciscdn.org/naturalearth/10m/cultural/ne_10m_admin_1_states_provinces.zip
(Natural Earth, public domain).

Writes assets/world/states.bin. Every outline is thinned to 0.004 of a
degree (Douglas-Peucker) and moved onto a grid of 1/200 of a degree, so a
border is right to about 700 m. Each outline is thinned on its own, so two
neighbours can leave a sliver between them or overlap by as much.
Little-endian:

    "TXPL", version 1 (1 byte), grid cells in a degree (2 bytes)
    countries (2 bytes), each: its code and its name
    places (2 bytes), each: its country (2 bytes), its name, the box around it
        (west, south, east, north: 4 bytes each, in cells), the bytes its
        rings take (4 bytes)
    every place's rings, in the same order

A code or a name is a length byte and UTF-8. A place's rings: how many, then
each as its number of points, its first point (east, north in cells) and a
step to each next one, all as varints, zigzag where they can be negative. A
ring closes itself. A point is in a place when it is inside an odd number of
its rings, so a hole needs no mark.
"""

import struct
import sys
from pathlib import Path

import shapefile

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "world" / "states.bin"
GRID = 200
THIN = 0.004

# The codes people say, where they aren't the ISO two letters.
SAID = {"US": "USA", "GB": "UK"}


def thin(ring, eps):
    """The points of a closed ring that keep it within [eps] degrees."""
    n = len(ring)
    if n > 1 and ring[0] == ring[-1]:
        ring, n = ring[:-1], n - 1
    if n < 4:
        return ring
    # Cut the ring at its first point and the one furthest from it.
    far = max(range(n), key=lambda i: (ring[i][0] - ring[0][0]) ** 2 + (ring[i][1] - ring[0][1]) ** 2)
    path = ring + [ring[0]]
    keep = [False] * (n + 1)
    keep[0] = keep[far] = keep[n] = True
    spans = [(0, far), (far, n)]
    while spans:
        a, b = spans.pop()
        ax, ay = path[a]
        dx, dy = path[b][0] - ax, path[b][1] - ay
        l2 = dx * dx + dy * dy
        worst, at = -1.0, -1
        for i in range(a + 1, b):
            px, py = path[i][0] - ax, path[i][1] - ay
            t = 0.0 if l2 == 0 else max(0.0, min(1.0, (px * dx + py * dy) / l2))
            d = (px - t * dx) ** 2 + (py - t * dy) ** 2
            if d > worst:
                worst, at = d, i
        if at >= 0 and worst > eps * eps:
            keep[at] = True
            spans += [(a, at), (at, b)]
    return [path[i] for i in range(n) if keep[i]]


def tidy(ring):
    """A ring on the grid without repeats, spikes or points along a straight."""
    out = []
    for p in ring:
        if not out or out[-1] != p:
            out.append(p)
    if len(out) > 1 and out[0] == out[-1]:
        out.pop()
    changed = True
    while changed and len(out) >= 3:
        changed = False
        kept = []
        n = len(out)
        for i in range(n):
            a, b, c = (kept[-1] if kept else out[i - 1]), out[i], out[(i + 1) % n]
            if a == c or (b[0] - a[0]) * (c[1] - b[1]) == (b[1] - a[1]) * (c[0] - b[0]):
                changed = True
                continue
            kept.append(b)
        out = []
        for p in kept:
            if not out or out[-1] != p:
                out.append(p)
        if len(out) > 1 and out[0] == out[-1]:
            out.pop()
    return out if len(out) >= 3 else None


def varint(n):
    out = bytearray()
    while True:
        b = n & 0x7F
        n >>= 7
        if n:
            out.append(b | 0x80)
        else:
            out.append(b)
            return bytes(out)


def zigzag(n):
    return varint(2 * n if n >= 0 else -2 * n - 1)


def text(s):
    b = s.encode("utf-8")
    while len(b) > 255:
        s = s[:-1]
        b = s.encode("utf-8")
    return bytes([len(b)]) + b


def main(folder):
    reader = shapefile.Reader(str(Path(folder) / "ne_10m_admin_1_states_provinces"), encoding="utf-8")
    fields = [f[0] for f in reader.fields[1:]]
    countries, country_of = [], {}
    places, points = [], 0
    for sr in reader.iterShapeRecords():
        rec = dict(zip(fields, sr.record))
        country = rec["admin"].strip()
        iso = rec["iso_a2"].strip()
        code = SAID.get(iso, iso) if len(iso) == 2 and iso.isalpha() else ""
        if country not in country_of:
            country_of[country] = len(countries)
            countries.append((code, country))
        name = (rec["name_en"] or rec["name"] or country).strip().rstrip("-")
        parts = list(sr.shape.parts) + [len(sr.shape.points)]
        rings = []
        for a, b in zip(parts, parts[1:]):
            ring = tidy([(round(x * GRID), round(y * GRID)) for x, y in thin(list(sr.shape.points[a:b]), THIN)])
            if ring:
                rings.append(ring)
        if not rings:
            continue
        data = bytearray(varint(len(rings)))
        for ring in rings:
            data += varint(len(ring)) + zigzag(ring[0][0]) + zigzag(ring[0][1])
            for p, q in zip(ring, ring[1:]):
                data += zigzag(q[0] - p[0]) + zigzag(q[1] - p[1])
            points += len(ring)
        xs = [p[0] for r in rings for p in r]
        ys = [p[1] for r in rings for p in r]
        places.append((country_of[country], name, (min(xs), min(ys), max(xs), max(ys)), bytes(data)))

    out = bytearray(b"TXPL" + bytes([1]) + struct.pack("<H", GRID))
    out += struct.pack("<H", len(countries))
    for code, name in countries:
        out += text(code) + text(name)
    out += struct.pack("<H", len(places))
    for country, name, box, data in places:
        out += struct.pack("<H", country) + text(name) + struct.pack("<4iI", *box, len(data))
    for *_, data in places:
        out += data
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_bytes(out)
    print(f"{OUT.relative_to(ROOT)}: {len(places)} places in {len(countries)} countries, {points:,} points, {len(out):,} bytes")


main(sys.argv[1])
