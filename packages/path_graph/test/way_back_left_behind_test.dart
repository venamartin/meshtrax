import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';
const davePk = 'd0' 'd0' 'd0';
const a277 = [0xA2, 0x77];
const beef = [0xBE, 0xEF];
const f5ee = [0xF5, 0xEE];
const minute = 60 * 1000;

/// The radio's side of "I have moved" (owner, 2026-12-01; no position is
/// asked). A contact whose own radio answers sends its ACK by the way back
/// that radio stored, which ends at the repeater of mine my last delivery
/// to them left by, or their last packet came through. When this radio has
/// not heard that repeater for ten minutes while it hears others, a route
/// out would reach them and the ACK would not get back: a flood goes first
/// and teaches their radio the new way (the simulator's deaf-here run,
/// 2026-10-25).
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

  /// A send to Bob was delivered A277 → BEEF: his radio's way back ends at
  /// A277.
  void deliveredViaA277() => graph.reportSendResult(
      path([...a277, ...beef]), true,
      contactPubkey: bobPk);

  /// Where the radio is now F5EE answers a Discover, and F5EE reaches BEEF:
  /// a route out exists.
  void f5eeHearsMe() {
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'F5EE', uplinkSnr: 8)]);
    graph.observePath(path([...f5ee, ...beef]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
  }

  FloodReason? floodReason(String who) => switch (graph.findPath(who)) {
        FloodResult(:final reason) => reason,
        _ => null,
      };

  test('their way back ends at a repeater not heard for ten minutes while '
      'another is: flood first', () {
    deliveredViaA277();
    expect(graph.findPath(bobPk), isA<RouteResult>());

    advance(11 * minute);
    f5eeHearsMe();
    expect(floodReason(bobPk), FloodReason.wayBackLeftBehind);
  });

  // Final review, 2026-12-12: "others are heard" counted only repeaters
  // proved to hear this radio, so after a move to where none had proved
  // itself yet, the room's way back was never relearned.
  test('another heard, not yet proved to hear this radio, still shows the '
      'radio has moved', () {
    deliveredViaA277();
    advance(11 * minute);
    graph.observeRepeaterHeard('F5EE', rxSnr: 6);
    graph.observePath(path([...f5ee, ...beef]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    expect(floodReason(bobPk), FloodReason.wayBackLeftBehind);
  });

  test('heard within ten minutes, it is not left behind', () {
    deliveredViaA277();
    advance(9 * minute);
    f5eeHearsMe();
    expect(graph.findPath(bobPk), isA<RouteResult>());
  });

  test('hearing it again ends the flood', () {
    deliveredViaA277();
    advance(11 * minute);
    f5eeHearsMe();
    expect(floodReason(bobPk), FloodReason.wayBackLeftBehind);
    graph.observeRepeaterHeard('A277');
    expect(graph.findPath(bobPk), isA<RouteResult>());
  });

  // A277, unheard for 11 minutes, is silent and starts nothing
  // (dm-rules.md, Silent): the flood is not for their way back.
  test('a quiet radio has not moved: with no repeater heard it is no way '
      'back left behind', () {
    deliveredViaA277();
    advance(11 * minute);
    final result = graph.findPath(bobPk);
    expect(result, isA<FloodResult>());
    expect((result as FloodResult).reason,
        isNot(FloodReason.wayBackLeftBehind));
  });

  test('nothing known of their way back: unknown is not moved', () {
    deliveredViaA277();
    // Dave was only ever heard, through BEEF.
    graph.observePath(path(beef), 2,
        const ObservationOrigin.pubkeyConfirmed(davePk),
        lastHopHeard: false);
    advance(11 * minute);
    f5eeHearsMe();
    expect(floodReason(bobPk), FloodReason.wayBackLeftBehind);
    expect((graph.findPath(davePk) as RouteResult).pathBytes,
        [...f5ee, ...beef]);
  });

  // A MeshTrax phone answers on its own Pathfinder's route, told who
  // hears me now by the message itself: the way back its radio holds is
  // not what the answer rides on.
  test('a contact whose phone picks the way back itself is routed to', () {
    deliveredViaA277();
    advance(11 * minute);
    f5eeHearsMe();
    expect(graph.findPath(bobPk), isA<FloodResult>());

    graph.setPicksOwnWayBack(bobPk, true);
    expect((graph.findPath(bobPk) as RouteResult).pathBytes,
        [...f5ee, ...beef]);

    graph.setPicksOwnWayBack(bobPk, false);
    expect(floodReason(bobPk), FloodReason.wayBackLeftBehind);
  });

  test('their path reply to the flood names the new way: routed again', () {
    deliveredViaA277();
    advance(11 * minute);
    f5eeHearsMe();
    expect(floodReason(bobPk), FloodReason.wayBackLeftBehind);

    // The flood got through and their radio answered by F5EE.
    graph.reportSendResult(path([...f5ee, ...beef]), true,
        contactPubkey: bobPk, tally: false);
    expect((graph.findPath(bobPk) as RouteResult).pathBytes,
        [...f5ee, ...beef]);
  });

  test('the last repeater their packet came through is where their way '
      'back ends', () {
    // Bob's packet reached me BEEF → A277; no send of mine was delivered.
    graph.observeRepeaterHeard('A277');
    graph.observeTheirWay(bobPk, path([...beef, ...a277]), 2, snr: 5);

    advance(11 * minute);
    f5eeHearsMe();
    expect(floodReason(bobPk), FloodReason.wayBackLeftBehind);

    // His next packet comes through F5EE: his radio knows that way now.
    graph.observeTheirWay(bobPk, path([...beef, ...f5ee]), 2, snr: 5);
    expect(floodReason(bobPk), isNot(FloodReason.wayBackLeftBehind));
  });
}
