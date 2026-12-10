import 'dart:math';

import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';

const _perM = 1 / 111195.0;
const _o = (lat: 36.40, lon: -116.80);

TrailPoint east(double m, [double n = 0]) =>
    (lat: _o.lat + n * _perM, lon: _o.lon + m * _perM / cos(_o.lat * pi / 180));

void main() {
  test('stops and stretches make one line; off paths counts straight ones', () {
    final b = TrexBuild()..start(east(0));
    b.add(TrexStretch([east(0), east(300, 50), east(600)], straight: false));
    b.add(TrexStretch.straight(east(600), east(1000)));
    expect(b.stops, [east(0), east(600), east(1000)]);
    expect(b.line.segments.single, hasLength(4));
    expect(b.offPathsM, closeTo(400, 0.5));
    expect(b.lengthM, closeTo(b.line.lengthM, 0.01));
    expect(b.allStraight, isFalse);
  });

  test('the first stretch starting off the tap moves the start onto it', () {
    final b = TrexBuild()
      ..start(east(0, 80))
      ..add(TrexStretch([east(20), east(400)], straight: false));
    expect(b.stops, [east(20), east(400)]);
    expect(b.line.start, east(20));
    // Later stops stay where they are: the step to a stretch is straight.
    b.add(TrexStretch([east(430), east(700)], straight: false));
    expect(b.stops, [east(20), east(400), east(700)]);
  });

  test('a stretch that stops short moves the stop to where it ended', () {
    final b = TrexBuild()..start(east(0));
    b.add(TrexStretch([east(0), east(450)], straight: false));
    expect(b.stops.last, east(450));
  });

  test('back to start makes a loop; the same way back doubles it', () {
    final loop = TrexBuild()..start(east(0));
    loop.add(TrexStretch.straight(east(0), east(500)));
    loop.add(TrexStretch.straight(east(500), east(500, 500)));
    loop.backToStart(TrexStretch.straight(east(500, 500), east(0)));
    expect(loop.line.end, loop.line.start);

    final back = TrexBuild()..start(east(0));
    back.add(TrexStretch([east(0), east(200, 20), east(500)], straight: false));
    back.add(TrexStretch.straight(east(500), east(800)));
    back.returnSameWay();
    expect(back.stops, [east(0), east(500), east(800), east(500), east(0)]);
    expect(back.lengthM, closeTo(2 * (back.stretches[0].lengthM + 300), 0.5));
    expect(back.stretches[3].straight, isFalse);
    expect(back.offPathsM, closeTo(600, 0.5));
  });

  test('back at the start, neither helper adds more', () {
    final b = TrexBuild()..start(east(0));
    b.add(TrexStretch.straight(east(0), east(500)));
    expect(b.canGoBackToStart, isFalse);
    expect(b.canReturnSameWay, isTrue);
    b.returnSameWay();
    expect(b.isBack, isTrue);
    expect(b.canReturnSameWay, isFalse);
    expect(b.canGoBackToStart, isFalse);
    for (var i = 0; i < 20; i++) {
      b.returnSameWay();
      b.backToStart(TrexStretch.straight(east(0), east(0)));
    }
    expect(b.stops, [east(0), east(500), east(0)]);
    expect(b.lengthM, closeTo(1000, 0.5));
  });

  test('a stop after coming back: the same way back goes to the start', () {
    final b = TrexBuild()..start(east(0));
    b.add(TrexStretch.straight(east(0), east(500)));
    b.returnSameWay();
    b.add(TrexStretch.straight(east(0), east(0, 300)));
    expect(b.isBack, isFalse);
    b.returnSameWay();
    expect(b.stops, [east(0), east(500), east(0), east(0, 300), east(0)]);
    expect(b.lengthM, closeTo(1600, 0.5));
  });

  test('back to start ends on the start, even when the way stops short', () {
    final b = TrexBuild()..start(east(0));
    b.add(TrexStretch.straight(east(0), east(500)));
    b.add(TrexStretch.straight(east(500), east(500, 500)));
    expect(b.canGoBackToStart, isTrue);
    b.backToStart(TrexStretch([east(500, 500), east(10, 10)], straight: false));
    expect(b.stops.last, east(0));
    expect(b.isBack, isTrue);
    expect(b.canReturnSameWay, isFalse);
    expect(b.canGoBackToStart, isFalse);
  });

  test('every step undone and redone', () {
    final b = TrexBuild()..start(east(0));
    b.add(TrexStretch.straight(east(0), east(100)));
    b.undo();
    expect(b.stops, [east(0)]);
    b.undo();
    expect(b.isEmpty, isTrue);
    expect(b.canUndo, isFalse);
    b.redo();
    b.redo();
    expect(b.stops, hasLength(2));
    expect(b.allStraight, isTrue);
  });

  test('the line marks its straight stretches', () {
    final b = TrexBuild()..start(east(0));
    b.add(TrexStretch([east(0), east(300, 50), east(600)], straight: false));
    b.add(TrexStretch.straight(east(600), east(1000)));
    expect(b.line.straight, [
      [false, false, true],
    ]);
    expect(b.line.straightM, closeTo(b.offPathsM, 0.01));
  });

  group('the last stretch again, another way', () {
    test('it is replaced, and its stop moves to where the new way ends', () {
      final b = TrexBuild()..start(east(0));
      b.add(TrexStretch.straight(east(0), east(500)));
      b.add(
        TrexStretch(
          [east(500), east(700, 80), east(950)],
          straight: false,
          asked: (to: east(1000), how: 'dirt'),
        ),
      );
      expect(b.stretches.last.asked, (to: east(1000), how: 'dirt'));
      b.replaceLast(
        TrexStretch.straight(
          east(500),
          east(1000),
          asked: (to: east(1000), how: null),
        ),
      );
      expect(b.stops, [east(0), east(500), east(1000)]);
      expect(b.stretches, hasLength(2));
      expect(b.stretches.last.straight, isTrue);
      expect(b.stretches.first.straight, isTrue, reason: 'the first is kept');
      b.undo();
      expect(b.stops.last, east(950), reason: 'one step to undo');
      expect(b.stretches.last.straight, isFalse);
    });

    test('the only stretch: the start moves onto the new way too', () {
      final b = TrexBuild()..start(east(0));
      b.add(TrexStretch.straight(east(0), east(500)));
      b.replaceLast(TrexStretch([east(15), east(480)], straight: false));
      expect(b.stops, [east(15), east(480)]);
    });

    test('a Trex that is back stays on its start', () {
      final b = TrexBuild()..start(east(0));
      b.add(TrexStretch.straight(east(0), east(500)));
      b.add(TrexStretch.straight(east(500), east(500, 500)));
      b.backToStart(TrexStretch.straight(east(500, 500), east(0)));
      b.replaceLast(
        TrexStretch([east(500, 500), east(12, 9)], straight: false),
      );
      expect(b.stops.last, east(0));
      expect(b.isBack, isTrue);
    });

    test('nothing built: nothing happens', () {
      final b = TrexBuild()..start(east(0));
      b.replaceLast(TrexStretch.straight(east(0), east(1)));
      expect(b.stops, [east(0)]);
      expect(b.canUndo, isTrue);
      expect(b.stretches, isEmpty);
    });

    test('the same way back is no stretch to find again', () {
      final b = TrexBuild()..start(east(0));
      b.add(
        TrexStretch(
          [east(0), east(300)],
          straight: false,
          asked: (to: east(300), how: 'hiking'),
        ),
      );
      b.returnSameWay();
      expect(b.stretches.last.asked, isNull);
      expect(b.stretches.first.asked, isNotNull);
    });
  });
}
