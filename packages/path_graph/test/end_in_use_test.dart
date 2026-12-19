import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'e0' 'e0' 'e0';
const bobPk = 'b0' 'b0' 'b0';

// Repeaters of the owner's mesh, from his Pathfinder export (2026-12-02).
const a277 = [0xA2, 0x77];
const aa77 = [0xAA, 0x77];
const f5ee = [0xF5, 0xEE];
const r1000 = [0x10, 0x00];
const c0de = [0xC0, 0xDE];
const a377 = [0xA3, 0x77];
const r036e = [0x03, 0x6E];
const f4d5 = [0xF4, 0xD5];

/// Links of that export, each heard there the way a route of mine goes.
const meshLinks = [
  [a277, aa77],
  [a277, f5ee],
  [f5ee, aa77],
  [a277, r1000],
  [r1000, c0de],
  [a277, a377],
  [f5ee, a377],
  [aa77, r036e],
  [r036e, f4d5],
];

/// The ways Bob's packets reached this radio on that mesh, by the
/// repeater that heard him first.
const viaAa77 = [...aa77, ...a277];
const viaF5ee = [...f5ee, ...a277];
const viaC0de = [...c0de, ...r1000, ...a277];

const minute = 60 * 1000;
const day = 24 * 60 * minute;

/// Where a route may end (dm-rules.md, "Where a route may end"): a
/// repeater shows it is theirs when it heard a packet of theirs first, or
/// when a send of mine shows which copy they opened. Each showing counts
/// once; an end's share is (its showings + 1) / (all their showings + 2),
/// with no clock. One end is in use: the first to show, until another
/// shows after it with a better share, or it is in doubt (two packets of
/// theirs since it last showed heard first by others and by it on none).
/// Only news from them moves an end.
void main() {
  late PathGraph graph;
  var nowMillis = 1000000000;
  var packets = 0;

  setUp(() async {
    nowMillis = 1000000000;
    graph = PathGraph(NativeDatabase.memory(),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
    // A277 hears me.
    for (var i = 0; i < 4; i++) {
      graph.reportSendResult(path(a277), true);
    }
    for (final link in meshLinks) {
      for (var i = 0; i < 30; i++) {
        graph.observePath(path([...link[0], ...link[1]]), 2,
            const ObservationOrigin.anonymous(),
            lastHopHeard: false, messageId: 'link$i$link');
      }
    }
  });

  tearDown(() => graph.dispose());

  /// One packet of Bob's, surely his, heard on [hops].
  void packet(List<int> hops, {String? id}) =>
      graph.observeContactSender(bobPk, path(hops), 2,
          confirmed: true, messageId: id ?? 'p${packets++}');

  /// [days] of this radio listening: A277 heard every 10 minutes. The
  /// 30-day clean-up counts only while it listens (dm-rules.md, "The
  /// numbers").
  void listen(int days) {
    for (var i = 0; i < days * 144; i++) {
      nowMillis += 10 * minute;
      graph.ingestNode('A277');
    }
  }

  /// [times] packets of Bob's heard first by AA77, a minute apart.
  void atHome(int times) {
    for (var i = 0; i < times; i++) {
      packet(viaAa77);
      nowMillis += minute;
    }
  }

  Candidate? row(String hash) => graph
      .ingressCandidates(bobPk)
      .where((c) => c.repeaterHash == hash)
      .firstOrNull;

  int showings(String hash) => row(hash)?.showings ?? 0;

  /// The start is never silent when a route is asked for.
  PathResult findPath({bool oneChance = false}) {
    graph.observeRepeaterHeard('A277');
    return graph.findPath(bobPk, oneChance: oneChance);
  }

  List<int> endOf(PathResult r) {
    final bytes = (r as RouteResult).pathBytes;
    return bytes.sublist(bytes.length - 2);
  }

  /// The ends a message's routes go to, in the order they are tried: the
  /// order they first appear in, over enough routes for every end (another
  /// way to an end may come before the next end).
  List<List<int>> ladder({bool oneChance = false}) {
    graph.observeRepeaterHeard('A277');
    final routes = graph.findRoutes(bobPk, oneChance: oneChance, count: 10);
    final ends = <List<int>>[];
    for (final r in [routes.best, ...routes.alternatives]) {
      final end = endOf(r);
      if (!ends.any((e) => e.join() == end.join())) ends.add(end);
    }
    return ends;
  }

  EdgeState link(String from, String to) => graph.snapshot().edges[(from, to)]!;

  double failures(String from, String to) =>
      link(from, to).failuresAt(nowMillis, graph.config.failureHalfLifeHours);

  group('a showing', () {
    test('a repeater that heard their packet first shows it is theirs', () {
      packet(viaAa77, id: 'p1');
      expect(showings('AA77'), 1);
      expect(row('AA77')!.share, closeTo(2 / 3, 1e-9),
          reason: 'one showing, from an even start');
    });

    test('every copy of one packet shows its first repeater once', () {
      packet(viaAa77, id: 'p1');
      packet(viaAa77, id: 'p1');
      packet(viaC0de, id: 'p1');
      expect(showings('AA77'), 1, reason: 'two copies, one packet');
      expect(showings('C0DE'), 1,
          reason: 'another copy of it, heard first '
              'by C0DE: C0DE heard them too');
    });

    // A name only they use on a channel post is a showing too; its copies
    // are one packet as a DM's are (dm-rules.md, "Where a route may end").
    test('every copy of one packet matched by their name shows once', () {
      for (final hops in [viaAa77, viaAa77, viaC0de]) {
        graph.observePath(
            path(hops), 2, const ObservationOrigin.uniqueName(bobPk),
            messageId: 'n1', lastHopHeard: false);
      }
      expect(showings('AA77'), 1, reason: 'two copies, one packet');
      expect(showings('C0DE'), 1);
    });

    test(
        'a standard DM delivered with one chance shows the end its route '
        'went to', () {
      graph.reportSendResult(path([...a277, ...aa77]), true,
          contactPubkey: bobPk, showsEnd: true);
      expect(showings('AA77'), 1,
          reason: 'only their radio opened it, from the last copy');
    });

    test('a MeshTrax DM delivered shows no end: their phone opens any copy',
        () {
      graph.reportSendResult(path([...a277, ...aa77]), true,
          contactPubkey: bobPk, showsEnd: true);
      expect(showings('AA77'), 1);
      graph.reportSendResult(path([...a277, ...f5ee]), true,
          contactPubkey: bobPk, showsEnd: false);
      expect(showings('F5EE'), 0);
      expect(showings('AA77'), 1);
      expect(graph.endInUse(bobPk), 'AA77');
    });

    test(
        'a flood of mine that reached them shows the last repeater of its '
        'way', () {
      // Their path reply names the way my flood took.
      graph.reportSendResult(path([...a277, ...f5ee]), true,
          contactPubkey: bobPk, tally: false);
      expect(showings('F5EE'), 1);
    });

    test('an end\x27s share has no clock', () {
      packet(viaAa77, id: 'p1');
      final share = row('AA77')!.share;
      expect(share, closeTo(2 / 3, 1e-9));
      // Under the 30-day clean-up, which deletes a row whole.
      nowMillis += 29 * day;
      expect(row('AA77')!.share, closeTo(share, 1e-9));
    });

    test('how long ago they were last heard lowers nothing', () {
      packet(viaAa77, id: 'p1');
      final rated = graph.doorstepConfidence(row('AA77')!);
      nowMillis += 29 * day;
      expect(graph.doorstepConfidence(row('AA77')!), closeTo(rated, 1e-9),
          reason: 'only news from them moves an end');
    });
  });

  group('the end in use', () {
    test('with none in use, the first repeater to show becomes it', () {
      packet(viaC0de);
      nowMillis += minute;
      packet(viaAa77);
      expect(graph.endInUse(bobPk), 'C0DE',
          reason: 'AA77 showed after it with an equal share');
      expect(endOf(findPath()), c0de);
    });

    test('a later showing takes it only with a better share', () {
      atHome(2);
      expect(graph.endInUse(bobPk), 'AA77');
      // My standard DMs, one chance each, delivered through C0DE. They are
      // not packets of theirs: no doubt builds.
      void deliveredViaC0de() =>
          graph.reportSendResult(path([...a277, ...r1000, ...c0de]), true,
              contactPubkey: bobPk, showsEnd: true);
      deliveredViaC0de();
      expect(graph.endInUse(bobPk), 'AA77', reason: '0.4 against 0.6');
      deliveredViaC0de();
      expect(graph.endInUse(bobPk), 'AA77',
          reason: 'an equal share does not take it');
      deliveredViaC0de();
      expect(graph.endInUse(bobPk), 'C0DE', reason: '4/7 against 3/7');
    });

    test('one packet heard first by another repeater moves nothing', () {
      atHome(10);
      packet(viaC0de);
      expect(graph.endInUse(bobPk), 'AA77');
      expect(endOf(findPath()), aa77);
    });

    test(
        'two packets heard first by others, and by the end in use on none '
        'of their copies, put it in doubt: one that showed since takes over',
        () {
      atHome(10);
      packet(viaC0de);
      expect(graph.endInUse(bobPk), 'AA77', reason: 'one is no doubt');
      nowMillis += minute;
      packet(viaC0de);
      expect(graph.endInUse(bobPk), 'C0DE',
          reason: 'the best share among those that showed since');
      expect(endOf(findPath()), c0de);
    });

    test('a copy heard first by the end in use is no doubt', () {
      atHome(10);
      packet(viaC0de, id: 'p1');
      nowMillis += 1000;
      packet(viaAa77, id: 'p1');
      nowMillis += minute;
      packet(viaC0de, id: 'p2');
      expect(graph.endInUse(bobPk), 'AA77',
          reason: 'AA77 heard p1 first on one of its copies');
      expect(showings('AA77'), 11);
      expect(showings('C0DE'), 2);
    });

    // Audit, 2026-11-28: a routed packet is evidence for its own link only.
    test(
        'a routed packet of theirs heard first by another repeater shows it, '
        'and is no doubt', () {
      atHome(10);
      for (var i = 0; i < 3; i++) {
        graph.observeContactSender(bobPk, path(viaC0de), 2,
            confirmed: true, addressed: true, messageId: 'routed$i');
        nowMillis += minute;
      }
      expect(graph.endInUse(bobPk), 'AA77',
          reason: 'only C0DE could pass it on: AA77 had no chance to be first');
      expect(showings('C0DE'), 3);
    });

    // Kept with their rows, as the outgoing repeater in use is: an app
    // start changes neither.
    test('kept across app restarts', () async {
      final dir = Directory.systemTemp.createTempSync('end_in_use');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/g.db');
      Future<PathGraph> start() async {
        final g = PathGraph(NativeDatabase(file),
            now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
            config: const PathGraphConfig(newCodeConfirmMinutes: 0));
        await g.init();
        g.setRadioIdentity(selfPk, 2);
        return g;
      }

      final before = await start();
      for (final hops in [viaAa77, viaC0de, viaC0de, viaAa77]) {
        before.observeContactSender(bobPk, path(hops), 2,
            confirmed: true, messageId: 'p${packets++}');
        nowMillis += minute;
      }
      expect(before.endInUse(bobPk), 'C0DE',
          reason: 'AA77 in doubt at the second packet; its showing since has '
              'an equal share');
      await before.dispose();

      final after = await start();
      expect(after.endInUse(bobPk), 'C0DE',
          reason: 'neither the first nor the last to show, and no better '
              'share: it was kept');
      await after.dispose();
    });

    // dm-rules.md, "Where a route may end": a row of theirs unseen for 30
    // days is deleted whole; one end is in use, and, as at the update, the
    // one that showed last becomes it.
    test(
        'its row deleted by the 30-day clean-up, the one that showed last '
        'becomes it', () {
      atHome(3);
      listen(20);
      // One packet of theirs, heard first by C0DE and a second later by F5EE.
      packet(viaC0de, id: 'x');
      nowMillis += 1000;
      packet(viaF5ee, id: 'x');
      expect(graph.endInUse(bobPk), 'AA77', reason: 'one doubt is no doubt');
      listen(11);
      // This radio and the mesh are still heard; Bob's AA77 is not.
      for (var i = 0; i < 4; i++) {
        graph.reportSendResult(path(a277), true);
      }
      for (final link in meshLinks) {
        graph.observePath(path([...link[0], ...link[1]]), 2,
            const ObservationOrigin.anonymous(),
            lastHopHeard: false, messageId: 'again$link');
      }
      graph.sweepStale();
      expect(row('AA77'), isNull);
      expect(graph.endInUse(bobPk), 'F5EE', reason: 'it showed last');
      expect(ladder(oneChance: true), [f5ee, c0de]);
    });
  });

  group('the order ends are tried in', () {
    test(
        'their list, the end in use, then those that showed since, best '
        'share first', () {
      graph.observeContactHears(bobPk, 'A377', snr: 6);
      graph.observeContactBest(bobPk, ['A377']);
      for (var i = 0; i < 3; i++) {
        packet(viaF5ee);
        nowMillis += minute;
      }
      // AA77 takes over from F5EE at its second packet (F5EE's doubt).
      atHome(20);
      // One packet, heard first by C0DE and by F5EE: one doubt, no more.
      // F5EE, heard second, has the better share and goes first.
      packet(viaC0de, id: 'x');
      packet(viaF5ee, id: 'x');
      expect(graph.endInUse(bobPk), 'AA77');
      // One chance: no route is left off for passing an end on its way.
      expect(ladder(oneChance: true), [a377, aa77, f5ee, c0de]);
    });

    // Owner, 2026-12-16: they are tried last, before the floods.
    test(
        'the ends that showed before the end in use last showed are tried '
        'last', () {
      for (var i = 0; i < 3; i++) {
        packet(viaF5ee);
        nowMillis += minute;
      }
      atHome(5);
      packet(viaC0de);
      expect(graph.endInUse(bobPk), 'AA77');
      expect(ladder(oneChance: true), [aa77, c0de, f5ee]);
    });

    // Review, 2026-12-16: filed first, but the worse share.
    test('of the ends that showed before, the best share first', () {
      packet(viaF5ee);
      nowMillis += minute;
      for (var i = 0; i < 3; i++) {
        packet(viaC0de);
        nowMillis += minute;
      }
      atHome(5);
      expect(graph.endInUse(bobPk), 'AA77');
      expect(ladder(oneChance: true), [aa77, c0de, f5ee],
          reason: 'C0DE showed three times, F5EE once');
    });
  });

  group('a try with no ACK', () {
    test('one moves no end', () {
      atHome(3);
      graph.reportSendResult(path([...a277, ...aa77]), false,
          contactPubkey: bobPk, hopsHeard: 1);
      expect(graph.endInUse(bobPk), 'AA77',
          reason: 'their ACK comes back on their own route, and may be lost');
      expect(endOf(findPath()), aa77);
    });

    // Field, 2026-12-18: four tries to a far contact's end, each passed on
    // by A277, failed and moved nothing (dm-rules.md, "Where a route may
    // end").
    test('heard passed on, it counts toward its end\x27s doubt', () {
      atHome(3);
      // A standard DM delivered, with one chance, through AA77.
      graph.reportSendResult(path([...a277, ...aa77]), true,
          contactPubkey: bobPk, showsEnd: true);
      packet(viaC0de);
      expect(graph.endInUse(bobPk), 'AA77');
      for (var i = 0; i < 2; i++) {
        graph.reportSendResult(path([...a277, ...aa77]), false,
            contactPubkey: bobPk);
      }
      expect(graph.endInUse(bobPk), 'AA77',
          reason: 'a try nobody could listen for says nothing of the end');
      graph.reportSendResult(path([...a277, ...aa77]), false,
          contactPubkey: bobPk, hopsHeard: 1);
      expect(graph.endInUse(bobPk), 'C0DE',
          reason: 'a packet of theirs it missed and a try with no ACK make '
              'two: C0DE showed since');
      expect(endOf(findPath()), c0de);
    });

    test('heard passed on, at its timeout it charges no link', () {
      atHome(3);
      graph.reportSendResult(path([...a277, ...f5ee, ...aa77]), false,
          contactPubkey: bobPk, hopsHeard: 1);
      expect(failures('A277', 'F5EE'), 0);
      expect(failures('F5EE', 'AA77'), 0);
      expect(graph.endInUse(bobPk), 'AA77');
    });

    test(
        'their next DM leaves it out: the links nobody was heard carrying '
        'are charged, never the start or the end', () {
      atHome(3);
      graph.reportNotArrived(path([...a277, ...f5ee, ...aa77]),
          contactPubkey: bobPk, hopsHeard: 1);
      expect(failures('A277', 'F5EE'), greaterThan(0));
      expect(failures('F5EE', 'AA77'), greaterThan(0));
      expect(
          graph
              .egressCandidates()
              .firstWhere((c) => c.repeaterHash == 'A277')
              .failedSinceProof,
          0);
      expect(graph.endInUse(bobPk), 'AA77');
    });

    test(
        'their next DM leaves it out, F5EE heard passing it on: only the '
        'link after F5EE is charged', () {
      atHome(3);
      graph.reportNotArrived(path([...a277, ...f5ee, ...aa77]),
          contactPubkey: bobPk, hopsHeard: 2);
      expect(failures('A277', 'F5EE'), 0, reason: 'F5EE was heard carrying it');
      expect(failures('F5EE', 'AA77'), greaterThan(0));
      expect(graph.endInUse(bobPk), 'AA77');
    });

    // Review, 2026-12-16: with their end in use already one packet in
    // doubt, a miss held against it would hand it on.
    test(
        'their next DM leaves it out: neither their end nor my start\x27s '
        'record is charged', () {
      atHome(3);
      packet(viaC0de);
      Candidate start() =>
          graph.egressCandidates().firstWhere((c) => c.repeaterHash == 'A277');
      final record = (start().carried, start().notHeard);
      graph.reportNotArrived(path([...a277, ...f5ee, ...aa77]),
          contactPubkey: bobPk, hopsHeard: 1);
      expect(graph.endInUse(bobPk), 'AA77',
          reason: 'only news from them moves an end');
      expect((start().carried, start().notHeard), record,
          reason: 'its pass-on was counted when the try timed out');
    });

    // dm-rules.md, section 2, "A try with no ACK": "It is held against the
    // links of my route nobody was heard carrying". Nobody was heard
    // carrying any link of a silent try.
    test(
        'a silent try their next DM leaves out is held against every link, '
        'until its late ACK', () {
      atHome(3);
      final route = path([...a277, ...f5ee, ...aa77]);
      graph.reportNotArrived(route, contactPubkey: bobPk, hopsHeard: 0);
      expect(failures('A277', 'F5EE'), greaterThan(0));
      expect(failures('F5EE', 'AA77'), greaterThan(0));
      expect(
          graph
              .egressCandidates()
              .firstWhere((c) => c.repeaterHash == 'A277')
              .failedSinceProof,
          0);
      expect(graph.endInUse(bobPk), 'AA77');
      graph.reportArrivedAfterAll(route,
          contactPubkey: bobPk, hopsHeard: 0, notArrived: true);
      expect(failures('A277', 'F5EE'), closeTo(0, 1e-9));
      expect(failures('F5EE', 'AA77'), closeTo(0, 1e-9));
    });

    // dm-rules.md, section 2: "Its ACK after that takes back what was held
    // against it: it was late, not lost."
    test('its late ACK takes back what their DM held against the links', () {
      atHome(3);
      final route = path([...a277, ...f5ee, ...aa77]);
      graph.reportNotArrived(route, contactPubkey: bobPk, hopsHeard: 1);
      expect(failures('F5EE', 'AA77'), greaterThan(0));
      graph.reportArrivedAfterAll(route,
          contactPubkey: bobPk, hopsHeard: 1, notArrived: true);
      expect(failures('A277', 'F5EE'), closeTo(0, 1e-9));
      expect(failures('F5EE', 'AA77'), closeTo(0, 1e-9));
    });
  });
}
