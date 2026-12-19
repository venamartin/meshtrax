import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';

const a277 = [0xA2, 0x77];
const r5b98 = [0x5B, 0x98];
const f477 = [0xF4, 0x77];
const f5ee = [0xF5, 0xEE];

// Owner, 2026-12-01: "the most important thing to know from whomever sends
// something, weather it is a meshtrax ACK or a meshtrax message DM is what
// repeaters the sender ... hears best"; "an extra bonus is if pathfinder
// can find a path that hits more than one at a time (only if possible)
// because of our sniffer". A contact's MeshTrax DM or ACK lists the
// repeaters its phone hears best, the best first.
void main() {
  late PathGraph graph;
  var nowMillis = 1000000000;

  void corridor(List<int> hops, int times) {
    for (var i = 0; i < times; i++) {
      graph.observePath(path(hops), 2, const ObservationOrigin.anonymous(),
          lastHopHeard: false, messageId: '$hops$i');
    }
  }

  setUp(() async {
    nowMillis = 1000000000;
    graph = PathGraph(NativeDatabase.memory(),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
    // A277 hears me.
    for (var i = 0; i < 4; i++) {
      graph.reportSendResult(path(a277), true);
    }
  });

  tearDown(() => graph.dispose());

  List<int> endOf(PathResult r) {
    final bytes = (r as RouteResult).pathBytes;
    return bytes.sublist(bytes.length - 2);
  }

  test('a route ends at the repeater they hear best, then their next', () {
    corridor([...a277, ...r5b98], 30);
    corridor([...a277, ...f477], 30);
    graph.observeContactHears(bobPk, '5B98', snr: 9);
    graph.observeContactHears(bobPk, 'F477', snr: 2);

    graph.observeContactBest(bobPk, ['F477', '5B98']);
    final routes = graph.findRoutes(bobPk);
    expect(endOf(routes.best), f477, reason: 'their list says F477 first');
    expect(endOf(routes.alternatives.first), r5b98);

    graph.observeContactBest(bobPk, ['5B98', 'F477']);
    expect(endOf(graph.findPath(bobPk)), r5b98);
  });

  // Owner, 2026-12-15: it leads until they send a newer one; no clock ends
  // its lead (dm-rules.md, "Where a route may end").
  test('a list older than half an hour still orders the ends', () {
    corridor([...a277, ...r5b98], 30);
    corridor([...a277, ...f477], 30);
    graph.observeContactHears(bobPk, '5B98', snr: 9);
    graph.observeContactHears(bobPk, 'F477', snr: 2);
    final unordered = endOf(graph.findPath(bobPk));
    final other = unordered[0] == 0x5B ? 'F477' : '5B98';

    graph.observeContactBest(bobPk, [other]);
    final ordered = endOf(graph.findPath(bobPk));
    expect(ordered, isNot(unordered));
    nowMillis += 31 * 60 * 1000;
    // A277 proves again, so the start is not silent.
    for (var i = 0; i < 4; i++) {
      graph.reportSendResult(path(a277), true);
    }
    expect(endOf(graph.findPath(bobPk)), ordered);
  });

  group('two chances', () {
    setUp(() {
      corridor([...a277, ...r5b98], 30);
      graph.observeContactHears(bobPk, '5B98', snr: 9);
      graph.observeContactHears(bobPk, 'F5EE', snr: 5);
    });

    // Simulator, 2026-12-17 (E1): on busy air a longer way to pick up a
    // second chance arrived less often, and later.
    test('a way past another repeater they hear goes no longer than the '
        'way it would replace', () {
      corridor([...a277, ...f5ee], 30);
      corridor([...f5ee, ...r5b98], 30);
      graph.observeContactBest(bobPk, ['5B98', 'F5EE']);
      final once = graph.findPath(bobPk) as RouteResult;
      expect(once.pathBytes, [...a277, ...r5b98],
          reason: 'A277,F5EE,5B98 is a repeater longer');
    });

    test('not when the way to the other one is much less likely to arrive',
        () {
      corridor([...a277, ...f5ee], 1);
      corridor([...f5ee, ...r5b98], 1);
      graph.observeContactBest(bobPk, ['5B98', 'F5EE']);
      expect((graph.findPath(bobPk) as RouteResult).pathBytes,
          [...a277, ...r5b98]);
    });

    test('not without their list', () {
      corridor([...a277, ...f5ee], 30);
      corridor([...f5ee, ...r5b98], 30);
      final route = graph.findPath(bobPk) as RouteResult;
      expect(route.pathBytes.length, 4,
          reason: 'their newest word names F5EE alone, a list of one: '
              'A277,F5EE, no detour by another of theirs');
    });
  });
}
