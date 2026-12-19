import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:path_graph/src/db/database.dart';
import 'package:test/test.dart';

// Two radios on one preset share one graph, and each is the other's
// contact (round 2's probes P1 and P5). A radio's own rows (its outgoing
// repeaters, its record, the one in use) are kept apart from its rows as
// the other radio's contact (dm-rules.md, section 1, "Where a route may
// start": "Each radio keeps track of its own outgoing repeaters"). The
// repeaters are the real mesh's: A277 and AA77 hear radio A, F5EE heard
// A's advert first where radio B is. The keys are made up.

const aPk = 'a1' 'a1' 'a1';
const bPk = 'b2' 'b2' 'b2';
const minute = 60 * 1000;

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const a277 = [0xA2, 0x77];
const f5ee = [0xF5, 0xEE];

void main() {
  const base = 1000000000;
  var nowMillis = base;
  final dirs = <Directory>[];

  tearDown(() {
    for (final d in dirs) {
      d.deleteSync(recursive: true);
    }
    dirs.clear();
  });

  Future<PathGraph> open(QueryExecutor executor) async {
    final graph = PathGraph(executor,
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    return graph;
  }

  /// Radio B is connected, and radio A, one of its contacts, sends an
  /// advert: F5EE heard it first.
  void bHearsAdvertOfA(PathGraph graph) {
    graph.setRadioIdentity(bPk, 2);
    graph.observeContactSender(aPk, path([...f5ee, ...a277]), 2,
        confirmed: true, messageId: 'advert-of-a');
    nowMillis += minute;
  }

  /// Radio A is connected again, and hears A277 and F5EE.
  void aBack(PathGraph graph) {
    graph.setRadioIdentity(aPk, 2);
    graph.observeRepeaterHeard('A277');
    graph.observeRepeaterHeard('F5EE');
  }

  group('after the update (probe P5)', () {
    late PathGraph graph;

    setUp(() async {
      nowMillis = base;
      graph = await open(NativeDatabase.memory());
      // Radio A: four sends of mine delivered from A277.
      graph.setRadioIdentity(aPk, 2);
      for (var i = 0; i < 4; i++) {
        graph.reportSendResult(path(a277), true);
        nowMillis += 1000;
      }
      graph.observeRepeaterHeard('A277');
      bHearsAdvertOfA(graph);
    });

    tearDown(() => graph.dispose());

    // L44: "A DM, a reply and an ACK leave through an outgoing repeater of
    // this radio: one that has proved it hears this radio." L46: "Each
    // radio keeps track of its own outgoing repeaters ... we don't want
    // anyone telling us that".
    test(
        "radio B filing A's advert moves no start of A's: A's route starts "
        'at A277, which proved it hears A, never at F5EE', () {
      aBack(graph);
      expect(
          graph.startState(), (inUse: 'A277', inDoubt: false, silent: false));
      expect(graph.startOrder(), ['A277']);
      expect(graph.mayStartRoutes('F5EE'), isFalse);
      expect(
          graph
              .egressCandidates()
              .where((c) => c.repeaterHash == 'F5EE' && c.proven),
          isEmpty);
    });

    // L116: "A repeater shows it is theirs when it heard a packet of
    // theirs first". A's own outgoing repeaters say nothing of where B's
    // routes to A end.
    test(
        "B's end for A is the repeater that heard A first, F5EE: A's own "
        'outgoing repeater is no end of A for B', () {
      aBack(graph);
      graph.setRadioIdentity(bPk, 2);
      expect(graph.endInUse(aPk), 'F5EE');
      expect(graph.ingressCandidates(aPk).map((c) => c.repeaterHash), ['F5EE']);
    });
  });

  group('at the update (probe P1)', () {
    /// A file at schema 13 as the last build left it: radio A's own rows
    /// (A277 proved it hears A 40 times, last; AA77 6 times, before it) and
    /// what radio B filed of A as its contact (F5EE heard A's packets
    /// first twice), all under A's key.
    Future<File> v13() async {
      final dir = Directory.systemTemp.createTempSync('two_radios');
      dirs.add(dir);
      final file = File('${dir.path}/g.db');
      final db = PathGraphDatabase(NativeDatabase(file));
      for (final (hash, proofs, at) in [('AA77', 6, 10), ('A277', 40, 20)]) {
        await db.customStatement(
            'INSERT INTO contact_ingress (owner_pubkey, repeater_hash, '
            'weight, last_seen, evidence, proven_at, uplink_snr, '
            "proven_count) VALUES ('$aPk', '$hash', 3.0, "
            "${base + at * minute}, 'proven', ${base + at * minute}, 8.0, "
            '$proofs)');
      }
      await db.customStatement(
          'INSERT INTO contact_ingress (owner_pubkey, repeater_hash, weight, '
          'last_seen, evidence, final_count, last_heard_at) VALUES '
          "('$aPk', 'F5EE', 6.0, ${base + 30 * minute}, 'inferred', 2, "
          '${base + 30 * minute})');
      await db.customStatement('PRAGMA user_version = 13');
      await db.close();
      return file;
    }

    // L108: "At the update, each record starts from what Pathfinder
    // already holds ... The outgoing repeater that proved itself last
    // becomes the one in use". L71: "It is kept with this radio's rows".
    test(
        'radio A connecting first takes the rows under its key as its own: '
        'A277, which proved itself last, is in use, and B filing its advert '
        'later moves nothing', () async {
      nowMillis = base + 40 * minute;
      final graph = await open(NativeDatabase(await v13()));
      addTearDown(graph.dispose);
      graph.setRadioIdentity(aPk, 2);
      graph.observeRepeaterHeard('A277');
      expect(graph.startState().inUse, 'A277');
      final a277Row =
          graph.egressCandidates().firstWhere((c) => c.repeaterHash == 'A277');
      expect(a277Row.carried, closeTo(40, 0.01),
          reason: 'each proof one packet at its stored level, +8 dB');
      bHearsAdvertOfA(graph);
      aBack(graph);
      expect(graph.startState().inUse, 'A277');
      expect(graph.startOrder(), ['A277']);
    });

    // L109: "A radio with no repeater in use (a new radio, or its row is
    // gone) asks with a Discover before its next try." Rows under a key
    // are counted in one place: read first as B's contact, they are B's
    // rows of A.
    test(
        "rows under A's key that B read first as its contact's are B's: A, "
        'connecting later, has no repeater in use, and asks with a '
        'Discover', () async {
      nowMillis = base + 40 * minute;
      final graph = await open(NativeDatabase(await v13()));
      addTearDown(graph.dispose);
      bHearsAdvertOfA(graph);
      expect(graph.endInUse(aPk), 'F5EE');
      aBack(graph);
      expect(graph.startState().inUse, isNull);
      expect(graph.startOrder(), isEmpty);
      expect(graph.selfAdvice(), DiscoverReason.noProvenStart);
    });
  });
}
