import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';

void main() {
  late PathGraph graph;
  var nowMillis = 1000000000;

  setUp(() async {
    nowMillis = 1000000000;
    // These tests exercise the corridor search; endpoint proof is
    // covered in evidence_test, so inferred doorsteps are allowed here.
    graph = PathGraph(NativeDatabase.memory(),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(
            newCodeConfirmMinutes: 0, allowInferredEndpoints: true));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
  });

  tearDown(() => graph.dispose());

  /// Makes edge a<->b seen both ways. Payload-grade observations
  /// (lastHopHeard: false) so no egress candidates are minted as a side
  /// effect — tests control candidates solely through anchor().
  void link(List<int> a, List<int> b) {
    graph.observePath(path([...a, ...b]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    graph.observePath(path([...b, ...a]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
  }

  /// Doorsteps: A277 hears me, 88A9 hears Bob. Single-hop paths so no
  /// edges are created as a side effect.
  void anchor() {
    graph.reportSendResult(path([0xA2, 0x77]), true); // proven egress A277
    // Payload-embedded path (e.g. path-return): ingress only, the last
    // hop was not heard over RF.
    graph.observePath(path([0x88, 0xA9]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk), lastHopHeard: false);
  }

  test('routes my doorstep -> their doorstep over a seen corridor', () {
    anchor();
    link([0xA2, 0x77], [0x88, 0xA9]);
    final result = graph.findPath(bobPk);
    expect(result, isA<RouteResult>());
    final route = result as RouteResult;
    expect(route.pathBytes, [0xA2, 0x77, 0x88, 0xA9]);
    expect(route.estDelivery, inExclusiveRange(0, 1.0001));
  });

  test('a corridor seen only in the outbound direction routes', () {
    anchor();
    // Only A277 -> 88A9 observed; reverse never — that is the direction
    // my packet will travel.
    graph.observePath(path([0xA2, 0x77, 0x88, 0xA9]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    final result = graph.findPath(bobPk);
    expect((result as RouteResult).pathBytes, [0xA2, 0x77, 0x88, 0xA9]);
  });

  // Owner, 2026-11-28: "A to B heard many times we have to presume B to
  // A." It floods only where nothing was heard on the link at all.
  test('a corridor seen only in the opposite direction is presumed', () {
    anchor();
    expect((graph.findPath(bobPk) as FloodResult).reason,
        FloodReason.noCorridor);
    graph.observePath(path([0x88, 0xA9, 0xA2, 0x77]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    expect((graph.findPath(bobPk) as RouteResult).pathBytes,
        [0xA2, 0x77, 0x88, 0xA9]);
  });

  test('no candidates floods with noEvidence', () {
    expect((graph.findPath(bobPk) as FloodResult).reason,
        FloodReason.noEvidence);
  });

  test('shared doorstep yields a single-hop path', () {
    graph.reportSendResult(path([0xA2, 0x77]), true);
    graph.observePath(path([0xA2, 0x77, 0xEC, 0x34]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk)); // A277 hears Bob too
    final result = graph.findPath(bobPk);
    expect(result, isA<RouteResult>());
    expect((result as RouteResult).pathBytes, [0xA2, 0x77]);
  });

  test('loud dead-end loses to quieter candidate with a real route', () {
    anchor();
    // EC34 is a much louder egress candidate — but routes nowhere.
    for (var i = 0; i < 10; i++) {
      graph.reportSendResult(path([0xEC, 0x34]), true);
    }
    link([0xA2, 0x77], [0x88, 0xA9]); // quiet A277 has the route
    final result = graph.findPath(bobPk);
    expect(result, isA<RouteResult>());
    expect((result as RouteResult).pathBytes.sublist(0, 2), [0xA2, 0x77]);
  });

  test('a strong doorstep with a longer corridor beats a weak one with a short corridor',
      () async {
    // A277 hears me well (proven five times); 1000 heard me once. Bob is
    // heard through 41B1. 1000 links to 41B1 directly; A277 needs BEEF.
    Future<PathGraph> build(double doorstepWeight,
        {bool measureWeak = false}) async {
      final g = PathGraph(NativeDatabase.memory(),
          config: PathGraphConfig(
              newCodeConfirmMinutes: 0, doorstepWeight: doorstepWeight));
      await g.init();
      g.setRadioIdentity(selfPk, 2);
      for (var i = 0; i < 5; i++) {
        g.reportSendResult(path([0xA2, 0x77]), true);
      }
      g.reportSendResult(path([0x10, 0x00]), true);
      if (measureWeak) {
        g.observeDiscoverResults(
            [const DiscoverResponse(repeaterHash: '1000', uplinkSnr: -12)]);
      }
      g.observePath(path([0x41, 0xB1]), 2,
          const ObservationOrigin.pubkeyConfirmed(bobPk), lastHopHeard: false);
      // Each link heard ten times: rated 50%.
      void both(List<int> a, List<int> b) {
        for (var i = 0; i < 10; i++) {
          g.observePath(path([...a, ...b]), 2,
              const ObservationOrigin.anonymous(), lastHopHeard: false);
          g.observePath(path([...b, ...a]), 2,
              const ObservationOrigin.anonymous(), lastHopHeard: false);
        }
      }

      both([0x10, 0x00], [0x41, 0xB1]);
      both([0xA2, 0x77], [0xBE, 0xEF]);
      both([0xBE, 0xEF], [0x41, 0xB1]);
      return g;
    }

    final strong = await build(3);
    expect((strong.findPath(bobPk) as RouteResult).pathBytes,
        [0xA2, 0x77, 0xBE, 0xEF, 0x41, 0xB1],
        reason: 'start at the repeater that hears me best');
    await strong.dispose();

    final flat = await build(1);
    expect((flat.findPath(bobPk) as RouteResult).pathBytes,
        [0xA2, 0x77, 0xBE, 0xEF, 0x41, 0xB1],
        reason: 'A277 is in use and starts every route it has: 1000 proved '
            'itself after it with no better share');
    await flat.dispose();

    final measured = await build(1, measureWeak: true);
    expect((measured.findPath(bobPk) as RouteResult).pathBytes.sublist(0, 2),
        [0xA2, 0x77],
        reason: 'a measured weak uplink loses even without the knob');
    await measured.dispose();
  });

  // Owner, 2026-11-27: "If repeater A hears repeater B 1000 times it is
  // good." Field graph: 96% of links stood at one fixed 50%, and a DM went
  // over a link heard twice beside links heard two thousand times.
  test('of two corridors the same length, the one heard often wins', () {
    anchor();
    void heard(List<int> a, List<int> b, int times) {
      for (var i = 0; i < times; i++) {
        graph.observePath(path([...a, ...b]), 2,
            const ObservationOrigin.anonymous(), lastHopHeard: false);
      }
    }

    // Each link heard both ways.
    void both(List<int> a, List<int> b, int times) {
      heard(a, b, times);
      heard(b, a, times);
    }

    both([0xA2, 0x77], [0xBE, 0xEF], 200);
    both([0xBE, 0xEF], [0x88, 0xA9], 200);
    both([0xA2, 0x77], [0xEC, 0x34], 200);
    both([0xEC, 0x34], [0x88, 0xA9], 2);
    final route = graph.findPath(bobPk) as RouteResult;
    expect(route.pathBytes, [0xA2, 0x77, 0xBE, 0xEF, 0x88, 0xA9]);
    expect(route.hopProbabilities, everyElement(greaterThan(0.9)));
  });

  // Owner, 2026-11-28: a radio hears packets on their way to it, so a far
  // link is heard often coming in and seldom going out. A corridor heard
  // constantly coming in is preferred going out over one barely heard.
  test('a corridor heard often the other way beats one barely heard', () {
    anchor();
    void heard(List<int> a, List<int> b, int times) {
      for (var i = 0; i < times; i++) {
        graph.observePath(path([...a, ...b]), 2,
            const ObservationOrigin.anonymous(), lastHopHeard: false);
      }
    }

    // Through BEEF: never heard going out, constantly coming in.
    heard([0x88, 0xA9], [0xBE, 0xEF], 300);
    heard([0xBE, 0xEF], [0xA2, 0x77], 300);
    // Through EC34: heard a few times going out, never coming in.
    heard([0xA2, 0x77], [0xEC, 0x34], 6);
    heard([0xEC, 0x34], [0x88, 0xA9], 6);
    final route = graph.findPath(bobPk) as RouteResult;
    expect(route.pathBytes, [0xA2, 0x77, 0xBE, 0xEF, 0x88, 0xA9]);
    expect(route.hopProbabilities, everyElement(greaterThan(0.9)));
  });

  test('multi-hop route through the trunk', () {
    anchor();
    link([0xA2, 0x77], [0xEC, 0x34]);
    link([0xEC, 0x34], [0x88, 0xA9]);
    final result = graph.findPath(bobPk);
    expect(result, isA<RouteResult>());
    expect((result as RouteResult).pathBytes,
        [0xA2, 0x77, 0xEC, 0x34, 0x88, 0xA9]);
  });

  test('findPathToRepeater: doorstep target is single hop, trunk is multi',
      () {
    graph.reportSendResult(path([0xA2, 0x77]), true);
    expect((graph.findPathToRepeater('A277') as RouteResult).pathBytes,
        [0xA2, 0x77]);

    link([0xA2, 0x77], [0xEC, 0x34]);
    expect((graph.findPathToRepeater('EC34') as RouteResult).pathBytes,
        [0xA2, 0x77, 0xEC, 0x34]);

    expect(graph.findPathToRepeater('F857'), isA<FloodResult>());
  });

  test('beta steers hop tolerance', () async {
    // With beta near 1, a 2-hop strong route should beat... build both:
    // direct weak-ish corridor vs detour. Here just assert route search
    // respects maxHops budget: a corridor longer than maxHops floods.
    final tiny = PathGraph(NativeDatabase.memory(),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0, maxHops: 2));
    await tiny.init();
    tiny.setRadioIdentity(selfPk, 2);
    tiny.reportSendResult(path([0xA2, 0x77]), true);
    tiny.observePath(path([0x88, 0xA9]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk), lastHopHeard: false);
    // 3-hop corridor: A277 - EC34 - 88A9.
    for (final pair in [
      ([0xA2, 0x77], [0xEC, 0x34]),
      ([0xEC, 0x34], [0x88, 0xA9])
    ]) {
      tiny.observePath(path([...pair.$1, ...pair.$2]), 2,
          const ObservationOrigin.anonymous(), lastHopHeard: false);
      tiny.observePath(path([...pair.$2, ...pair.$1]), 2,
          const ObservationOrigin.anonymous(), lastHopHeard: false);
    }
    final result = tiny.findPath(bobPk);
    expect(result, isA<FloodResult>(),
        reason: '3 hops exceeds maxHops=2 budget');
    await tiny.dispose();
  });
}
