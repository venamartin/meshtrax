import 'dart:math';

import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';

const _perM = 1 / 111195.0;
const _o = (lat: 36.40, lon: -116.80);

TrailPoint east(double m, [double n = 0]) =>
    (lat: _o.lat + n * _perM, lon: _o.lon + m * _perM / cos(_o.lat * pi / 180));

void main() {
  TrexLine straight() => TrexLine([
    [for (var m = 0.0; m <= 1000; m += 100) east(m)],
  ]);

  test('handles: the ends always, and only the corners of a straight line', () {
    final e = TrexEditor(straight(), const []);
    expect(e.handles(), [(segment: 0, index: 0), (segment: 0, index: 10)]);
    final bent = TrexEditor(
      TrexLine([
        [east(0), east(500), east(500, 400), east(1000, 400)],
      ]),
      const [],
    );
    expect(bent.handles(), hasLength(4));
  });

  test('move, insert and delete, each undone and redone', () {
    final e = TrexEditor(straight(), const []);
    e.movePoint((segment: 0, index: 5), east(500, 100));
    expect(e.line.segments[0][5], east(500, 100));
    final added = e.insertPoint(east(250, 30));
    expect(added, (segment: 0, index: 3));
    expect(e.line.pointCount, 12);
    expect(e.deletePoint(added), isTrue);
    expect(e.line.pointCount, 11);

    e.undo();
    expect(e.line.pointCount, 12);
    e.undo();
    e.undo();
    expect(e.line.segments[0][5], east(500));
    expect(e.canUndo, isFalse);
    e.redo();
    expect(e.line.segments[0][5], east(500, 100));
    expect(e.changed, isTrue);
  });

  test('a new change after undo drops what could be redone', () {
    final e = TrexEditor(straight(), const []);
    e.movePoint((segment: 0, index: 1), east(100, 10));
    e.undo();
    e.movePoint((segment: 0, index: 2), east(200, 10));
    expect(e.canRedo, isFalse);
  });

  test('a segment keeps two points', () {
    final e = TrexEditor(
      TrexLine([
        [east(0), east(100)],
      ]),
      const [],
    );
    expect(e.deletePoint((segment: 0, index: 0)), isFalse);
    expect(e.canUndo, isFalse);
  });

  test('trim either end, cut exactly there', () {
    final e = TrexEditor(straight(), const []);
    expect(e.trimStart(250), isTrue);
    expect(e.line.lengthM, closeTo(750, 0.5));
    expect(distanceM(e.line.start, east(250)), lessThan(0.5));
    expect(e.trimEnd(500), isTrue);
    expect(e.line.lengthM, closeTo(500, 0.5));
    expect(distanceM(e.line.end, east(750)), lessThan(0.5));
    expect(e.trimEnd(0), isFalse);
  });

  test('a trim takes the waypoints of the part cut off; undo brings them', () {
    final e = TrexEditor(straight(), [
      TrexEditWaypoint(east(100, 5), name: 'Gate'),
      TrexEditWaypoint(east(600, 5), name: 'Spring'),
      TrexEditWaypoint(east(900, 5), name: 'Camp'),
    ]);
    expect(e.trimEnd(700), isTrue);
    expect(e.waypoints.map((w) => w.name), ['Gate', 'Spring']);
    expect(e.trimStart(300), isTrue);
    expect(e.waypoints.map((w) => w.name), ['Spring']);
    e
      ..undo()
      ..undo();
    expect(e.waypoints.map((w) => w.name), ['Gate', 'Spring', 'Camp']);
  });

  test('reached: a change made and not undone', () {
    final e = TrexEditor(straight(), const []);
    e.trimEnd(700);
    final trimmed = e.state;
    expect(e.reached(trimmed), isTrue);
    e.undo();
    expect(e.reached(trimmed), isFalse);
    e.redo();
    expect(e.reached(trimmed), isTrue);
    e
      ..undo()
      ..trimEnd(500);
    expect(
      e.reached(trimmed),
      isFalse,
      reason: 'another change took its place',
    );
  });

  test('a cut at a point keeps no doubled point', () {
    final e = TrexEditor(straight(), const []);
    e.trimStart(300);
    expect(e.line.segments[0].first, east(300));
    expect(e.line.segments[0][1], east(400));
  });

  test('split: two Trex, each with the waypoints nearer it', () {
    final e = TrexEditor(straight(), [
      TrexEditWaypoint(east(100, 5), name: 'Gate'),
      TrexEditWaypoint(east(900, 5), name: 'Camp'),
    ]);
    final rest = e.splitAt(400)!;
    expect(e.line.lengthM, closeTo(400, 0.5));
    expect(rest.line.lengthM, closeTo(600, 0.5));
    expect(e.waypoints.map((w) => w.name), ['Gate']);
    expect(rest.waypoints.map((w) => w.name), ['Camp']);
    expect(e.splitAt(0), isNull);
  });

  test('split keeps the gap between segments where it falls', () {
    final e = TrexEditor(
      TrexLine([
        [east(0), east(500)],
        [east(2000), east(2500)],
      ]),
      const [],
    );
    final rest = e.splitAt(500)!;
    expect(e.line.segments, hasLength(1));
    expect(rest.line.segments, hasLength(1));
    expect(rest.line.start, east(2000));
  });

  test('join: the other turned round when its end is nearer', () {
    final e = TrexEditor(straight(), const []);
    final other = TrexLine([
      [east(3000), east(1100)],
    ]);
    e.join(other, [TrexEditWaypoint(east(2000), name: 'Spring')]);
    expect(e.line.segments, hasLength(1));
    expect(e.line.end, east(3000));
    expect(e.line.lengthM, closeTo(3000, 1));
    expect(e.waypoints.single.name, 'Spring');

    final g = TrexEditor(straight(), const []);
    g.join(other, const [], gap: true);
    expect(g.line.segments, hasLength(2));
    expect(g.line.lengthM, closeTo(2900, 1));
  });

  test('waypoints: add, change and delete, undoable', () {
    final e = TrexEditor(straight(), const []);
    e.addWaypoint(TrexEditWaypoint(east(300), name: 'V0701'));
    e.updateWaypoint(0, e.waypoints[0].copyWith(name: 'Gate', symbol: 'Flag'));
    expect(e.waypoints.single.name, 'Gate');
    e.deleteWaypoint(0);
    expect(e.waypoints, isEmpty);
    e.undo();
    expect(e.waypoints.single.symbol, 'Flag');
  });

  test('alongOf counts along the segments, gaps left out', () {
    final e = TrexEditor(
      TrexLine([
        [east(0), east(500)],
        [east(2000), east(2300), east(2500)],
      ]),
      const [],
    );
    expect(e.alongOf((segment: 0, index: 1)), closeTo(500, 0.5));
    expect(e.alongOf((segment: 1, index: 0)), closeTo(500, 0.5));
    expect(e.alongOf((segment: 1, index: 2)), closeTo(1000, 0.5));
  });

  group('straight edges', () {
    // Paths for 500 m, then straight for 500 m.
    TrexLine mixed() => TrexLine(
      [
        [for (var m = 0.0; m <= 1000; m += 100) east(m)],
      ],
      straight: [
        [for (var i = 0; i < 10; i++) i >= 5],
      ],
    );

    test('a moved point keeps them; an added one splits its edge', () {
      final e = TrexEditor(mixed(), const []);
      e.movePoint((segment: 0, index: 2), east(200, 40));
      expect(e.line.straightM, closeTo(500, 0.5));
      e.insertPoint(east(750, 20));
      expect(e.line.straight!.single, [
        ...List.filled(5, false),
        ...List.filled(6, true),
      ]);
    });

    test('a deleted point leaves one edge, straight if either was', () {
      final e = TrexEditor(mixed(), const []);
      e.deletePoint((segment: 0, index: 5));
      expect(e.line.straight!.single, [
        ...List.filled(4, false),
        ...List.filled(5, true),
      ]);
      e.deletePoint((segment: 0, index: 2));
      expect(e.line.straight!.single.where((s) => !s), hasLength(3));
    });

    test('trim, split and join keep them where they were', () {
      final e = TrexEditor(mixed(), const []);
      e.trimStart(250);
      expect(e.line.straightM, closeTo(500, 0.5));
      final rest = e.splitAt(450)!;
      expect(e.line.straightM, closeTo(200, 0.5));
      expect(rest.line.straightM, closeTo(300, 0.5));
      final j =
          TrexEditor(
            TrexLine([
              [east(0), east(100)],
            ]),
            const [],
          )..join(
            TrexLine([
              [east(300), east(400)],
            ]),
            const [],
          );
      expect(j.line.straight!.single, [false, true, false]);
    });

    test('reversed, they turn round with the line', () {
      final r = mixed().reversed();
      expect(r.straight!.single.take(5), everyElement(isTrue));
      expect(r.straight!.single.skip(5), everyElement(isFalse));
    });
  });
}
