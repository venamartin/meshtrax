import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'e0' 'e0' 'e0';
const bobPk = 'b0' 'b0' 'b0';

// Repeaters of the owner's mesh, from his Pathfinder export (2026-12-02);
// every link below was heard there the way a route of mine goes.
const a277 = [0xA2, 0x77];
const aa77 = [0xAA, 0x77];
const f5ee = [0xF5, 0xEE];
const r1000 = [0x10, 0x00];
const c0de = [0xC0, 0xDE];
const r036e = [0x03, 0x6E];
const f4d5 = [0xF4, 0xD5];
const beef = [0xBE, 0xEF];
const r4000 = [0x40, 0x00];
const r5b98 = [0x5B, 0x98];

/// Two chances (dm-rules.md, "Where a route may end"): their phone opens
/// a MeshTrax packet from any repeater on its route it hears, so a route
/// keeps every end of theirs it passes. A route that stops at an end on
/// the way gains nothing while one from the same start goes on through it
/// to a better end. Their radio alone opens a standard DM only from its
/// last repeater's copy: there a route has one chance. The ladder's next
/// route is the chooser's next: another way to the end they hear best goes
/// before a route to a worse end (section 2, The ladder).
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
    // A277 hears me.
    for (var i = 0; i < 4; i++) {
      graph.reportSendResult(path(a277), true);
    }
  });

  tearDown(() => graph.dispose());

  void link(List<int> from, List<int> to) {
    for (var i = 0; i < 30; i++) {
      graph.observePath(
          path([...from, ...to]), 2, const ObservationOrigin.anonymous(),
          lastHopHeard: false, messageId: '$from$to$i');
    }
  }

  /// The start is never silent when a route is asked for.
  ({PathResult best, List<RouteResult> alternatives}) routes(
      {bool oneChance = false}) {
    graph.observeRepeaterHeard('A277');
    return graph.findRoutes(bobPk, oneChance: oneChance);
  }

  List<int> bytesOf(PathResult r) => (r as RouteResult).pathBytes;

  group('Bob hears AA77 best and A277 too', () {
    setUp(() {
      link(a277, aa77);
      graph.observeContactHears(bobPk, 'AA77', snr: 10);
      graph.observeContactHears(bobPk, 'A277', snr: 3);
      graph.observeContactBest(bobPk, ['AA77', 'A277']);
    });

    test('A277,AA77 covers A277 too: A277 alone is not tried', () {
      final r = routes();
      expect(bytesOf(r.best), [...a277, ...aa77]);
      expect(r.alternatives.map((r) => r.pathBytes),
          isNot(contains(equals(a277))));
    });

    // dm-rules.md:129: two chances are "decided for each route: on a route
    // that makes it too long, it has one chance". Here the DM fits their
    // phone with a route of 2 bytes, not of 4 (round 4 review).
    test('decided for each route: A277,AA77 is too long for two chances, '
        'so it covers nothing, and A277 alone is tried after it', () {
      graph.observeRepeaterHeard('A277');
      final r = graph.findRoutes(bobPk,
          oneChanceFor: (routeBytes) => routeBytes > 2);
      expect([bytesOf(r.best), ...r.alternatives.map((r) => r.pathBytes)], [
        [...a277, ...aa77],
        a277,
      ], reason: "the chooser's order: AA77, their best end, first");
    });

    // Passes today, which always tries A277 alone after it: it pins that
    // one chance keeps the end on the way as a chance of its own.
    test('with one chance, A277 alone is a chance of its own', () {
      final r = routes(oneChance: true);
      expect(bytesOf(r.best), [...a277, ...aa77]);
      expect(r.alternatives.map((r) => r.pathBytes), contains(equals(a277)));
    });
  });

  // Two ways of one length to AA77: one passes F5EE, another end of
  // theirs. A way a repeater longer never goes for it (simulator, E1).
  test('with one chance there is no way past another end they hear', () {
    // The way by BEEF is heard more, so it is the better with one chance.
    for (var i = 0; i < 60; i++) {
      graph.observePath(
          path([...a277, ...beef, ...aa77]), 2, const ObservationOrigin.anonymous(),
          lastHopHeard: false, messageId: 'beef$i');
    }
    link(a277, f5ee);
    link(f5ee, aa77);
    graph.observeContactHears(bobPk, 'AA77', snr: 9);
    graph.observeContactHears(bobPk, 'F5EE', snr: 5);
    graph.observeContactBest(bobPk, ['AA77', 'F5EE']);
    expect(bytesOf(routes().best), [...a277, ...f5ee, ...aa77],
        reason: 'two chances: heard at F5EE, or else at AA77');
    expect(bytesOf(routes(oneChance: true).best), [...a277, ...beef, ...aa77],
        reason: 'one chance, at its end');
  });

  // dm-rules.md:129, "decided for each route": a route is never made
  // longer for a second chance than the DM fits their phone with.
  test('a route is not lengthened past the fit: by F5EE the DM would be '
      'too long for their phone, so it goes A277,AA77', () {
    link(a277, aa77);
    link(a277, f5ee);
    link(f5ee, aa77);
    graph.observeContactHears(bobPk, 'AA77', snr: 9);
    graph.observeContactHears(bobPk, 'F5EE', snr: 5);
    graph.observeContactBest(bobPk, ['AA77', 'F5EE']);
    graph.observeRepeaterHeard('A277');
    final r =
        graph.findRoutes(bobPk, oneChanceFor: (routeBytes) => routeBytes > 4);
    expect(bytesOf(r.best), [...a277, ...aa77]);
  });

  test(
      'the next route is another way to the end they hear best, before a '
      'route to a worse end', () {
    link(a277, aa77);
    link(a277, f5ee);
    link(f5ee, aa77);
    link(a277, r1000);
    link(r1000, c0de);
    graph.observeContactHears(bobPk, 'AA77', snr: 10);
    graph.observeContactHears(bobPk, 'C0DE', snr: 2);
    graph.observeContactBest(bobPk, ['AA77', 'C0DE']);
    final r = routes();
    expect(bytesOf(r.best), [...a277, ...aa77]);
    final next = r.alternatives.map((r) => r.pathBytes.join(',')).toList();
    expect(next.first, [...a277, ...f5ee, ...aa77].join(','));
    final worse = next.indexOf([...a277, ...r1000, ...c0de].join(','));
    expect(worse == -1 || worse > 0, isTrue,
        reason: 'C0DE, the worse end, comes after it');
  });

  /// A packet of Bob's, surely his, heard first by [hop].
  void shown(List<int> hop, String id) =>
      graph.observeContactSender(bobPk, path(hop), 2,
          confirmed: true, messageId: id);

  // Review, 2026-12-16: another way to that end may leave the start by the
  // same first link; it need only differ somewhere.
  test('another way to the end they hear best may share its first link', () {
    link(a277, r1000);
    link(r1000, f4d5);
    link(r1000, r036e);
    link(r036e, f4d5);
    link(r1000, c0de);
    // F4D5 showed first: their end in use. C0DE showed since.
    shown(f4d5, 'p1');
    shown(c0de, 'p2');
    expect(graph.endInUse(bobPk), 'F4D5');
    final r = routes();
    expect(bytesOf(r.best), [...a277, ...r1000, ...f4d5]);
    expect(r.alternatives.map((r) => r.pathBytes).toList(), [
      [...a277, ...r1000, ...r036e, ...f4d5],
      [...a277, ...r1000, ...c0de],
    ]);
  });

  // dm-rules.md, "Who else may start a route": each start is searched to
  // every end of theirs, in the order the ends are tried; among equal
  // shares, the order their ends are tried decides, then the route.
  test('starts with equal shares each try every end of theirs', () {
    // A277 is in use with the best record, and has no way to Bob. BEEF and
    // 4000 answered one Discover after it, equally well.
    for (var i = 0; i < 3; i++) {
      graph.observeDiscoverResults(
          [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 8)]);
    }
    graph.observeDiscoverResults([
      const DiscoverResponse(repeaterHash: 'BEEF', uplinkSnr: 8),
      const DiscoverResponse(repeaterHash: '4000', uplinkSnr: 8),
    ]);
    expect(graph.startOrder(), ['A277', 'BEEF', '4000']);
    link(beef, r5b98);
    link(beef, r036e);
    link(r4000, r5b98);
    link(r4000, r036e);
    link(r5b98, r036e);
    // 5B98 showed first: their end in use. 036E showed since.
    shown(r5b98, 'p1');
    shown(r036e, 'p2');
    graph.observeRepeaterHeard('A277');
    final r = graph.findRoutes(bobPk, oneChance: true, count: 10);
    final tried = [
      for (final route in [r.best as RouteResult, ...r.alternatives])
        [
          for (var i = 0; i < route.pathBytes.length; i += 2)
            route.pathBytes.sublist(i, i + 2)
        ]
    ];
    String start(List<List<int>> t) => t.first.join(',');
    String end(List<List<int>> t) => t.last.join(',');
    for (final from in [beef, r4000]) {
      for (final to in [r5b98, r036e]) {
        expect(
            tried.any(
                (t) => start(t) == from.join(',') && end(t) == to.join(',')),
            isTrue,
            reason: 'a route from ${from.join(',')} to ${to.join(',')}');
      }
    }
    for (final from in [beef, r4000]) {
      expect(tried.map((t) => t.map((h) => h.join(',')).join('>')),
          contains([from, r036e, r5b98].map((h) => h.join(',')).join('>')),
          reason: 'from each start, another way to the end in use');
    }
    final lastTo5b98 = tried.lastIndexWhere((t) => end(t) == r5b98.join(','));
    final firstTo036e = tried.indexWhere((t) => end(t) == r036e.join(','));
    expect(lastTo5b98, lessThan(firstTo036e),
        reason: 'every route to the end in use before any to the next end');
  });

  // dm-rules.md, "Who else may start a route": among equal shares, the end
  // decides, then the route. Section 2, "The ladder": another way from the
  // same start goes before a route to a worse end, not before another
  // start's route to the same end.
  test(
      'with equal shares, every start\x27s route to an end goes before '
      'another way to it', () {
    for (var i = 0; i < 3; i++) {
      graph.observeDiscoverResults(
          [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 8)]);
    }
    graph.observeDiscoverResults([
      const DiscoverResponse(repeaterHash: 'BEEF', uplinkSnr: 8),
      const DiscoverResponse(repeaterHash: '4000', uplinkSnr: 8),
    ]);
    expect(graph.startOrder(), ['A277', 'BEEF', '4000']);
    link(beef, r5b98);
    link(beef, r036e);
    link(r5b98, r036e);
    link(r4000, r5b98);
    // 5B98 is Bob's only end.
    shown(r5b98, 'p1');
    final r = routes();
    final tried = [
      for (final route in [r.best as RouteResult, ...r.alternatives])
        route.pathBytes.join(',')
    ];
    final otherWay = tried.indexOf([...beef, ...r036e, ...r5b98].join(','));
    expect(otherWay, greaterThan(0));
    for (final start in [beef, r4000]) {
      expect(tried.indexOf([...start, ...r5b98].join(',')),
          allOf(greaterThanOrEqualTo(0), lessThan(otherWay)),
          reason: 'the route from ${start.join(',')} goes first');
    }
  });
}
