import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const roomPk = 'c0' 'c0' 'c0';

const a277 = [0xA2, 0x77];
const f5ee = [0xF5, 0xEE];
const beef = [0xBE, 0xEF];

/// Field 2026-10-24 (indoors, Monterey Bay): F5EE heard the room and heard
/// this radio, the room did not hear F5EE. Four posts went out on F5EE and
/// none was answered; every flood that followed echoed via F5EE and reset
/// my own doorstep's failure count, so F5EE was tried again and again. The
/// contact's end now keeps its own count (owner, 2026-10-24).
///
/// What counts (owner, 2026-11-24: one missed ACK is no reason to drop a
/// learned route): a miss through the doorstep followed by a delivery that
/// came another way. Such a doorstep, and one with a miss the next delivery
/// has yet to settle, ends a route only after their other repeaters; it is
/// never shut out (owner, 2026-12-01).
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

  /// F5EE and A277 both hear me (proven). The room's advert came via BEEF,
  /// its replies since via F5EE (its doorstep now, heard-only, BEEF left
  /// as a fallback), and A277→BEEF is a known corridor to BEEF.
  void setupMesh() {
    graph.reportSendResult(path(f5ee), true);
    graph.reportSendResult(path(a277), true);
    graph.observePath(path([...a277, ...beef]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    graph.observePath(path(beef), 2,
        const ObservationOrigin.pubkeyConfirmed(roomPk),
        messageId: 'advert');
    for (final id in ['reply', 'post']) {
      graph.observePath(path(f5ee), 2,
          const ObservationOrigin.pubkeyConfirmed(roomPk),
          messageId: id);
    }
  }

  List<int> bytesOf(PathResult r) => (r as RouteResult).pathBytes;

  /// The best route and the one a message tries after it.
  List<List<int>> tries() {
    final routes = graph.findRoutes(roomPk);
    return [
      bytesOf(routes.best),
      for (final r in routes.alternatives.take(1)) r.pathBytes,
    ];
  }

  Candidate theirs(String hash) => graph
      .ingressCandidates(roomPk)
      .firstWhere((c) => c.repeaterHash == hash);

  /// A post went out on [route], F5EE was heard passing it on (so my own
  /// end is not in question), and no ACK came.
  void missed([List<int> route = f5ee]) => graph.reportSendResult(
      path(route), false,
      contactPubkey: roomPk, hopsHeard: 1);

  /// Twice a post missed through F5EE and then got through as a flood (a
  /// room sends no path reply, so by a way nobody named).
  void holdF5ee() {
    for (var i = 0; i < 2; i++) {
      missed();
      graph.reportFloodDelivered(roomPk);
    }
  }

  test('a miss through a doorstep: until a delivery settles it, their other '
      'repeater is tried first and it is still tried', () {
    setupMesh();
    expect(bytesOf(graph.findPath(roomPk)), f5ee, reason: 'one hop beats two');
    missed();
    expect(theirs('F5EE').failedSinceProof, 0,
        reason: 'a missed ACK by itself is held against nothing');
    expect(tries(), [
      [...a277, ...beef],
      f5ee,
    ]);
  });

  test('a miss not settled within fifteen minutes is forgotten', () {
    setupMesh();
    missed();
    expect(bytesOf(graph.findPath(roomPk)), [...a277, ...beef]);
    nowMillis += 9 * 60 * 1000;
    // Both of mine are still heard.
    graph.observeOwnEcho(path(f5ee), 2);
    graph.observeOwnEcho(path(a277), 2);
    nowMillis += 7 * 60 * 1000;
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  test('a miss through a doorstep and then a delivery another way: it is '
      'held against it, and it ends a route last', () {
    setupMesh();
    missed();
    missed();
    graph.reportFloodDelivered(roomPk);
    expect(theirs('F5EE').failedSinceProof, 1,
        reason: 'one delivery settles the misses before it once');

    expect(tries(), [
      [...a277, ...beef],
      f5ee,
    ], reason: 'F5EE ends a route after BEEF, and is not shut out');
  });

  test('a delivery on a route ending elsewhere counts like the flood', () {
    setupMesh();
    for (var i = 0; i < 2; i++) {
      missed();
      graph.reportSendResult(path([...a277, ...beef]), true,
          contactPubkey: roomPk);
    }
    expect(theirs('F5EE').failedSinceProof, 2);
  });

  test('a flood that got through by the same doorstep clears it: the '
      'misses were chance', () {
    setupMesh();
    missed();
    graph.reportFloodDelivered(roomPk);
    missed();
    missed();
    // Their path reply names the way the flood took: it ended at F5EE.
    graph.reportSendResult(path(f5ee), true,
        contactPubkey: roomPk, tally: false);
    graph.reportFloodDelivered(roomPk);
    expect(theirs('F5EE').failedSinceProof, 0);
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  test('a packet that never left my own doorstep says nothing about '
      'theirs', () {
    setupMesh();
    for (var i = 0; i < 2; i++) {
      graph.reportSendResult(path([...a277, ...f5ee]), false,
          contactPubkey: roomPk, hopsHeard: 0);
      graph.reportFloodDelivered(roomPk);
    }
    expect(theirs('F5EE').failedSinceProof, 0);
  });

  test('a miss from long before the delivery is not held against it', () {
    setupMesh();
    for (var i = 0; i < 2; i++) {
      missed();
      nowMillis += 16 * 60 * 1000;
      graph.reportFloodDelivered(roomPk);
    }
    expect(theirs('F5EE').failedSinceProof, 0);
  });

  test('the flooded ACK of a delivery through the doorstep puts it first '
      'again', () {
    setupMesh();
    holdF5ee();
    expect(bytesOf(graph.findPath(roomPk)), [...a277, ...beef]);
    // My flood got through and its ACK came back via F5EE: a delivery.
    graph.observeContactSender(roomPk, path(f5ee), 2,
        confirmed: true, deliveredAck: true);
    expect(theirs('F5EE').failedSinceProof, 0);
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  test('hearing them via the doorstep again does not put it first', () {
    setupMesh();
    holdF5ee();
    // The room's next reply arrives via F5EE: proves room→F5EE, not F5EE→room.
    graph.observePath(path(f5ee), 2,
        const ObservationOrigin.pubkeyConfirmed(roomPk),
        messageId: 'reply-2');

    expect(bytesOf(graph.findPath(roomPk)), [...a277, ...beef]);
  });

  test('a delivery through the doorstep puts it first again', () {
    setupMesh();
    holdF5ee();
    graph.reportSendResult(path(f5ee), true, contactPubkey: roomPk);

    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  test('my own echoes resetting my doorstep do not clear theirs', () {
    setupMesh();
    holdF5ee();
    // The flood rung's echo: F5EE heard me — true, and beside the point.
    graph.observeOwnEcho(path(f5ee), 2);

    expect(bytesOf(graph.findPath(roomPk)), [...a277, ...beef]);
  });

  test('their only doorstep, failed, still ends the route: no flood for it',
      () {
    graph.reportSendResult(path(f5ee), true);
    graph.reportSendResult(path(a277), true);
    graph.observePath(path(f5ee), 2,
        const ObservationOrigin.pubkeyConfirmed(roomPk),
        messageId: 'reply');
    holdF5ee();

    expect(theirs('F5EE').failedSinceProof, 2);
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  test('a live PATH route leads until a send on it fails; its end is then '
      'tried last', () {
    setupMesh();
    // The room's PATH reply names F5EE as the route my flood took: a live
    // route that leads for ten minutes, and one delivery proved through F5EE.
    graph.reportSendResult(path(f5ee), true, contactPubkey: roomPk, tally: false);
    final live = graph.findPath(roomPk) as RouteResult;
    expect(live.pathBytes, f5ee);
    expect(live.liveAgeMillis, 0);
    // A miss on another route ending at F5EE leaves it leading.
    missed([...a277, ...f5ee]);
    expect((graph.findPath(roomPk) as RouteResult).liveAgeMillis, 0);

    missed();
    final next = graph.findPath(roomPk) as RouteResult;
    expect(next.pathBytes, [...a277, ...beef]);
    expect(next.liveAgeMillis, isNull);
  });
}
