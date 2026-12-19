import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

// Field 2026-11-24 (at home, the repeater 30 m away, the contact at home
// too): one missed ACK and the next try was a flood, a second and every
// route to every contact was dropped for ten minutes. The ACK was missed
// because two radios sent at once, about one try in four. A failed try is
// now charged by where it broke, and what tells is this radio hearing its
// own packet passed on. A doorstep that is charged is tried after the ones
// that are not, and never shut out (owner, 2026-12-01).

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';
const minute = 60 * 1000;

const a277 = [0xA2, 0x77];
const beef = [0xBE, 0xEF];
const aa77 = [0xAA, 0x77];
const home = [...a277, ...aa77];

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
    // A route with a delivery record: one failure's count would make an
    // unproven link unusable by itself, which is not what is under test.
    for (var i = 0; i < 5; i++) {
      graph.reportSendResult(path(home), true, contactPubkey: bobPk);
    }
  });

  tearDown(() => graph.dispose());

  /// A try on [route] got no ACK, with [hopsHeard] of its hops heard
  /// passing it on.
  void missed(int? hopsHeard, [List<int> route = home]) =>
      graph.reportSendResult(path(route), false,
          contactPubkey: bobPk, hopsHeard: hopsHeard);

  String? firstHop() => switch (graph.findPath(bobPk)) {
        RouteResult(:final pathBytes) => pathBytes
            .take(2)
            .map((b) => b.toRadixString(16).padLeft(2, '0'))
            .join()
            .toUpperCase(),
        _ => null,
      };

  Candidate mine(String hash) =>
      graph.egressCandidates().firstWhere((c) => c.repeaterHash == hash);

  double estimate() => (graph.findPath(bobPk) as RouteResult).estDelivery;

  group('heard passing it on', () {
    test('however many ACKs are missed, my doorstep is not charged', () {
      for (var i = 0; i < 6; i++) {
        missed(1);
      }
      expect(mine('A277').failedSinceProof, 0);
      expect(firstHop(), 'A277');
      expect(graph.selfAdvice(), isNull);
    });

    test('it is a proof that it hears me, and pushes no other doorstep down',
        () {
      graph.observeOwnEcho(path(beef), 2);
      final before = mine('BEEF').weight;
      missed(null);
      expect(mine('A277').failedSinceProof, 1);

      graph.observePassedOn(path(home), 2);
      expect(mine('A277').failedSinceProof, 0);
      expect(mine('BEEF').weight, before);
    });

    test('where the radio knows its area, it is filed as heard here', () {
      nowMillis += 4 * minute;
      graph.setPlace('c1_1', const {});
      expect(graph.placesHere(), isEmpty,
          reason: 'nobody was heard hearing me here');
      graph.observePassedOn(path(home), 2);
      expect(graph.placesHere().keys, ['A277']);
      expect(firstHop(), 'A277');
    });

    test('a try heard passed on with no ACK is not known: nothing is held '
        'against a link at its timeout', () {
      final clean = estimate();
      missed(2);
      final carried = estimate();
      expect(carried, greaterThanOrEqualTo(clean),
          reason: 'A277 to AA77 carried it');

      missed(1);
      expect(estimate(), greaterThanOrEqualTo(carried),
          reason: 'whether it arrived is not known: their ACK, late, or '
              'their next DM settles it');
    });
  });

  group('listened for and not heard, the same packet sent twice', () {
    test('one silent try moves nothing: no doubt, no link tried, no end '
        'moved', () {
      final showings = graph
          .ingressCandidates(bobPk)
          .firstWhere((c) => c.repeaterHash == 'AA77')
          .showings;
      final end = graph.endInUse(bobPk);
      missed(0);
      expect(graph.selfAdvice(), isNull);
      expect(mine('A277').failedSinceProof, 1);
      expect(firstHop(), 'A277', reason: 'one silent try drops nothing');
      expect(
          graph.snapshot().edges[('A277', 'AA77')]!.failuresAt(nowMillis, 24),
          0,
          reason: 'no link was tried');
      expect(mine('A277').notHeard, 1);
      expect(
          graph
              .ingressCandidates(bobPk)
              .firstWhere((c) => c.repeaterHash == 'AA77')
              .showings,
          showings);
      expect(graph.endInUse(bobPk), end);
    });

    test('its Discover answer ends the doubt', () {
      missed(0);
      graph.observeDiscoverResults(
          [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 12)]);
      expect(graph.selfAdvice(), isNull);
      expect(mine('A277').failedSinceProof, 0);
    });

    // Simulator, 2026-12-17: a proof from before the misses says nothing
    // of now; with none since, a Discover settles the doubt.
    test('two misses in a row put the doorstep in doubt; a repeater proved '
        'before them takes nothing, and the doorstep\'s answer keeps it', () {
      for (var i = 0; i < 5; i++) {
        graph.observeOwnEcho(path(a277), 2);
      }
      // Bob is reachable from BEEF too, which proved itself after A277.
      nowMillis += 1000;
      for (var i = 0; i < 5; i++) {
        graph.reportSendResult(path([...beef, ...aa77]), true,
            contactPubkey: bobPk);
      }
      expect(firstHop(), 'A277');

      // Owner, 2026-12-12: a repeater that hears me often passes a send on
      // unheard. "It happens a lot."
      missed(0);
      expect(firstHop(), 'A277', reason: 'one miss moves nothing');
      missed(0);
      expect(graph.startState().inDoubt, isTrue);
      expect(graph.startState().inUse, 'A277',
          reason: "BEEF's proof came before the misses");

      nowMillis += 2000;
      graph.observeDiscoverResults(
          [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 12)]);
      expect(graph.startState().inDoubt, isFalse);
      expect(firstHop(), 'A277');
    });

    test('a doubt is not over after ten minutes: hearing the doorstep ends '
        'no doubt, only a proof does', () {
      missed(0);
      missed(0);
      for (var i = 0; i < 11; i++) {
        nowMillis += minute;
        graph.observeRepeaterHeard('A277');
      }
      expect(graph.startState().inDoubt, isTrue);
      expect(graph.startState().silent, isFalse);
      expect(graph.selfAdvice(), DiscoverReason.doorstepSilent);
    });
  });

  test('nobody could be listened for: charged as a whole, and my only '
      'doorstep still starts the route', () {
    missed(null);
    missed(null);
    expect(mine('A277').failedSinceProof, 2);
    expect(firstHop(), 'A277');
  });
}
