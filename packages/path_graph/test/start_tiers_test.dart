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
const aa77 = [0xAA, 0x77];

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

  // Field, 2026-12-12: AA77, heard at +12 dB 47 times an hour, was last
  // proven 26 hours before. Its weight had faded out of the list, so every
  // DM went first by A277, heard at -6 dB, which never passed one on.
  group('a proven repeater heard now', () {
    test('leads one only heard, however old its proof', () {
      echo(aa77);
      bobBehind([aa77, a277]);
      nowMillis += 26 * 60 * minute;
      heard('AA77');
      heard('A277');
      final route = graph.findPath(bobPk) as RouteResult;
      expect(firstHop(), 'AA77');
      expect(route.egressProven, isTrue);
    });

    test('not heard lately, an old proof starts nothing while another is '
        'heard', () {
      echo(aa77);
      bobBehind([aa77, a277]);
      nowMillis += 26 * 60 * minute;
      heard('A277');
      expect(firstHop(), 'A277');
    });
  });

  // Field, 2026-12-12: A277, heard at -6 dB and never proven, started four
  // tries and passed none on, staying the start because it was the only one.
  group('a start never proven that stays silent', () {
    void silentTry() => graph.reportSendResult(path([...a277, ...r1312]),
        false, contactPubkey: bobPk, stride: 2, hopsHeard: 0);

    test('twice: it starts no more routes, and the DM floods', () {
      heard('A277');
      bobBehind([a277]);
      expect(firstHop(), 'A277');
      silentTry();
      expect(firstHop(), 'A277', reason: 'once may be a collision');
      silentTry();
      final result = graph.findPath(bobPk);
      expect(result, isA<FloodResult>());
      expect((result as FloodResult).reason, FloodReason.startsSilent);
    });

    test('a proven start is never held so', () {
      echo(aa77);
      heard('AA77');
      bobBehind([aa77]);
      graph.reportSendResult(path([...aa77, ...r1312]), false,
          contactPubkey: bobPk, stride: 2, hopsHeard: 0);
      graph.reportSendResult(path([...aa77, ...r1312]), false,
          contactPubkey: bobPk, stride: 2, hopsHeard: 0);
      expect(firstHop(), 'AA77');
    });

    // Second review, 2026-12-12: on a phone that cannot listen for its own
    // packets, two DMs to a contact who was off the air shut the only
    // start it had.
    test('failures nobody listened for never hold it', () {
      heard('A277');
      bobBehind([a277]);
      for (var i = 0; i < 3; i++) {
        graph.reportSendResult(path(a277), false,
            contactPubkey: bobPk, stride: 2, hopsHeard: null);
      }
      expect(
          graph
              .egressCandidates()
              .singleWhere((c) => c.repeaterHash == 'A277')
              .failedSinceProof,
          3,
          reason: 'charged as failures, which they are');
      expect(firstHop(), 'A277');
    });

    test('the flood says why, though a heavier start not heard lately was '
        'held first', () {
      echo(aa77);
      nowMillis += 11 * minute;
      heard('A277');
      bobBehind([a277]);
      silentTry();
      silentTry();
      final result = graph.findPath(bobPk);
      expect((result as FloodResult).reason, FloodReason.startsSilent);
    });
  });

  // Owner, 2026-12-12: "If you have a repeater next to you with 12db why
  // on Earth would you go to one that you can't reach or have hardly ever
  // reached?"
  group('their own word starts only at one of the best starts', () {
    test('their packet came by a repeater this radio only hears: the route '
        'starts at the one that proved it hears this radio', () {
      echo(aa77);
      heard('AA77');
      heard('A277');
      bobBehind([aa77, a277]);
      graph.observeTheirWay(bobPk, path([...r1312, ...a277]), 2, snr: 3);
      expect(firstHop(), 'AA77');
    });

    test('their packet came by the one that proved it hears this radio: '
        'their own word leads', () {
      echo(aa77);
      heard('AA77');
      bobBehind([aa77]);
      graph.observeTheirWay(bobPk, path([...r1312, ...aa77]), 2, snr: 3);
      expect(graph.findPath(bobPk), isA<RouteResult>());
      expect((graph.findPath(bobPk) as RouteResult).liveAgeMillis, isNotNull,
          reason: 'rule 3, their own word');
    });

    test('with no start proved, their own word leads as before', () {
      heard('A277');
      heard('BEEF');
      bobBehind([a277, beef]);
      graph.observeTheirWay(bobPk, path([...r1312, ...a277]), 2, snr: 3);
      expect(firstHop(), 'A277');
    });
  });

  group('another start proved itself', () {
    test('how long ago another repeater that may start a route proved it '
        'hears this radio, never the one named', () {
      echo(aa77);
      heard('A277');
      nowMillis += 20 * 1000;
      expect(graph.otherStartProvedAgo('A277'),
          const Duration(seconds: 20));
      expect(graph.otherStartProvedAgo('AA77'), isNull,
          reason: 'A277 only heard: it proved nothing');
    });

    test('one that failed a send since its proof is not counted', () {
      echo(aa77);
      graph.reportSendResult(path([...aa77, ...r1312]), false,
          contactPubkey: bobPk, stride: 2, hopsHeard: 0);
      expect(graph.otherStartProvedAgo('A277'), isNull);
    });
  });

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
