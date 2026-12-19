import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

// An outgoing repeater's record (dm-rules.md, section 1, "Its record"):
// packets of mine it carried, and packets of mine not heard passed on. Its
// share is (carried + 1) / (carried + not heard + 2); no clock decides it.
// Owner, 2026-12-12: "If you have a repeater next to you with 12db why on
// Earth would you go to one that you can't reach or have hardly ever
// reached?"
//
// The repeaters and links are the owner's, from his Pathfinder export of
// 2026-12-02: A277 (+11 dB, his home repeater), AA77 (+8.7 dB), BEEF
// (+5 dB), F5EE (+6.1 dB), A477 and 1000 (-5.3 dB) all proved they hear
// his radio; 88A9, a far one, proved it six times. A277>AA77 and
// BEEF>A377 are links in it. Bob and the radios' keys are made up.

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'e0' 'e0' 'e0';
const otherRadioPk = 'e1' 'e1' 'e1';
const bobPk = 'b0' 'b0' 'b0';
const minute = 60 * 1000;
const day = 24 * 60 * minute;

const a277 = [0xA2, 0x77];
const aa77 = [0xAA, 0x77];
const beef = [0xBE, 0xEF];
const home = [...a277, ...aa77];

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

  void echo(List<int> hop) => graph.observeOwnEcho(path(hop), 2);

  /// A DM try or an ACK of mine on [route], heard passed on.
  void passedOn([List<int> route = home, bool counts = true]) =>
      graph.observePassedOn(path(route), 2, counts: counts);

  /// A DM try on [route], listened for, neither copy heard passed on, no
  /// ACK.
  void silent([List<int> route = home]) => graph
      .reportSendResult(path(route), false, contactPubkey: bobPk, hopsHeard: 0);

  Candidate? row(String hash) =>
      graph.egressCandidates().where((c) => c.repeaterHash == hash).firstOrNull;

  /// [hash]'s record: carried, not heard, share. A repeater with no row has
  /// an empty one.
  ({double carried, double notHeard, double share}) record(String hash) {
    final c = row(hash);
    return (
      carried: c?.carried ?? 0,
      notHeard: c?.notHeard ?? 0,
      share: c?.share ?? 0.5,
    );
  }

  /// Bob's end AA77, one link from A277.
  void bobBehindA277() {
    graph.observePath(
        path(aa77), 2, const ObservationOrigin.pubkeyConfirmed(bobPk),
        lastHopHeard: false);
    for (var i = 0; i < 30; i++) {
      graph.observePath(path(home), 2, const ObservationOrigin.anonymous(),
          lastHopHeard: false, messageId: 'home$i');
    }
  }

  test('an even start: an echo leaves the record empty, a pass-on counts', () {
    echo(a277);
    expect(record('A277'), (carried: 0.0, notHeard: 0.0, share: 0.5));
    passedOn();
    expect(record('A277').share, closeTo(2 / 3, 1e-9));
  });

  test('a DM try or an ACK heard passed on is carried', () {
    for (var i = 0; i < 3; i++) {
      passedOn();
    }
    expect(record('A277').carried, 3);
    expect(record('A277').share, closeTo(0.8, 1e-9));
  });

  test('a silent DM try is not heard, and a failed try', () {
    echo(a277);
    silent();
    expect(record('A277').notHeard, 1);
    expect(record('A277').share, closeTo(1 / 3, 1e-9));
    expect(row('A277')!.failedSinceProof, 1);
  });

  test(
      'a dB reading is one packet: +8 dB and up carried, -18 dB and below '
      'not heard, -5.3 dB about half', () {
    graph.observeDiscoverResults([
      const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 12),
      const DiscoverResponse(repeaterHash: 'AA77', uplinkSnr: 8),
      const DiscoverResponse(repeaterHash: 'F5EE', uplinkSnr: -18),
      const DiscoverResponse(repeaterHash: '1000', uplinkSnr: -5.3),
      const DiscoverResponse(repeaterHash: 'A477'),
    ]);
    expect(record('A477'), (carried: 1.0, notHeard: 0.0, share: 2 / 3),
        reason: 'an answer with no level is carried in full');
    expect(record('A277'), (carried: 1.0, notHeard: 0.0, share: 2 / 3));
    expect(record('AA77'), (carried: 1.0, notHeard: 0.0, share: 2 / 3));
    expect(record('F5EE').carried, 0);
    expect(record('F5EE').notHeard, 1);
    expect(record('1000').carried, closeTo(0.488, 0.01));
    expect(record('1000').notHeard, closeTo(0.512, 0.01));

    // A trace's first level is one reading too.
    graph.observeTrace(['BEEF', 'A377'], [-5.3, 11.6, 9]);
    expect(record('BEEF').carried, closeTo(0.488, 0.01));
    expect(record('BEEF').notHeard, closeTo(0.512, 0.01));
  });

  test('each packet counts once: its pass-on and its delivery are one', () {
    passedOn();
    graph.reportSendResult(path(home), true,
        contactPubkey: bobPk, proveEgress: false);
    expect(record('A277').carried, 1);
    expect(record('A277').notHeard, 0);
  });

  test('a late pass-on turns not heard into carried', () {
    echo(a277);
    silent();
    expect(record('A277').notHeard, 1);
    graph.takeBackSilence(path(home), 2);
    passedOn();
    expect(record('A277').carried, 1);
    expect(record('A277').notHeard, 0);
    expect(row('A277')!.failedSinceProof, 0);
  });

  test(
      'an ACK not heard passed on is not heard, and no failed try; its '
      'late copy turns it into carried', () {
    echo(a277);
    graph.reportNotPassedOn(path(home), 2);
    expect(record('A277').notHeard, 1);
    expect(row('A277')!.failedSinceProof, 0, reason: 'an ACK makes no doubt');
    graph.takeBackSilence(path(home), 2);
    passedOn();
    expect(record('A277').carried, 1);
    expect(record('A277').notHeard, 0);
    expect(row('A277')!.failedSinceProof, 0);
  });

  test(
      'only packets this radio could listen for enter the record; a pass-on '
      'heard anyway still proves', () {
    passedOn();
    expect(record('A277').carried, 1);
    final provedAt = row('A277')!.provenAt;
    nowMillis += 1000;
    passedOn(home, false);
    expect(row('A277')!.provenAt, greaterThan(provedAt!));
    expect(record('A277').carried, 1);
    graph.reportSendResult(path(home), false,
        contactPubkey: bobPk, hopsHeard: null);
    expect(record('A277').notHeard, 0);
  });

  test(
      'delivered with no pass-on heard counts neither way: the late ACK '
      'takes its not heard back', () {
    echo(a277);
    silent();
    expect(record('A277').notHeard, 1);
    graph.takeBackSilence(path(home), 2);
    expect(record('A277').carried, 0);
    expect(record('A277').notHeard, 0);
    expect(row('A277')!.failedSinceProof, 0);
  });

  group('a proof outside the record ends a doubt and leaves the record', () {
    final proofs = <String, void Function(PathGraph)>{
      'an echo of my flood': (g) => g.observeOwnEcho(path(a277), 2),
      'a path reply naming it first': (g) => g.reportSendResult(
          path(home), true,
          contactPubkey: bobPk, tally: false),
      'a delivery': (g) =>
          g.reportSendResult(path(home), true, contactPubkey: bobPk),
      "a photo packet's pass-on": (g) =>
          g.observePassedOn(path(home), 2, counts: false),
    };
    for (final MapEntry(key: name, value: prove) in proofs.entries) {
      test(name, () {
        passedOn();
        passedOn();
        silent();
        silent();
        expect(record('A277').carried, 2);
        expect(record('A277').notHeard, 2);
        expect(row('A277')!.failedSinceProof, 2);
        expect(graph.startState().inDoubt, isTrue);
        nowMillis += 1000;
        prove(graph);
        expect(record('A277').carried, 2);
        expect(record('A277').notHeard, 2);
        expect(row('A277')!.failedSinceProof, 0);
      });
    }
  });

  test('no clock: the share is the same a month later', () {
    for (var i = 0; i < 3; i++) {
      passedOn();
    }
    nowMillis += 29 * day;
    graph.observeRepeaterHeard('A277');
    expect(record('A277').share, closeTo(0.8, 1e-9));
  });

  test(
      "the share is the start's part of a route's rating; loudness never "
      'rates it', () {
    bobBehindA277();
    echo(a277);
    final e0 = (graph.findPath(bobPk) as RouteResult).estDelivery;
    for (var i = 0; i < 8; i++) {
      passedOn();
    }
    final e1 = (graph.findPath(bobPk) as RouteResult).estDelivery;
    expect(e1 / e0, closeTo((9 / 10) / (1 / 2), 0.018));
    for (var i = 0; i < 50; i++) {
      graph.observeRepeaterHeard('A277', rxSnr: 12);
    }
    final e2 = (graph.findPath(bobPk) as RouteResult).estDelivery;
    expect(e2, e1);
  });

  test('a far repeater that proved itself is a start like any other', () {
    // Owner, 2026-12-14: "A mountain top repeater can be an outgoing
    // repeater if it hears you. Can't exclude it. It is all based on dB."
    graph.ingestNode('A277', lat: 10.0, lon: 10.0);
    graph.ingestNode('88A9', lat: 10.45, lon: 10.0);
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: '88A9', uplinkSnr: 4)]);
    expect(graph.startOrder(), contains('88A9'));
  });

  test('the record is kept per radio', () {
    for (var i = 0; i < 3; i++) {
      passedOn();
    }
    expect(record('A277').carried, 3);
    graph.setRadioIdentity(otherRadioPk, 2);
    expect(record('A277').carried, 0);
    graph.setRadioIdentity(selfPk, 2);
    expect(record('A277').carried, 3);
  });

  test("the page's numbers", () {
    const config = PathGraphConfig();
    expect(config.wayBackWorksMinutes, 10);
    expect(config.endDoubtPackets, 2);
    expect(config.snrFullQualityDb, 8);
    expect(config.snrZeroQualityDb, -18);
    expect(config.silencesToMoveBack, 2);
    expect(config.provenStartMinutes, 10);
    expect(config.heardNowMinutes, 2);
  });

  test(
      "an echo, or a failure-episode Discover, leaves every other "
      "repeater's record alone", () {
    for (var i = 0; i < 3; i++) {
      passedOn();
    }
    silent();
    expect(record('A277').carried, 3);
    expect(record('A277').notHeard, 1);
    for (var i = 0; i < 5; i++) {
      echo(beef);
      expect(record('A277').carried, 3);
      expect(record('A277').notHeard, 1);
    }
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'F5EE', uplinkSnr: 6)]);
    expect(record('A277').carried, 3);
    expect(record('A277').notHeard, 1);
  });
}
