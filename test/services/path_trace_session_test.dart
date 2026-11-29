import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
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
  });
}
