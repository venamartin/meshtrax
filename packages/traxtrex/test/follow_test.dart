import 'dart:math';

import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';

const _perM = 1 / 111195.0;

/// [m] metres east and [n] north of [o].
TrailPoint at(TrailPoint o, double m, double n) =>
    (lat: o.lat + n * _perM, lon: o.lon + m * _perM / cos(o.lat * pi / 180));

void main() {
  const o = (lat: 36.40, lon: -116.80);

  group('TrexMatcher', () {
    // An out-and-back: 1 km east, then back west 50 m north of the way out.
    final outAndBack = TrexLine([
      [o, at(o, 1000, 0), at(o, 1000, 50), at(o, 0, 50)],
    ]);

    test('progress along the line, and what is left', () {
      final m = TrexMatcher(outAndBack);
      final p = m.match(at(o, 400, 5));
      expect(p.alongM, closeTo(400, 1));
      expect(p.offM, closeTo(5, 0.5));
      expect(p.leftM, closeTo(2050 - 400, 1));
    });

    test('on the way back it stays on the way back', () {
      final m = TrexMatcher(outAndBack);
      m.match(at(o, 900, 0));
      m.match(at(o, 1000, 30));
      // 20 m north is nearer the way out (20 m) than the way back (30 m),
      // but not clearly: it keeps going forward, on the way back.
      final p = m.match(at(o, 900, 20));
      expect(p.alongM, closeTo(1050 + 100, 1));
    });

    test('out and back on one road: after the turn, the way back', () {
      final road = TrexLine([
        [o, at(o, 1000, 0), at(o, 0, 0)],
      ]);
      final m = TrexMatcher(road);
      expect(m.match(at(o, 900, 1)).alongM, closeTo(900, 1));
      expect(m.match(at(o, 998, 1)).alongM, closeTo(998, 3));
      expect(m.match(at(o, 900, -1)).alongM, closeTo(1100, 1));
      expect(m.match(at(o, 500, 2)).alongM, closeTo(1500, 1));
    });

    test('a fresh matcher goes to the nearest point', () {
      final p = TrexMatcher(outAndBack).match(at(o, 900, 20));
      expect(p.alongM, closeTo(900, 1));
    });

    test('far off, the last match is kept for when they come back', () {
      final m = TrexMatcher(outAndBack);
      m.match(at(o, 600, 0));
      final off = m.match(at(o, 600, -400));
      expect(off.offM, closeTo(400, 1));
      final back = m.match(at(o, 650, 3));
      expect(back.alongM, closeTo(650, 1));
    });

    test('reversed runs from the end', () {
      final m = TrexMatcher(outAndBack, reversed: true);
      final p = m.match(at(o, 100, 52));
      expect(p.alongM, closeTo(100, 1));
      expect(p.leftM, closeTo(1950, 1));
    });

    test('a gap between segments counts nothing', () {
      final line = TrexLine([
        [o, at(o, 500, 0)],
        [at(o, 2000, 0), at(o, 2500, 0)],
      ]);
      final p = TrexMatcher(line).match(at(o, 2100, 0));
      expect(p.alongM, closeTo(600, 1));
      expect(p.leftM, closeTo(400, 1));
    });
  });

  group('OffTrexWatch', () {
    final t0 = DateTime(2026, 12, 4, 14);
    DateTime s(int seconds) => t0.add(Duration(seconds: seconds));

    /// A watch of someone who has been on the Trex.
    OffTrexWatch onIt() => OffTrexWatch()..update(10, s(-60));

    test('warns after 30 s more than 100 m off, once', () {
      final w = onIt();
      expect(w.dueIn(s(0)), isNull);
      expect(w.update(150, s(0)), isNull);
      expect(w.dueIn(s(10)), const Duration(seconds: 20));
      expect(w.update(160, s(20)), isNull);
      expect(w.update(170, s(30)), TrexAlert.offTrex);
      expect(w.update(180, s(40)), isNull);
      expect(w.warned, isTrue);
      expect(w.dueIn(s(40)), isNull);
    });

    test('never on it yet, it never warns: on the way to its start', () {
      final w = OffTrexWatch();
      expect(w.update(85000, s(0)), isNull);
      expect(w.update(84000, s(60)), isNull);
      expect(w.dueIn(s(60)), isNull);
      expect(w.warned, isFalse);
      // On it at the trailhead, then off it: now it counts.
      expect(w.update(40, s(3600)), isNull);
      expect(w.update(150, s(3700)), isNull);
      expect(w.update(150, s(3730)), TrexAlert.offTrex);
    });

    test('a short excursion never warns', () {
      final w = onIt();
      expect(w.update(150, s(0)), isNull);
      expect(w.update(20, s(20)), isNull);
      expect(w.update(150, s(25)), isNull);
      expect(w.update(150, s(50)), isNull);
      expect(w.update(150, s(55)), TrexAlert.offTrex);
    });

    test('back on within 75 m, not at the 100 m edge', () {
      final w = onIt();
      w.update(200, s(0));
      expect(w.update(200, s(30)), TrexAlert.offTrex);
      expect(w.update(90, s(40)), isNull);
      expect(w.update(70, s(50)), TrexAlert.backOnTrex);
      expect(w.warned, isFalse);
    });
  });
}
