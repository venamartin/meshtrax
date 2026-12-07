import 'dart:math' as math;

import 'profile.dart';

/// Heights along a line followed on the ground (a Trex), from the contours.
class LineHeights {
  const LineHeights({
    required this.heights,
    required this.stepM,
    required this.lengthM,
    required this.climbM,
    required this.descentM,
    required this.highestM,
    required this.lowestM,
    required this.atLeast,
    required this.unknownM,
  });

  /// Every [stepM] metres along the line, the gaps between its segments
  /// left out: the first at its start, the last at its end. Metres above
  /// sea level; NaN where no installed pack covers the ground. Ground
  /// inside the lowest contour line, whose height the packs can't tell,
  /// runs flat at the nearest height known.
  final List<double> heights;
  final double stepM;
  final double lengthM;

  /// Up and down along the line: each contour line crossed going up or
  /// down counts its interval, and the ends their heights. A hill or valley
  /// between two crossings of the same line counts nothing, so this is a
  /// floor: the ground may rise and fall up to an interval more there.
  final double climbM;
  final double descentM;

  /// Null when no height along the line is known.
  final double? highestM;
  final double? lowestM;

  /// The climb and descent may be well more than given: part of the line
  /// has no pack under it. Not said for what every sum leaves out, a
  /// hilltop standing up to an interval higher than drawn: nearly every
  /// line has one, and a word on all of them tells nothing.
  final bool atLeast;

  /// Metres of line no installed pack covers.
  final double unknownM;

  /// How many heights a line of [lengthM] takes at [stepM]: one every step
  /// and one at the end.
  static int sampleCount(double lengthM, double stepM) =>
      lengthM <= 0 ? 1 : (lengthM / stepM).ceil() + 1;
}

/// [LineHeights] from the profiles of a line's segments, in order.
LineHeights lineHeightsFrom(List<ProfileData> segments, {double stepM = 30}) {
  final lengthM = segments.fold(0.0, (m, p) => m + p.length);
  final n = LineHeights.sampleCount(lengthM, stepM);
  final heights = List<double>.filled(n, double.nan);
  final segmentOf = List<int>.filled(n, -1);
  final notDownloaded = List<bool>.filled(n, false);

  var seg = 0, offset = 0.0;
  for (var i = 0; i < n && segments.isNotEmpty; i++) {
    final x = math.min(i * stepM, lengthM);
    while (seg < segments.length - 1 && x > offset + segments[seg].length) {
      offset += segments[seg].length;
      seg++;
    }
    final p = segments[seg];
    final local = (x - offset).clamp(0.0, p.length);
    heights[i] = p.heightAt(local);
    segmentOf[i] = seg;
    notDownloaded[i] = _unknownAt(p, local);
  }

  // Ground the packs can't tell, though they cover it: flat at the nearest
  // known height in the same segment, else at sea level.
  final left = List<int>.filled(n, -1), right = List<int>.filled(n, -1);
  for (var i = 0; i < n; i++) {
    left[i] = !heights[i].isNaN
        ? i
        : (i > 0 && segmentOf[i - 1] == segmentOf[i] ? left[i - 1] : -1);
  }
  for (var i = n - 1; i >= 0; i--) {
    right[i] = !heights[i].isNaN
        ? i
        : (i < n - 1 && segmentOf[i + 1] == segmentOf[i] ? right[i + 1] : -1);
  }
  for (var i = 0; i < n; i++) {
    if (!heights[i].isNaN || notDownloaded[i]) continue;
    final l = left[i], r = right[i];
    final j = l < 0 ? r : (r < 0 || i - l <= r - i ? l : r);
    heights[i] = j < 0 ? 0 : heights[j];
  }

  var climb = 0.0, descent = 0.0, unknown = 0.0;
  var atLeast = false;
  double? highest, lowest;
  for (final p in segments) {
    double? last;
    for (var k = 0; k < p.count; k++) {
      final kind = p.kind[k];
      if (k + 1 < p.count &&
          kind & PointKind.unknown != 0 &&
          p.kind[k + 1] & PointKind.unknown != 0) {
        unknown += p.d[k + 1] - p.d[k];
        atLeast = true;
      }
      final h = p.h[k];
      if (h.isNaN) continue;
      // Climb counts the lines crossed and the ends, not the drawn tops of
      // hills and bottoms of valleys between two crossings of one line: on
      // rough ground a path crosses the same line again and again, and a
      // full interval each time would count bumps that aren't there.
      if (kind & (PointKind.crossing | PointKind.end) != 0) {
        if (last != null) {
          if (h > last) climb += h - last;
          if (h < last) descent += last - h;
        }
        last = h;
      }
      highest = highest == null ? h : math.max(highest, h);
      lowest = lowest == null ? h : math.min(lowest, h);
    }
  }
  for (var i = 0; i < n; i++) {
    final h = heights[i];
    if (h.isNaN) continue;
    highest = highest == null ? h : math.max(highest, h);
    lowest = lowest == null ? h : math.min(lowest, h);
  }

  return LineHeights(
    heights: heights,
    stepM: stepM,
    lengthM: lengthM,
    climbM: climb,
    descentM: descent,
    highestM: highest,
    lowestM: lowest,
    atLeast: atLeast,
    unknownM: unknown,
  );
}

/// Whether [x] lies in a stretch of [p] that no pack covers.
bool _unknownAt(ProfileData p, double x) {
  final i = p.indexAtOrBefore(x);
  if (i < 0) return false;
  if (p.kind[i] & PointKind.unknown == 0) return false;
  if (i + 1 < p.count) return p.kind[i + 1] & PointKind.unknown != 0;
  return true;
}
