import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

// Field finding 2026-10-14: GWQ (no GPS) learned A277 at home, moved 20
// miles to Aptos where 8802 heard it, and every DM still started at A277.
// My own end must forget by proof, without a position.

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';
const minute = 60 * 1000;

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

  Candidate? egress(String hash) =>
      graph.egressCandidates().where((c) => c.repeaterHash == hash).firstOrNull;

  void echo(List<int> firstHop) => graph.observeOwnEcho(path(firstHop), 2);

  // The raw feed files the same echo first: I heard its first hop, at a
  // level (the field order, frame_adapter).
  void heardEcho(List<int> firstHop, double rxSnr) {
    graph.observePath(path(firstHop), 2, const ObservationOrigin.anonymous(),
        rxSnr: rxSnr);
    echo(firstHop);
  }

  test('hearing a proven doorstep neither feeds nor refreshes "hears me"', () {
    echo([0xA2, 0x77]);
    final provenAt = egress('A277')!.provenAt;

    nowMillis += 90 * minute;
    graph.observePath(
        path([0x5B, 0x98, 0xA2, 0x77]), 2, const ObservationOrigin.anonymous());

    final after = egress('A277')!;
    expect(after.provenAt, provenAt);
    expect(after.finalCount, 1, reason: 'the hearing is still counted');
  });

  // An echo is outside every record (dm-rules.md, "Its record"): a flood
  // goes to every repeater, so one that did not echo it has not shown that
  // it missed it.
  test("after a quiet hour, echoes elsewhere leave every repeater's record "
      'as it was', () {
    void passedOn(List<int> hop, int times) {
      for (var i = 0; i < times; i++) {
        graph.observePassedOn(path([...hop, 0xAA, 0x77]), 2, counts: true);
      }
    }

    passedOn([0xAD, 0x77], 4);
    passedOn([0x5B, 0x98], 2);
    nowMillis += 60 * minute;
    echo([0xA2, 0x77]);
    nowMillis += 30 * 1000;
    echo([0xBE, 0xEF]);
    nowMillis += 30 * 1000;
    echo([0xAD, 0x77]);

    expect(egress('AD77')?.carried, 4);
    expect(egress('AD77')?.notHeard, 0);
    expect(egress('5B98')?.carried, 2);
    expect(egress('5B98')?.notHeard, 0);
  });
  test('a proven repeater I keep hearing stays in the routes-back list', () {
    // Review finding: proof weight is slashed and no longer fed by
    // hearing, so it must not rank the heard list.
    graph.observePath(
        path([0x41, 0xB1, 0xBE, 0xEF]), 2, const ObservationOrigin.anonymous());
    graph.observeTrace(['BEEF'], [5.0]);
    nowMillis += 16 * minute;
    for (var i = 0; i < 10; i++) {
      graph.observePath(path([0x41, 0xB1, 0xBE, 0xEF]), 2,
          const ObservationOrigin.anonymous());
      echo([0xA2, 0x77]);
      nowMillis += 3 * minute;
    }
    expect(graph.findReturnPathFromRepeater('41B1'), isA<RouteResult>());
  });

  test('moving away hands the route to the doorstep that hears me now', () {
    // Home: A277 echoes my floods and is traced at 11.9 dB with a
    // measured link to AA77, and a delivered DM proves AA77 reaches Bob.
    echo([0xA2, 0x77]);
    for (var i = 0; i < 10; i++) {
      graph.observeTrace(['A277', 'AA77'], [11.9, 11.75, 11.0]);
      graph.reportSendResult(path([0xA2, 0x77, 0xAA, 0x77]), true,
          contactPubkey: bobPk);
    }
    // 8802's corridor to AA77 is two links only ever overheard.
    graph.observePath(path([0x88, 0x02, 0xEC, 0x34, 0xAA, 0x77]), 2,
        const ObservationOrigin.anonymous());

    String firstHop() {
      final r = graph.findPath(bobPk) as RouteResult;
      final b = r.pathBytes;
      return [for (final x in b.take(2)) x.toRadixString(16).padLeft(2, '0')]
          .join();
    }

    expect(firstHop(), 'a277');

    // An hour later, 20 miles away: 8802 echoes my sends, A277 is silent.
    nowMillis += 60 * minute;
    heardEcho([0x88, 0x02], 9.7);
    // Bob's radio still sends its ACK by the way back that ends at A277,
    // which has not been heard for an hour while 8802 is: a flood goes
    // first and teaches it the new way (owner, 2026-12-01).
    expect((graph.findPath(bobPk) as FloodResult).reason,
        FloodReason.wayBackLeftBehind);
    // A contact whose phone picks the way back needs no flood: the route
    // starts at once where this radio is heard from now, measured corridor
    // from A277 or not.
    graph.setPicksOwnWayBack(bobPk, true);
    expect(firstHop(), '8802',
        reason: 'A277 has proved nothing for an hour while 8802 just did');
    graph.setPicksOwnWayBack(bobPk, false);

    // The flood reached Bob through 8802: his radio knows the new way back.
    graph.reportSendResult(path([0x88, 0x02, 0xEC, 0x34, 0xAA, 0x77]), true,
        contactPubkey: bobPk, tally: false);
    expect(firstHop(), '8802');
    expect(graph.egressCandidates().first.repeaterHash, '8802');
  });

  test('a doorstep proven by a PATH reply keeps its record when another '
      'echoes', () {
    // Field 2026-10-17: the reply to my flood named BEEF as its first hop.
    // A277's echo after it says nothing of BEEF (dm-rules.md, "Its
    // record").
    graph.reportSendResult(path([0xBE, 0xEF, 0x10, 0x00]), true,
        contactPubkey: bobPk, tally: false);
    for (var i = 0; i < 3; i++) {
      graph.observePassedOn(path([0xBE, 0xEF, 0x10, 0x00]), 2, counts: true);
    }
    expect(egress('BEEF')!.carried, 3);

    nowMillis += 20 * minute;
    echo([0xA2, 0x77]);

    expect(egress('BEEF')!.carried, 3);
    expect(egress('BEEF')!.notHeard, 0);
  });

  test('a doorstep that once echoed my floods keeps its record when another '
      'echoes', () {
    echo([0xBE, 0xEF]);
    for (var i = 0; i < 3; i++) {
      graph.observePassedOn(path([0xBE, 0xEF, 0x10, 0x00]), 2, counts: true);
    }
    expect(egress('BEEF')!.carried, 3);

    nowMillis += 20 * minute;
    echo([0xA2, 0x77]);

    expect(egress('BEEF')!.carried, 3);
    expect(egress('BEEF')!.notHeard, 0);
  });

  test('the first proof keeps the hearing tally', () {
    for (var i = 0; i < 12; i++) {
      graph.observePath(path([0x5B, 0x98, 0xBE, 0xEF]), 2,
          const ObservationOrigin.anonymous(),
          messageId: 'heard$i');
    }
    graph.reportSendResult(path([0xBE, 0xEF]), true, contactPubkey: bobPk);

    final b = egress('BEEF')!;
    expect(b.proven, isTrue);
    expect(b.finalCount, 12, reason: 'the hearing tally is kept');
  });

  test('a proof does not make a repeater look freshly heard', () {
    // Both hear 41B1's packets reach me: BEEF two hours ago, AD77 just now.
    graph.observePath(path([0x41, 0xB1, 0xBE, 0xEF]), 2,
        const ObservationOrigin.anonymous());
    nowMillis += 115 * minute;
    graph.observePath(path([0x41, 0xB1, 0xAD, 0x77]), 2,
        const ObservationOrigin.anonymous());
    // Then BEEF proves it hears ME, which says nothing about hearing it.
    nowMillis += 5 * minute;
    graph.reportSendResult(path([0xBE, 0xEF]), true, contactPubkey: bobPk);

    final back = graph.findReturnPathFromRepeater('41B1') as RouteResult;
    final last = back.pathBytes.sublist(back.pathBytes.length - 2);
    expect(last, [0xAD, 0x77],
        reason: 'the way home ends at the repeater I heard most recently');
  });
}
