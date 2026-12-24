import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'e0' 'e0' 'e0';
const bobPk = 'b0' 'b0' 'b0';

// Repeaters of the owner's mesh, from his Pathfinder export (2026-12-02);
// every link below was heard there the way a route of mine goes.
const a277 = [0xA2, 0x77];
const aa77 = [0xAA, 0x77];
const f5ee = [0xF5, 0xEE];
const a377 = [0xA3, 0x77];

const minute = 60 * 1000;
const hour = 60 * minute;
const day = 24 * hour;

/// Their newest list (dm-rules.md, "Where a route may end"): the
/// repeaters their phone said it hears best, on its newest MeshTrax DM or
/// ACK, best first. It leads until they send a newer one: no clock ends
/// its lead, its levels do not fade, and it is kept across app restarts.
void main() {
  late PathGraph graph;
  var nowMillis = 1000000000;

  Future<PathGraph> open(QueryExecutor db) async {
    final g = PathGraph(db,
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await g.init();
    g.setRadioIdentity(selfPk, 2);
    return g;
  }

  /// A277 hears me, and the links from it of the owner's mesh.
  void myEnd(PathGraph g) {
    for (var i = 0; i < 4; i++) {
      g.reportSendResult(path(a277), true);
    }
    for (final link in [
      [a277, aa77],
      [a277, a377],
      [a277, f5ee],
      [f5ee, aa77],
    ]) {
      for (var i = 0; i < 30; i++) {
        g.observePath(path([...link[0], ...link[1]]), 2,
            const ObservationOrigin.anonymous(),
            lastHopHeard: false, messageId: 'link$i$link');
      }
    }
  }

  setUp(() async {
    nowMillis = 1000000000;
    graph = await open(NativeDatabase.memory());
    myEnd(graph);
  });

  tearDown(() => graph.dispose());

  /// The start is never silent when a route is asked for.
  List<int> route(PathGraph g) {
    g.observeRepeaterHeard('A277');
    return (g.findPath(bobPk) as RouteResult).pathBytes;
  }

  List<int> endOf(List<int> bytes) => bytes.sublist(bytes.length - 2);

  Candidate theirs(String hash) =>
      graph.ingressCandidates(bobPk).firstWhere((c) => c.repeaterHash == hash);

  /// Bob hears AA77 at 9 dB and A377 at 2 dB; his list puts A377 first.
  void listA377First(PathGraph g) {
    g.observeContactHears(bobPk, 'AA77', snr: 9);
    g.observeContactHears(bobPk, 'A377', snr: 2);
    g.observeContactBest(bobPk, ['A377', 'AA77']);
  }

  test('no clock ends their list\x27s lead', () {
    listA377First(graph);
    expect(endOf(route(graph)), a377);
    nowMillis += 31 * minute;
    expect(endOf(route(graph)), a377, reason: 'half an hour on');
    nowMillis += 2 * day;
    expect(endOf(route(graph)), a377, reason: 'two days on');
  });

  test('no clock ends the lead of their best end', () {
    graph.observeContactHears(bobPk, 'AA77', snr: 9);
    graph.observeContactHears(bobPk, 'F5EE', snr: 5);
    graph.observeContactBest(bobPk, ['AA77', 'F5EE']);
    expect(route(graph), [...a277, ...aa77],
        reason: 'no repeater longer for a second chance (simulator, E1)');
    nowMillis += 31 * minute;
    expect(route(graph), [...a277, ...aa77], reason: 'half an hour on too');
  });

  test('a newer list replaces it', () {
    listA377First(graph);
    expect(endOf(route(graph)), a377);
    graph.observeContactBest(bobPk, ['AA77', 'A377']);
    expect(endOf(route(graph)), aa77);
  });

  // Review, 2026-12-16: a repeater a newer list leaves out keeps neither
  // its place nor the level an older list gave it; one that never showed
  // is theirs no more.
  test('a newer list that leaves one out: it keeps no place and no level', () {
    listA377First(graph);
    graph.observeContactBest(bobPk, ['AA77']);
    expect(endOf(route(graph)), aa77);
    // One chance: no route is left off for passing an end on its way.
    final routes = graph.findRoutes(bobPk, count: 10, oneChance: true);
    expect([
      for (final r in [routes.best, ...routes.alternatives])
        endOf((r as RouteResult).pathBytes)
    ], isNot(contains(equals(a377))),
        reason: 'A377 never showed: only their list made it theirs');
    graph.observeContactBest(bobPk, ['A377']);
    expect(endOf(route(graph)), a377);
    expect(graph.doorstepConfidence(theirs('AA77')),
        closeTo(theirs('AA77').share, 1e-9),
        reason: 'left out, AA77 is rated by its share');
  });

  test(
      'one a newer list leaves out, that showed, is tried where its showings '
      'put it', () {
    // F5EE heard Bob first once, then AA77 ten times: AA77 is his end in
    // use, and F5EE showed before it last did.
    graph.observeContactSender(bobPk, path([...f5ee, ...a277]), 2,
        confirmed: true, messageId: 'f');
    for (var i = 0; i < 10; i++) {
      nowMillis += minute;
      graph.observeContactSender(bobPk, path([...aa77, ...a277]), 2,
          confirmed: true, messageId: 'p$i');
    }
    expect(graph.endInUse(bobPk), 'AA77');
    graph.observeContactBest(bobPk, ['F5EE']);
    graph.observeContactBest(bobPk, ['A377']);
    graph.observeRepeaterHeard('A277');
    final routes = graph.findRoutes(bobPk, count: 10, oneChance: true);
    final ends = <String>[];
    for (final r in [routes.best, ...routes.alternatives]) {
      final end = endOf((r as RouteResult).pathBytes).join(',');
      if (!ends.contains(end)) ends.add(end);
    }
    expect(ends, [a377.join(','), aa77.join(','), f5ee.join(',')],
        reason: 'F5EE keeps no place from the older list');
  });

  test('their list holds, whichever is told first: the list or its levels', () {
    graph.observeContactBest(bobPk, ['A377', 'AA77']);
    expect(endOf(route(graph)), a377);
    graph.observeContactHears(bobPk, 'AA77', snr: 9);
    graph.observeContactHears(bobPk, 'A377', snr: 2);
    expect(endOf(route(graph)), a377);
  });

  // dm-rules.md, "Where a route may end": a row of theirs unseen for 30
  // days is deleted whole. One their newest list names was seen then.
  test('a repeater their newest list names is seen when it names it', () {
    listA377First(graph);
    nowMillis += 29 * day;
    graph.observeContactBest(bobPk, ['A377', 'AA77']);
    nowMillis += 2 * day;
    // This radio and the way to A377 are still heard.
    for (var i = 0; i < 4; i++) {
      graph.reportSendResult(path(a277), true);
    }
    for (var i = 0; i < 30; i++) {
      graph.observePath(
          path([...a277, ...a377]), 2, const ObservationOrigin.anonymous(),
          lastHopHeard: false, messageId: 'again$i');
    }
    graph.sweepStale();
    expect(endOf(route(graph)), a377);
  });

  // dm-rules.md, "At the update": no newest list of theirs is known then.
  test('at the update, a level an older build kept is no list', () async {
    // Three packets of Bob's heard first by AA77, and a send of mine that
    // reached him through F5EE, kept as an older build kept them: no
    // showings, no end in use, and a level it blended from his lists.
    for (var i = 0; i < 3; i++) {
      graph.observeContactSender(bobPk, path([...aa77, ...a277]), 2,
          confirmed: true, messageId: 'p$i');
    }
    graph.reportSendResult(path([...a277, ...f5ee]), true,
        contactPubkey: bobPk);
    final document = graph.saveSession();
    for (final row in document['ingress'] as List) {
      if (row['owner'] != bobPk) continue;
      for (final kept in ['in_use', 'showings', 'shown_at', 'filed']) {
        row.remove(kept);
      }
      row['uplink_snr'] = -16.0;
    }
    await graph.loadSession(document);

    final home = theirs('AA77');
    expect(home.uplinkSnr, -16, reason: 'kept as it was saved');
    expect(graph.doorstepConfidence(home), closeTo(home.share, 1e-9),
        reason: 'rated by its share until his next list');
    expect(endOf(route(graph)), aa77);
    // One chance: no route is left off for passing an end on its way.
    final routes = graph.findRoutes(bobPk, count: 10, oneChance: true);
    expect([
      for (final r in [routes.best, ...routes.alternatives])
        endOf((r as RouteResult).pathBytes)
    ], isNot(contains(equals(f5ee))),
        reason: 'F5EE never showed: the delivery did not say which copy '
            'he opened');
    expect(theirs('F5EE').proven, isTrue, reason: 'kept as it was saved');
  });

  test('it is kept across app restarts', () async {
    final dir = Directory.systemTemp.createTempSync('their_list');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/graph.db');
    final before = await open(NativeDatabase(file));
    myEnd(before);
    listA377First(before);
    expect(endOf(route(before)), a377);
    await before.dispose();

    final after = await open(NativeDatabase(file));
    expect(endOf(route(after)), a377,
        reason: 'A377 led before the restart and leads after it');
    await after.dispose();
  });

  test('its levels do not fade', () {
    graph.observeContactHears(bobPk, 'AA77', snr: 9);
    graph.observeContactBest(bobPk, ['AA77']);
    final rated = graph.doorstepConfidence(theirs('AA77'));
    nowMillis += 2 * day;
    expect(graph.doorstepConfidence(theirs('AA77')), closeTo(rated, 1e-9));
  });

  test('an end is rated at the level they said last', () {
    graph.observeContactHears(bobPk, 'AA77', snr: 12);
    graph.observeContactHears(bobPk, 'AA77', snr: -3);
    expect(theirs('AA77').uplinkSnr, -3, reason: 'their newest, not a blend');
  });

  test('their list leads the ends shown to be theirs, however old it is', () {
    graph.observeContactHears(bobPk, 'A377', snr: 6);
    graph.observeContactBest(bobPk, ['A377']);
    nowMillis += 41 * hour;
    // Since then: ten packets of theirs heard first by AA77, and a standard
    // DM delivered through it.
    for (var i = 0; i < 10; i++) {
      graph.observeContactSender(bobPk, path([...aa77, ...a277]), 2,
          confirmed: true, messageId: 'p$i');
      nowMillis += minute;
    }
    graph.reportSendResult(path([...a277, ...aa77]), true,
        contactPubkey: bobPk, showsEnd: true);
    expect(graph.endInUse(bobPk), 'AA77');
    expect(endOf(route(graph)), a377);
  });

  // Review, 2026-12-22: a level of -18 dB or lower rates an end 0, and the
  // search broke on it instead of ending nowhere there.
  test('no route ends where their list gives -18 dB or less', () {
    graph.observeContactHears(bobPk, 'A377', snr: -18);
    graph.observeContactHears(bobPk, 'AA77', snr: 9);
    graph.observeContactBest(bobPk, ['A377', 'AA77']);
    expect(endOf(route(graph)), aa77);

    graph.observeContactHears(bobPk, 'A377', snr: -40);
    graph.observeContactBest(bobPk, ['A377']);
    graph.observeRepeaterHeard('A277');
    final only = graph.findRoutes(bobPk, count: 3);
    expect((only.best as FloodResult).reason, FloodReason.noProvenEndpoint,
        reason: 'no end of theirs reaches them, though a chain joins A377');
    expect(only.alternatives, isEmpty);
  });

  test('their end in use, at -18 dB on their newest list, hands over to the '
      'next end', () {
    for (var i = 0; i < 10; i++) {
      graph.observeContactSender(bobPk, path([...aa77, ...a277]), 2,
          confirmed: true, messageId: 'aa$i');
    }
    graph.observeContactSender(bobPk, path([...f5ee, ...a277]), 2,
        confirmed: true, messageId: 'f5');
    graph.observeContactHears(bobPk, 'AA77', snr: -18);
    graph.observeContactBest(bobPk, ['AA77']);
    expect(endOf(route(graph)), f5ee);
  });

  test('the way back starts where their packets were heard, whatever level '
      'their list gave it', () {
    for (var i = 0; i < 5; i++) {
      graph.observeContactSender(bobPk, path([...aa77, ...a277]), 2,
          confirmed: true, messageId: 'aa$i');
    }
    graph.observeRepeaterHeard('A277');
    graph.observeContactHears(bobPk, 'AA77', snr: -18);
    graph.observeContactBest(bobPk, ['AA77']);
    expect((graph.findReturnPath(bobPk) as RouteResult).pathBytes,
        [...aa77, ...a277]);
  });

  test('a repeater heard at -17.6 dB goes in no list of mine: it reads -18',
      () {
    graph.observeRepeaterHeard('AA77', rxSnr: -17.6);
    graph.observeRepeaterHeard('A377', rxSnr: -17.4);
    final mine = [for (final c in graph.hearsBest(5)) c.repeaterHash];
    expect(mine, contains('A377'));
    expect(mine, isNot(contains('AA77')));
  });
}
