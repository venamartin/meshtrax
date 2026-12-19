import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

// The one in use (dm-rules.md, section 1, "Where a route may start"): each
// radio has one outgoing repeater in use, and it starts every route it has.
// Another takes the start only at the moment it proves itself, after the
// one in use last did, with a better share, or when the one in use is in
// doubt. Silent repeaters start nothing. Owner, 2026-12-14: "I always need
// to send via A277 because it can hear me really well."
//
// The repeaters and links are the owner's, from his Pathfinder export of
// 2026-12-02: A277, AA77, BEEF, F5EE, A377, A477 and 1000 all proved they
// hear his radio (1000 at -5.3 dB). The links filed below are in it:
// A277>AA77, BEEF>AA77, BEEF>A377, BEEF>8802, F5EE>AA77, A477>AA77 and
// AA77>D050. A link of it left out of a case is one this radio has not
// learned yet. Bob and the radios' keys are made up.

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'e0' 'e0' 'e0';
const otherRadioPk = 'e1' 'e1' 'e1';
const bobPk = 'b0' 'b0' 'b0';
const second = 1000;
const minute = 60 * second;

const a277 = [0xA2, 0x77];
const aa77 = [0xAA, 0x77];
const beef = [0xBE, 0xEF];
const f5ee = [0xF5, 0xEE];
const a377 = [0xA3, 0x77];
const a477 = [0xA4, 0x77];
const r1000 = [0x10, 0x00];
const r8802 = [0x88, 0x02];
const d050 = [0xD0, 0x50];

/// A try's second hop: a real link from each start that is no end of Bob's
/// in these cases (A277>5B98, AA77>D050, BEEF>94F1, F5EE>1000, A477>1000,
/// A377>6E2D).
const _next = {
  'A277': [0x5B, 0x98],
  'AA77': d050,
  'BEEF': [0x94, 0xF1],
  'F5EE': r1000,
  'A477': r1000,
  'A377': [0x6E, 0x2D],
};

List<int> tryFrom(List<int> hop) => [...hop, ..._next[code(hop)]!];

String code(List<int> hop) =>
    hop.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();

/// The hops of [r], as 'A277,AA77', or 'flood'.
String hops(PathResult r) => switch (r) {
      RouteResult(:final pathBytes) => [
          for (var i = 0; i < pathBytes.length; i += 2)
            code(pathBytes.sublist(i, i + 2))
        ].join(','),
      FloodResult() => 'flood',
      DirectResult() => 'direct',
    };

void main() {
  late PathGraph graph;
  var nowMillis = 1000000000;

  PathGraph open(QueryExecutor db) => PathGraph(db,
      now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
      config: const PathGraphConfig(newCodeConfirmMinutes: 0));

  setUp(() async {
    nowMillis = 1000000000;
    graph = open(NativeDatabase.memory());
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
  });

  tearDown(() => graph.dispose());

  void later([int ms = second]) => nowMillis += ms;

  void echo(List<int> hop) => graph.observeOwnEcho(path(hop), 2);

  void heard(List<int> hop) => graph.observeRepeaterHeard(code(hop));

  /// A DM try or an ACK of mine started at [hop], heard passed on.
  void passedOn(List<int> hop, [int times = 1]) {
    for (var i = 0; i < times; i++) {
      graph.observePassedOn(path(tryFrom(hop)), 2, counts: true);
    }
  }

  /// A DM try started at [hop], listened for and not heard passed on.
  void silent(List<int> hop, [int times = 1]) {
    for (var i = 0; i < times; i++) {
      graph.reportSendResult(path(tryFrom(hop)), false,
          contactPubkey: bobPk, hopsHeard: 0);
    }
  }

  /// An ACK of mine started at [hop], listened for and not heard passed on.
  void ackNotHeard(List<int> hop, [int times = 1]) {
    for (var i = 0; i < times; i++) {
      graph.reportNotPassedOn(path(tryFrom(hop)), 2);
    }
  }

  /// One Discover call, its answers in the order heard.
  void discover(Map<String, double> answers) =>
      graph.observeDiscoverResults([
        for (final MapEntry(key: hash, value: snr) in answers.entries)
          DiscoverResponse(repeaterHash: hash, uplinkSnr: snr)
      ]);

  /// Nothing heard and nothing proved for [minutes], but [keep].
  void quiet(int minutes, {List<List<int>> keep = const []}) {
    for (var i = 0; i < minutes; i++) {
      later(minute);
      for (final hop in keep) {
        heard(hop);
      }
    }
  }

  void link(List<int> from, List<int> to) {
    for (var i = 0; i < 30; i++) {
      graph.observePath(
          path([...from, ...to]), 2, const ObservationOrigin.anonymous(),
          lastHopHeard: false, messageId: '$from$to$i');
    }
  }

  /// A packet of Bob's heard first by [end].
  void bobShows(List<int> end) => graph.observePath(
      path(end), 2, const ObservationOrigin.pubkeyConfirmed(bobPk),
      lastHopHeard: false);

  Candidate? row(String hash) =>
      graph.egressCandidates().where((c) => c.repeaterHash == hash).firstOrNull;

  double carried(String hash) => row(hash)?.carried ?? 0;

  String? inUse() => graph.startState().inUse;

  test(
      'a new radio has none in use and floods; one Discover makes the best '
      'answer the one in use', () {
    link(a277, aa77);
    bobShows(aa77);
    expect(inUse(), isNull);
    expect(graph.findPath(bobPk), isA<FloodResult>());
    discover({'A277': 10, '1000': -5.3});
    expect(inUse(), 'A277');
    expect(carried('A277'), 1);
    expect(carried('1000'), closeTo(0.488, 0.01));
  });

  test(
      'with none in use, the first proof of any kind makes one: an echo; '
      'later echoes, with an equal share, take nothing', () {
    echo(beef);
    expect(inUse(), 'BEEF');
    later();
    for (var i = 0; i < 3; i++) {
      echo(a277);
    }
    expect(inUse(), 'BEEF');
  });

  // Owner, 2026-12-18: "wake only from a proved start". One rule says
  // what a try does before it goes from where it starts: a try, a waiting
  // message's wake and a quick reroute all ask it.
  test('a try goes only from a start a repeater proved itself at; elsewhere '
      'it asks first, and waits when the start is in doubt', () {
    expect(graph.tryStart('A277'), TryStart.noStart, reason: 'none in use');
    echo(a277);
    expect(graph.tryStart('A277'), TryStart.proved);
    expect(graph.tryStart(null), TryStart.proved,
        reason: 'a flood for want of a start: one is in use');
    later();
    echo(beef);
    expect(graph.tryStart('BEEF'), TryStart.proved,
        reason: 'behind A277, proved after it');
    silent(beef, 2);
    expect(graph.tryStart('BEEF'), TryStart.backupInDoubt);
    silent(a277, 2);
    expect(inUse(), 'A277');
    expect(graph.tryStart('A277'), TryStart.inUseInDoubt);
    quiet(11);
    expect(graph.tryStart('A277'), TryStart.noStart, reason: 'silent');
    expect(graph.tryStart(null), TryStart.noStart);
  });

  test('kept across app restarts', () async {
    final dir = Directory.systemTemp.createTempSync('start_in_use');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/g.db');
    Future<PathGraph> start() async {
      final g = open(NativeDatabase(file));
      await g.init();
      g.setRadioIdentity(selfPk, 2);
      return g;
    }

    final before = await start();
    before.observeOwnEcho(path(a277), 2);
    later();
    for (var i = 0; i < 3; i++) {
      before.observeOwnEcho(path(beef), 2);
    }
    expect(before.startState().inUse, 'A277');
    await before.dispose();

    final after = await start();
    expect(after.startState().inUse, 'A277');
    await after.dispose();
  });

  test('one in use for each radio', () {
    echo(a277);
    later();
    for (var i = 0; i < 3; i++) {
      echo(beef);
    }
    graph.setRadioIdentity(otherRadioPk, 2);
    echo(beef);
    graph.setRadioIdentity(selfPk, 2);
    expect(inUse(), 'A277');
    graph.setRadioIdentity(otherRadioPk, 2);
    expect(inUse(), 'BEEF');
  });

  test('a better share at its proof takes the start', () {
    echo(a277);
    later();
    discover({'BEEF': 12});
    expect(inUse(), 'BEEF');
    expect(carried('BEEF'), 1);
  });

  test('an equal share does not', () {
    echo(a277);
    later();
    echo(beef);
    expect(inUse(), 'A277');
  });

  group('one moment: the best share among the answers takes the start', () {
    test('answers to one Discover call', () {
      echo(a277);
      ackNotHeard(a277, 2);
      later();
      discover({'A277': 12, 'BEEF': 12, 'F5EE': -5.3});
      expect(row('A277')!.share, closeTo(2 / 5, 1e-9));
      expect(inUse(), 'BEEF');
    });

    test('the same answers one by one', () {
      echo(a277);
      ackNotHeard(a277, 2);
      for (final answer in {'A277': 12.0, 'BEEF': 12.0, 'F5EE': -5.3}.entries) {
        later();
        discover({answer.key: answer.value});
      }
      expect(inUse(), 'BEEF');
    });

    test('the one in use is counted when it is among the answers', () {
      passedOn(a277);
      later();
      discover({'A277': 12, 'BEEF': 12});
      expect(carried('A277'), 2);
      expect(inUse(), 'A277', reason: '3/4 beats 2/3');
    });

    test('tied with the one in use, it stays', () {
      echo(a277);
      later();
      discover({'BEEF': 12, 'A277': 12});
      expect(carried('A277'), 1);
      expect(carried('BEEF'), 1);
      expect(inUse(), 'A277', reason: 'both 2/3: an equal share takes nothing');
    });
  });

  test('a miss never hands the start on', () {
    passedOn(a277);
    later();
    discover({'BEEF': -5.3});
    expect(inUse(), 'A277', reason: '0.496 is no better than 2/3');
    ackNotHeard(a277, 2);
    expect(row('A277')!.share, closeTo(2 / 5, 1e-9));
    expect(inUse(), 'A277');
  });

  test('a record built elsewhere is compared only after a new proof', () {
    link(aa77, d050);
    bobShows(d050);
    passedOn(aa77, 20);
    quiet(11);
    discover({'A277': 12});
    expect(inUse(), 'A277', reason: 'AA77 is silent, so in doubt');
    heard(aa77);
    expect(graph.startOrder(), ['A277']);
    expect(graph.findPath(bobPk), isA<FloodResult>(),
        reason: 'only AA77 has a way to Bob, and it proved itself before');
    later();
    echo(aa77);
    expect(inUse(), 'AA77', reason: '21/22 beats 2/3');
  });

  test('silent: ten minutes neither heard nor proved; hearing it ends it', () {
    echo(a277);
    later(9 * minute + 59 * second);
    expect(graph.startState().silent, isFalse);
    later(2 * second);
    expect(graph.startState().silent, isTrue);
  });

  test(
      'heard nine minutes after its proof, it is not silent nine minutes '
      'later', () {
    echo(a277);
    later(9 * minute);
    heard(a277);
    later(9 * minute);
    expect(graph.startState().silent, isFalse);
  });

  test('a silent one in use starts nothing: it floods', () {
    link(a277, aa77);
    bobShows(aa77);
    echo(a277);
    quiet(11);
    expect(graph.findPath(bobPk), isA<FloodResult>());
    expect(graph.startOrder(), isEmpty);
  });

  test(
      'silent in use, another proved since takes the start; hearing the '
      'old one gives it no start back', () {
    for (var i = 0; i < 5; i++) {
      echo(a277);
    }
    quiet(11);
    discover({'BEEF': 12});
    expect(inUse(), 'BEEF');
    heard(a277);
    expect(graph.startState().silent, isFalse);
    expect(inUse(), 'BEEF');
    expect(graph.startOrder(), ['BEEF']);
  });

  group('who else may start', () {
    // A277 has no way to Bob known here; BEEF, F5EE and A477 have, each
    // over its own link to AA77.
    void setUpStarts() {
      echo(a477);
      later();
      passedOn(a277, 3);
      later();
      echo(beef);
      later();
      discover({'F5EE': 12});
      bobShows(aa77);
    }

    test('those that proved since the one in use last did, best share first',
        () {
      setUpStarts();
      for (final from in [beef, f5ee, a477]) {
        link(from, aa77);
      }
      expect(inUse(), 'A277', reason: '0.8 is better than 2/3');
      expect(graph.startOrder(), ['A277', 'F5EE', 'BEEF']);
      expect(hops(graph.findPath(bobPk)), 'F5EE,AA77');
    });

    test('one that proved before it last did starts nothing: flood', () {
      setUpStarts();
      link(a477, aa77);
      expect(graph.findPath(bobPk), isA<FloodResult>());
    });
  });

  test('each start is searched to every end of theirs before the next start',
      () {
    link(a277, aa77);
    link(beef, r8802);
    graph.observeContactHears(bobPk, '8802', snr: 10);
    graph.observeContactHears(bobPk, 'AA77', snr: 4);
    graph.observeContactBest(bobPk, ['8802', 'AA77']);
    echo(a277);
    later();
    echo(beef);
    expect(hops(graph.findPath(bobPk)), 'A277,AA77');
  });

  test('among equal shares the order their ends are tried decides', () {
    link(f5ee, aa77);
    link(beef, a377);
    graph.observeContactHears(bobPk, 'AA77', snr: 10);
    graph.observeContactHears(bobPk, 'A377', snr: 4);
    graph.observeContactBest(bobPk, ['AA77', 'A377']);
    echo(a277);
    later();
    echo(beef);
    later();
    echo(f5ee);
    expect(hops(graph.findPath(bobPk)), 'F5EE,AA77');
  });

  test('one silent try moves nothing', () {
    echo(a277);
    silent(a277);
    expect(graph.startState().inDoubt, isFalse);
    expect(inUse(), 'A277');
    expect(graph.selfAdvice(), isNull);
  });

  test(
      'tries heard passed on with no ACK are no failed tries; two silent '
      'ones put it in doubt', () {
    echo(a277);
    for (var i = 0; i < 3; i++) {
      graph.reportSendResult(path([...a277, ...aa77]), false,
          contactPubkey: bobPk, hopsHeard: 1);
    }
    expect(row('A277')!.failedSinceProof, 0);
    expect(graph.startState().inDoubt, isFalse);
    silent(a277, 2);
    expect(graph.startState().inDoubt, isTrue);
  });

  test('in doubt, the best share among those proved since its failures '
      'began takes the start', () {
    passedOn(a277);
    later();
    silent(a277);
    later();
    discover({'BEEF': -5.3});
    later();
    discover({'F5EE': -10});
    expect(inUse(), 'A277');
    later();
    silent(a277);
    expect(inUse(), 'BEEF');
    expect(carried('BEEF'), closeTo(0.488, 0.01));
  });

  // Simulator, 2026-12-17 (D1): 1000 proved itself at a meeting, then could
  // no longer hear her; once A277 was in doubt it took the start, and every
  // try there was lost.
  test('in doubt, a proof from before its failures began takes nothing: it '
      'keeps the start, and a Discover settles it', () {
    passedOn(a277);
    later();
    discover({'1000': 8});
    later();
    silent(a277, 2);
    expect(graph.startState().inDoubt, isTrue);
    expect(inUse(), 'A277', reason: "1000's proof says nothing of now");
    later();
    discover({'BEEF': 2});
    expect(inUse(), 'BEEF', reason: 'an answer since the failures');
  });

  group('any proof makes a repeater proved since', () {
    final proofs = <String, void Function(PathGraph)>{
      'a Discover answer': (g) => g.observeDiscoverResults(
          [const DiscoverResponse(repeaterHash: 'BEEF', uplinkSnr: 5)]),
      'an echo': (g) => g.observeOwnEcho(path(beef), 2),
      'a pass-on': (g) => g.observePassedOn(path([...beef, ...a377]), 2),
      'a path reply naming it first': (g) => g.reportSendResult(
          path([...beef, ...a377]), true,
          contactPubkey: bobPk, tally: false),
      'a trace': (g) => g.observeTrace(['BEEF', 'A377'], [5, 11.6, 9]),
      'a delivery': (g) => g.reportSendResult(path([...beef, ...a377]), true,
          contactPubkey: bobPk),
    };
    for (final MapEntry(key: name, value: prove) in proofs.entries) {
      test(name, () {
        echo(a277);
        later();
        for (var i = 0; i < 10; i++) {
          echo(a377);
        }
        later();
        echo(a277);
        silent(a277, 2);
        later();
        prove(graph);
        expect(inUse(), 'BEEF',
            reason: 'A377 proved itself before A277 last did');
      });
    }
  });

  // Owner's decision, 2026-12-17: a try that would start at a repeater in
  // doubt behind the one in use asks first (dm-rules.md, "Doubt").
  test(
      'a repeater behind the one in use is in doubt after two silent tries; '
      'its proof ends it, and a proof of the one in use takes it out of the '
      'start', () {
    passedOn(a277, 3);
    later();
    echo(beef);
    link(beef, aa77);
    bobShows(aa77);
    expect(hops(graph.findPath(bobPk)), 'BEEF,AA77');
    silent(beef);
    expect(graph.inDoubt('BEEF'), isFalse, reason: 'one silent try moves nothing');
    silent(beef);
    expect(graph.inDoubt('BEEF'), isTrue);
    expect(graph.inDoubt('A277'), isFalse);
    expect(graph.inDoubt('F5EE'), isFalse, reason: 'not one of mine');
    expect(inUse(), 'A277');
    expect(hops(graph.findPath(bobPk)), 'BEEF,AA77',
        reason: 'no start ahead of it has a route');
    later();
    echo(beef);
    expect(graph.inDoubt('BEEF'), isFalse, reason: 'its proof ends its doubt');
    silent(beef, 2);
    later();
    passedOn(a277);
    expect(graph.startsRoutesNow('BEEF'), isFalse,
        reason: 'it proved itself before the one in use last did');
    expect(graph.findPath(bobPk), isA<FloodResult>());
  });

  test('time never ends a doubt; a proof does', () {
    echo(a277);
    silent(a277, 2);
    for (var i = 0; i < 120; i++) {
      later(minute);
      heard(a277);
    }
    expect(graph.startState().inDoubt, isTrue);
    expect(graph.selfAdvice(), DiscoverReason.doorstepSilent);
    later();
    echo(a277);
    expect(graph.startState().inDoubt, isFalse);
  });

  group('a repeater that lost the start takes it back as any other does', () {
    void lostToBeef() {
      quiet(11);
      discover({'BEEF': -5.3});
      expect(inUse(), 'BEEF');
      heard(a277);
      later();
    }

    test('with a better record', () {
      passedOn(a277, 5);
      lostToBeef();
      discover({'A277': 12});
      expect(carried('A277'), 6);
      expect(inUse(), 'A277', reason: '7/8 beats 0.496');
    });

    test('not with a worse one', () {
      echo(a277);
      ackNotHeard(a277, 5);
      lostToBeef();
      discover({'A277': 12});
      expect(inUse(), 'BEEF');
    });
  });

  test(
      'a repeater in doubt behind the one in use goes after every one '
      'proved since', () {
    passedOn(a277, 9);
    later();
    for (var i = 0; i < 8; i++) {
      graph.observePassedOn(path([...beef, ...a377]), 2, counts: true);
    }
    later();
    echo(f5ee);
    later();
    for (var i = 0; i < 2; i++) {
      graph.reportSendResult(path([...beef, ...a377]), false,
          contactPubkey: bobPk, hopsHeard: 0);
    }
    expect(row('BEEF')!.share, closeTo(0.75, 1e-9));
    expect(graph.startOrder(), ['A277', 'F5EE', 'BEEF']);
  });

  test(
      'an ACK never waits: in doubt, the one in use starts it; silent, it '
      'floods', () {
    link(a277, aa77);
    bobShows(aa77);
    echo(a277);
    silent(a277, 2);
    expect(graph.startState(), (inUse: 'A277', inDoubt: true, silent: false));
    expect(hops(graph.findPath(bobPk)), 'A277,AA77');
    quiet(11);
    expect(graph.findPath(bobPk), isA<FloodResult>());
  });

  test(
      'a stored route may start at the one in use, one proved since, and a '
      'silent one in use; never at one proved before', () {
    echo(a377);
    later();
    passedOn(a277);
    later();
    echo(beef);
    expect(graph.mayStartRoutes('A277'), isTrue);
    expect(graph.mayStartRoutes('BEEF'), isTrue);
    expect(graph.mayStartRoutes('A377'), isFalse);
    // A277 heard a minute later: BEEF goes silent first, so nobody takes
    // the start from A277 while it is silent.
    later(minute);
    heard(a277);
    quiet(11);
    expect(graph.mayStartRoutes('A277'), isTrue);
  });

  test('its row gone, none is in use', () async {
    echo(a277);
    await graph.clearLearnedData();
    expect(inUse(), isNull);
  });

  test(
      'others proved since that are in doubt or silent do not take the '
      'start', () {
    echo(a277);
    later();
    echo(beef);
    later();
    echo(f5ee);
    quiet(11, keep: [a277, f5ee]);
    graph.reportSendResult(path([...f5ee, ...aa77]), false,
        contactPubkey: bobPk, hopsHeard: 0);
    graph.reportSendResult(path([...f5ee, ...aa77]), false,
        contactPubkey: bobPk, hopsHeard: 0);
    silent(a277, 2);
    expect(inUse(), 'A277');
    expect(graph.startState().inDoubt, isTrue);
    expect(graph.startOrder(), ['A277', 'F5EE'], reason: 'BEEF is silent');
  });

  group('none in use: at one moment the first heard wins', () {
    test('two equal answers to one Discover call', () {
      discover({'BEEF': 12, 'F5EE': 12});
      expect(inUse(), 'BEEF');
    });

    test('two echoes of one flood', () {
      echo(f5ee);
      echo(beef);
      expect(inUse(), 'F5EE');
    });
  });
}
