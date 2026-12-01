import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

// Where a route may start (owner, 2026-11-30 and 2026-12-01). Field,
// 2026-11-30: of routed sends by a first repeater heard in the two minutes
// before, 38 of 81 were passed on; by one that was not, 3 of 16. A repeater
// heard, or proving it hears this radio, in the last two minutes is one the
// radio is heard from now; a proven one stays so for ten minutes. While
// there is any, a route starts at one of them and nowhere else; with none,
// at any proven one.

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';
const minute = 60 * 1000;

const a277 = [0xA2, 0x77];
const beef = [0xBE, 0xEF];
const r1312 = [0x13, 0x12];

void main() {
  late PathGraph graph;
  var nowMillis = 1000000000;

  setUp(() async {
    nowMillis = 1000000000;
    graph = PathGraph(NativeDatabase.memory(),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
  });

  tearDown(() => graph.dispose());

  /// [hop] proved it hears me.
  void echo(List<int> hop) => graph.observeOwnEcho(path(hop), 2);

  /// I heard [hop]; nothing says it hears me.
  void heard(String hop) => graph.observeRepeaterHeard(hop);

  /// Bob's doorstep is 1312, one link from each of [starts].
  void bobBehind(List<List<int>> starts) {
    graph.observePath(path(r1312), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk),
        lastHopHeard: false);
    for (final start in starts) {
      graph.observePath(path([...start, ...r1312]), 2,
          const ObservationOrigin.anonymous(),
          lastHopHeard: false);
    }
  }

  String? firstHop() => switch (graph.findPath(bobPk)) {
        RouteResult(:final pathBytes) => pathBytes
            .take(2)
            .map((b) => b.toRadixString(16).padLeft(2, '0'))
            .join()
            .toUpperCase(),
        _ => null,
      };

  group('the two minute window', () {
    test('a repeater only heard starts a route while it is heard', () {
      heard('BEEF');
      bobBehind([beef]);
      final route = graph.findPath(bobPk) as RouteResult;
      expect(route.pathBytes, [...beef, ...r1312]);
      expect(route.egressProven, isFalse);
    });

    test('heard two minutes ago it may start, later it may not while '
        'another is heard', () {
      heard('A277');
      nowMillis += 2 * minute;
      heard('BEEF');
      expect(graph.startsRoutesNow('A277'), isTrue);

      nowMillis += minute;
      heard('BEEF');
      expect(graph.startsRoutesNow('A277'), isFalse);
      expect(graph.startsRoutesNow('BEEF'), isTrue);
    });
  });

  group('the ten minute window', () {
    test('a proven repeater stays a start for ten minutes after it was last '
        'heard', () {
      echo(a277);
      nowMillis += 10 * minute;
      heard('BEEF');
      expect(graph.startsRoutesNow('A277'), isTrue);

      nowMillis += minute;
      heard('BEEF');
      expect(graph.startsRoutesNow('A277'), isFalse);
    });

    test('hearing it counts like its proof', () {
      echo(a277);
      nowMillis += 8 * minute;
      heard('A277');
      nowMillis += 8 * minute;
      heard('BEEF');
      expect(graph.startsRoutesNow('A277'), isTrue);
    });

    test('heard passing on a routed packet of mine, it was heard', () {
      echo(a277);
      nowMillis += 11 * minute;
      heard('BEEF');
      expect(graph.startsRoutesNow('A277'), isFalse);
      graph.observePassedOn(path([...a277, ...r1312]), 2);
      expect(graph.startsRoutesNow('A277'), isTrue);
    });
  });

  group('no repeater heard', () {
    test('every proven repeater may start, and none only heard', () {
      echo(a277);
      heard('BEEF');
      nowMillis += 60 * minute;
      expect(graph.startsRoutesNow('A277'), isTrue);
      expect(graph.startsRoutesNow('BEEF'), isFalse);
    });

    test('nothing proven: the flood says so', () {
      heard('BEEF');
      bobBehind([beef]);
      nowMillis += 3 * minute;
      expect((graph.findPath(bobPk) as FloodResult).reason,
          FloodReason.noProvenEndpoint);
    });
  });

  group('the order starts are tried in', () {
    test('proven and heard in the last two minutes, before proven and heard '
        'longer ago, however heavy', () {
      for (var i = 0; i < 4; i++) {
        echo(a277);
      }
      bobBehind([a277, beef]);
      nowMillis += 5 * minute;
      echo(beef);
      expect(firstHop(), 'BEEF');
    });

    test('proven before only heard', () {
      echo(beef);
      bobBehind([a277, beef]);
      nowMillis += 5 * minute;
      for (var i = 0; i < 8; i++) {
        graph.observeRepeaterHeard('A277', rxSnr: 12);
      }
      expect(graph.startsRoutesNow('A277'), isTrue);
      expect(firstHop(), 'BEEF');
    });

    test('one that failed a send since its last proof, last', () {
      for (var i = 0; i < 4; i++) {
        echo(beef);
      }
      heard('A277');
      bobBehind([a277, beef]);
      expect(firstHop(), 'BEEF');
      graph.reportSendResult(path([...beef, ...r1312]), false);
      expect(firstHop(), 'A277', reason: 'even one only heard goes before it');
    });

    test('a later one is used where the earlier give no route', () {
      echo(a277); // heard now, and no way to Bob from it
      heard('BEEF');
      bobBehind([beef]);
      expect(firstHop(), 'BEEF');
    });
  });

  group('their own word', () {
    /// Bob's packet came 1312 → A277 to me: turned round, the way to him.
    void bobsPacketVia(List<int> last) =>
        graph.observeTheirWay(bobPk, path([...r1312, ...last]), 2, snr: 5);

    test('leads while its first repeater is one I am heard from', () {
      heard('A277');
      bobBehind([beef]);
      heard('BEEF');
      bobsPacketVia(a277);
      final route = graph.findPath(bobPk) as RouteResult;
      expect(route.pathBytes, [...a277, ...r1312]);
      expect(route.liveAgeMillis, 0);
    });

    test('steps aside when its first repeater is not heard now', () {
      heard('A277');
      bobBehind([beef]);
      bobsPacketVia(a277);
      nowMillis += 3 * minute;
      heard('BEEF');
      final route = graph.findPath(bobPk) as RouteResult;
      expect(route.pathBytes, [...beef, ...r1312]);
      expect(route.liveAgeMillis, isNull);
    });

    test('is over after ten minutes', () {
      echo(a277);
      bobBehind([beef]);
      echo(beef);
      bobsPacketVia(a277);
      expect(firstHop(), 'A277');
      nowMillis += 10 * minute;
      expect((graph.findPath(bobPk) as RouteResult).liveAgeMillis, isNotNull);
      nowMillis += minute;
      echo(a277);
      echo(beef);
      final route = graph.findPath(bobPk) as RouteResult;
      expect(route.pathBytes, [...beef, ...r1312]);
      expect(route.liveAgeMillis, isNull);
    });

    test('of two copies within three seconds, the one heard best is kept',
        () {
      echo(a277);
      echo(beef);
      graph.observeTheirWay(bobPk, path([...r1312, ...a277]), 2, snr: -4);
      nowMillis += 1000;
      graph.observeTheirWay(bobPk, path([...r1312, ...beef]), 2, snr: 6);
      nowMillis += 1000;
      graph.observeTheirWay(bobPk, path([...r1312, ...a277]), 2, snr: 2);
      expect(firstHop(), 'BEEF');
    });
  });
}
