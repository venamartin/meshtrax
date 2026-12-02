import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';

const a277 = [0xA2, 0x77];
const r1312 = [0x13, 0x12];
const c0de = [0xC0, 0xDE];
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
    corridor([...a277, ...r1312], 30);
    corridor([...a277, ...c0de], 30);
    graph.observeContactHears(bobPk, '1312', snr: 9);
    graph.observeContactHears(bobPk, 'C0DE', snr: 2);

    graph.observeContactBest(bobPk, ['C0DE', '1312']);
    final routes = graph.findRoutes(bobPk);
    expect(endOf(routes.best), c0de, reason: 'their list says C0DE first');
    expect(endOf(routes.alternatives.first), r1312);

    graph.observeContactBest(bobPk, ['1312', 'C0DE']);
    expect(endOf(graph.findPath(bobPk)), r1312);
  });

  test('a list older than half an hour orders nothing', () {
    corridor([...a277, ...r1312], 30);
    corridor([...a277, ...c0de], 30);
    graph.observeContactHears(bobPk, '1312', snr: 9);
    graph.observeContactHears(bobPk, 'C0DE', snr: 2);
    final unordered = endOf(graph.findPath(bobPk));
    final other = unordered[0] == 0x13 ? 'C0DE' : '1312';

    graph.observeContactBest(bobPk, [other]);
    expect(endOf(graph.findPath(bobPk)), isNot(unordered));
    nowMillis += 31 * 60 * 1000;
    // Still proven ends, as before; only the order is gone.
    for (var i = 0; i < 4; i++) {
      graph.reportSendResult(path(a277), true);
    }
    expect(endOf(graph.findPath(bobPk)), unordered);
  });

  test('their own word leads only when it ends at a repeater on their '
      'list', () {
    corridor([...a277, ...r1312], 30);
    corridor([...a277, ...c0de], 30);
    graph.observeContactHears(bobPk, '1312', snr: 9);
    // Their packet came by C0DE, then A277: turned round, it ends at C0DE.
    graph.observeTheirWay(bobPk, path([...c0de, ...a277]), 2, snr: 4);
    final word = graph.findPath(bobPk) as RouteResult;
    expect(word.pathBytes, [...a277, ...c0de], reason: 'no list yet');

    graph.observeContactBest(bobPk, ['1312']);
    expect(endOf(graph.findPath(bobPk)), r1312,
        reason: 'they hear 1312, not C0DE');

    graph.observeContactBest(bobPk, ['C0DE', '1312']);
    expect((graph.findPath(bobPk) as RouteResult).pathBytes,
        [...a277, ...c0de]);
  });

  group('two chances', () {
    setUp(() {
      corridor([...a277, ...r1312], 30);
      graph.observeContactHears(bobPk, '1312', snr: 9);
      graph.observeContactHears(bobPk, 'F5EE', snr: 5);
    });

    test('a way past another repeater they hear goes first, rated with '
        'both chances', () {
      corridor([...a277, ...f5ee], 30);
      corridor([...f5ee, ...r1312], 30);
      final direct = graph.findPath(bobPk) as RouteResult;
      graph.observeContactBest(bobPk, ['1312', 'F5EE']);
      final twice = graph.findPath(bobPk) as RouteResult;
      expect(twice.pathBytes, [...a277, ...f5ee, ...r1312]);
      expect(twice.estDelivery, greaterThan(direct.estDelivery),
          reason: 'heard at F5EE, or else carried on and heard at 1312');
    });

    test('not when the way to the other one is much less likely to arrive',
        () {
      corridor([...a277, ...f5ee], 1);
      corridor([...f5ee, ...r1312], 1);
      graph.observeContactBest(bobPk, ['1312', 'F5EE']);
      expect((graph.findPath(bobPk) as RouteResult).pathBytes,
          [...a277, ...r1312]);
    });

    test('not without their list', () {
      corridor([...a277, ...f5ee], 30);
      corridor([...f5ee, ...r1312], 30);
      final route = graph.findPath(bobPk) as RouteResult;
      expect(route.pathBytes.length, 4, reason: 'A277 and 1312, no detour');
    });
  });
}
