import 'dart:io';

import 'package:test/test.dart';
import 'package:traxlos/traxlos.dart';

import 'support/fixtures.dart';
import 'support/mvt_writer.dart';

const ft = 0.3048;

/// A square ring of half-size [r] around the synthetic tile's centre.
Line ring(num ele, int r) => (
  ele,
  [
    (2048 - r, 2048 - r),
    (2048 + r, 2048 - r),
    (2048 + r, 2048 + r),
    (2048 - r, 2048 + r),
    (2048 - r, 2048 - r),
  ],
);

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('traxlos_heights'));
  tearDown(() => dir.deleteSync(recursive: true));

  ContourTerrain terrainOf(
    List<Line> lines, {
    List<List<List<Geo>>>? coverage,
  }) {
    final path = syntheticPack(dir, 'c', {(tx, ty): contourTile(lines)});
    return ContourTerrain(
      contours: [ContourPack(path, coverage: coverage ?? tileSquare())],
    );
  }

  /// Lines every 20 ft rising east: 100 ft at x = 500, 120 at 1000, ...
  List<Line> slope() => [
    for (var i = 0; i < 7; i++) vertical(100 + 20 * i, 500 + 500 * i),
  ];

  Geo p(int x, [int y = 2048]) => at(x.toDouble(), y.toDouble());

  test('up a slope: heights rise, climb is the height gained', () {
    final t = terrainOf(slope());
    final r = t.heightsAlong([
      [p(750), p(1250), p(1750), p(2250)],
    ]);
    expect(r.lengthM, closeTo(distanceM(p(750), p(2250)), 0.5));
    expect(r.heights, hasLength(LineHeights.sampleCount(r.lengthM, 30)));
    for (var i = 1; i < r.heights.length; i++) {
      expect(r.heights[i], greaterThanOrEqualTo(r.heights[i - 1] - 1e-9));
    }
    expect(r.heights.first, closeTo(110 * ft, 1 * ft));
    expect(r.heights.last, closeTo(170 * ft, 1 * ft));
    expect(r.climbM, closeTo(60 * ft, 1 * ft));
    expect(r.descentM, closeTo(0, 1e-9));
    expect(r.highestM, closeTo(170 * ft, 1 * ft));
    expect(r.lowestM, closeTo(110 * ft, 1 * ft));
    expect(r.unknownM, 0);
  });

  test('out and back in one segment climbs and comes down again', () {
    final t = terrainOf(slope());
    final r = t.heightsAlong([
      [p(750), p(2250), p(750, 2100)],
    ]);
    // The turn is between the 160 and 180 ft lines: the hilltop drawn there
    // doesn't count, so climb is a floor. Every line has such tops, so it
    // isn't flagged "at least": that is for ground with no pack under it.
    expect(r.climbM, closeTo(50 * ft, 1 * ft));
    expect(r.descentM, closeTo(50 * ft, 1 * ft));
    expect(r.atLeast, isFalse);
    expect(r.highestM, greaterThan(160 * ft));
    expect(r.heights.last, closeTo(110 * ft, 1 * ft));
  });

  test('a path crossing the same line again and again adds no climb', () {
    final t = terrainOf(slope());
    // Zigzag across the 120 ft line at x = 1000, staying between 110 and
    // 130 ft.
    final r = t.heightsAlong([
      [for (var i = 0; i < 9; i++) p(i.isEven ? 900 : 1100, 1000 + 100 * i)],
    ]);
    expect(r.climbM, lessThan(25 * ft));
  });

  test('nothing is counted across the gap between segments', () {
    final t = terrainOf(slope());
    final r = t.heightsAlong([
      [p(750, 1000), p(1250, 1000)], // 110 up to 130 ft
      [p(2250, 3000), p(1750, 3000)], // 170 down to 150 ft
    ]);
    expect(
      r.lengthM,
      closeTo(
        distanceM(p(750, 1000), p(1250, 1000)) +
            distanceM(p(2250, 3000), p(1750, 3000)),
        0.5,
      ),
    );
    expect(r.climbM, closeTo(20 * ft, 1 * ft));
    expect(r.descentM, closeTo(20 * ft, 1 * ft));
  });

  test('where no pack covers the ground: a gap, its length, "at least"', () {
    final t = terrainOf(slope(), coverage: tileSquare(0, 2048));
    final r = t.heightsAlong([
      [p(750), p(3000)],
    ]);
    expect(r.unknownM, closeTo(distanceM(p(2048), p(3000)), 2));
    expect(r.atLeast, isTrue);
    expect(r.heights.first.isNaN, isFalse);
    expect(r.heights.last.isNaN, isTrue);
  });

  test('inside the lowest line, where the packs can\'t tell: flat, no gap', () {
    // A 20 ft ring around the whole path, nothing lower: the ground inside
    // may be below sea level, as in Death Valley.
    final t = terrainOf([ring(20, 1500), ring(40, 1900)]);
    final r = t.heightsAlong([
      [p(1800), p(2300)],
    ]);
    expect(r.heights.any((h) => h.isNaN), isFalse);
    expect(r.heights.toSet(), hasLength(1));
    expect(r.unknownM, 0);
    expect(r.climbM, 0);
  });

  test('a line all in one place has a single height', () {
    final t = terrainOf(slope());
    final r = t.heightsAlong([
      [p(750), p(750)],
    ]);
    expect(r.lengthM, 0);
    expect(r.heights, hasLength(1));
  });
}
