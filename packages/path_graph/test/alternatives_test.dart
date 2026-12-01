import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';

void main() {
  late PathGraph graph;

  setUp(() async {
    // Corridor search only; endpoint proof is covered in evidence_test.
    graph = PathGraph(NativeDatabase.memory(),
        config: const PathGraphConfig(
            newCodeConfirmMinutes: 0, allowInferredEndpoints: true));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
  });

  tearDown(() => graph.dispose());

  void link(List<int> a, List<int> b) {
    graph.observePath(path([...a, ...b]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    graph.observePath(path([...b, ...a]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
  }

  test('alternatives diverge: second route avoids the first corridor', () {
    graph.reportSendResult(path([0xA2, 0x77]), true);
    graph.observePath(path([0x13, 0x12]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk), lastHopHeard: false);
    // Two disjoint corridors: direct link, and a detour via 5CBB.
    link([0xA2, 0x77], [0x13, 0x12]);
    link([0xA2, 0x77], [0x5C, 0xBB]);
    link([0x5C, 0xBB], [0x13, 0x12]);

    expect((graph.findPath(bobPk) as RouteResult).pathBytes,
        [0xA2, 0x77, 0x13, 0x12]);
    // What a message tries after its best route: the best is not repeated.
    final alternatives = graph.findAlternatives(bobPk, count: 3);
    expect(alternatives.single.pathBytes,
        [0xA2, 0x77, 0x5C, 0xBB, 0x13, 0x12]);
  });

  test('no candidates yields no alternatives', () {
    expect(graph.findAlternatives(bobPk), isEmpty);
  });

  // The stored-route keeper asks for both for every recent contact: one
  // link map serves both searches.
  test('findRoutes gives what findPath and findAlternatives give', () {
    expect(graph.findRoutes(bobPk).best, isA<FloodResult>());
    expect(graph.findRoutes(bobPk).alternatives, isEmpty);

    graph.reportSendResult(path([0xA2, 0x77]), true);
    graph.observePath(path([0x13, 0x12]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk), lastHopHeard: false);
    link([0xA2, 0x77], [0x13, 0x12]);
    link([0xA2, 0x77], [0x5C, 0xBB]);
    link([0x5C, 0xBB], [0x13, 0x12]);

    final both = graph.findRoutes(bobPk.toUpperCase(), count: 3);
    final best = both.best as RouteResult;
    final alone = graph.findPath(bobPk) as RouteResult;
    expect(best.pathBytes, alone.pathBytes);
    expect(best.estDelivery, closeTo(alone.estDelivery, 1e-6));
    expect(both.alternatives.map((r) => r.pathBytes),
        graph.findAlternatives(bobPk, count: 3).map((r) => r.pathBytes));
    expect(both.alternatives.single.pathBytes,
        [0xA2, 0x77, 0x5C, 0xBB, 0x13, 0x12],
        reason: 'the detour; the best route is not among them');
  });
}
