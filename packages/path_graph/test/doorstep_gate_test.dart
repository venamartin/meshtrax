import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

// Field 2026-10-17 (drive Aromas → San Jose): the home repeater started
// every route 40 km away. A failed one-hop route marked nothing down,
// Dijkstra never drops a source by weight and the ladder always tries the
// best route. What takes the start from a doorstep now (owner, 2026-11-30
// and 2026-12-01): a send that failed since its last proof puts it after
// the ones that have not failed, and while this radio hears repeaters, one
// it does not hear starts nothing.

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';
const minute = 60 * 1000;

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

  void echo(List<int> firstHop) => graph.observeOwnEcho(path(firstHop), 2);

  /// A link a → b, seen in that direction only.
  void corridor(List<int> a, List<int> b) => graph.observePath(
      path([...a, ...b]), 2, const ObservationOrigin.anonymous(),
      lastHopHeard: false);

  /// Bob's packets arrive through [hop].
  void bobVia(List<int> hop) => graph.observePath(
      path(hop), 2, const ObservationOrigin.pubkeyConfirmed(bobPk),
      lastHopHeard: false);

  /// A packet reached me with [hop] as its last repeater, from a repeater
  /// that is no way to Bob: a link heard one way is a link both ways.
  void heardLast(List<int> hop) => graph.observePath(
      path([0x87, 0x00, ...hop]), 2, const ObservationOrigin.anonymous());

  void failed(List<int> route) =>
      graph.reportSendResult(path(route), false, contactPubkey: bobPk);

  /// A corridor with delivery history: one failure's n+1 would make a
  /// passive link unusable on its own, which is not what is under test.
  void provenCorridor(List<int> route) {
    for (var i = 0; i < 5; i++) {
      graph.reportSendResult(path(route), true, contactPubkey: bobPk);
    }
  }

  String? firstHop() => switch (graph.findPath(bobPk)) {
        RouteResult(:final pathBytes) =>
          pathBytes.take(2).map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
        _ => null,
      };

  FloodReason? floodReason() => switch (graph.findPath(bobPk)) {
        FloodResult(:final reason) => reason,
        _ => null,
      };

  const a277 = [0xA2, 0x77];
  const beef = [0xBE, 0xEF];
  const r5b98 = [0x5B, 0x98];

  group('failures since the last proof', () {
    test('failed sends from my only doorstep are held against it, and it '
        'still starts the route', () {
      provenCorridor([...a277, ...r5b98]);
      expect(firstHop(), 'a277');

      failed([...a277, ...r5b98]);
      failed([...a277, ...r5b98]);
      expect(graph.egressCandidates().single.failedSinceProof, 2);
      expect(firstHop(), 'a277', reason: 'last of one is first');
      expect(graph.doorstepHold(graph.egressCandidates().single), isNull);
    });

    test('any proof resets the count', () {
      provenCorridor([...a277, ...r5b98]);
      failed([...a277, ...r5b98]);
      failed([...a277, ...r5b98]);
      expect(graph.egressCandidates().single.failedSinceProof, 2);

      echo(a277); // the flood's echo: it still hears me
      expect(graph.egressCandidates().single.failedSinceProof, 0);
      expect(firstHop(), 'a277');
    });

    test('another proven doorstep takes over only when it proved itself '
        'after the one in use last did', () {
      for (var i = 0; i < 4; i++) {
        echo(a277);
      }
      echo(beef);
      // Bob's doorstep 5B98 is off A277 and off BEEF alike, and a send
      // was delivered through it.
      bobVia(r5b98);
      nowMillis += 1000;
      graph.reportSendResult(path([...a277, ...r5b98]), true,
          contactPubkey: bobPk);
      corridor(beef, r5b98);
      expect(firstHop(), 'a277', reason: 'the one in use starts');

      // One failure moves nothing: a repeater that hears me often passes
      // a send on unheard (owner, 2026-12-12: "It happens a lot").
      failed([...a277, ...r5b98]);
      expect(firstHop(), 'a277');
      // A second in a row puts A277 in doubt, but BEEF's echo came before
      // A277's delivery: it has not proved itself since, and starts nothing.
      failed([...a277, ...r5b98]);
      expect(firstHop(), 'a277');
    });
  });

  group('not heard while I hear others', () {
    test('a doorstep I stop hearing stops starting routes: one packet from '
        'another repeater is enough', () {
      echo(a277);
      nowMillis += 1000;
      echo(beef);
      bobVia(r5b98);
      corridor(beef, r5b98);
      expect(firstHop(), 'beef');
      // A277 heard a minute later: BEEF goes silent first, so nobody takes
      // the start from A277 while it is silent (DM rules, In doubt).
      nowMillis += minute;
      heardLast(a277);

      nowMillis += 40 * minute;
      heardLast(a277);
      expect(graph.startsRoutesNow('BEEF'), isFalse);
      final held = graph.egressCandidates()
          .firstWhere((c) => c.repeaterHash == 'BEEF');
      expect(graph.doorstepHold(held), isNull,
          reason: 'not heard now is not a hold of the doorstep');
      expect(firstHop(), isNull);
      expect(floodReason(), FloodReason.noCorridor,
          reason: 'A277 starts, but has no corridor; never notHeardNow');
    });

    test('a proof keeps a doorstep alive even when I never hear it', () {
      echo(a277);
      echo(beef);
      bobVia(r5b98);
      corridor(beef, r5b98);

      nowMillis += 40 * minute;
      echo(beef); // it echoed my send; its own transmissions I never hear
      for (var i = 0; i < 3; i++) {
        heardLast(a277);
        nowMillis += minute;
      }
      expect(firstHop(), 'beef');
    });

    test('my only doorstep is never left behind: the clock is my own '
        'hearing', () {
      echo(beef);
      bobVia(r5b98);
      corridor(beef, r5b98);

      nowMillis += 3 * 60 * minute;
      for (var i = 0; i < 3; i++) {
        heardLast(beef);
        nowMillis += minute;
      }
      expect(firstHop(), 'beef');
    });

    test('a quiet mesh: both silent, neither starts a route', () {
      echo(a277);
      echo(beef);
      bobVia(r5b98);
      corridor(beef, r5b98);

      nowMillis += 3 * 60 * minute;
      expect(firstHop(), isNull);
    });
  });

  // What the app asks before it corrects a contact's way back to me: is
  // this the repeater my own routes start at, here and now?
  group('a repeater a route may start at now', () {
    // Owner, 2026-12-12: "Why on earth would I try and send a message
    // starting at a repeater I can hear but it can not hear me."
    test('one proven to hear me is; one I only hear never is', () {
      echo(a277);
      heardLast(beef);
      expect(graph.startsRoutesNow('A277'), isTrue);
      expect(graph.startsRoutesNow('a277'), isTrue);
      expect(graph.startsRoutesNow('BEEF'), isFalse, reason: 'heard, not proved');
      expect(graph.startsRoutesNow('5B98'), isFalse);

      // Nothing heard or proved for ten minutes: it is silent, and starts
      // nothing.
      nowMillis += 11 * minute;
      expect(graph.startsRoutesNow('A277'), isFalse);
      expect(graph.startsRoutesNow('BEEF'), isFalse);
    });

    test('silent, it lost the start to one that proved itself since; '
        'hearing it again gives the start no way back', () {
      echo(a277);
      expect(graph.startsRoutesNow('A277'), isTrue);
      nowMillis += 11 * minute;
      echo(beef);
      expect(graph.startsRoutesNow('A277'), isFalse);
      heardLast(a277);
      expect(graph.startsRoutesNow('A277'), isFalse);
    });

    test('failed sends do not stop it', () {
      provenCorridor([...a277, ...r5b98]);
      failed([...a277, ...r5b98]);
      failed([...a277, ...r5b98]);
      expect(graph.startsRoutesNow('A277'), isTrue);
    });
  });
}
