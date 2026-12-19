import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'e0' 'e0' 'e0';
const farPk = 'f0' 'f0' 'f0';

// Repeaters of the owner's mesh, from his Pathfinder export (2026-12-18).
const a277 = [0xA2, 0x77];
const beef = [0xBE, 0xEF];
const r41b1 = [0x41, 0xB1];
const e8c5 = [0xE8, 0xC5];
const c8e6 = [0xC8, 0xE6];

/// The way a far contact's packets come in, five hops out: their usual
/// first repeater is E8C5. Some come first through C8E6, which they also
/// hear.
const viaE8c5 = [...e8c5, ...r41b1, ...beef, ...a277];
const viaC8e6 = [...c8e6, ...e8c5, ...r41b1, ...beef, ...a277];

/// Routes of mine to them.
const toE8c5 = [...a277, ...beef, ...r41b1, ...e8c5];
const toC8e6 = [...a277, ...beef, ...r41b1, ...e8c5, ...c8e6];

const minute = 60 * 1000;

/// An end's doubt counts my tries too (dm-rules.md, "Where a route may
/// end"): a routed try to it that its first repeater was heard passing on,
/// and that got no ACK, counts toward the doubt of the route's end, as a
/// packet of theirs heard first by other repeaters does. An end in doubt is
/// tried after the ends that are not, their newest list's included, and an
/// end in use in doubt hands the end on. Field, 2026-12-18: a far contact's
/// packets come first through E8C5 day after day; their list put C8E6
/// first, and four tries through E8C5 to C8E6, each heard passed on by
/// A277, failed without moving it.
void main() {
  late PathGraph graph;
  var nowMillis = 1000000000;
  var packets = 0;

  setUp(() async {
    nowMillis = 1000000000;
    packets = 0;
    graph = PathGraph(NativeDatabase.memory(),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
    // A277 hears me.
    for (var i = 0; i < 4; i++) {
      graph.reportSendResult(path(a277), true);
    }
    // Links heard on the way their packets come in.
    for (final link in [
      [beef, a277],
      [r41b1, beef],
      [e8c5, r41b1],
      [c8e6, e8c5],
    ]) {
      for (var i = 0; i < 30; i++) {
        graph.observePath(path([...link[0], ...link[1]]), 2,
            const ObservationOrigin.anonymous(),
            lastHopHeard: false, messageId: 'link$i$link');
      }
    }
  });

  tearDown(() => graph.dispose());

  /// One packet of theirs, surely theirs, heard on [hops].
  void packet(List<int> hops) {
    graph.observeContactSender(farPk, path(hops), 2,
        confirmed: true, messageId: 'p${packets++}');
    nowMillis += minute;
  }

  /// Their usual traffic: most packets come first through E8C5, the rest
  /// through C8E6 between them.
  void regular() {
    for (var i = 0; i < 8; i++) {
      packet(viaE8c5);
    }
    for (var i = 0; i < 12; i++) {
      packet(viaC8e6);
      packet(viaE8c5);
    }
  }

  /// Their newest list: their phone hears C8E6 best.
  void theirListC8e6First() {
    graph.observeContactHears(farPk, 'C8E6', snr: 12);
    graph.observeContactHears(farPk, 'E8C5', snr: 10);
    graph.observeContactBest(farPk, ['C8E6', 'E8C5']);
  }

  /// A routed try of mine on [route] that got no ACK; [hopsHeard] of its
  /// hops were heard passing it on.
  void failed(List<int> route, {int? hopsHeard = 1}) {
    graph.reportSendResult(path(route), false,
        contactPubkey: farPk, stride: 2, hopsHeard: hopsHeard);
    nowMillis += minute;
  }

  String best() {
    graph.observeRepeaterHeard('A277');
    final r = graph.findPath(farPk);
    expect(r, isA<RouteResult>());
    final bytes = (r as RouteResult).pathBytes;
    return [
      for (var i = 0; i < bytes.length; i += 2)
        bytes
            .sublist(i, i + 2)
            .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
            .join()
    ].join(',');
  }

  int doubt(String hash) => graph
      .ingressCandidates(farPk)
      .firstWhere((c) => c.repeaterHash == hash)
      .failedSinceProof;

  group('the far contact', () {
    setUp(regular);

    test('their usual first repeater is the end in use', () {
      expect(graph.endInUse(farPk), 'E8C5');
      expect(best(), 'A277,BEEF,41B1,E8C5');
    });

    test(
        'one delivery through C8E6 and a post first heard by it do not '
        'outrank E8C5\x27s showings', () {
      graph.reportSendResult(path(toC8e6), true,
          contactPubkey: farPk, stride: 2);
      packet(viaC8e6);
      expect(graph.endInUse(farPk), 'E8C5');
      expect(best(), 'A277,BEEF,41B1,E8C5');
    });

    test(
        'their list puts C8E6 first; two tries through it that A277 passed '
        'on and no ACK answered, and the route ends at E8C5 again', () {
      graph.reportSendResult(path(toC8e6), true,
          contactPubkey: farPk, stride: 2);
      theirListC8e6First();
      expect(best(), 'A277,BEEF,41B1,E8C5,C8E6',
          reason: 'their newest list leads');
      failed(toC8e6);
      expect(best(), 'A277,BEEF,41B1,E8C5,C8E6',
          reason: 'one failed try moves nothing');
      failed(toC8e6);
      expect(doubt('C8E6'), 2);
      expect(best(), 'A277,BEEF,41B1,E8C5',
          reason: 'C8E6 is in doubt: the next end takes over');
      expect(graph.endInUse(farPk), 'E8C5');
    });

    test('a try whose ACK comes late takes its count back', () {
      theirListC8e6First();
      failed(toC8e6);
      failed(toC8e6);
      expect(best(), 'A277,BEEF,41B1,E8C5');
      graph.reportArrivedAfterAll(path(toC8e6),
          contactPubkey: farPk, stride: 2, hopsHeard: 1, showsEnd: false);
      expect(doubt('C8E6'), 1);
      expect(best(), 'A277,BEEF,41B1,E8C5,C8E6');
    });

    test('a showing ends the doubt', () {
      theirListC8e6First();
      failed(toC8e6);
      failed(toC8e6);
      expect(best(), 'A277,BEEF,41B1,E8C5');
      packet(viaC8e6);
      expect(doubt('C8E6'), 0);
      expect(best(), 'A277,BEEF,41B1,E8C5,C8E6');
    });

    test(
        'fair to the first repeater: a try it was not heard passing on, or '
        'that could not be listened for, counts nothing against the end', () {
      theirListC8e6First();
      failed(toC8e6, hopsHeard: 0);
      failed(toC8e6, hopsHeard: 0);
      failed(toC8e6, hopsHeard: null);
      failed(toC8e6, hopsHeard: null);
      expect(doubt('C8E6'), 0);
      expect(best(), 'A277,BEEF,41B1,E8C5,C8E6');
    });

    test('a lost ACK of mine counts nothing against the end', () {
      theirListC8e6First();
      for (var i = 0; i < 2; i++) {
        graph.reportSendResult(path(toC8e6), false,
            contactPubkey: farPk,
            stride: 2,
            hopsHeard: 1,
            chargeDoorstep: false);
      }
      expect(doubt('C8E6'), 0);
    });

    test('every end in doubt: still tried, in the order, before a flood', () {
      theirListC8e6First();
      failed(toC8e6);
      failed(toC8e6);
      failed(toE8c5);
      failed(toE8c5);
      expect(best(), 'A277,BEEF,41B1,E8C5,C8E6',
          reason: 'both in doubt: the order among them stands');
    });
  });

  test(
      'an end in use in doubt by failed tries hands the end on to one that '
      'showed since', () {
    // C8E6 is the first to show, so it is in use; E8C5 shows after it,
    // with a lower share, and does not take over. Its packet is one C8E6
    // missed.
    for (var i = 0; i < 3; i++) {
      packet(viaC8e6);
    }
    packet(viaE8c5);
    expect(graph.endInUse(farPk), 'C8E6');
    expect(best(), 'A277,BEEF,41B1,E8C5,C8E6');
    failed(toC8e6);
    expect(graph.endInUse(farPk), 'E8C5',
        reason: 'a packet it missed and a try with no ACK make two');
    expect(best(), 'A277,BEEF,41B1,E8C5');
  });

  test('an end in use in doubt with nobody shown since goes after the others',
      () {
    for (var i = 0; i < 3; i++) {
      packet(viaC8e6);
    }
    graph.reportSendResult(path(toE8c5), true, contactPubkey: farPk, stride: 2);
    packet(viaC8e6);
    expect(graph.endInUse(farPk), 'C8E6');
    expect(best(), 'A277,BEEF,41B1,E8C5,C8E6');
    failed(toC8e6);
    failed(toC8e6);
    expect(graph.endInUse(farPk), 'C8E6',
        reason: 'E8C5 last showed before C8E6 did');
    expect(best(), 'A277,BEEF,41B1,E8C5',
        reason: 'in doubt, it goes after the ends that are not');
  });
}
