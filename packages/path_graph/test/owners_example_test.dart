import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

// The owner's example, 2026-12-14: "I always need to send via A277 because
// it can hear me really well. Bob always needs to send via AB77 because it
// can hear him really well." Bob's flood reached me on AB77,1000,A277. My
// route to Bob is A277,1000,AB77, and Bob's to me is AB77,1000,A277, even
// when Bob got my DM through 1000.
//
// The repeaters are the owner's, from his Pathfinder export of 2026-12-02:
// A277 heard this radio in 2,698 proofs at about +11 dB; 1000 proved itself
// 6 times at -5.3 dB, and this radio hears it loud, often at +9 dB; the
// links A277>1000 and 1000>A277 are in it. AB77 and its link with 1000 are
// the owner's own words (Bob's repeater can hear 1000, and 1000 can hear
// AB77). Bob and the two radios' keys are made up.
//
// dm-rules.md, section 1: "Where a route may start" and "Where a route may
// end".

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const mePk = 'e0' 'e0' 'e0';
const bobPk = 'b0' 'b0' 'b0';
const minute = 60 * 1000;

const a277 = [0xA2, 0x77];
const r1000 = [0x10, 0x00];
const ab77 = [0xAB, 0x77];

/// The hops of [r], as 'A277,1000,AB77', or 'flood'.
String hops(PathResult r) => switch (r) {
      RouteResult(:final pathBytes) => [
          for (var i = 0; i < pathBytes.length; i += 2)
            pathBytes
                .sublist(i, i + 2)
                .map((b) => b.toRadixString(16).padLeft(2, '0'))
                .join()
                .toUpperCase()
        ].join(','),
      FloodResult() => 'flood',
      DirectResult() => 'direct',
    };

void main() {
  var nowMillis = 1000000000;
  final graphs = <PathGraph>[];

  Future<PathGraph> radio(String selfPk) async {
    final graph = PathGraph(NativeDatabase.memory(),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
    graphs.add(graph);
    return graph;
  }

  setUp(() => nowMillis = 1000000000);

  tearDown(() async {
    for (final g in graphs) {
      await g.dispose();
    }
    graphs.clear();
  });

  /// A link [from] > [to], heard often in that direction.
  void link(PathGraph graph, List<int> from, List<int> to) {
    for (var i = 0; i < 30; i++) {
      graph.observePath(
          path([...from, ...to]), 2, const ObservationOrigin.anonymous(),
          lastHopHeard: false, messageId: '$from$to$i');
    }
  }

  Candidate? mine(PathGraph graph, String hash) =>
      graph.egressCandidates().where((c) => c.repeaterHash == hash).firstOrNull;

  /// My radio: 1000 proved itself first, A277 since, by 20 DM tries heard
  /// passed on; 1000 is heard loud. Bob runs MeshTrax; his flood came
  /// AB77,1000,A277, and his list says AB77, then 1000.
  Future<PathGraph> ownersMesh({bool list = true, bool meshTrax = true}) async {
    final graph = await radio(mePk);
    link(graph, a277, r1000);
    link(graph, r1000, ab77);
    for (var i = 0; i < 3; i++) {
      graph.observeOwnEcho(path(r1000), 2);
    }
    nowMillis += minute;
    for (var i = 0; i < 10; i++) {
      graph.observeRepeaterHeard('1000', rxSnr: 9);
    }
    for (var i = 0; i < 20; i++) {
      graph.observePassedOn(path([...a277, ...r1000]), 2, counts: true);
    }
    graph.setPicksOwnWayBack(bobPk, meshTrax);
    final flood = path([...ab77, ...r1000, ...a277]);
    graph.observeContactSender(bobPk, flood, 2,
        confirmed: true, messageId: 'bob-1');
    graph.observeTheirWay(bobPk, flood, 2, snr: 8);
    if (list) {
      graph.observeContactHears(bobPk, 'AB77', snr: 11);
      graph.observeContactHears(bobPk, '1000', snr: 2);
      graph.observeContactBest(bobPk, ['AB77', '1000']);
    }
    return graph;
  }

  /// Bob's radio: 1000 proved itself first, AB77 since; 1000 is heard now.
  /// My flood reached Bob on A277,1000,AB77, and my list says A277.
  Future<PathGraph> bobsMesh({bool linkFromAb77 = true}) async {
    final graph = await radio(bobPk);
    if (linkFromAb77) link(graph, ab77, r1000);
    link(graph, r1000, a277);
    graph.observeOwnEcho(path(r1000), 2);
    nowMillis += minute;
    for (var i = 0; i < 20; i++) {
      graph.observePassedOn(path([...ab77, ...r1000]), 2, counts: true);
    }
    graph.observeRepeaterHeard('1000', rxSnr: 9);
    graph.setPicksOwnWayBack(mePk, true);
    graph.observeContactSender(mePk, path([...a277, ...r1000, ...ab77]), 2,
        confirmed: true, messageId: 'me-1');
    graph.observeContactHears(mePk, 'A277', snr: 12);
    graph.observeContactBest(mePk, ['A277']);
    return graph;
  }

  test(
      'my route to Bob is A277,1000,AB77, though 1000 is heard loud and '
      'proved itself once', () async {
    final graph = await ownersMesh();
    expect(hops(graph.findPath(bobPk)), 'A277,1000,AB77');
    expect(graph.startState().inUse, 'A277');
    expect(graph.startOrder(), ['A277'],
        reason: '1000 proved itself before A277 last did');
  });

  test(
      'Bob got my DM through 1000; my ACK to his next DM still goes '
      'A277,1000,AB77, never 1000,AB77', () async {
    final graph = await ownersMesh();
    // Bob's routed DM, sent AB77,1000,A277, opened from 1000's copy.
    graph.observeTheirWay(bobPk, path([...ab77, ...r1000]), 2, snr: 6);
    graph.observeContactSender(bobPk, path([...ab77, ...r1000]), 2,
        confirmed: true, addressed: true);
    final routes = graph.findRoutes(bobPk);
    expect(hops(routes.best), 'A277,1000,AB77');
    for (final r in routes.alternatives) {
      expect(hops(r), isNot(startsWith('1000')));
    }
  });

  test("Bob's side: AB77,1000,A277", () async {
    final graph = await bobsMesh();
    expect(hops(graph.findPath(mePk)), 'AB77,1000,A277');
    expect(graph.startOrder(), ['AB77'],
        reason: '1000 proved itself before AB77 last did');
  });

  test(
      '1000 proves itself after A277 last did, with a worse share: the '
      'start stays A277', () async {
    final graph = await ownersMesh();
    nowMillis += 1000;
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: '1000', uplinkSnr: -5.3)]);
    // -5.3 dB counts (-5.3 + 18) / 26 carried, the rest not heard.
    expect(mine(graph, '1000')!.carried, closeTo(0.488, 0.01));
    expect(mine(graph, '1000')!.share, closeTo(0.496, 0.01));
    expect(mine(graph, 'A277')!.share, closeTo(21 / 22, 0.001));
    expect(graph.startState().inUse, 'A277');
    expect(graph.startOrder(), ['A277', '1000']);
    expect(hops(graph.findPath(bobPk)), 'A277,1000,AB77',
        reason: 'A277 is searched to every end of Bob before 1000 is');
  });

  test(
      'A277 silent (10 minutes neither heard nor proved) and nobody proved '
      'since: flood, not 1000', () async {
    final graph = await ownersMesh();
    for (var i = 0; i < 11; i++) {
      nowMillis += minute;
      graph.observeRepeaterHeard('1000', rxSnr: 9);
    }
    final result = graph.findPath(bobPk);
    expect(result, isA<FloodResult>());
    expect(
        (result as FloodResult).reason, isNot(FloodReason.wayBackLeftBehind));
    expect(graph.startState(), (inUse: 'A277', inDoubt: true, silent: true));
    expect(graph.startOrder(), isEmpty);
  });

  test(
      'A277 silent, 1000 answered a Discover since: 1000,AB77; A277\'s next '
      'proof, with its better record, takes the start back', () async {
    final graph = await ownersMesh();
    for (var i = 0; i < 11; i++) {
      nowMillis += minute;
      graph.observeRepeaterHeard('1000', rxSnr: 9);
    }
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: '1000', uplinkSnr: -5.3)]);
    expect(hops(graph.findPath(bobPk)), '1000,AB77');
    expect(graph.startState().inUse, '1000');

    nowMillis += 1000;
    graph.observeOwnEcho(path(a277), 2);
    // An echo proves A277 and does not enter its record; the records decide.
    expect(mine(graph, 'A277')!.share, closeTo(21 / 22, 0.001));
    expect(mine(graph, '1000')!.share, closeTo(0.496, 0.01));
    expect(graph.startState().inUse, 'A277',
        reason: '21/22 beats 0.496, and its proof came after 1000\'s');
    expect(hops(graph.findPath(bobPk)), 'A277,1000,AB77');
  });

  test(
      'standard-firmware Bob: AB77 heard many of his adverts first; one '
      'advert heard first by 1000 alone moves nothing', () async {
    final graph = await ownersMesh(list: false, meshTrax: false);
    for (var i = 0; i < 10; i++) {
      graph.observeContactSender(bobPk, path([...ab77, ...r1000, ...a277]), 2,
          confirmed: true, messageId: 'a$i');
    }
    graph.observeContactSender(bobPk, path([...r1000, ...a277]), 2,
        confirmed: true, messageId: 'a10');
    expect(graph.endInUse(bobPk), 'AB77');
    expect(hops(graph.findPath(bobPk, oneChance: true)), 'A277,1000,AB77');
  });

  test(
      'he moves for good: two adverts in a row heard first by 1000, and by '
      'AB77 on none of their copies, so 1000 takes over', () async {
    final graph = await ownersMesh(list: false, meshTrax: false);
    for (var i = 0; i < 10; i++) {
      graph.observeContactSender(bobPk, path([...ab77, ...r1000, ...a277]), 2,
          confirmed: true, messageId: 'a$i');
    }
    for (final id in ['a10', 'a11']) {
      nowMillis += 1000;
      graph.observeContactSender(bobPk, path([...r1000, ...a277]), 2,
          confirmed: true, messageId: id);
    }
    expect(graph.endInUse(bobPk), '1000');
    expect(hops(graph.findPath(bobPk, oneChance: true)), 'A277,1000');
  });

  test(
      "Bob's ACK when his phone knows no way from AB77 to a repeater I "
      'hear: flood, never 1000,A277', () async {
    final graph = await bobsMesh(linkFromAb77: false);
    expect(graph.findPath(mePk), isA<FloodResult>());
  });
}
