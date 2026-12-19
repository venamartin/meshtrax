import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/path_trace_run.dart';
import 'package:meshtrax/services/path_trace_session.dart';
import 'package:path_graph/path_graph.dart';

// Owner, 2026-11-29: "Tap the destination; the way is filled in." One tap
// on a repeater names where the trace goes. With Pathfinder running and a
// route to it, the way out and back is Pathfinder's; otherwise, or once
// the user chooses the way, each tap adds the next repeater.
Contact _repeater(int a, int b, String name) => Contact(
      publicKey: Uint8List.fromList([a, b, ...List.filled(30, 0x11)]),
      name: name,
      type: advTypeRepeater,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 2,
      lastSeen: DateTime(2026, 11, 29),
    );

void main() {
  final hill = _repeater(0xA2, 0x77, 'Hill');
  final beef = _repeater(0xBE, 0xEF, 'Beef Ridge');
  final lost = _repeater(0xC0, 0xDE, 'Far Away');

  late PathGraph graph;

  setUp(() async {
    graph = PathGraph(NativeDatabase.memory(),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity('ab' * 32, 2);
    // A277 and BEEF each hear me, proven.
    graph.reportSendResult(Uint8List.fromList([0xA2, 0x77]), true);
    graph.reportSendResult(Uint8List.fromList([0xBE, 0xEF]), true);
  });

  tearDown(() => graph.dispose());

  PathTraceSession session({bool pathfinder = true}) => PathTraceSession(
        radioWidth: 2,
        graphOf: () => pathfinder ? graph : null,
      );

  test('with Pathfinder, one tap is where the trace goes and the way is '
      "Pathfinder's", () {
    final s = session();
    expect(s.ready, isFalse);
    s.tap(hill);
    expect(s.ownWay, isFalse);
    expect(s.picked.single.contact, hill);
    final plan = s.plan!;
    expect(plan.outHops, ['A277']);
    expect(plan.width, 2);
    expect(plan.roundTrip, isNotEmpty);
    expect(s.ready, isTrue);

    // Another tap changes where it goes; it does not add a stop.
    s.tap(beef);
    expect(s.picked.single.contact, beef);
    expect(s.plan!.outHops, ['BEEF']);
  });

  // Owner, 2026-12-18: the trace to AA77 went "A277,AA77" and never
  // answered: its way back was AA77 straight to me, heard only now and
  // then. A277,AA77,A277 answered at once.
  test('a repeater reached through another comes back through it, never '
      'straight to me', () {
    final aromas = _repeater(0xAA, 0x77, 'Aromas');
    Uint8List p(List<int> b) => Uint8List.fromList(b);
    for (var i = 0; i < 10; i++) {
      graph.observePath(p([0xAA, 0x77, 0xA2, 0x77]), 2,
          const ObservationOrigin.anonymous());
    }
    // Heard straight as often, Pathfinder's best way back is AA77 alone.
    for (var i = 0; i < 10; i++) {
      graph.observePath(p([0xAA, 0x77]), 2,
          const ObservationOrigin.anonymous());
    }
    expect((graph.findReturnPathFromRepeater('AA77') as RouteResult).pathBytes,
        [0xAA, 0x77]);
    final s = session();
    s.tap(aromas);
    final plan = s.plan!;
    expect(plan.outHops, ['A277', 'AA77']);
    expect(plan.backHops, ['A277']);
    expect(plan.roundTrip, [0xA2, 0x77, 0xAA, 0x77, 0xA2, 0x77]);
  });

  test('a repeater Pathfinder has no way to starts a way of the user\'s own',
      () {
    final s = session();
    s.tap(lost);
    expect(s.ownWay, isTrue);
    expect(s.plan, isNull);
    expect(s.picked.single.contact, lost);
    expect(s.ready, isTrue, reason: 'it is traced as tapped');
    s.tap(hill);
    expect(s.picked.map((p) => p.contact), [lost, hill]);
  });

  test('without Pathfinder every tap adds the next repeater of the way', () {
    final s = session(pathfinder: false);
    expect(s.pathfinderRuns, isFalse);
    s.tap(beef);
    s.tap(hill);
    expect(s.ownWay, isTrue);
    expect(s.plan, isNull);
    expect(s.ownPath, [0xBE, 0xEF, 0xA2, 0x77]);
    s.removeAt(0);
    expect(s.ownPath, [0xA2, 0x77]);
    s.removeAt(0);
    expect(s.ready, isFalse);
  });

  test('choosing the way myself keeps the repeater picked, and Pathfinder '
      'can be given it back', () {
    final s = session();
    s.tap(hill);
    s.chooseOwnWay();
    expect(s.ownWay, isTrue);
    expect(s.plan, isNull);
    expect(s.picked.single.contact, hill);
    s.tap(beef);
    expect(s.picked, hasLength(2));

    expect(s.letPathfinderChoose(), isTrue);
    expect(s.ownWay, isFalse);
    expect(s.picked.single.contact, beef, reason: 'the last one tapped');
    expect(s.plan, isNotNull);
  });

  test('Pathfinder is not given a way it does not have', () {
    final s = session();
    s.tap(hill);
    s.chooseOwnWay();
    s.tap(lost);
    expect(s.letPathfinderChoose(), isFalse);
    expect(s.ownWay, isTrue);
    expect(s.picked, hasLength(2), reason: 'nothing changed');
  });

  test('it tells its listeners of each change', () {
    final s = session();
    var told = 0;
    s.addListener(() => told++);
    s.tap(hill);
    s.chooseOwnWay();
    s.backSameWay = false;
    s.backSameWay = false;
    s.removeAt(0);
    expect(told, 4);
    expect(s.backSameWay, isFalse);
  });

  test('a guessed place is kept for the map, by the repeater', () {
    final s = session(pathfinder: false);
    s.tap(hill);
    expect(s.guesses, isEmpty);
    expect(s.picked.single.position, isNull);
    s.tap(beef, guessed: const LatLng(37.3, -122.0));
    expect(s.guesses, {beef.publicKeyHex: const LatLng(37.3, -122.0)});
    expect(s.picked.last.position, const LatLng(37.3, -122.0));
  });

  // Review of the first version, 2026-11-29.
  test('with a destination picked, a tap on one Pathfinder has no way to '
      'takes its place, and says why', () {
    final s = session();
    s.tap(hill);
    s.tap(lost);
    expect(s.picked.single.contact, lost,
        reason: 'not a way through the one before, which nobody chose');
    expect(s.ownWay, isTrue);
    expect(s.plan, isNull);
    expect(s.noWayTo, lost);
    s.tap(hill);
    expect(s.noWayTo, isNull, reason: 'the user has gone on from there');
    expect(s.picked.map((p) => p.contact), [lost, hill]);
  });

  test('with every stop removed it is as when the sheet opened', () {
    final s = session();
    s.tap(lost);
    s.removeAt(0);
    expect(s.ownWay, isFalse);
    expect(s.noWayTo, isNull);
    s.tap(hill);
    expect(s.plan, isNotNull, reason: "Pathfinder's way is offered again");
    expect(s.noWayTo, isNull);
  });

  // Owner, 2026-11-30: repeaters picked by hand, by a tap or by their code.
  test('a code typed goes into the way after the taps, at the radio width', () {
    final s = session(pathfinder: false);
    expect(s.ownWay, isTrue, reason: 'without Pathfinder the way is mine');
    s.tap(hill);
    s.addCode('beef', contact: beef);
    s.addCode('7F2E');
    expect(s.picked.map((p) => p.code), ['A277', 'BEEF', '7F2E']);
    expect(s.picked.last.contact, isNull);
    expect(s.picked.last.position, isNull);
    expect(s.ownPath, [0xA2, 0x77, 0xBE, 0xEF, 0x7F, 0x2E]);
    expect(s.ready, isTrue);
  });

  test("a code is not typed into Pathfinder's way", () {
    final s = session();
    s.addCode('BEEF');
    expect(s.picked, isEmpty, reason: 'the first pick is where it goes');
    s.tap(hill);
    s.addCode('BEEF');
    expect(s.picked.single.contact, hill);
  });

  test('a way the user chose to pick stays theirs with every stop removed, '
      'until Pathfinder is asked', () {
    final s = session();
    s.chooseOwnWay();
    expect(s.ownWay, isTrue);
    expect(s.ready, isFalse);
    s.addCode('BEEF', contact: beef);
    s.removeAt(0);
    expect(s.ownWay, isTrue);
    s.tap(hill);
    expect(s.plan, isNull, reason: 'a tap adds to the way, as before');
    s.removeAt(0);
    expect(s.letPathfinderChoose(), isTrue);
    expect(s.ownWay, isFalse);
    s.tap(hill);
    expect(s.plan, isNotNull);
  });

  test("Pathfinder can take over a way ending in a code typed", () {
    final s = session();
    s.chooseOwnWay();
    s.addCode('A277');
    expect(s.letPathfinderChoose(), isTrue);
    expect(s.plan!.outHops, ['A277']);
    expect(s.picked.single.code, 'A277');
  });

  test('removing the stop Pathfinder had no way to stops saying so', () {
    final s = session();
    s.tap(lost);
    expect(s.noWayTo, lost);
    s.chooseOwnWay();
    s.tap(hill);
    s.removeAt(0);
    expect(s.noWayTo, isNull);
    expect(s.picked.single.contact, hill);
  });

  test('the way shown is the way sent, also when Pathfinder stops', () {
    var running = true;
    final s = PathTraceSession(
      radioWidth: 2,
      graphOf: () => running ? graph : null,
    );
    s.tap(hill);
    final shown = s.plan!.roundTrip;
    running = false;
    expect(s.plan!.roundTrip, shown);
    expect(s.ready, isTrue, reason: 'the Trace button still sends it');
  });

  test('a room server may be tapped into a way: one with forwarding on '
      'passes a trace', () {
    final room = Contact(
      publicKey: Uint8List.fromList([0x3F, 0x77, ...List.filled(30, 0x11)]),
      name: 'Harbour Room',
      type: advTypeRoom,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 2,
      lastSeen: DateTime(2026, 11, 29),
    );
    final s = session(pathfinder: false);
    s.tap(hill);
    s.tap(room);
    expect(s.ownPath, [0xA2, 0x77, 0x3F, 0x77]);
  });

  test('one way out: nothing to pick, and every try goes by it', () {
    final s = session();
    s.tap(hill);
    expect(s.outWays, 1);
    expect(s.tries.map((t) => PathHelper.hopHex(t.path)).toSet(), hasLength(1));
  });

  // Owner, 2026-12-16: "Pathfinder has three choices on how to get to a
  // repeater, let people choose them in the there and back." Out and back
  // each picked; a way picked is traced every try.
  group("Pathfinder's three ways", () {
    final goat = _repeater(0x5C, 0xBB, 'Goat');
    Uint8List p(List<int> b) => Uint8List.fromList(b);

    // A277, BEEF and D00D each hear me and hear Goat, both ways.
    setUp(() {
      graph.reportSendResult(p([0xD0, 0x0D]), true);
      for (final door in [
        [0xA2, 0x77],
        [0xBE, 0xEF],
        [0xD0, 0x0D],
      ]) {
        for (final heard in [
          [...door, 0x5C, 0xBB],
          [0x5C, 0xBB, ...door],
        ]) {
          graph.observePath(
            p(heard),
            2,
            const ObservationOrigin.anonymous(),
            lastHopHeard: false,
          );
        }
        graph.observePath(
          p([0x5C, 0xBB, ...door]),
          2,
          const ObservationOrigin.anonymous(),
        );
      }
    });

    List<List<String>> outs(PathTraceSession s) => [
      for (final t in s.tries)
        PathHelper.getHops(
          t.path,
          stride: 2,
        ).take(t.outHops!).map(PathHelper.hopHex).toList(),
    ];

    test('three ways out and three back, Pathfinder\'s best first', () {
      final s = session();
      s.tap(goat);
      expect(s.outWays, 3);
      expect(s.backWays, 3);
      expect((s.outPick, s.backPick), (0, 0));
      final best = graph.findPathToRepeater('5CBB') as RouteResult;
      expect(s.plan!.out, best.pathBytes);
      final back = graph.findReturnPathFromRepeater('5CBB') as RouteResult;
      expect(s.plan!.back, back.pathBytes);
    });

    // Owner, 2026-12-18: the sheet lists each way by the repeaters it goes
    // through, as Pathfinder's screen does, so a pick shows what it is.
    test('the ways listed: the repeaters between, and how likely', () {
      final s = session();
      s.tap(goat);
      final best = graph.findPathToRepeater('5CBB') as RouteResult;
      expect(s.outWayList, hasLength(3));
      expect(s.outWayList.first.chance, closeTo(best.estDelivery, 1e-6));
      final doors = {for (final w in s.outWayList) w.between.single};
      expect(doors, {
        'A277',
        'BEEF',
        'D00D',
      }, reason: 'one door each, Goat itself left out');
      expect(s.outWayList.first.between, s.plan!.outHops.take(1));
      expect(s.backWayList, hasLength(3));
      expect(s.backWayList.first.between, s.plan!.backHops);
      s.pickBack(2);
      expect(s.plan!.backHops, s.backWayList[2].between);
    });

    test('which ways a trace went by, counted from 1', () {
      final s = session();
      s.tap(goat);
      expect(s.waysOf(s.tries.first), (out: 1, back: 1));
      expect(s.waysOf(s.tries.last), (
        out: 2,
        back: 1,
      ), reason: "nobody picked: the third try by Pathfinder's next way out");
      s.pickOut(2);
      s.pickBack(1);
      expect(s.waysOf(s.tries.first), (out: 3, back: 2));
      expect(
        s.waysOf(PathTraceWay(Uint8List.fromList([0x12, 0x34]), 2)),
        isNull,
      );
    });

    test('a way out and a way back picked are the plan, and listeners hear '
        'of it', () {
      final s = session();
      s.tap(goat);
      var told = 0;
      s.addListener(() => told++);
      final third = graph
          .findAlternativesToRepeater('5CBB')
          .map((r) => r.pathBytes)
          .last;
      s.pickOut(2);
      expect(s.outPick, 2);
      expect(s.plan!.out, third);
      s.pickBack(1);
      expect(s.backPick, 1);
      final bestBack = graph.findReturnPathFromRepeater('5CBB') as RouteResult;
      expect(s.plan!.back, isNot(bestBack.pathBytes));
      expect(s.plan!.back!.take(2), [0x5C, 0xBB], reason: 'back from Goat');
      expect(s.plan!.out, third, reason: 'the way out stays as picked');
      expect(told, 2);
      s.pickOut(3);
      s.pickBack(-1);
      expect((s.outPick, s.backPick), (2, 1), reason: 'no such way');
    });

    test('nobody picked: the best way twice, then the next; a way picked: '
        'that way every try', () {
      final s = session();
      s.tap(goat);
      final ways =
          [
            (graph.findPathToRepeater('5CBB') as RouteResult).pathBytes,
            ...graph.findAlternativesToRepeater('5CBB').map((r) => r.pathBytes),
          ].map(
            (b) => PathHelper.getHops(
              b,
              stride: 2,
            ).map(PathHelper.hopHex).toList(),
          );
      final distinct = {for (final w in ways) w.join(): w}.values.toList();
      expect(outs(s), [distinct[0], distinct[0], distinct[1]]);

      s.pickOut(2);
      expect(outs(s), [distinct[2], distinct[2], distinct[2]]);

      s.pickOut(0);
      expect(outs(s), [
        distinct[0],
        distinct[0],
        distinct[0],
      ], reason: 'the best, picked, is traced every try too');

      // Another repeater tapped: nobody has picked its ways yet.
      s.tap(goat);
      expect(outs(s), [distinct[0], distinct[0], distinct[1]]);
    });

    test('a way back picked is traced every try as well', () {
      final s = session();
      s.tap(goat);
      s.pickBack(2);
      final tries = s.tries.map((t) => PathHelper.hopHex(t.path)).toSet();
      expect(tries, {PathHelper.hopHex(s.plan!.roundTrip)});
    });

    test('the way picked goes with the way chosen by hand and back', () {
      final s = session();
      s.tap(goat);
      s.pickOut(1);
      s.chooseOwnWay();
      expect(s.outWays, 0);
      expect(s.letPathfinderChoose(), isTrue);
      expect(s.outPick, 0, reason: "Pathfinder's best again");
      expect(s.outWays, 3);
    });
  });

  // dm-rules.md, section 1, "Offline repeaters": "It starts no route,
  // carries none and ends none, a DM's, an ACK's or a trace's, until it is
  // seen again ... A trace to an offline repeater goes only by a way picked
  // by hand." The links are the real mesh's: A277→AD77→AA77, and
  // A277→F5EE→AA77.
  group('a repeater offline: unseen for 3 days of listening', () {
    final mountain = _repeater(0xAD, 0x77, 'Mountain');
    final far = _repeater(0xAA, 0x77, 'Far Ridge');
    late PathGraph offline;
    var nowMs = 0;

    setUp(() async {
      nowMs = DateTime.utc(2026, 12, 16, 9).millisecondsSinceEpoch;
      offline = PathGraph(NativeDatabase.memory(),
          now: () => DateTime.fromMillisecondsSinceEpoch(nowMs),
          config: const PathGraphConfig(newCodeConfirmMinutes: 0));
      await offline.init();
      offline.setRadioIdentity('ab' * 32, 2);
      for (var i = 0; i < 30; i++) {
        offline.observePath(
            Uint8List.fromList([0xA2, 0x77, 0xAD, 0x77, 0xAA, 0x77]), 2,
            const ObservationOrigin.anonymous(),
            messageId: 'ad77-$i', lastHopHeard: false);
      }
      for (var i = 0; i < 4; i++) {
        offline.observePath(
            Uint8List.fromList([0xA2, 0x77, 0xF5, 0xEE, 0xAA, 0x77]), 2,
            const ObservationOrigin.anonymous(),
            messageId: 'f5ee-$i', lastHopHeard: false);
      }
      offline.observeOwnEcho(Uint8List.fromList([0xA2, 0x77]), 2);
      // 72 hours of listening, AD77 never seen.
      for (var t = 0; t < 72 * 60; t += 5) {
        nowMs += 5 * 60 * 1000;
        for (final code in const [
          [0xA2, 0x77],
          [0xF5, 0xEE],
          [0xAA, 0x77],
        ]) {
          offline.observePath(Uint8List.fromList(code), 2,
              const ObservationOrigin.anonymous());
        }
      }
    });

    tearDown(() => offline.dispose());

    PathTraceSession session() =>
        PathTraceSession(radioWidth: 2, graphOf: () => offline);

    test('tapped, it gets no way of Pathfinder\'s: the way is picked by '
        'hand, and goes as tapped', () {
      final s = session();
      s.tap(mountain);
      expect(s.plan, isNull);
      expect(s.ownWay, isTrue);
      expect(s.ownPath, [0xAD, 0x77]);
      expect(s.ready, isTrue);
    });

    test("Pathfinder's way to another repeater goes round it", () {
      final s = session();
      s.tap(far);
      expect(s.plan!.outHops, ['A277', 'F5EE', 'AA77']);
    });

    test('a way picked by hand through it is kept', () {
      final s = session();
      s.chooseOwnWay();
      s.tap(hill);
      s.tap(mountain);
      s.tap(far);
      expect(s.ownPath, [0xA2, 0x77, 0xAD, 0x77, 0xAA, 0x77]);
    });
  });
}
