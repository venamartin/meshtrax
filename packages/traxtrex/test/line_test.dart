import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';

/// [n] points from [from], [stepM] metres apart, due east.
List<TrailPoint> east(TrailPoint from, int n, {double stepM = 100}) => [
  for (var i = 0; i < n; i++)
    (
      lat: from.lat,
      lon:
          from.lon +
          i * stepM / (6371008.8 * pi / 180 * cos(from.lat * pi / 180)),
    ),
];

void main() {
  const a = (lat: 36.4570, lon: -116.8660);

  test('evenly: the same points as pointAt, in one walk', () {
    final line = TrexLine([
      east(a, 8),
      east((lat: a.lat + 0.01, lon: a.lon), 5, stepM: 250),
    ]);
    for (final steps in [1, 3, 17]) {
      final points = line.evenly(steps);
      expect(points, hasLength(steps + 1));
      for (var i = 0; i <= steps; i++) {
        expect(
          distanceM(points[i], line.pointAt(line.lengthM * i / steps)),
          lessThan(0.01),
        );
      }
    }
    expect(line.evenly(4).first, line.start);
    expect(line.evenly(4).last, line.end);
    expect(identical(line.runs, line.runs), isTrue);
  });

  group('distanceM', () {
    test('a degree of latitude is about 111.2 km', () {
      expect(distanceM(a, (lat: a.lat + 1, lon: a.lon)), closeTo(111195, 5));
    });

    test('takes the short way across 180°', () {
      expect(
        distanceM((lat: 0, lon: 179.999), (lat: 0, lon: -179.999)),
        closeTo(222.4, 0.5),
      );
    });
  });

  group('TrexLine', () {
    final first = east(a, 11); // 1 km
    final second = east((lat: a.lat + 0.01, lon: a.lon), 6); // 500 m

    test('drops segments of fewer than two points', () {
      final line = TrexLine([
        first,
        [a],
        const [],
      ]);
      expect(line.segments, hasLength(1));
      expect(line.pointCount, 11);
    });

    test('its length leaves out the gap between segments', () {
      final line = TrexLine([first, second]);
      expect(line.lengthM, closeTo(1500, 0.5));
    });

    test('nearest: along the line, off it, and never across a gap', () {
      final line = TrexLine([first, second]);
      // 30 m north of the point 250 m along the first segment.
      final p = (lat: a.lat + 30 / 111195, lon: east(a, 2, stepM: 250)[1].lon);
      final spot = line.nearest(p);
      expect(spot.alongM, closeTo(250, 0.5));
      expect(spot.offM, closeTo(30, 0.5));

      // Near the second segment's start: 1,000 m along, not 0.
      final q = (lat: a.lat + 0.01 + 10 / 111195, lon: a.lon);
      expect(line.nearest(q).alongM, closeTo(1000, 0.5));
      expect(line.nearest(q).offM, closeTo(10, 0.5));
    });

    test('pointAt walks the segments and holds to the ends', () {
      final line = TrexLine([first, second]);
      expect(distanceM(line.pointAt(1250), second[2]), closeTo(50, 0.5));
      expect(line.pointAt(-5), line.start);
      expect(line.pointAt(99999), line.end);
    });

    test('alongOfPoints counts on across the gap', () {
      final along = TrexLine([first, second]).alongOfPoints();
      expect(along[0].first, 0);
      expect(along[0].last, closeTo(1000, 0.5));
      expect(along[1].first, closeTo(1000, 0.5));
      expect(along[1].last, closeTo(1500, 0.5));
    });

    test('reversed runs the other way', () {
      final r = TrexLine([first, second]).reversed();
      expect(r.start, second.last);
      expect(r.end, first.first);
      expect(r.lengthM, closeTo(1500, 0.5));
    });

    test('bounds hold every point, and their distance never overshoots', () {
      final line = TrexLine([first, second]);
      final b = line.bounds;
      expect(b.minLat, a.lat);
      expect(b.maxLat, a.lat + 0.01);
      final far = (lat: a.lat + 0.1, lon: a.lon + 0.1);
      expect(b.distanceTo(far), lessThanOrEqualTo(line.nearest(far).offM));
      expect(b.distanceTo(first[3]), 0);
    });

    test('encodes in 8 bytes a point and decodes to within 1e-7°', () {
      final line = TrexLine([first, second]);
      final bytes = line.encode();
      expect(bytes.length, 4 + 2 * 4 + 17 * 8);
      final back = TrexLine.decode(bytes);
      expect(back.segments.length, 2);
      for (var s = 0; s < 2; s++) {
        for (var i = 0; i < line.segments[s].length; i++) {
          expect(
            back.segments[s][i].lat,
            closeTo(line.segments[s][i].lat, 1e-7),
          );
          expect(
            back.segments[s][i].lon,
            closeTo(line.segments[s][i].lon, 1e-7),
          );
        }
      }
    });

    test('decode refuses bytes that are not a line', () {
      final bytes = TrexLine([first]).encode();
      expect(
        () => TrexLine.decode(Uint8List.sublistView(bytes, 0, 20)),
        throwsFormatException,
      );
      expect(
        () => TrexLine.decode(Uint8List.fromList([...bytes, 0])),
        throwsFormatException,
      );
    });
  });

  group('TrexHeights', () {
    test('the last height stands at the end of the line', () {
      expect(TrexHeights.sampleCount(100, 30), 5); // 0 30 60 90 100
      final h = TrexHeights([0, 30, 60, 90, 100], 30, 100);
      expect(h.alongOf(4), 100);
      expect(h.at(95), closeTo(95, 1e-9));
      expect(h.at(45), closeTo(45, 1e-9));
      expect(h.at(500), 100);
    });

    test('unknown stays unknown', () {
      final h = TrexHeights([10, double.nan, 30], 30, 60);
      expect(h.at(15).isNaN, isTrue);
      expect(h.at(0), 10);
    });

    test('stored as int16 metres with unknown kept', () {
      final h = TrexHeights([-86.4, double.nan, 3369.6], 30, 60);
      final back = TrexHeights.decode(h.encode(), 30, 60);
      expect(back.heights[0], -86);
      expect(back.heights[1].isNaN, isTrue);
      expect(back.heights[2], 3370);
    });
  });

  group('straight edges', () {
    final line = TrexLine(
      [east(a, 12), east((lat: a.lat + 0.01, lon: a.lon), 4)],
      straight: [
        [for (var i = 0; i < 11; i++) i >= 3 && i < 7],
        [true, true, true],
      ],
    );

    test('runs cut where a segment turns between paths and straight', () {
      expect(
        [for (final r in line.runs) (r.points.length, r.straight)],
        [(4, false), (5, true), (5, false), (4, true)],
      );
      expect(line.straightM, closeTo(700, 1));
    });

    test('stored and read back', () {
      expect(line.straightRanges(), [
        (start: 3, count: 4),
        (start: 12, count: 3),
      ]);
      final back = TrexLine.decode(
        line.encode(),
        straight: line.encodeStraight(),
      );
      expect(back.straight, line.straight);
      expect(TrexLine.decode(line.encode()).straight, isNull);
      expect(TrexLine(line.segments).encodeStraight(), isNull);
    });

    test('thinned run by run: where they turn stays', () {
      final thin = line.simplified(5);
      expect(thin.segments.first, hasLength(4));
      expect(thin.straight!.first, [false, true, false]);
      expect(thin.straightM, closeTo(700, 1));
    });
  });
}
