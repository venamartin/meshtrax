import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/services/path_trace_run.dart';
import 'package:meshtrax/services/trace_stalls.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Owner, 2026-11-29: "Many many times the trace route does not work on the
// first try ... Maybe we automatically retry on paths that Pathfinder
// suggested." Up to three tries, each a new packet; an answer to any of
// them counts, also one that comes late.
class _Radio {
  final frames = StreamController<Uint8List>.broadcast(sync: true);
  final sent = <Uint8List>[];
  final tags = <int>[];

  int tagOf(int send) =>
      ByteData.sublistView(sent[send]).getUint32(1, Endian.little);

  /// RESP_CODE_SENT for send number [send], with the radio's wait.
  void took(int send, {int waitMs = 5000}) => frames.add(Uint8List.fromList([
        respCodeSent,
        0,
        ...(ByteData(8)
              ..setUint32(0, tagOf(send), Endian.little)
              ..setUint32(4, waitMs, Endian.little))
            .buffer
            .asUint8List(),
      ]));

  /// PUSH_CODE_TRACE_DATA answering send number [send]: the path it was
  /// given at 2-byte codes, and a level for each hop and one more.
  void answer(int send, {List<int>? levels}) {
    final path = sent[send].sublist(10);
    final hops = path.length ~/ 2;
    frames.add(Uint8List.fromList([
      pushCodeTraceData,
      0,
      path.length,
      1, // 2-byte codes
      ...sent[send].sublist(1, 5),
      0, 0, 0, 0,
      ...path,
      ...(levels ?? List.filled(hops + 1, 8)),
    ]));
  }
}

final _best = PathTraceWay(Uint8List.fromList([0xBE, 0xEF, 0xA2, 0x77]), 2);
final _next = PathTraceWay(Uint8List.fromList([0x10, 0x00, 0xA2, 0x77]), 2);

void main() {
  PathTraceRun run(
    _Radio radio,
    FakeAsync async, {
    List<PathTraceWay>? ways,
    TraceStalls? stalls,
  }) {
    final r = PathTraceRun(
      frames: radio.frames.stream,
      send: radio.sent.add,
      ways: ways ?? [_best, _best, _next],
      onTag: radio.tags.add,
      stalls: stalls,
      random: Random(7),
      clock: () => DateTime(2026, 11, 29).add(async.elapsed),
    );
    return r;
  }

  test('answered on the first try: reached, with a level for every link',
      () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async);
      expect(r.state, PathTraceRunState.trying);
      expect(r.tryNumber, 1);
      expect(radio.sent.single[0], cmdSendTracePath);
      expect(radio.sent.single.sublist(10), _best.path);
      radio.took(0);
      async.elapse(const Duration(milliseconds: 2100));
      radio.answer(0, levels: [24, -8, 16]); // +6, -2, +4 dB

      expect(r.state, PathTraceRunState.reached);
      final a = r.answer!;
      expect(a.hops, ['BEEF', 'A277']);
      expect(a.levels, [6, -2, 4]);
      expect(a.tryNumber, 1);
      expect(a.took, const Duration(milliseconds: 2100));
      expect(a.late, isFalse);
      async.elapse(const Duration(minutes: 5));
      expect(radio.sent, hasLength(1), reason: 'no more tries');
      r.dispose();
    });
  });

  test('no answer: tried again as a new packet, the third time by the next '
      'way', () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async);
      radio.took(0);
      async.elapse(const Duration(seconds: 5));
      expect(r.tryNumber, 2);
      expect(radio.sent, hasLength(2));
      expect(radio.sent[1].sublist(10), _best.path);
      expect(radio.tagOf(1), isNot(radio.tagOf(0)),
          reason: 'a repeater drops a packet it has passed on');
      radio.took(1);
      async.elapse(const Duration(seconds: 5));
      expect(r.tryNumber, 3);
      expect(radio.sent[2].sublist(10), _next.path);
      expect(r.way, same(_next));
      expect(radio.tags, [radio.tagOf(0), radio.tagOf(1), radio.tagOf(2)],
          reason: 'each tag is told, so Pathfinder knows the answer for mine');

      radio.took(2);
      async.elapse(const Duration(seconds: 5));
      expect(r.state, PathTraceRunState.noAnswer);
      expect(r.tryNumber, 3);
      expect(radio.sent, hasLength(3));
      r.dispose();
    });
  });

  test('an answer to an earlier try during a later one is the answer', () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async);
      radio.took(0);
      async.elapse(const Duration(seconds: 5));
      radio.took(1);
      async.elapse(const Duration(seconds: 2));
      radio.answer(0);
      expect(r.state, PathTraceRunState.reached);
      expect(r.answer!.tryNumber, 1);
      expect(r.answer!.took, const Duration(seconds: 7));
      expect(r.answer!.late, isFalse);
      async.elapse(const Duration(minutes: 5));
      expect(radio.sent, hasLength(2), reason: 'the third try is not sent');
      r.dispose();
    });
  });

  test('an answer within a minute of giving up replaces "no answer"', () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async, ways: [_best]);
      var told = 0;
      r.addListener(() => told++);
      radio.took(0);
      async.elapse(const Duration(seconds: 5));
      expect(r.state, PathTraceRunState.noAnswer);
      async.elapse(const Duration(seconds: 40));
      radio.answer(0);
      expect(r.state, PathTraceRunState.reached);
      expect(r.answer!.late, isTrue);
      expect(r.answer!.took, const Duration(seconds: 45));
      expect(told, 2);
      r.dispose();
    });
  });

  test('after that minute it is over', () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async, ways: [_best]);
      radio.took(0);
      async.elapse(const Duration(seconds: 5));
      async.elapse(const Duration(seconds: 61));
      radio.answer(0);
      expect(r.state, PathTraceRunState.noAnswer);
      r.dispose();
    });
  });

  test("someone else's trace, and a DM's own SENT, change nothing", () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async, ways: [_best]);
      // RESP_CODE_SENT of a DM: an ACK code where the tag would be.
      radio.frames.add(Uint8List.fromList(
          [respCodeSent, 0, 1, 2, 3, 4, 0x10, 0x27, 0, 0]));
      async.elapse(const Duration(seconds: 12));
      expect(r.state, PathTraceRunState.trying,
          reason: 'still on its own wait, not the 10 s of that frame');
      // A trace with another tag.
      radio.frames.add(Uint8List.fromList([
        pushCodeTraceData, 0, 2, 1, 9, 9, 9, 9, 0, 0, 0, 0, 0xBE, 0xEF, 8, 8,
      ]));
      expect(r.state, PathTraceRunState.trying);
      r.dispose();
    });
  });

  test('the radio never says it took the try: the next goes after the wait',
      () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async, ways: [_best, _best]);
      async.elapse(const Duration(seconds: 29));
      expect(radio.sent, hasLength(1));
      async.elapse(const Duration(seconds: 2));
      expect(radio.sent, hasLength(2));
      r.dispose();
    });
  });

  test('an error, then "taken": the error was not this try\'s', () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async, ways: [_best, _best]);
      radio.frames.add(Uint8List.fromList([respCodeErr, 2]));
      radio.took(0);
      async.elapse(const Duration(seconds: 1));
      expect(radio.sent, hasLength(1));
      expect(r.tryNumber, 1);
      r.dispose();
    });
  });

  test('an error and no "taken": the next try goes after a moment', () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async, ways: [_best, _best]);
      radio.frames.add(Uint8List.fromList([respCodeErr, 2]));
      expect(radio.sent, hasLength(1), reason: 'its "taken" may follow');
      async.elapse(const Duration(milliseconds: 600));
      expect(radio.sent, hasLength(2));
      expect(r.tryNumber, 2);
      r.dispose();
    });
  });

  test('every try refused: not sent, and no answer waited for', () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async, ways: [_best, _best]);
      for (var i = 0; i < 2; i++) {
        radio.frames.add(Uint8List.fromList([respCodeErr, 2]));
        async.elapse(const Duration(milliseconds: 600));
      }
      expect(r.state, PathTraceRunState.notSent);
      expect(r.notSent, PathTraceNotSent.refused);
      expect(radio.frames.hasListener, isFalse);
      r.dispose();
    });
  });

  test('3-byte codes: a trace cannot carry them, nothing is sent', () {
    fakeAsync((async) {
      final radio = _Radio();
      final wide = PathTraceWay(Uint8List.fromList([1, 2, 3]), 3);
      final r = run(radio, async, ways: [wide, wide, wide]);
      expect(radio.sent, isEmpty);
      expect(r.state, PathTraceRunState.notSent);
      expect(r.notSent, PathTraceNotSent.width);
      r.dispose();
    });
  });

  test('not connected: not sent, said at once', () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = PathTraceRun(
        frames: radio.frames.stream,
        send: (_) async => throw StateError('not connected'),
        ways: [_best, _best, _next],
        random: Random(7),
      );
      async.flushMicrotasks();
      expect(r.state, PathTraceRunState.notSent);
      expect(r.notSent, PathTraceNotSent.offline);
      r.dispose();
    });
  });

  test('the answer carries the way of its own try, not of the last', () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async);
      radio.took(0);
      async.elapse(const Duration(seconds: 6));
      radio.took(1);
      async.elapse(const Duration(seconds: 6));
      expect(r.tryNumber, 3);
      expect(r.way.path, _next.path);
      radio.answer(0);
      expect(r.answer!.tryNumber, 1);
      expect(r.answer!.way.path, _best.path);
      r.dispose();
    });
  });

  test('disposed, it sends nothing more and hears nothing', () {
    fakeAsync((async) {
      final radio = _Radio();
      final r = run(radio, async);
      radio.took(0);
      r.dispose();
      async.elapse(const Duration(minutes: 5));
      expect(radio.sent, hasLength(1));
      expect(radio.frames.hasListener, isFalse);
    });
  });

  // Two 2-byte codes and a radio wait of 2000 ms: an airtime of 42 ms, so
  // legs of 315 ms with no stall on the way (TimeoutHelper.traceLegsMs).
  group('with this phone\'s answered traces', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test(
      'a try waits for one stall on the way, not just the radio\'s wait',
      () {
        fakeAsync((async) {
          final radio = _Radio();
          final r = run(radio, async, stalls: TraceStalls(prefs));
          radio.took(0, waitMs: 2000);
          async.elapse(const Duration(milliseconds: 4800));
          expect(radio.sent, hasLength(1));
          async.elapse(const Duration(milliseconds: 100));
          expect(radio.sent, hasLength(2), reason: '500 + 315 + 4000 ms');
          r.dispose();
        });
      },
    );

    test('a slower mesh seen waits longer', () {
      fakeAsync((async) {
        final stalls = TraceStalls(prefs)..add(9000);
        final radio = _Radio();
        final r = run(radio, async, stalls: stalls);
        radio.took(0, waitMs: 2000);
        async.elapse(const Duration(milliseconds: 9800));
        expect(radio.sent, hasLength(1));
        async.elapse(const Duration(milliseconds: 100));
        expect(radio.sent, hasLength(2), reason: '500 + 315 + 9000 ms');
        r.dispose();
      });
    });

    test('an answer adds its stall: how much longer than its legs it took', () {
      fakeAsync((async) {
        final stalls = TraceStalls(prefs);
        final radio = _Radio();
        final r = run(radio, async, stalls: stalls);
        radio.took(0, waitMs: 2000);
        async.elapse(const Duration(milliseconds: 1500));
        radio.answer(0);
        expect(r.state, PathTraceRunState.reached);
        expect(stalls.stallsMs, [1500 - 315]);
        r.dispose();
      });
    });
  });
}
