import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

Uint8List path(List<int> bytes) => Uint8List.fromList(bytes);

const selfPk = 'ab' 'ab' 'ab';
const contactPk = 'c1' 'c1' 'c1';

const a277 = [0xA2, 0x77];
const aa77 = [0xAA, 0x77];
const f5ee = [0xF5, 0xEE];
const f477 = [0xF4, 0x77];
const r036e = [0x03, 0x6E];
const r4000 = [0x40, 0x00];
const f4d5 = [0xF4, 0xD5];

/// Field 2026-11-21. Morning: a contact 35 km from home was sent to
/// through their home doorstep AA77 on every route attempt, then by flood,
/// while AA77 stood fourth in the path of both of their DMs and a route to
/// the repeater that heard them was known. Evening: a rule that put the
/// newest sighting first and erased the records sent a contact who had not
/// moved to one-off repeaters, then to floods. The owner: use the repeater
/// that heard them, and use what is stored before flooding.
///
/// As it stands (dm-rules.md, "Where a route may end"): a message tries
/// their end in use first, then the repeaters that showed they are theirs
/// after it last did, best share first, and last those that showed before
/// it. Each packet of theirs shows its first repeaters once; two of them
/// heard first by others, and by the end in use on none, put it in doubt.
/// A try with no ACK moves no end.
void main() {
  late PathGraph graph;
  var nowMillis = 1000000000;

  Future<void> open() async {
    nowMillis = 1000000000;
    graph = PathGraph(NativeDatabase.memory(),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
    // A277 hears me, proven; the corridors heard going out from it.
    for (var i = 0; i < 4; i++) {
      graph.reportSendResult(path(a277), true);
    }
    for (final hops in [
      [...a277, ...aa77, ...r036e, ...f4d5],
      [...a277, ...f5ee, ...aa77],
      [...a277, ...f5ee, ...f477],
    ]) {
      // Heard often: links a route can count on.
      for (var id = 0; id < 30; id++) {
        graph.observePath(path(hops), 2, const ObservationOrigin.anonymous(),
            lastHopHeard: false, messageId: '$id$hops');
      }
    }
  }

  tearDown(() => graph.dispose());

  var packets = 0;

  /// One packet surely theirs, heard on [hops].
  void heard(List<int> hops, {String? id}) => graph.observeContactSender(
      contactPk, path(hops), 2,
      confirmed: true, messageId: id ?? 'p${packets++}');

  /// Twenty DMs at home, each heard first by AA77 and answered through it.
  /// A277 is heard at the end, so it is not silent.
  void atHome() {
    for (var i = 0; i < 20; i++) {
      heard([...aa77, ...a277]);
      graph.reportSendResult(path([...a277, ...aa77]), true,
          contactPubkey: contactPk);
      nowMillis += 20 * 60 * 1000;
    }
    graph.observeRepeaterHeard('A277');
  }

  List<int> doorstepOf(RouteResult r) =>
      r.pathBytes.sublist(r.pathBytes.length - 2);

  /// The doorsteps a message's route attempts end at, in order.
  /// [oneChance]: a standard DM only their radio opens.
  List<List<int>> ladder({bool oneChance = false}) {
    final routes = graph.findRoutes(contactPk, oneChance: oneChance);
    final ends = <List<int>>[];
    for (final r in [routes.best as RouteResult, ...routes.alternatives]) {
      final end = doorstepOf(r);
      if (!ends.any((e) => e.join() == end.join())) ends.add(end);
    }
    return ends;
  }

  int showingsOf(String hash) => graph
      .ingressCandidates(contactPk)
      .firstWhere((c) => c.repeaterHash == hash)
      .showings;

  // Two chances (dm-rules.md): a route keeps every end of theirs it
  // passes, so A277,F5EE is not tried while A277,F5EE,AA77 can be. With one
  // chance, another way to the end in use goes before a route to a worse
  // end (section 2, The ladder).
  test('the attempts after the best one: another way to the end in use, '
      'which passes their other doorstep', () async {
    await open();
    atHome();
    heard([...f5ee, ...a277]);
    final routes = graph.findRoutes(contactPk);
    expect((routes.best as RouteResult).pathBytes, [...a277, ...aa77]);
    expect(routes.alternatives.map((r) => r.pathBytes), [
      [...a277, ...f5ee, ...aa77],
    ], reason: 'and the best one is not tried twice');
    expect(
        graph
            .findRoutes(contactPk, oneChance: true)
            .alternatives
            .map((r) => r.pathBytes),
        [
          [...a277, ...f5ee, ...aa77],
          [...a277, ...f5ee],
        ]);
  });

  // Field, 2026-11-21: a contact 35 km from home was sent to through the
  // home repeater on every try, while it stood fourth in the path of both
  // of their DMs. A repeater forwards the first copy it hears, so it did
  // not hear them.
  test('a doorstep that only passed their packet on stays the end in use '
      'for one packet; two put it in doubt', () async {
    await open();
    atHome();

    // 35 km away: F4D5 heard them; AA77 passed it on fourth.
    heard([...f4d5, ...r036e, ...r4000, ...aa77, ...a277]);
    expect(ladder(), [aa77, f4d5],
        reason: 'the end in use, then the repeater that showed since');

    // Their next packet, heard first by F4D5 too: AA77 is in doubt, and
    // F4D5 is the end in use. Two chances (dm-rules.md): the route to it,
    // A277,AA77,036E,F4D5, passes AA77, so A277,AA77 is not tried while it
    // can be. With one chance AA77 comes after F4D5: it showed before F4D5
    // last did (owner, 2026-12-16).
    nowMillis += 60 * 1000;
    heard([...f4d5, ...r036e, ...r4000, ...aa77, ...a277]);
    expect(ladder(), [f4d5]);
    expect(ladder(oneChance: true), [f4d5, aa77]);

    // Home again: AA77 hears them first.
    nowMillis += 60 * 1000;
    heard([...aa77, ...a277]);
    expect(ladder().first, aa77);
  });

  test('one sighting through another repeater leaves the record first, and '
      'that repeater is the next attempt', () async {
    await open();
    atHome();
    heard([...f477, ...f5ee, ...a277]);
    expect(ladder(), [aa77, f477]);
  });

  // A failed try counts against its first repeater whatever end of theirs
  // its route went to (dm-rules.md, Doubt): the "second opinion" exemption
  // is gone.
  test('a failure through a route to a stray of theirs is held against my '
      'doorstep too', () async {
    await open();
    atHome();
    heard([...f477, ...f5ee, ...a277]); // a stray heard them
    int myFails() => graph
        .egressCandidates()
        .firstWhere((c) => c.repeaterHash == 'A277')
        .failedSinceProof;
    graph.reportSendResult(path([...a277, ...f5ee, ...f477]), false,
        contactPubkey: contactPk);
    expect(myFails(), 1, reason: 'no ACK and no pass-on heard');
    graph.reportSendResult(path([...a277, ...aa77]), false,
        contactPubkey: contactPk);
    expect(myFails(), 2, reason: 'a failure through the record counts');
  });

  // Only news from them moves an end; a try with no ACK moves none
  // (dm-rules.md, "Where a route may end").
  test('bad luck on the record, then on the stray: the record stays the '
      'best', () async {
    await open();
    atHome();
    heard([...f477, ...f5ee, ...a277]);
    RouteResult best() => graph.findPath(contactPk) as RouteResult;
    expect(best().pathBytes, [...a277, ...aa77]);

    graph.reportSendResult(path([...a277, ...aa77]), false,
        contactPubkey: contactPk);
    expect(best().pathBytes, [...a277, ...aa77],
        reason: 'their ACK comes back on their own route, not on mine');

    graph.reportSendResult(path([...a277, ...f5ee, ...f477]), false,
        contactPubkey: contactPk);
    expect(best().pathBytes, [...a277, ...aa77]);
    expect(
        graph.findRoutes(contactPk).alternatives.map((r) => r.pathBytes),
        contains(equals([...a277, ...f5ee, ...aa77])),
        reason: 'another way to the record, with my doorstep still open');
  });

  // Two packets of theirs heard first by others, and by the end in use on
  // none of their copies, put it in doubt; it showed before F477 last did,
  // so it is tried after it (owner, 2026-12-16). With two chances the other
  // way to F477 passes AA77, which keeps its chance there.
  test('packets of theirs heard first by another repeater, and by the end '
      'in use on none, put it in doubt', () async {
    await open();
    atHome();
    heard([...f477, ...f5ee, ...a277]);
    heard([...f477, ...f5ee, ...a277]);
    heard([...f477, ...f5ee, ...a277]);
    expect(ladder(oneChance: true), [f477, aa77]);
    expect(ladder(), [f477]);
    expect(graph.findRoutes(contactPk).alternatives.first.pathBytes,
        [...a277, ...aa77, ...f5ee, ...f477]);
  });

  test('one packet heard first far from their doorstep moves nothing: a '
      'high site hears them far from home', () async {
    await open();
    // About 90 km apart.
    graph.ingestNode('AA77', lat: 10.0, lon: 10.0);
    graph.ingestNode('F477', lat: 10.8, lon: 10.0);
    atHome();
    heard([...f477, ...f5ee, ...a277]);
    expect(ladder(), [aa77, f477],
        reason: 'the record first, the repeater that heard them next');
  });

  test('copies of one packet are one sighting', () async {
    await open();
    atHome();
    // One advert, heard twice: by AA77, then by F477.
    heard([...aa77, ...a277], id: 'advert');
    heard([...f477, ...f5ee, ...a277], id: 'advert');
    expect(showingsOf('F477'), 1,
        reason: 'F477 heard a copy of it first: it heard them too');
    expect(ladder(), [aa77, f477],
        reason: 'AA77 heard the advert first on one of its copies: no doubt');
  });

  // The first to show is the end in use; F5EE showed after it with an
  // equal share, which does not take it. The only way to F477 passes F5EE,
  // so with two chances F5EE alone is not tried (dm-rules.md).
  test('repeaters only heard carrying their packets: the first to show is '
      'the end in use', () async {
    await open();
    heard([...f477, ...f5ee, ...a277]);
    nowMillis += 60 * 1000;
    heard([...f5ee, ...a277]);
    expect(ladder(), [f477]);
    expect(ladder(oneChance: true), [f477, f5ee]);

    nowMillis += 60 * 1000;
    heard([...f477, ...f5ee, ...a277]);
    expect(ladder(), [f477]);
    expect(ladder(oneChance: true), [f477, f5ee]);
  });

  test('with one doorstep, the next attempt is another corridor to it',
      () async {
    await open();
    atHome();
    final routes = graph.findRoutes(contactPk);
    expect((routes.best as RouteResult).pathBytes, [...a277, ...aa77]);
    expect(routes.alternatives.map((r) => r.pathBytes), [
      [...a277, ...f5ee, ...aa77],
    ]);
  });

  // Audit, 2026-11-28. A routed packet is addressed to its first repeater,
  // and no other forwards it (Mesh.cpp:89): their other doorsteps were not
  // asked. Fed as floods, two routed MeshTrax packets (a DM and an ACK,
  // say) by another repeater quartered the weight of the doorstep with the
  // record.
  group('a routed packet of theirs', () {
    void routed(List<int> hops) => graph.observeContactSender(
        contactPk, path(hops), 2,
        confirmed: true, addressed: true);

    test('is a showing of its first repeater, and no doubt of the others',
        () async {
      await open();
      atHome();
      routed([...f477, ...f5ee, ...a277]);
      routed([...f477, ...f5ee, ...a277]);
      routed([...f477, ...f5ee, ...a277]);
      expect(showingsOf('F477'), 3,
          reason: 'F477 heard them: a doorstep of theirs');
      expect(ladder(), [aa77, f477],
          reason: 'only F477 could pass them on: AA77 had no chance to be '
              'first, so the record still leads');
    });

    test('the same packets as floods put the record in doubt', () async {
      await open();
      atHome();
      heard([...f477, ...f5ee, ...a277]);
      heard([...f477, ...f5ee, ...a277]);
      expect(ladder(oneChance: true), [f477, aa77]);
      expect(ladder(), [f477],
          reason: 'the other way to F477 passes AA77 (two chances)');
    });

    test('does not end a flood\x27s copies being one showing', () async {
      await open();
      atHome();
      heard([...f477, ...f5ee, ...a277], id: 'flood');
      routed([...f5ee, ...a277]);
      // A late copy of the same flood, by another way.
      heard([...f5ee, ...a277], id: 'flood');
      expect(showingsOf('F477'), 1);
      expect(showingsOf('F5EE'), 2,
          reason: 'the routed packet, and one showing of the flood');
      expect(ladder().first, aa77,
          reason: 'one flood heard first elsewhere, and a routed packet: no '
              'doubt');
    });
  });
}
