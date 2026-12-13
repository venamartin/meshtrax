import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

// Where a route may start: only at a repeater that has proved it hears this
// radio (owner, 2026-12-12: "Why on earth would I try and send a message
// starting at a repeater I can hear but it can not hear me. That makes zero
// sense."). Of those, one heard from now goes first (owner, 2026-11-30 and
// 2026-12-01; field, 2026-11-30: of routed sends by a first repeater heard
// in the two minutes before, 38 of 81 were passed on; by one that was not, 3
// of 16): heard, or proving it hears this radio, in the last two minutes; a
// proven one stays so for ten minutes.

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
    test('starts the route, however old its proof', () {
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
        'heard, and one only heard starts nothing either: it floods', () {
      echo(aa77);
      bobBehind([aa77, a277]);
      nowMillis += 26 * 60 * minute;
      heard('A277');
      expect(graph.findPath(bobPk), isA<FloodResult>());
    });
  });

  // Owner, 2026-12-12: "Why on earth would I try and send a message
  // starting at a repeater I can hear but it can not hear me." Field, the
  // same day: A277, heard at -6 dB and never proved, started four tries and
  // passed none on.
  group('a repeater this radio only hears never starts a route', () {
    test('heard loud and often: no route starts there; it floods', () {
      for (var i = 0; i < 8; i++) {
        graph.observeRepeaterHeard('A277', rxSnr: 12);
      }
      bobBehind([a277]);
      expect(graph.startsRoutesNow('A277'), isFalse);
      final result = graph.findPath(bobPk);
      expect((result as FloodResult).reason, FloodReason.noProvenEndpoint);
    });

    test('their packet came by it: still no route starts there', () {
      heard('A277');
      bobBehind([a277]);
      graph.observeTheirWay(bobPk, path([...r1312, ...a277]), 2, snr: 8);
      expect(graph.findPath(bobPk), isA<FloodResult>());
    });

    test('beside one that proved it hears this radio, the route starts at '
        'that one, whatever way their packet came', () {
      echo(aa77);
      heard('AA77');
      heard('A277');
      bobBehind([aa77, a277]);
      graph.observeTheirWay(bobPk, path([...r1312, ...a277]), 2, snr: 8);
      expect(firstHop(), 'AA77');
    });

    test('once it proves it hears this radio, it may', () {
      heard('A277');
      bobBehind([a277]);
      expect(graph.findPath(bobPk), isA<FloodResult>());
      echo(a277);
      expect(firstHop(), 'A277');
    });

    test('a proven start that stayed silent stays one, last', () {
      echo(aa77);
      heard('AA77');
      bobBehind([aa77]);
      for (var i = 0; i < 2; i++) {
        graph.reportSendResult(path([...aa77, ...r1312]), false,
            contactPubkey: bobPk, stride: 2, hopsHeard: 0);
      }
      expect(firstHop(), 'AA77');
    });

    // Rule audit, 2026-12-12: A277 heard a moment ago counted as "a start
    // heard now", so AA77, proven and not heard for 15 minutes, was held
    // back and the DM flooded.
    test('heard now, it holds back no repeater that proved it hears this '
        'radio', () {
      echo(aa77);
      bobBehind([aa77, a277]);
      nowMillis += 15 * minute;
      heard('A277');
      expect(firstHop(), 'AA77');
    });

    test('the flood says why: the one that proved it hears this radio has no '
        'way to them', () {
      echo(aa77);
      nowMillis += 11 * minute;
      heard('A277');
      bobBehind([a277]);
      final result = graph.findPath(bobPk);
      expect((result as FloodResult).reason, FloodReason.noCorridor);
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

    test('one silent twice since its proof is not counted; once, it is', () {
      echo(aa77);
      void silent() => graph.reportSendResult(path([...aa77, ...r1312]), false,
          contactPubkey: bobPk, stride: 2, hopsHeard: 0);
      silent();
      expect(graph.otherStartProvedAgo('A277'), isNotNull);
      silent();
      expect(graph.otherStartProvedAgo('A277'), isNull);
    });
  });

  group('the ten minute window', () {
    test('a proven repeater stays a start for ten minutes after it was last '
        'heard', () {
      echo(a277);
      nowMillis += 10 * minute;
      echo(beef);
      expect(graph.startsRoutesNow('A277'), isTrue);

      nowMillis += minute;
      echo(beef);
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
      echo(beef);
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

    test('one that failed a send since its last proof, last, and still '
        'before any only heard', () {
      for (var i = 0; i < 4; i++) {
        echo(beef);
      }
      for (var i = 0; i < 8; i++) {
        graph.observeRepeaterHeard('A277', rxSnr: 12);
      }
      bobBehind([a277, beef]);
      expect(firstHop(), 'BEEF');
      graph.reportSendResult(path([...beef, ...r1312]), false);
      expect(firstHop(), 'BEEF');
    });

    test('a later one is used where the earlier give no route', () {
      echo(beef);
      bobBehind([beef]);
      nowMillis += 5 * minute;
      echo(a277); // heard now, and no way to Bob from it
      expect(firstHop(), 'BEEF');
    });
  });

}
