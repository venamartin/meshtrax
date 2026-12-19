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
/// As it stands (dm-rules.md, "Where a route may end"): only news from them
/// moves an end, a newer list or a showing. A try with no ACK moves no end:
/// their ACK comes back on their own route, not on mine. So a miss through
/// their end in use is held against nothing of theirs.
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

  /// F5EE and A277 both hear me (proven), A277 a second after F5EE. The
  /// room's advert came via BEEF, its replies since via F5EE (its end in
  /// use now: two packets BEEF did not hear first), and A277→BEEF is a known
  /// corridor to BEEF.
  void setupMesh() {
    graph.reportSendResult(path(f5ee), true);
    nowMillis += 1000;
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

  /// The room's end in use and its best route are what they were.
  void unchanged() {
    expect(graph.endInUse(roomPk), 'F5EE');
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
    expect(tries(), [
      f5ee,
      [...a277, ...beef],
    ]);
  }

  test('a miss through their end in use moves no end', () {
    setupMesh();
    expect(bytesOf(graph.findPath(roomPk)), f5ee, reason: 'one hop beats two');
    missed();
    unchanged();
  });

  test('a miss through it, then sixteen minutes, moves no end', () {
    setupMesh();
    missed();
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
    nowMillis += 9 * 60 * 1000;
    // Both of mine are still heard.
    graph.observeOwnEcho(path(f5ee), 2);
    graph.observeOwnEcho(path(a277), 2);
    nowMillis += 7 * 60 * 1000;
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  test('misses through it and then a flood delivered with no path reply '
      'move no end', () {
    setupMesh();
    missed();
    missed();
    graph.reportFloodDelivered(roomPk);
    unchanged();
  });

  test('a delivery on a route ending elsewhere shows that end; an equal '
      'share does not take it', () {
    setupMesh();
    missed();
    graph.reportSendResult(path([...a277, ...beef]), true,
        contactPubkey: roomPk);
    expect(graph.endInUse(roomPk), 'F5EE',
        reason: 'BEEF and F5EE both 3 of 6');
    missed();
    graph.reportSendResult(path([...a277, ...beef]), true,
        contactPubkey: roomPk);
    expect(graph.endInUse(roomPk), 'BEEF',
        reason: 'it showed after F5EE last did, with a better share');
  });

  test('a path reply shows the end my flood reached them by', () {
    setupMesh();
    final before = graph
        .ingressCandidates(roomPk)
        .firstWhere((c) => c.repeaterHash == 'F5EE')
        .showings;
    missed();
    graph.reportFloodDelivered(roomPk);
    missed();
    missed();
    // Their path reply names the way the flood took: it ended at F5EE.
    graph.reportSendResult(path(f5ee), true,
        contactPubkey: roomPk, tally: false);
    graph.reportFloodDelivered(roomPk);
    expect(
        graph
            .ingressCandidates(roomPk)
            .firstWhere((c) => c.repeaterHash == 'F5EE')
            .showings,
        before + 1);
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  // Passes today too: a silent try never left my doorstep.
  test('a packet that never left my own doorstep says nothing about '
      'theirs', () {
    setupMesh();
    for (var i = 0; i < 2; i++) {
      graph.reportSendResult(path([...a277, ...f5ee]), false,
          contactPubkey: roomPk, hopsHeard: 0);
      graph.reportFloodDelivered(roomPk);
    }
    expect(graph.endInUse(roomPk), 'F5EE');
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  // Passes today too: a miss older than fifteen minutes was never held.
  test('a miss from long before the delivery moves no end', () {
    setupMesh();
    for (var i = 0; i < 2; i++) {
      missed();
      nowMillis += 16 * 60 * 1000;
      graph.reportFloodDelivered(roomPk);
    }
    expect(graph.endInUse(roomPk), 'F5EE');
  });

  test('the flooded ACK of a delivery through it keeps it first', () {
    setupMesh();
    holdF5ee();
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
    // My flood got through and its ACK came back via F5EE: a delivery.
    graph.observeContactSender(roomPk, path(f5ee), 2,
        confirmed: true);
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  test('their next packet via it shows it again', () {
    setupMesh();
    holdF5ee();
    // The room's next reply arrives via F5EE.
    graph.observePath(path(f5ee), 2,
        const ObservationOrigin.pubkeyConfirmed(roomPk),
        messageId: 'reply-2');

    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  test('a delivery through it keeps it first', () {
    setupMesh();
    holdF5ee();
    expect(bytesOf(graph.findPath(roomPk)), f5ee);
    graph.reportSendResult(path(f5ee), true, contactPubkey: roomPk);

    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  test('my own echoes move none of their ends', () {
    setupMesh();
    holdF5ee();
    // The flood rung's echoes: F5EE and then A277 heard me — true, and
    // beside the point. A277, proved since F5EE did, still starts the next
    // try.
    graph.observeOwnEcho(path(f5ee), 2);
    nowMillis += 1000;
    graph.observeOwnEcho(path(a277), 2);

    unchanged();
  });

  test('their only doorstep, missed, still ends the route: no flood for it',
      () {
    graph.reportSendResult(path(f5ee), true);
    nowMillis += 1000;
    graph.reportSendResult(path(a277), true);
    graph.observePath(path(f5ee), 2,
        const ObservationOrigin.pubkeyConfirmed(roomPk),
        messageId: 'reply');
    holdF5ee();

    expect(bytesOf(graph.findPath(roomPk)), f5ee);
  });

  test('the end a path reply showed leads though sends to it fail', () {
    setupMesh();
    // The room's PATH reply names F5EE as the route my flood took.
    graph.reportSendResult(path(f5ee), true,
        contactPubkey: roomPk, tally: false);
    expect((graph.findPath(roomPk) as RouteResult).pathBytes, f5ee);

    missed([...a277, ...f5ee]);
    missed();
    expect((graph.findPath(roomPk) as RouteResult).pathBytes, f5ee);
  });
}
