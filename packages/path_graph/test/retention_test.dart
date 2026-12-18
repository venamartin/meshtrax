import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';
const dayMs = 24 * 60 * 60 * 1000;

void main() {
  late int nowMs;
  late PathGraph graph;

  setUp(() async {
    nowMs = DateTime.utc(2026, 1, 1).millisecondsSinceEpoch;
    graph = PathGraph(NativeDatabase.memory(),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMs),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
  });

  tearDown(() => graph.dispose());

  void hear(List<int> path) => graph.observePath(
      Uint8List.fromList(path), 2, const ObservationOrigin.anonymous());

  // The radio listening for [days]: F5EE heard every 10 minutes. The 30
  // days count only while it listens (dm-rules.md, "The numbers").
  void listen(int days, [PathGraph? g]) {
    for (var i = 0; i < days * 144; i++) {
      nowMs += 10 * 60 * 1000;
      (g ?? graph).ingestNode('F5EE');
    }
  }

  group('age gate', () {
    test('idle unconfirmed hearsay past the gate is forgotten', () {
      hear([0xA2, 0x77, 0x13, 0x12]);
      listen(40);
      final report = graph.sweepStale();
      expect(report.edgesAged, 1);
      expect(report.nodesAged, 2, reason: 'both hashes were edge-only mints');
      expect(graph.snapshot().edges, isEmpty);
      expect(graph.snapshot().nodes.keys, ['F5EE']);
    });

    // Owner, 2026-12-14, of offline repeaters: "What if I go away on
    // vacation for a while or have the app off." The 30 days are the same.
    test('40 days with nothing heard, the app off or away, ages nothing', () {
      hear([0xA2, 0x77, 0x13, 0x12]);
      graph.ingestNode('C0DE', name: 'Far away', lat: 34.05, lon: -118.24);
      nowMs += 40 * dayMs;
      expect(graph.sweepStale().totalRemoved, 0);
      listen(29);
      expect(graph.sweepStale().totalRemoved, 0,
          reason: 'only 29 days of listening since');
      listen(2);
      expect(graph.sweepStale().edgesAged, 1);
    });

    test('recent hearsay survives', () {
      hear([0xA2, 0x77, 0x13, 0x12]);
      listen(10);
      expect(graph.sweepStale().totalRemoved, 0);
      expect(graph.snapshot().edges, hasLength(1));
    });

    // dm-rules.md, "The numbers": "A row, an outgoing repeater's or an
    // end's, or a link, unseen this long is deleted whole; a link once
    // traced or delivered on too" (30 days).
    test('a link delivered on ages out after 30 days unseen', () {
      graph.reportSendResult(Uint8List.fromList([0xA2, 0x77, 0x13, 0x12]), true);
      listen(29);
      expect(graph.sweepStale().edgesAged, 0);
      listen(2);
      expect(graph.sweepStale().edgesAged, 1);
      expect(graph.snapshot().edges.keys, isNot(contains(('A277', '1312'))));
    });

    // Owner, 2026-12-17: a repeater known only from its advert stayed for
    // ever (137 of them, unheard 30 to 63 days, in one phone's map).
    test('a repeater known from its advert ages out after 30 days unheard, '
        'unless the user said whether it moves', () {
      graph.ingestNode('C0DE', name: 'Far away', lat: 34.05, lon: -118.24);
      graph.ingestNode('BEEF', name: 'In my car', lat: 37.0, lon: -122.0);
      graph.setMovingOverride('BEEF', MovingOverride.withMe);
      listen(29);
      expect(graph.sweepStale().nodesAged, 0);
      listen(2);
      expect(graph.sweepStale().nodesAged, 1);
      expect(graph.snapshot().nodes.keys, isNot(contains('C0DE')));
      expect(graph.snapshot().nodes.keys, contains('BEEF'));
    });

    // Owner, 2026-12-17: are aged-out repeaters deleted? A link heard
    // thousands of times kept enough traffic after 30 days to stay.
    test('a busy link ages out after 30 days unseen too', () {
      for (var i = 0; i < 3000; i++) {
        hear([0xA2, 0x77, 0x13, 0x12]);
      }
      listen(31);
      expect(graph.sweepStale().edgesAged, 1);
      expect(graph.snapshot().edges, isEmpty);
    });

    // Owner, 2026-10-31: 342 of a field graph's 379 kept-forever links had
    // never delivered anything.
    test('a link that only ever failed ages out like hearsay', () {
      hear([0xA2, 0x77, 0x13, 0x12]);
      graph.reportSendResult(Uint8List.fromList([0xA2, 0x77, 0x13, 0x12]), false);
      listen(40);
      expect(graph.sweepStale().edgesAged, 1);
      expect(graph.snapshot().edges, isEmpty);
    });

    test('a failure on a link never heard is kept 30 days, from the failure',
        () {
      graph.reportSendResult(Uint8List.fromList([0xA2, 0x77, 0x13, 0x12]), false);
      listen(10);
      expect(graph.sweepStale().totalRemoved, 0);
      listen(25);
      final report = graph.sweepStale();
      expect(report.edgesAged, 1);
      expect(report.nodesAged, 2);
    });

    test('a failed send does not refresh a link or its repeaters', () {
      hear([0xA2, 0x77, 0x13, 0x12]);
      listen(29);
      graph.reportSendResult(Uint8List.fromList([0xA2, 0x77, 0x13, 0x12]), false);
      listen(2);
      final report = graph.sweepStale();
      expect(report.edgesAged, 1);
      expect(report.nodesAged, 2);
    });

    // dm-rules.md, "The numbers": a link once traced, unseen 30 days, is
    // deleted too.
    test('a traced link ages out after 30 days unseen', () {
      graph.observeTrace(['A277', '1312'], [8.0, 6.0]);
      listen(29);
      expect(graph.sweepStale().edgesAged, 0);
      listen(2);
      expect(graph.sweepStale().edgesAged, 1);
      expect(graph.snapshot().edges.keys, isNot(contains(('A277', '1312'))));
    });

    // dm-rules.md, "The numbers": unseen 30 days, deleted whole. Before
    // 2026-12-17 a repeater known from its advert outlived its links.
    test('advert-known node ages out with its stale edges', () {
      graph.ingestNode('A277', name: 'Alpha', pubkey: 'a2' * 32);
      hear([0xA2, 0x77, 0x13, 0x12]);
      listen(40);
      final report = graph.sweepStale();
      expect(report.edgesAged, 1);
      expect(report.nodesAged, 2);
      expect(graph.snapshot().nodes.keys, ['F5EE']);
    });

    test('stale ingress rows age out', () {
      graph.observePath(Uint8List.fromList([0xA2, 0x77]), 2,
          const ObservationOrigin.pubkeyConfirmed(bobPk));
      listen(40);
      final report = graph.sweepStale();
      expect(report.ingressAged, greaterThan(0));
      expect(graph.ingressCandidates(bobPk), isEmpty);
    });

    test('maxAgeDays null disables the age pass', () {
      hear([0xA2, 0x77, 0x13, 0x12]);
      nowMs += 4000 * dayMs;
      final report =
          graph.sweepStale(policy: const RetentionPolicy(maxAgeDays: null));
      expect(report.totalRemoved, 0);
    });
  });

  group('growth caps', () {
    test('evict lowest-traffic hearsay first, protected rows last', () {
      graph.reportSendResult(
          Uint8List.fromList([0xC0, 0x01, 0xC0, 0x02]), true);
      hear([0xA2, 0x77, 0x13, 0x12]); // 1 sighting
      hear([0xB1, 0x11, 0xB2, 0x22]);
      hear([0xB1, 0x11, 0xB2, 0x22]); // 2 sightings
      final report = graph.sweepStale(
          policy: const RetentionPolicy(maxEdges: 2, maxNodes: 1000));
      expect(report.edgesEvicted, 1);
      final edges = graph.snapshot().edges.keys;
      expect(edges, contains(('C001', 'C002')), reason: 'attempt-counted');
      expect(edges, contains(('B111', 'B222')), reason: 'heavier traffic');
      expect(edges, isNot(contains(('A277', '1312'))));
    });

    test('node cap evicts loose observed mints before anything else', () {
      graph.ingestNode('AD00', name: 'Advert');
      hear([0xA2, 0x77, 0x13, 0x12]);
      hear([0xCC, 0xCC]); // single hop: loose observed node, no edge
      final report = graph.sweepStale(
          policy: const RetentionPolicy(maxNodes: 3, maxEdges: 1000));
      expect(report.nodesEvicted, 1);
      final nodes = graph.snapshot().nodes.keys;
      expect(nodes, containsAll(['A277', '1312']), reason: 'edge-referenced');
      expect(nodes, contains('AD00'), reason: 'advert metadata');
      expect(nodes, isNot(contains('CCCC')));
    });

    // Field 2026-10-22: every row was linked, so the cap ranked on time
    // alone and 'DTM Repeater' left while nameless codes stayed.
    test('node cap keeps a quiet named repeater over a fresh nameless code',
        () {
      graph.ingestNode('AD00', name: 'Advert', pubkey: 'ad' * 32);
      hear([0xAD, 0x00, 0x13, 0x12]);
      nowMs += 20 * dayMs;
      hear([0xA2, 0x77, 0xB2, 0x22]);
      final report = graph.sweepStale(
          policy: const RetentionPolicy(maxNodes: 1, maxEdges: 1000));
      expect(report.nodesEvicted, 3);
      expect(graph.snapshot().nodes.keys, ['AD00'],
          reason: 'the fresh nameless pair went before the quiet named one');
    });
  });

  group('clear learned data', () {
    test('wipes everything; the graph relearns from the next packet',
        () async {
      graph.reportSendResult(Uint8List.fromList([0xAA, 0xAA, 0xBB, 0xBB]), true,
          contactPubkey: bobPk);
      graph.ingestNode('A277', name: 'Alpha');
      hear([0xA2, 0x77, 0x13, 0x12]);
      graph.observePath(Uint8List.fromList([0xA2, 0x77]), 2,
          const ObservationOrigin.pubkeyConfirmed(bobPk));

      await graph.clearLearnedData();

      final snap = graph.snapshot();
      expect(snap.edges, isEmpty);
      expect(snap.nodes, isEmpty);
      expect(graph.egressCandidates(), isEmpty);
      expect(graph.ingressCandidates(bobPk), isEmpty);
      expect(graph.counters.observationsApplied, 0);

      hear([0xA2, 0x77, 0x13, 0x12]);
      expect(graph.snapshot().edges.keys, [('A277', '1312')]);
    });
  });

  group('persistence', () {
    test('a swept row stays gone after reopen', () async {
      final dir = Directory.systemTemp.createTempSync('path_graph_ret');
      final file = File('${dir.path}/ret.db');

      final g1 = PathGraph(NativeDatabase(file),
          now: () => DateTime.fromMillisecondsSinceEpoch(nowMs),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
      await g1.init();
      g1.setRadioIdentity(selfPk, 2);
      g1.observePath(Uint8List.fromList([0xA2, 0x77, 0x13, 0x12]), 2,
          const ObservationOrigin.anonymous());
      await g1.flush();

      listen(40, g1);
      expect(g1.sweepStale().edgesAged, 1);
      await g1.dispose(); // flushes the deletes

      final g2 = PathGraph(NativeDatabase(file),
          now: () => DateTime.fromMillisecondsSinceEpoch(nowMs),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
      await g2.init();
      expect(g2.snapshot().edges, isEmpty);
      expect(g2.snapshot().nodes.keys, ['F5EE']);
      await g2.dispose();
      dir.deleteSync(recursive: true);
    });

    test('the listening marks survive a reopen', () async {
      final dir = Directory.systemTemp.createTempSync('path_graph_marks');
      final file = File('${dir.path}/marks.db');
      PathGraph open() => PathGraph(NativeDatabase(file),
          now: () => DateTime.fromMillisecondsSinceEpoch(nowMs),
          config: const PathGraphConfig(newCodeConfirmMinutes: 0));

      final g1 = open();
      await g1.init();
      g1.setRadioIdentity(selfPk, 2);
      g1.observePath(Uint8List.fromList([0xA2, 0x77, 0x13, 0x12]), 2,
          const ObservationOrigin.anonymous());
      listen(20, g1);
      await g1.dispose();

      nowMs += 60 * dayMs;
      final g2 = open();
      await g2.init();
      listen(9, g2);
      expect(g2.sweepStale().edgesAged, 0, reason: '29 days of listening');
      listen(2, g2);
      expect(g2.sweepStale().edgesAged, 1);
      await g2.dispose();
      dir.deleteSync(recursive: true);
    });

    // Field 2026-10-22: rows re-heard through paths kept their first time
    // on disk, read as 8 days quiet after a restart and the cap took them.
    test('a repeater heard again keeps its time across a reopen', () async {
      final dir = Directory.systemTemp.createTempSync('path_graph_heard');
      final file = File('${dir.path}/heard.db');

      final g1 = PathGraph(NativeDatabase(file),
          now: () => DateTime.fromMillisecondsSinceEpoch(nowMs),
          config: const PathGraphConfig(newCodeConfirmMinutes: 0));
      await g1.init();
      g1.setRadioIdentity(selfPk, 2);
      g1.observePath(Uint8List.fromList([0xA2, 0x77, 0x13, 0x12]), 2,
          const ObservationOrigin.anonymous());
      await g1.flush();
      nowMs += 20 * dayMs;
      g1.observePath(Uint8List.fromList([0xA2, 0x77, 0x13, 0x12]), 2,
          const ObservationOrigin.anonymous());
      await g1.dispose();

      final g2 = PathGraph(NativeDatabase(file),
          now: () => DateTime.fromMillisecondsSinceEpoch(nowMs),
          config: const PathGraphConfig(newCodeConfirmMinutes: 0));
      await g2.init();
      expect(g2.snapshot().nodes['A277']!.lastHeard, nowMs);
      expect(g2.snapshot().nodes['1312']!.lastHeard, nowMs);
      await g2.dispose();
      dir.deleteSync(recursive: true);
    });
  });
}
