import 'dart:math';
import 'dart:typed_data';

import 'package:traxshare/traxshare.dart' show TrailPoint;

/// The earth's mean radius, as traxlos measures, so distances along a Trex
/// match the heights traxlos works out for it.
const _earthRadiusM = 6371008.8;
const _deg = pi / 180;

/// Metres between [a] and [b] on the great circle.
double distanceM(TrailPoint a, TrailPoint b) {
  final dLat = (b.lat - a.lat) * _deg;
  final dLon = _wrap(b.lon - a.lon) * _deg;
  final h =
      pow(sin(dLat / 2), 2) +
      cos(a.lat * _deg) * cos(b.lat * _deg) * pow(sin(dLon / 2), 2);
  return 2 * _earthRadiusM * asin(min(1.0, sqrt(h)));
}

/// A longitude difference wrapped into ±180°.
double _wrap(double dLon) => dLon > 180
    ? dLon - 360
    : dLon < -180
    ? dLon + 360
    : dLon;

/// The box around a line.
class TrexBounds {
  const TrexBounds(this.minLat, this.minLon, this.maxLat, this.maxLon);

  /// The box around [points]; all zero when there are none.
  factory TrexBounds.of(Iterable<TrailPoint> points) {
    var minLat = 90.0, maxLat = -90.0, minLon = 180.0, maxLon = -180.0;
    var any = false;
    for (final p in points) {
      any = true;
      minLat = min(minLat, p.lat);
      maxLat = max(maxLat, p.lat);
      minLon = min(minLon, p.lon);
      maxLon = max(maxLon, p.lon);
    }
    return any
        ? TrexBounds(minLat, minLon, maxLat, maxLon)
        : const TrexBounds(0, 0, 0, 0);
  }

  final double minLat, minLon, maxLat, maxLon;

  /// Metres from [p] to the nearest edge of the box, 0 inside it: never
  /// more than the distance to any point of the line inside.
  double distanceTo(TrailPoint p) => distanceM(p, (
    lat: p.lat.clamp(minLat, maxLat),
    lon: p.lon.clamp(minLon, maxLon),
  ));
}

/// Where a point lies against a line: the nearest point on it, how far
/// along the line that is (gaps left out) and how far off it.
class TrexSpot {
  const TrexSpot(this.point, this.alongM, this.offM);

  final TrailPoint point;
  final double alongM;
  final double offM;
}

/// A Trex's line: its segments in order. A break between two segments is a
/// gap: nothing is drawn, counted or matched across it. A segment of fewer
/// than two points is dropped.
class TrexLine {
  TrexLine(Iterable<List<TrailPoint>> segments)
    : segments = List.unmodifiable([
        for (final s in segments)
          if (s.length >= 2) List<TrailPoint>.unmodifiable(s),
      ]);

  final List<List<TrailPoint>> segments;

  bool get isEmpty => segments.isEmpty;

  int get pointCount => segments.fold(0, (n, s) => n + s.length);

  /// Metres along the segments, the gaps left out.
  late final double lengthM = segments.fold(
    0.0,
    (m, s) => m + _segmentMetres(s),
  );

  late final TrexBounds bounds = TrexBounds.of(segments.expand((s) => s));

  TrailPoint get start => segments.first.first;
  TrailPoint get end => segments.last.last;

  static double _segmentMetres(List<TrailPoint> s) {
    var m = 0.0;
    for (var i = 1; i < s.length; i++) {
      m += distanceM(s[i - 1], s[i]);
    }
    return m;
  }

  /// The nearest point of the line to [p]; only between [fromM] and [toM]
  /// metres along, when given (an infinite [TrexSpot.offM] when the line
  /// doesn't reach there).
  TrexSpot nearest(TrailPoint p, {double? fromM, double? toM}) {
    final cosLat = max(cos(p.lat * _deg), 0.01);
    const m = _earthRadiusM * _deg;
    TrexSpot? best;
    var along = 0.0;
    for (final s in segments) {
      for (var i = 0; i + 1 < s.length; i++) {
        final a = s[i], b = s[i + 1];
        // Metres east and north of p, on a plane through it.
        final ax = _wrap(a.lon - p.lon) * cosLat * m, ay = (a.lat - p.lat) * m;
        final bx = _wrap(b.lon - p.lon) * cosLat * m, by = (b.lat - p.lat) * m;
        final dx = bx - ax, dy = by - ay;
        final len2 = dx * dx + dy * dy;
        final piece = distanceM(a, b);
        // The part of this piece between fromM and toM, as 0..1.
        final lo = fromM == null || piece == 0
            ? 0.0
            : ((fromM - along) / piece).clamp(0.0, 1.0);
        final hi = toM == null || piece == 0
            ? 1.0
            : ((toM - along) / piece).clamp(0.0, 1.0);
        final inRange =
            (fromM == null || along + piece >= fromM) &&
            (toM == null || along <= toM);
        if (inRange) {
          final t = len2 == 0
              ? lo
              : (-(ax * dx + ay * dy) / len2).clamp(lo, hi);
          final off = sqrt(pow(ax + t * dx, 2) + pow(ay + t * dy, 2));
          if (best == null || off < best.offM) {
            best = TrexSpot(_lerp(a, b, t), along + t * piece, off);
          }
        }
        along += piece;
      }
    }
    return best ?? TrexSpot(p, 0, double.infinity);
  }

  /// The point [alongM] metres along the line (gaps left out), held to its
  /// ends.
  TrailPoint pointAt(double alongM) {
    var left = max(0.0, alongM);
    for (final s in segments) {
      for (var i = 0; i + 1 < s.length; i++) {
        final piece = distanceM(s[i], s[i + 1]);
        if (left <= piece) {
          return _lerp(s[i], s[i + 1], piece == 0 ? 0 : left / piece);
        }
        left -= piece;
      }
    }
    return end;
  }

  /// Metres along the line of every point, segment by segment.
  List<List<double>> alongOfPoints() {
    var along = 0.0;
    return [
      for (final s in segments)
        [
          for (var i = 0; i < s.length; i++)
            along += i == 0 ? 0 : distanceM(s[i - 1], s[i]),
        ],
    ];
  }

  /// The line the other way round: segments and points reversed.
  TrexLine reversed() =>
      TrexLine([for (final s in segments.reversed) s.reversed.toList()]);

  /// The line as stored: a 4-byte segment count, then each segment's
  /// 4-byte point count and its points as int32 latitude then longitude in
  /// 1e-7 degrees, all little-endian. 8 bytes a point.
  Uint8List encode() {
    final data = ByteData(4 + segments.length * 4 + pointCount * 8);
    var o = 0;
    data.setUint32(o, segments.length, Endian.little);
    o += 4;
    for (final s in segments) {
      data.setUint32(o, s.length, Endian.little);
      o += 4;
      for (final p in s) {
        data.setInt32(o, (p.lat * 1e7).round(), Endian.little);
        data.setInt32(o + 4, (p.lon * 1e7).round(), Endian.little);
        o += 8;
      }
    }
    return data.buffer.asUint8List();
  }

  /// A line from [encode]'s bytes; throws [FormatException] when they
  /// don't make one.
  factory TrexLine.decode(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    var o = 0;
    int u32() {
      if (o + 4 > bytes.length) throw const FormatException('short line');
      final v = data.getUint32(o, Endian.little);
      o += 4;
      return v;
    }

    final count = u32();
    final segments = <List<TrailPoint>>[];
    for (var k = 0; k < count; k++) {
      final n = u32();
      if (o + n * 8 > bytes.length) throw const FormatException('short line');
      segments.add([
        for (var i = 0; i < n; i++, o += 8)
          (
            lat: data.getInt32(o, Endian.little) / 1e7,
            lon: data.getInt32(o + 4, Endian.little) / 1e7,
          ),
      ]);
    }
    if (o != bytes.length) throw const FormatException('long line');
    return TrexLine(segments);
  }
}

TrailPoint _lerp(TrailPoint a, TrailPoint b, double t) =>
    (lat: a.lat + (b.lat - a.lat) * t, lon: a.lon + _wrap(b.lon - a.lon) * t);

/// Heights every [stepM] metres along a line of [lengthM] metres: the
/// first at its start, the last at its end (closer than [stepM] to the one
/// before when the length isn't a whole number of steps). NaN where the
/// height isn't known.
class TrexHeights {
  TrexHeights(this.heights, this.stepM, this.lengthM);

  final List<double> heights;
  final double stepM;
  final double lengthM;

  /// How many heights a line of [lengthM] takes at [stepM].
  static int sampleCount(double lengthM, double stepM) =>
      lengthM <= 0 ? 1 : (lengthM / stepM).ceil() + 1;

  /// Metres along the line of height [i]. The last stands at the end, even
  /// when rounding gave one height more or fewer than [sampleCount].
  double alongOf(int i) =>
      i >= heights.length - 1 ? lengthM : min(i * stepM, lengthM);

  /// The height [alongM] metres along, linear between neighbours; NaN where
  /// either neighbour is unknown.
  double at(double alongM) {
    if (heights.isEmpty) return double.nan;
    final x = alongM.clamp(0.0, lengthM);
    final i = min((x / stepM).floor(), heights.length - 1);
    final a = alongOf(i);
    if (i == heights.length - 1 || x == a) return heights[i];
    final b = alongOf(i + 1);
    if (x >= b) return heights[i + 1];
    return heights[i] + (heights[i + 1] - heights[i]) * (x - a) / (b - a);
  }

  /// As stored: int16 metres, little-endian, −32768 where unknown.
  Uint8List encode() {
    final data = ByteData(heights.length * 2);
    for (var i = 0; i < heights.length; i++) {
      final h = heights[i];
      data.setInt16(
        i * 2,
        h.isNaN ? -32768 : h.round().clamp(-32767, 32767),
        Endian.little,
      );
    }
    return data.buffer.asUint8List();
  }

  factory TrexHeights.decode(Uint8List bytes, double stepM, double lengthM) {
    final data = ByteData.sublistView(bytes);
    return TrexHeights(
      [
        for (var o = 0; o + 1 < bytes.length; o += 2)
          switch (data.getInt16(o, Endian.little)) {
            -32768 => double.nan,
            final v => v.toDouble(),
          },
      ],
      stepM,
      lengthM,
    );
  }
}
