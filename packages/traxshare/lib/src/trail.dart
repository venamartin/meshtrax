import 'dart:math';
import 'dart:typed_data';

/// A point on a trail, in degrees.
typedef TrailPoint = ({double lat, double lon});

const _metresPerDegree = 111320.0;

/// A report's position as the wire carries it: latitude and longitude in
/// 2^24ths of their range, steps of 1.2 m north and 2.4 m east at the
/// equator. A trail is measured from it, so both ends start from the same
/// point.
TrailPoint wirePosition(double lat, double lon) =>
    positionOf(lat24(lat), lon24(lon));

const _steps = 1 << 24;

int lat24(double lat) =>
    min(((lat.clamp(-90.0, 90.0) + 90) * _steps / 180).round(), _steps - 1);

int lon24(double lon) => ((lon + 180) * _steps / 360).round() % _steps;

TrailPoint positionOf(int lat24, int lon24) =>
    (lat: lat24 * 180 / _steps - 90, lon: lon24 * 360 / _steps - 180);

/// The bits of [points], MSB first: for each point in turn, its step east
/// then north from the point before it (the first from [anchor], or from
/// [from], a point already on [anchor]'s grid, when the trail carries on
/// from one), in units of [gridM] metres, zigzag then exp-Golomb order 3.
/// Zero bits pad the last byte.
Uint8List encodeTrail(
  TrailPoint anchor,
  int gridM,
  List<TrailPoint> points, {
  TrailPoint? from,
}) {
  final w = _BitWriter();
  final frame = _Frame(anchor, gridM);
  var (px, py) = from == null ? (0, 0) : frame.units(from);
  for (final p in points) {
    final (x, y) = frame.units(p);
    w.expGolomb(_zigzag(x - px), 3);
    w.expGolomb(_zigzag(y - py), 3);
    px = x;
    py = y;
  }
  return w.finish();
}

/// [count] points read from [data] at [offset], and the bytes they took;
/// null when the bits run out or make no sense. [from] as [encodeTrail]
/// took it.
({List<TrailPoint> points, int bytes})? decodeTrail(
  TrailPoint anchor,
  int gridM,
  int count,
  Uint8List data,
  int offset, {
  TrailPoint? from,
}) {
  if (gridM <= 0 || offset > data.length) return null;
  final r = _BitReader(data, offset);
  final frame = _Frame(anchor, gridM);
  final points = <TrailPoint>[];
  var (x, y) = from == null ? (0, 0) : frame.units(from);
  for (var i = 0; i < count; i++) {
    final dx = r.expGolomb(3);
    final dy = dx == null ? null : r.expGolomb(3);
    if (dx == null || dy == null) return null;
    x += _unzigzag(dx);
    y += _unzigzag(dy);
    points.add(frame.point(x, y));
  }
  return (points: points, bytes: (r.read + 7) >> 3);
}

/// Douglas–Peucker in 2D: the points of [line] that keep it within
/// [epsilonM] metres, always the first and the last.
///
/// [at] is where each point lands when it is sent (on a grid, say): the
/// line is then kept within [epsilonM] of the line through where the kept
/// points land, so the rounding is counted too.
///
/// Distances are on a plane through the line's first point, so east to
/// west they drift with the latitude: about 1% for every 100 km the line
/// runs north or south at 36 degrees. A caller that needs a hard bound
/// over a long line cuts it up first.
List<TrailPoint> simplify(
  List<TrailPoint> line,
  double epsilonM, {
  List<TrailPoint>? at,
}) {
  if (line.length <= 2) return line;
  final frame = _Frame(line.first, 1);
  final xy = [for (final p in line) frame.metres(p)];
  final ends = at == null ? xy : [for (final p in at) frame.metres(p)];
  final keep = List<bool>.filled(line.length, false);
  keep[0] = true;
  keep[line.length - 1] = true;
  final spans = <(int, int)>[(0, line.length - 1)];
  while (spans.isNotEmpty) {
    final (a, b) = spans.removeLast();
    var worst = -1.0;
    var at = -1;
    for (var i = a + 1; i < b; i++) {
      final d = _distanceToSegment(xy[i], ends[a], ends[b]);
      if (d > worst) {
        worst = d;
        at = i;
      }
    }
    if (at >= 0 && worst > epsilonM) {
      keep[at] = true;
      spans
        ..add((a, at))
        ..add((at, b));
    }
  }
  return [
    for (var i = 0; i < line.length; i++)
      if (keep[i]) line[i],
  ];
}

/// Metres between [a] and [b], on a plane through [a].
double metresBetween(TrailPoint a, TrailPoint b) {
  final (x, y) = _Frame(a, 1).metres(b);
  return sqrt(x * x + y * y);
}

/// Metres along [line].
double pathMetres(List<TrailPoint> line) {
  var m = 0.0;
  for (var i = 1; i < line.length; i++) {
    m += metresBetween(line[i - 1], line[i]);
  }
  return m;
}

double _distanceToSegment(
  (double, double) p,
  (double, double) a,
  (double, double) b,
) {
  final (px, py) = p;
  final (ax, ay) = a;
  final (bx, by) = b;
  final dx = bx - ax, dy = by - ay;
  final length2 = dx * dx + dy * dy;
  final t = length2 == 0
      ? 0.0
      : (((px - ax) * dx + (py - ay) * dy) / length2).clamp(0.0, 1.0);
  final ex = ax + t * dx - px, ey = ay + t * dy - py;
  return sqrt(ex * ex + ey * ey);
}

/// Metres east and north of an anchor, on a grid; a longitude difference is
/// wrapped into ±180°, so a trail across 180° doesn't jump round the world.
class _Frame {
  _Frame(this.anchor, this.gridM)
    : _cos = max(cos(anchor.lat * pi / 180), 0.01);

  final TrailPoint anchor;
  final int gridM;
  final double _cos;

  (double, double) metres(TrailPoint p) => (
    _wrap(p.lon - anchor.lon) * _cos * _metresPerDegree,
    (p.lat - anchor.lat) * _metresPerDegree,
  );

  (int, int) units(TrailPoint p) {
    final (x, y) = metres(p);
    return ((x / gridM).round(), (y / gridM).round());
  }

  TrailPoint point(int x, int y) => (
    lat: (anchor.lat + y * gridM / _metresPerDegree).clamp(-90.0, 90.0),
    lon: _wrap(anchor.lon + x * gridM / (_metresPerDegree * _cos)),
  );

  static double _wrap(double lon) => (lon + 180) % 360 - 180;
}

int _zigzag(int v) => v >= 0 ? 2 * v : -2 * v - 1;

int _unzigzag(int u) => u.isEven ? u ~/ 2 : -(u + 1) ~/ 2;

class _BitWriter {
  final _bytes = <int>[];
  int _current = 0;
  int _count = 0;

  void bit(int b) {
    _current = _current << 1 | b;
    if (++_count == 8) {
      _bytes.add(_current);
      _current = 0;
      _count = 0;
    }
  }

  void bits(int value, int width) {
    for (var i = width - 1; i >= 0; i--) {
      bit(value >> i & 1);
    }
  }

  /// `q = u >> k`, `m = ⌊log2(q + 1)⌋`: m zero bits, q + 1 in m + 1 bits,
  /// then the low k bits of u.
  void expGolomb(int u, int k) {
    final q = u >> k;
    final m = (q + 1).bitLength - 1;
    for (var i = 0; i < m; i++) {
      bit(0);
    }
    bits(q + 1, m + 1);
    bits(u & (1 << k) - 1, k);
  }

  Uint8List finish() {
    if (_count > 0) _bytes.add(_current << (8 - _count));
    return Uint8List.fromList(_bytes);
  }
}

class _BitReader {
  _BitReader(this._data, this._offset);

  final Uint8List _data;
  final int _offset;

  /// Bits read so far.
  int read = 0;

  int? bit() {
    final i = _offset + (read >> 3);
    if (i >= _data.length) return null;
    final b = _data[i] >> (7 - (read & 7)) & 1;
    read++;
    return b;
  }

  int? bits(int width) {
    var v = 0;
    for (var i = 0; i < width; i++) {
      final b = bit();
      if (b == null) return null;
      v = v << 1 | b;
    }
    return v;
  }

  /// Null at the end of the data, or past 20 leading zeros, which no real
  /// step needs.
  int? expGolomb(int k) {
    var m = 0;
    while (true) {
      final b = bit();
      if (b == null) return null;
      if (b == 1) break;
      if (++m > 20) return null;
    }
    final rest = bits(m);
    final low = rest == null ? null : bits(k);
    if (rest == null || low == null) return null;
    return ((1 << m | rest) - 1) << k | low;
  }
}
