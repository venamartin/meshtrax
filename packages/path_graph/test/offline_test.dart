import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:path_graph/src/db/database.dart';
import 'package:test/test.dart';

// Offline repeaters (dm-rules.md, section 1, "Offline repeaters"): a
// repeater this radio has listened for 3 days without seeing is in no
// route until it is seen again, and only listening counts. The repeaters
// and links are the real mesh's: A277 hears this radio, AD77 (offline for
// 27 days in the owner's data, L139) and F5EE both join A277 to AA77, where
// Ann is heard. The keys are made up.

const selfPk = 'e0' 'e0' 'e0';
const annPk = 'a0' 'a0' 'a0';
const minute = 60 * 1000;
const hour = 60 * minute;
const day = 24 * hour;

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const a277 = [0xA2, 0x77];
const ad77 = [0xAD, 0x77];
const f5ee = [0xF5, 0xEE];
const aa77 = [0xAA, 0x77];
const beef = [0xBE, 0xEF];

String hex(List<int> bytes) => [
      for (final b in bytes) b.toRadixString(16).padLeft(2, '0')
    ].join().toUpperCase();

void main() {
  late int nowMs;
  late PathGraph graph;
  final dirs = <Directory>[];

  tearDown(() {
    for (final d in dirs) {
      d.deleteSync(recursive: true);
    }
    dirs.clear();
  });

  Future<PathGraph> open(QueryExecutor executor) async {
    final g = PathGraph(executor,
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMs),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await g.init();
    g.setRadioIdentity(selfPk, 2);
    // Connected, on this mesh, as the app tells it.
    g.setListening(true);
    return g;
  }

  /// The mesh: A277→AD77→AA77, well used, and A277→F5EE→AA77, used less.
  /// A277 proved it hears this radio; Ann's packets were heard first by
  /// AA77.
  void mesh(PathGraph g) {
    for (var i = 0; i < 30; i++) {
      g.observePath(path([...a277, ...ad77, ...aa77]), 2,
          const ObservationOrigin.anonymous(),
          messageId: 'ad77-$i', lastHopHeard: false);
    }
    for (var i = 0; i < 4; i++) {
      g.observePath(path([...a277, ...f5ee, ...aa77]), 2,
          const ObservationOrigin.anonymous(),
          messageId: 'f5ee-$i', lastHopHeard: false);
    }
    g.observeOwnEcho(path(a277), 2);
    for (var i = 0; i < 3; i++) {
      g.observeContactSender(annPk, path([...aa77, ...a277]), 2,
          confirmed: true, messageId: 'ann-$i');
    }
  }

  /// [span] of listening: a packet heard over a repeater every 5 minutes,
  /// naming each of [seeing] (a copy passed on by it alone).
  void listen(PathGraph g, Duration span,
      {List<List<int>> seeing = const [a277, f5ee, aa77]}) {
    for (var t = 0; t < span.inMinutes; t += 5) {
      nowMs += 5 * minute;
      for (final code in seeing) {
        g.observePath(path(code), 2, const ObservationOrigin.anonymous());
      }
    }
  }

  /// Whether the dump marks [hash] offline.
  bool offline(PathGraph g, String hash) => (g.exportGraph()['nodes'] as List)
      .any((n) => (n as Map)['id'] == hash && n['offline'] == true);

  String way(PathGraph g) => switch (g.findPath(annPk)) {
        RouteResult(:final pathBytes) => hex(pathBytes),
        DirectResult() => 'direct',
        FloodResult() => 'flood',
      };

  group('in memory', () {
    setUp(() async {
      nowMs = DateTime.utc(2026, 12, 16, 9).millisecondsSinceEpoch;
      graph = await open(NativeDatabase.memory());
      mesh(graph);
    });

    tearDown(() => graph.dispose());

    // L133: "A repeater is offline once this radio has listened for 3 days
    // without seeing it. It starts no route, carries none and ends none".
    test('unseen for 3 days of listening, a repeater carries no route', () {
      expect(way(graph), 'A277AD77AA77');
      listen(graph, const Duration(hours: 71));
      expect(way(graph), 'A277AD77AA77', reason: '71 hours of listening');
      listen(graph, const Duration(hours: 1));
      expect(way(graph), 'A277F5EEAA77', reason: '72 hours of listening');
    });

    // L133: "That holds for one their newest list names, too."
    test(
        'an offline repeater ends no route, though their newest list names '
        'it first', () {
      for (var i = 0; i < 30; i++) {
        graph.observePath(
            path([...a277, ...ad77]), 2, const ObservationOrigin.anonymous(),
            messageId: 'a277-ad77-$i', lastHopHeard: false);
      }
      graph.observeContactBest(annPk, ['AD77', 'AA77']);
      expect(way(graph), 'A277AD77');
      listen(graph, const Duration(hours: 72));
      expect(way(graph), 'A277F5EEAA77');
    });

    // L133: "It starts no route". L135: "A delivery alone is no
    // sighting".
    test(
        'an offline repeater starts no route, though deliveries keep '
        'proving it', () {
      for (var t = 0; t < 72 * 60; t += 5) {
        nowMs += 5 * minute;
        // Delivered with nobody listened for: a proof, and no sighting.
        graph.reportSendResult(path([...a277, ...ad77, ...aa77]), true,
            contactPubkey: annPk);
        for (final code in const [f5ee, aa77, ad77]) {
          graph.observePath(path(code), 2, const ObservationOrigin.anonymous());
        }
      }
      expect(graph.startOrder(), isNot(contains('A277')));
      expect(way(graph), 'flood');
    });

    // L135: "A delivery alone is no sighting: their phone may have opened
    // the DM from an earlier repeater of the route".
    test('a delivery over an offline repeater does not bring it back', () {
      listen(graph, const Duration(hours: 72));
      expect(way(graph), 'A277F5EEAA77');
      graph.reportSendResult(path([...a277, ...ad77, ...aa77]), true,
          contactPubkey: annPk, hopsHeard: 1);
      expect(way(graph), 'A277F5EEAA77');
      graph.reportArrivedAfterAll(path([...a277, ...ad77, ...aa77]),
          contactPubkey: annPk, hopsHeard: 1);
      expect(way(graph), 'A277F5EEAA77');
    });

    // L135: "This radio sees a repeater when a packet it hears names that
    // repeater anywhere on its path, or gives a path that does (a path
    // reply, the way an ACK gives, a trace that came back), or when the
    // repeater's own advert comes in, passed on or not. Seen again, an
    // offline repeater is back at once."
    group('seen again, back at once', () {
      setUp(() => listen(graph, const Duration(hours: 72)));

      test('in the middle of a path', () {
        graph.observePath(path([...beef, ...ad77, ...f5ee]), 2,
            const ObservationOrigin.anonymous());
        expect(way(graph), 'A277AD77AA77');
      });

      test('on the path a path reply gives', () {
        graph.reportSendResult(path([...a277, ...ad77, ...aa77]), true,
            contactPubkey: annPk, tally: false);
        expect(way(graph), 'A277AD77AA77');
      });

      test('by its own advert, passed on', () {
        graph.ingestNode('AD77', name: 'Mountain', pubkey: 'ad77' * 16);
        expect(way(graph), 'A277AD77AA77');
      });

      test('on a trace that came back', () {
        graph.observeTrace(['A277', 'AD77', 'A277'], [8, 6, 7, 9]);
        expect(way(graph), 'A277AD77AA77');
      });

      test('on the one-hop path a path reply gives', () {
        graph.reportSendResult(path(ad77), true,
            contactPubkey: annPk, tally: false);
        expect(offline(graph, 'AD77'), isFalse);
      });

      // L82: "This radio hears a repeater when it hears that repeater
      // send": passing a packet of mine on, it sent.
      test('passing a packet of mine on', () {
        graph.observePassedOn(path([...ad77, ...aa77]), 2);
        expect(offline(graph, 'AD77'), isFalse);
      });
    });

    // L133: "It starts no route". L84: "a silent repeater starts nothing,
    // the one in use included". L54: a stored route that starts at a
    // repeater that may not start a route is replaced.
    test('an offline one in use is silent, and may start no stored route',
        () {
      for (var t = 0; t < 72 * 60; t += 5) {
        nowMs += 5 * minute;
        // Delivered with nobody listened for: a proof, and no sighting.
        graph.reportSendResult(path([...a277, ...ad77, ...aa77]), true,
            contactPubkey: annPk);
        for (final code in const [f5ee, aa77, ad77]) {
          graph.observePath(path(code), 2, const ObservationOrigin.anonymous());
        }
      }
      expect(graph.startState(), (inUse: 'A277', inDoubt: false, silent: true));
      expect(graph.mayStartRoutes('A277'), isFalse);
    });

    // The log says when a repeater goes offline or comes back; one the
    // clean-up or a Pathfinder clear deleted did not come back.
    test('a repeater offline and then deleted is not said to be back',
        () async {
      final told = <(String, bool)>[];
      graph.onOffline = (hash,
              {required offline, required unseenListenedMs, lastSeen}) =>
          told.add((hash, offline));
      way(graph);
      listen(graph, const Duration(hours: 72));
      way(graph);
      expect(told, contains(('AD77', true)));
      await graph.clearLearnedData();
      graph.exportGraph();
      expect(told, isNot(contains(('AD77', false))));
    });

    // L137: "With the app off, the radio off, out of range or on another
    // mesh, nothing is heard, and the 3 days stand still."
    test(
        'time with nothing heard does not count: 5 days off, then 71 hours '
        'of listening, and it still carries', () {
      graph.setListening(false);
      nowMs += 5 * day;
      graph.setListening(true);
      // The first packet after them counts 10 minutes.
      listen(graph, const Duration(hours: 71));
      expect(way(graph), 'A277AD77AA77');
      listen(graph, const Duration(hours: 1));
      expect(way(graph), 'A277F5EEAA77');
    });

    // L137: "Only time in which this radio hears other repeaters counts:
    // up to 10 minutes after each packet it hears that came over a
    // repeater."
    test('a packet an hour counts 10 minutes of listening each', () {
      // 6 days and 23 hours of packets an hour apart: 7 x 24 x 10 minutes
      // is 28 hours of listening.
      for (var h = 0; h < 7 * 24; h++) {
        nowMs += hour;
        graph.observePath(path(a277), 2, const ObservationOrigin.anonymous());
      }
      expect(way(graph), 'A277AD77AA77');
    });

    // L133: "It starts no route, carries none and ends none, a DM's, an
    // ACK's or a trace's ... A trace to an offline repeater goes only by a
    // way picked by hand."
    test("a trace's way goes neither to nor through an offline repeater", () {
      expect(hex((graph.findPathToRepeater('AD77') as RouteResult).pathBytes),
          'A277AD77');
      listen(graph, const Duration(hours: 72));
      expect(graph.findPathToRepeater('AD77'), isNot(isA<RouteResult>()));
      expect(hex((graph.findPathToRepeater('AA77') as RouteResult).pathBytes),
          'A277F5EEAA77');
    });

    // L257: "A row, an outgoing repeater's or an end's, or a link, unseen
    // this long is deleted whole; a link once traced or delivered on too".
    test(
        'a link once delivered on or traced is deleted after 30 days '
        'unseen', () {
      graph.reportSendResult(path([...a277, 0x13, 0x12]), true);
      graph.observeTrace(['A277', '8802'], [8, 6, 7]);
      listen(graph, const Duration(days: 31));
      graph.sweepStale();
      final edges = graph.snapshot().edges.keys;
      expect(edges, isNot(contains(('A277', '1312'))));
      expect(edges, isNot(contains(('A277', '8802'))));
    });

    // For checking by eye: the dump says which repeaters are offline.
    test('the dump marks an offline repeater', () {
      listen(graph, const Duration(hours: 72));
      final nodes = {
        for (final n in graph.exportGraph()['nodes'] as List)
          (n as Map)['id']: n,
      };
      expect(nodes['AD77']?['offline'], isTrue);
      expect(nodes['F5EE']?['offline'], isNot(isTrue));
    });
  });

  // L110: "A Pathfinder backup and a session checkpoint carry each
  // record"; one without the listening clock is read as at the update,
  // from when it was saved: the time since is no listening.
  test('a checkpoint without the listening clock, restored 20 days later: '
      'nothing seen before it was saved is offline', () async {
    nowMs = DateTime.utc(2026, 12, 1, 9).millisecondsSinceEpoch;
    final a = await open(NativeDatabase.memory());
    mesh(a);
    listen(a, const Duration(hours: 1));
    final doc = a.saveSession()..remove('listened_ms');
    for (final n in doc['nodes'] as List) {
      (n as Map).remove('seen_listened');
    }
    await a.dispose();
    nowMs += 20 * day;
    final b = await open(NativeDatabase.memory());
    await b.loadSession(doc);
    expect(offline(b, 'A277'), isFalse);
    expect(offline(b, 'AA77'), isFalse);
    expect(offline(b, 'AD77'), isFalse);
    await b.dispose();
  });

  group('on a file', () {
    Future<File> file() async {
      final dir = Directory.systemTemp.createTempSync('offline');
      dirs.add(dir);
      return File('${dir.path}/g.db');
    }

    // L137 and the tests row: "across a restart: the clock stands still".
    test(
        'the listening clock is kept across a restart, and the time across '
        'it counts for nothing', () async {
      nowMs = DateTime.utc(2026, 12, 16, 9).millisecondsSinceEpoch;
      final f = await file();
      var g = await open(NativeDatabase(f));
      mesh(g);
      listen(g, const Duration(hours: 48));
      g.setListening(false);
      await g.dispose();
      nowMs += 10 * day;
      g = await open(NativeDatabase(f));
      // The first packet after the restart: no time before it counts.
      listen(g, const Duration(minutes: 5));
      expect(way(g), 'A277AD77AA77');
      listen(g, const Duration(hours: 23));
      expect(way(g), 'A277AD77AA77');
      listen(g, const Duration(hours: 1));
      expect(way(g), 'A277F5EEAA77');
      await g.dispose();
    });

    // The tests row: "at the update, the time from last seen to the last
    // listening counts". L139: "At the newest save the rule takes those
    // four out of routing".
    test(
        'at the update, the time from last seen to the last listening '
        'counts, and the time after it does not', () async {
      nowMs = DateTime.utc(2026, 12, 16, 9).millisecondsSinceEpoch;
      final f = await file();
      var g = await open(NativeDatabase(f));
      mesh(g);
      // BEEF, heard an hour before this radio last listened.
      nowMs -= hour;
      for (var i = 0; i < 30; i++) {
        g.observePath(
            path([...a277, ...beef]), 2, const ObservationOrigin.anonymous(),
            messageId: 'beef-$i', lastHopHeard: false);
      }
      nowMs += hour;
      await g.dispose();
      final listenedUntil = nowMs;
      // As the last build left it: AD77 last heard 4 days before this
      // radio last listened, no listening clock and no stamps.
      final db = PathGraphDatabase(NativeDatabase(f));
      await db.customStatement('UPDATE graph_nodes SET last_heard = '
          "${listenedUntil - 4 * day} WHERE hash_bytes = 'AD77'");
      for (final column in ['seen_listened']) {
        final has =
            (await db.customSelect('PRAGMA table_info(graph_nodes)').get())
                .any((r) => r.read<String>('name') == column);
        if (has) {
          await db.customStatement('UPDATE graph_nodes SET $column = NULL');
        }
      }
      await db
          .customStatement("DELETE FROM graph_meta WHERE key = 'listened_ms'");
      await db.customStatement(
          'INSERT OR REPLACE INTO graph_meta (key, value) VALUES '
          "('listened_until', '$listenedUntil')");
      await db.customStatement('PRAGMA user_version = 13');
      await db.close();
      // The update is installed 10 days later.
      nowMs += 10 * day;
      g = await open(NativeDatabase(f));
      listen(g, const Duration(minutes: 5));
      expect(way(g), 'A277F5EEAA77', reason: 'AD77 is offline at once');
      expect(g.findPathToRepeater('BEEF'), isA<RouteResult>(),
          reason: 'unseen for an hour before the last listening; the 10 '
              'days before the update are no listening');
      await g.dispose();
    });
  });
}
