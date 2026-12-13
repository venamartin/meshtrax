import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const bobPk = 'b0' 'b0' 'b0';
const carolPk = 'c0' 'c0' 'c0';
const a277 = [0xA2, 0x77];
const beef = [0xBE, 0xEF];
const minute = 60 * 1000;

/// selfAdvice: one Discover settles a doubt about MY side of the air.
/// Never about theirs. Three doubts: a doorstep not heard passing on a
/// packet sent twice, no proven repeater to start a route at, and a whole
/// ladder nobody answered or echoed.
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

  void advance(int ms) => nowMillis += ms;

  /// Bob and Carol both sit behind A277 (A277 → BEEF → them).
  void corridors() {
    for (final who in [bobPk, carolPk]) {
      graph.reportSendResult(path([...a277, ...beef]), true, contactPubkey: who);
    }
  }

  test('nothing to say with no cell and nothing wrong', () {
    corridors();
    expect(graph.selfAdvice(), isNull);
  });

  test('the area the radio is in raises no doubt', () {
    corridors();
    advance(4 * minute); // long enough ago that nothing is filed here
    graph.setPlace('c1_1', const {});
    expect(graph.selfAdvice(), isNull);
    advance(minute);
    graph.setPlace('c9_9', const {});
    expect(graph.selfAdvice(), isNull);
  });

  test('no repeater of mine proven: one Discover would find a start', () {
    expect(graph.selfAdvice(), DiscoverReason.noProvenStart,
        reason: 'nothing is known of my end');
    // One I only hear may start a route, and proves nothing.
    graph.observeRepeaterHeard('A277');
    expect(graph.selfAdvice(), DiscoverReason.noProvenStart);
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 8)],
        failureEpisode: false);
    expect(graph.selfAdvice(), isNull);
  });

  test('my only proven repeater failed twice since its proof: the same '
      'doubt, until it proves itself', () {
    corridors();
    graph.reportSendResult(path([...a277, ...beef]), false,
        contactPubkey: bobPk);
    expect(graph.selfAdvice(), isNull,
        reason: 'one failure moves no start (owner, 2026-12-12)');
    graph.reportSendResult(path([...a277, ...beef]), false,
        contactPubkey: bobPk);
    expect(graph.selfAdvice(), DiscoverReason.noProvenStart);
    graph.observeOwnEcho(path(a277), 2);
    expect(graph.selfAdvice(), isNull);
  });

  test('a doorstep not heard passing on a packet sent twice, until it '
      'proves itself', () {
    corridors();
    graph.reportSendResult(path([...a277, ...beef]), false,
        contactPubkey: bobPk, hopsHeard: 0);
    expect(graph.selfAdvice(), DiscoverReason.doorstepSilent);
    // A proof ends the doubt.
    graph.observeOwnEcho(path(a277), 2);
    expect(graph.selfAdvice(), isNull);
  });

  test('a silent doorstep is a doubt for ten minutes', () {
    corridors();
    graph.reportSendResult(path([...a277, ...beef]), false,
        contactPubkey: bobPk, hopsHeard: 0);
    advance(9 * minute);
    expect(graph.selfAdvice(), DiscoverReason.doorstepSilent);
    advance(2 * minute);
    expect(graph.selfAdvice(), isNull,
        reason: 'the doubt is over, and one silence moves no start');
  });

  test('a whole ladder unanswered with no echo, for ten minutes', () {
    corridors();
    graph.reportLadderEnded(bobPk, delivered: false, echoHeard: null);
    expect(graph.selfAdvice(), isNull, reason: 'no flood was observable');
    graph.reportLadderEnded(bobPk, delivered: false, echoHeard: true);
    expect(graph.selfAdvice(), isNull, reason: 'somebody echoed it');
    graph.reportLadderEnded(bobPk, delivered: false, echoHeard: false);
    expect(graph.selfAdvice(), DiscoverReason.ladderUnanswered);
    advance(11 * minute);
    expect(graph.selfAdvice(), isNull);
  });

  test('a repeater proving it hears me ends the unanswered ladder\x27s doubt',
      () {
    corridors();
    graph.reportLadderEnded(bobPk, delivered: false, echoHeard: false);
    expect(graph.selfAdvice(), DiscoverReason.ladderUnanswered);
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 8)],
        failureEpisode: false);
    expect(graph.selfAdvice(), isNull);
  });
}
