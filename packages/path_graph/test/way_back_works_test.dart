import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'e0' 'e0' 'e0';
const bobPk = 'b0' 'b0' 'b0';
const roomPk = 'c0' 'c0' 'c0';

// Repeaters of the owner's mesh, from his Pathfinder export (2026-12-02);
// every link below was heard there.
const a277 = [0xA2, 0x77];
const aa77 = [0xAA, 0x77];
const f5ee = [0xF5, 0xEE];
const beef = [0xBE, 0xEF];
const a377 = [0xA3, 0x77];

const minute = 60 * 1000;

/// Rule 2 and their way back (dm-rules.md, section 1). The repeater their
/// way back ends at is left behind when it has been neither heard nor
/// proved for 10 minutes, while other repeaters are heard in the last 2
/// minutes, and no routed DM or room post of theirs has reached this radio
/// itself in the last 10 minutes. Where it ends is taken from the newest
/// of: a routed packet of theirs heard with hops still to go (the last of
/// them), a flood of theirs (its last repeater), a delivered send of mine
/// (its first repeater). A flood of mine delivered with no path reply,
/// and a routed packet of theirs whose end this radio did not see, clear
/// it.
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

  void advance(int ms) => nowMillis += ms;

  void hear(String hash) => graph.observeRepeaterHeard(hash);

  /// A send to [who] was delivered A277 → AA77: their radio's way back
  /// ends at A277.
  void deliveredViaA277([String who = bobPk]) => graph
      .reportSendResult(path([...a277, ...aa77]), true, contactPubkey: who);

  /// Where the radio is now F5EE answers a Discover, and F5EE reaches AA77:
  /// a route out exists.
  void f5eeHearsMe() {
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'F5EE', uplinkSnr: 8)]);
    graph.observePath(
        path([...f5ee, ...aa77]), 2, const ObservationOrigin.anonymous(),
        lastHopHeard: false);
  }

  FloodReason? floodReason(String who) => switch (graph.findPath(who)) {
        FloodResult(:final reason) => reason,
        _ => null,
      };

  test('proved five minutes ago, it is not left behind though not heard', () {
    deliveredViaA277();
    advance(5 * minute);
    f5eeHearsMe();
    expect(floodReason(bobPk), isNot(FloodReason.wayBackLeftBehind));
  });

  test('another repeater counts as heard only in the last two minutes', () {
    deliveredViaA277();
    advance(6 * minute);
    f5eeHearsMe();
    advance(5 * minute);
    expect(floodReason(bobPk), isNot(FloodReason.wayBackLeftBehind),
        reason: 'F5EE answered five minutes ago; nothing heard since');
  });

  test(
      'a routed packet of theirs that reached this radio: their way back '
      'works for ten minutes', () {
    deliveredViaA277();
    advance(2 * minute);
    // One packet: heard passing on with A277 still to go, then the radio's
    // own copy, from A277.
    graph.observeTheirPassingCopy(bobPk, path(a277), 2, packetId: 'p');
    graph.observeTheirRoutedArrival(bobPk, packetId: 'p');
    advance(9 * minute);
    f5eeHearsMe();
    expect(floodReason(bobPk), isNot(FloodReason.wayBackLeftBehind),
        reason: 'their post reached this radio nine minutes ago');
    advance(minute + 1000);
    expect(floodReason(bobPk), FloodReason.wayBackLeftBehind,
        reason: 'ten minutes since it reached this radio, A277 unheard');
  });

  group('a passing copy of their routed packet', () {
    test('names where their way back ends: the last hop still to go', () {
      deliveredViaA277();
      graph.observeTheirPassingCopy(bobPk, path([...beef, ...f5ee]), 2,
          packetId: 'q');
      advance(11 * minute);
      f5eeHearsMe();
      expect(floodReason(bobPk), isNot(FloodReason.wayBackLeftBehind),
          reason: 'their way back ends at F5EE, which answered');
    });

    test('left unheard, that end is left behind', () {
      deliveredViaA277();
      hear('F5EE');
      graph.observeTheirPassingCopy(bobPk, path([...beef, ...f5ee]), 2,
          packetId: 'q');
      advance(11 * minute);
      hear('BEEF');
      hear('A277');
      expect(floodReason(bobPk), FloodReason.wayBackLeftBehind,
          reason: 'F5EE unheard for 11 minutes, BEEF and A277 heard');
    });

    // Review, 2026-12-16: only their packet reaching this radio itself
    // shows their way back works.
    test('heard passing on, it does not show their way back works', () {
      deliveredViaA277();
      hear('F5EE');
      advance(2 * minute);
      graph.observeTheirPassingCopy(bobPk, path([...beef, ...f5ee]), 2,
          packetId: 'q');
      advance(9 * minute);
      hear('BEEF');
      hear('A277');
      expect(floodReason(bobPk), FloodReason.wayBackLeftBehind,
          reason: 'F5EE unheard for 11 minutes; their packet was heard on its '
              'way, not arriving');
    });

    // Passes today, where the call files nothing: it pins that it never
    // will (a copy of theirs never says this radio hears its end).
    test('files nothing else', () {
      deliveredViaA277();
      hear('F5EE');
      advance(minute);
      final applied = graph.counters.observationsApplied;
      final f5eeHeard = graph
          .egressCandidates()
          .firstWhere((c) => c.repeaterHash == 'F5EE')
          .lastSeen;
      graph.observeTheirPassingCopy(bobPk, path([...beef, ...f5ee]), 2,
          packetId: 'q');
      final theirs = graph.ingressCandidates(bobPk).map((c) => c.repeaterHash);
      expect(theirs, isNot(contains('BEEF')));
      expect(theirs, isNot(contains('F5EE')));
      expect(theirs, isNot(contains(directHash)));
      expect(graph.liveRouteHops(bobPk), isNull);
      expect(
          graph
              .egressCandidates()
              .firstWhere((c) => c.repeaterHash == 'F5EE')
              .lastSeen,
          f5eeHeard);
      expect(graph.counters.observationsApplied, applied);
    });
  });

  test(
      'the newest of a delivery, a flood and a passing copy says where '
      'their way back ends', () {
    deliveredViaA277();
    advance(minute);
    // A flood of theirs, last through BEEF.
    graph.observeTheirWay(bobPk, path([...a377, ...beef]), 2, snr: 6);
    advance(11 * minute);
    hear('A277');
    hear('F5EE');
    expect(floodReason(bobPk), FloodReason.wayBackLeftBehind,
        reason: 'it ends at BEEF, unheard');

    // A routed packet of theirs passing on, F5EE still to go.
    graph.observeTheirPassingCopy(bobPk, path([...beef, ...f5ee]), 2,
        packetId: 'p');
    expect(floodReason(bobPk), isNot(FloodReason.wayBackLeftBehind),
        reason: 'it ends at F5EE, heard just now');
    advance(11 * minute);
    hear('A277');
    hear('BEEF');
    expect(floodReason(bobPk), FloodReason.wayBackLeftBehind,
        reason: 'it ends at F5EE, unheard');

    graph.observeTheirWay(bobPk, path([...a377, ...beef]), 2, snr: 6);
    expect(floodReason(bobPk), isNot(FloodReason.wayBackLeftBehind),
        reason: 'it ends at BEEF again, heard just now');
  });

  test('a room\x27s end holds only until its next routed packet', () {
    deliveredViaA277(roomPk);
    advance(minute);
    graph.observeTheirPassingCopy(roomPk, path(a277), 2, packetId: 'p1');
    advance(minute);
    graph.observeTheirPassingCopy(roomPk, path(aa77), 2, packetId: 'p2');
    advance(11 * minute);
    hear('A277');
    hear('F5EE');
    expect(floodReason(roomPk), FloodReason.wayBackLeftBehind,
        reason: 'its way back ends at AA77 now, unheard');
  });

  test('a flood of mine delivered with no path reply clears it', () {
    deliveredViaA277();
    advance(11 * minute);
    graph.reportFloodDelivered(bobPk);
    f5eeHearsMe();
    expect(floodReason(bobPk), isNot(FloodReason.wayBackLeftBehind),
        reason: 'unknown is not moved');
  });

  test('a routed packet of theirs heard only arriving clears it', () {
    deliveredViaA277();
    graph.observeTheirPassingCopy(bobPk, path(f5ee), 2, packetId: 'p1');
    advance(minute);
    // No copy of p2 was heard with hops still to go: its end is not seen.
    graph.observeTheirRoutedArrival(bobPk, packetId: 'p2');
    advance(10 * minute + 1000);
    hear('BEEF');
    expect(floodReason(bobPk), isNot(FloodReason.wayBackLeftBehind),
        reason: 'nothing is known of their way back: unknown is not moved');
  });
}
