import 'dart:io';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:path_graph/src/db/database.dart';
import 'package:test/test.dart';

// At the update (dm-rules.md, section 1, "At the update, and on a new
// radio"): each record starts from what Pathfinder already holds. Each
// proof it counted is one packet, read as a dB reading at the row's stored
// level (carried in full when none is stored), and the failures since its
// last proof are not heard. The outgoing repeater that proved itself last
// becomes the one in use; a contact's end in use is the one that showed
// last.
//
// The outgoing rows are the owner's own, from his Pathfinder export of
// 2026-12-02: his radio's six outgoing repeaters with their proof counts
// (A277's rounded), levels, failures since their last proof and the order
// they last proved in. The contact's rows are made up, on repeaters of the
// same export. The keys are made up.

const selfPk = 'e0' 'e0' 'e0';
const contactPk = 'c1' 'c1' 'c1';
const minute = 60 * 1000;

/// The owner's outgoing repeaters: proofs, the stored level, failures since
/// the last proof, and when it last proved, in minutes after F5EE did.
const ownRows = [
  (hash: 'F5EE', proofs: 11, snr: 6.13, failed: 0, at: 0),
  (hash: 'BEEF', proofs: 7, snr: 5.0, failed: 2, at: 8608),
  (hash: 'A377', proofs: 19, snr: 3.8, failed: 1, at: 8623),
  (hash: '1000', proofs: 6, snr: -5.25, failed: 0, at: 8679),
  (hash: 'AA77', proofs: 70, snr: 8.67, failed: 0, at: 8680),
  (hash: 'A277', proofs: 2700, snr: 11.4, failed: 0, at: 11199),
];

/// A contact's repeaters: times heard carrying their packets first, proofs
/// by a delivery, and when it last showed, in minutes after 1D45 did.
const contactRows = [
  (hash: '1D45', shown: 1, proofs: 0, at: 0),
  (hash: 'AA77', shown: 6, proofs: 2, at: 4210),
  (hash: 'F857', shown: 1, proofs: 0, at: 9655),
  (hash: '3174', shown: 2, proofs: 1, at: 12840),
  (hash: 'A377', shown: 3, proofs: 0, at: 17320),
  (hash: 'AD77', shown: 1, proofs: 0, at: 20515),
];

/// The part of a dB reading that counts as carried.
double carriedPart(double snr) => ((snr + 18) / 26).clamp(0.0, 1.0);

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

  /// A file at today's schema (13) holding [rows], as the last build left
  /// it.
  Future<File> v13(List<String> rows) async {
    final dir = Directory.systemTemp.createTempSync('start_migration');
    dirs.add(dir);
    final file = File('${dir.path}/g.db');
    final db = PathGraphDatabase(NativeDatabase(file));
    for (final row in rows) {
      await db.customStatement(row);
    }
    await db.customStatement('PRAGMA user_version = 13');
    await db.close();
    return file;
  }

  String ownRow(({String hash, int proofs, double snr, int failed, int at}) r,
          {int? at}) =>
      'INSERT INTO contact_ingress (owner_pubkey, repeater_hash, weight, '
      'last_seen, evidence, proven_at, uplink_snr, proven_count, '
      "failed_since_proof) VALUES ('$selfPk', '${r.hash}', "
      '${r.hash == 'A277' ? 12.0 : 3.0}, '
      '${base + (at ?? r.at) * minute}, \'proven\', '
      '${base + (at ?? r.at) * minute}, ${r.snr}, ${r.proofs}, ${r.failed})';

  String contactRow(({String hash, int shown, int proofs, int at}) r) {
    final seen = base + r.at * minute;
    return 'INSERT INTO contact_ingress (owner_pubkey, repeater_hash, '
        'weight, last_seen, evidence, proven_at, final_count, proven_count, '
        "last_heard_at) VALUES ('$contactPk', '${r.hash}', 1.0, $seen, "
        "'${r.proofs > 0 ? 'proven' : 'inferred'}', "
        '${r.proofs > 0 ? seen : 'NULL'}, ${r.shown}, ${r.proofs}, $seen)';
  }

  Future<PathGraph> open(File file) async {
    final graph = PathGraph(NativeDatabase(file),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
    return graph;
  }

  void expectRecords(PathGraph graph) {
    for (final r in ownRows) {
      // No clock fades a record: every row is listed, however old.
      final c = graph
          .egressCandidates()
          .where((c) => c.repeaterHash == r.hash)
          .firstOrNull;
      final part = carriedPart(r.snr);
      expect(c?.carried ?? 0, closeTo(r.proofs * part, 0.01), reason: r.hash);
      expect(c?.notHeard ?? 0, closeTo(r.proofs * (1 - part) + r.failed, 0.01),
          reason: r.hash);
    }
  }

  test(
      "each proof is one packet at the row's level, the failures since are "
      'not heard, and the last to prove is the one in use', () async {
    nowMillis = base + 11200 * minute;
    final file = await v13([for (final r in ownRows) ownRow(r)]);
    var graph = await open(file);
    expectRecords(graph);
    expect(graph.startState().inUse, 'A277');
    await graph.dispose();

    graph = await open(file);
    expectRecords(graph);
    expect(graph.startState().inUse, 'A277');
    await graph.dispose();
  });

  test(
      'the last to prove is the one in use, however light its record: no '
      'record is compared with one built elsewhere', () async {
    // 1000 answered a Discover a minute after A277 last proved itself.
    nowMillis = base + 11201 * minute;
    final file = await v13([
      for (final r in ownRows) ownRow(r, at: r.hash == '1000' ? 11200 : null)
    ]);
    final graph = await open(file);
    expect(graph.startState().inUse, '1000');
    await graph.dispose();
  });

  test(
      "a contact's end in use is the one that showed last; each end's "
      'showings start from the times it heard them first', () async {
    nowMillis = base + 20600 * minute;
    final file = await v13([for (final r in contactRows) contactRow(r)]);
    final graph = await open(file);
    expect(graph.endInUse(contactPk), 'AD77',
        reason: 'not AA77, with the most showings and proofs');
    expect({
      for (final c in graph.ingressCandidates(contactPk))
        c.repeaterHash: c.showings
    }, {
      for (final r in contactRows) r.hash: r.shown
    });
    await graph.dispose();
  });
  // dm-rules.md, "Where a route may end": "A delivery shows an end only when
  // it shows which copy they opened", and a row from before the update that
  // never showed ends no route (round 2, probe P3): with no end, the DM
  // floods for want of one, not for want of a chain of repeaters.
  test('a contact known only by deliveries before the update has no end: '
      'it floods for want of one shown to be theirs', () async {
    nowMillis = base + 11200 * minute;
    final file = await v13([
      for (final r in ownRows) ownRow(r),
      contactRow((hash: 'AA77', shown: 0, proofs: 2, at: 11000)),
    ]);
    final graph = await open(file);
    graph.observeRepeaterHeard('A277');
    final result = graph.findPath(contactPk);
    expect(result, isA<FloodResult>());
    expect((result as FloodResult).reason, FloodReason.noProvenEndpoint);
    await graph.dispose();
  });
}
