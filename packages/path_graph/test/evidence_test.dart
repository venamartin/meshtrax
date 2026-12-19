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
    graph = PathGraph(NativeDatabase.memory(),
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity(selfPk, 2);
  });

  tearDown(() => graph.dispose());

  test('confirmed traffic writes contact ingress from path[0] as a guess',
      () {
    graph.observePath(path([0xA2, 0x77, 0x88, 0xA9]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    final ingress = graph.ingressCandidates(bobPk);
    expect(ingress.single.repeaterHash, 'A277');
    expect(ingress.single.tier, EvidenceTier.inferred,
        reason: 'A277 heard Bob; that says nothing about reaching Bob');
    expect(ingress.single.proven, isFalse);
  });

  test('a delivered send proves its last hop reaches the contact', () {
    graph.reportSendResult(path([0xA2, 0x77, 0x88, 0xA9]), true,
        contactPubkey: bobPk);
    final ingress = graph.ingressCandidates(bobPk).single;
    expect(ingress.repeaterHash, '88A9');
    expect(ingress.tier, EvidenceTier.proven);
    expect(ingress.proven, isTrue);
    expect(graph.egressCandidates().single.proven, isTrue);
  });

  test('a heard-only doorstep of mine never starts a route: it floods until '
      'one proves itself', () {
    // Heard Bob through A277 and heard 5B98 last: Bob's end is good
    // (A277 heard him), mine is a guess (I hear 5B98; does it hear me?).
    graph.observePath(path([0xA2, 0x77, 0x5B, 0x98]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    graph.observePath(path([0x5B, 0x98, 0xA2, 0x77]), 2,
        const ObservationOrigin.anonymous());
    // Heard this minute, it is still a guess, and a guess starts nothing
    // (owner, 2026-12-12: "Why on earth would I try and send a message
    // starting at a repeater I can hear but it can not hear me.").
    expect((graph.findPath(bobPk) as FloodResult).reason,
        FloodReason.noProvenEndpoint);

    nowMillis += 3 * 60 * 1000;
    expect((graph.findPath(bobPk) as FloodResult).reason,
        FloodReason.noProvenEndpoint);
    expect(graph.findAlternatives(bobPk), isEmpty);

    // One flood exchange proves my end (A277 hears me) and shows 5B98 (it
    // reached him). A277 heard Bob first, so it is the end in use; 5B98's
    // showing has an equal share and does not take it (dm-rules.md, "Where
    // a route may end"). A277 alone is the best, 5B98 the next try.
    graph.reportSendResult(path([0xA2, 0x77, 0x5B, 0x98]), true,
        contactPubkey: bobPk);
    graph.observePath(path([0xA2, 0x77, 0x5B, 0x98]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    final routes = graph.findRoutes(bobPk);
    final route = routes.best as RouteResult;
    expect(route.pathBytes, [0xA2, 0x77]);
    expect(route.egressProven, isTrue);
    expect(routes.alternatives.first.pathBytes, [0xA2, 0x77, 0x5B, 0x98]);
  });

  test('a heard-from contact doorstep ends a route once mine is proven',
      () {
    graph.reportSendResult(path([0xA2, 0x77]), true); // A277 hears me
    // Bob's message came 88A9 -> A277 -> me: 88A9 heard Bob.
    graph.observePath(path([0x88, 0xA9, 0xA2, 0x77]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    graph.observePath(path([0xA2, 0x77, 0x88, 0xA9]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);

    final bobs = graph.ingressCandidates(bobPk).single;
    expect(bobs.repeaterHash, '88A9');
    expect(bobs.heard, isTrue);
    expect(bobs.proven, isFalse);

    final route = graph.findPath(bobPk);
    expect(route, isA<RouteResult>(),
        reason: 'a repeater that hears a handheld reaches it');
    expect((route as RouteResult).pathBytes, [0xA2, 0x77, 0x88, 0xA9]);
    expect(route.egressProven, isTrue);
    expect(route.ingressProven, isFalse);
  });

  test('a channel sender with a unique name is a packet of theirs', () {
    graph.ingestContact(bobPk, 'Bob');
    graph.observeChannelSender('Bob', path([0xA2, 0x77, 0x88, 0xA9]), 2);
    final bobs = graph.ingressCandidates(bobPk).single;
    expect(bobs.repeaterHash, 'A277');
    expect(bobs.weight, 3.0, reason: 'as a DM from them weighs');
    expect(bobs.heard, isTrue);
    expect(graph.snapshot().edges, isEmpty,
        reason: 'edges came from the raw feed already');
    expect(graph.egressCandidates(), isEmpty,
        reason: 'no second last-hop tally for me');

    graph.observeChannelSender(' bob ', path([0xA2, 0x77]), 2);
    expect(graph.ingressCandidates(bobPk).single.weight, 6.0,
        reason: 'case and whitespace do not matter');

    graph.ingestContact('cc' 'cc' 'cc', 'Bob');
    graph.observeChannelSender('Bob', path([0x5C, 0xBB]), 2);
    expect(graph.ingressCandidates(bobPk).single.repeaterHash, 'A277',
        reason: 'an ambiguous name credits nobody');
    expect(graph.ingressCandidates('cc' 'cc' 'cc'), isEmpty);
  });

  // Owner, 2026-11-29: "A name match is pretty darn good information."
  // Field, same day: a contact came in on a private channel through a new
  // repeater, and three DM tries still went to the old one.
  test('a channel message through a new repeater: one failed try moves no '
      'end', () {
    graph.ingestContact(bobPk, 'Bob');
    graph.reportSendResult(path([0xA2, 0x77]), true);
    for (var i = 0; i < 20; i++) {
      graph.observePath(path([0xAA, 0x77, 0xA2, 0x77]), 2,
          const ObservationOrigin.anonymous(),
          messageId: 'a$i');
      graph.observePath(path([0xA3, 0x77, 0xA2, 0x77]), 2,
          const ObservationOrigin.anonymous(),
          messageId: 'b$i');
    }
    // Yesterday: delivered to Bob through AA77, more than once.
    for (var i = 0; i < 3; i++) {
      graph.reportSendResult(path([0xA2, 0x77, 0xAA, 0x77]), true,
          contactPubkey: bobPk);
    }
    expect((graph.findPath(bobPk) as RouteResult).pathBytes,
        [0xA2, 0x77, 0xAA, 0x77]);

    expect(
        graph.observeChannelSender('Bob', path([0xA3, 0x77, 0xA2, 0x77]), 2,
            messageId: 'channel:1'),
        isTrue);
    // One sighting does not overrule a record with deliveries behind it
    // (2026-11-21: newest first sent stay-at-home contacts astray).
    expect((graph.findPath(bobPk) as RouteResult).pathBytes,
        [0xA2, 0x77, 0xAA, 0x77]);
    // A try with no ACK moves no end: their ACK comes back on their own
    // route, not on mine (dm-rules.md, "Where a route may end").
    graph.reportSendResult(path([0xA2, 0x77, 0xAA, 0x77]), false,
        contactPubkey: bobPk);
    expect((graph.findPath(bobPk) as RouteResult).pathBytes,
        [0xA2, 0x77, 0xAA, 0x77]);
  });

  // A channel post matched by a name only they use is a showing (owner,
  // 2026-12-16). Two of their packets heard first by A377, and by AA77 on
  // none of their copies, put AA77 in doubt; it showed before A377 last
  // did, so it is tried after it.
  test('two channel messages in a row that their old repeater missed: the '
      'new one leads, and the old one is the next try', () {
    graph.ingestContact(bobPk, 'Bob');
    graph.reportSendResult(path([0xA2, 0x77]), true);
    for (var i = 0; i < 20; i++) {
      graph.observePath(path([0xAA, 0x77, 0xA2, 0x77]), 2,
          const ObservationOrigin.anonymous(),
          messageId: 'a$i');
      graph.observePath(path([0xA3, 0x77, 0xA2, 0x77]), 2,
          const ObservationOrigin.anonymous(),
          messageId: 'b$i');
    }
    for (var i = 0; i < 3; i++) {
      graph.reportSendResult(path([0xA2, 0x77, 0xAA, 0x77]), true,
          contactPubkey: bobPk);
    }
    for (final id in ['channel:1', 'channel:2']) {
      graph.observeChannelSender('Bob', path([0xA3, 0x77, 0xA2, 0x77]), 2,
          messageId: id);
    }
    final routes = graph.findRoutes(bobPk);
    expect((routes.best as RouteResult).pathBytes, [0xA2, 0x77, 0xA3, 0x77]);
    expect(routes.alternatives.first.pathBytes, [0xA2, 0x77, 0xAA, 0x77]);
  });

  test('a channel message with no repeater says nothing: a name is not a '
      'key', () {
    graph.ingestContact(bobPk, 'Bob');
    expect(graph.observeChannelSender('Bob', Uint8List(0), 2), isFalse);
    expect(graph.ingressCandidates(bobPk), isEmpty);
    expect(graph.findPath(bobPk), isNot(isA<DirectResult>()));
  });

  // Review, 2026-11-29. The cases newest-first broke on 2026-11-21 must
  // hold for channel messages, which come far more often than DMs.
  group('channel messages and a contact who stays put', () {
    setUp(() {
      graph.ingestContact(bobPk, 'Bob');
      graph.reportSendResult(path([0xA2, 0x77]), true);
      for (var i = 0; i < 20; i++) {
        graph.observePath(path([0xAA, 0x77, 0xA2, 0x77]), 2,
            const ObservationOrigin.anonymous(),
            messageId: 'a$i');
        graph.observePath(path([0xA3, 0x77, 0xA2, 0x77]), 2,
            const ObservationOrigin.anonymous(),
            messageId: 'b$i');
        graph.reportSendResult(path([0xA2, 0x77, 0xAA, 0x77]), true,
            contactPubkey: bobPk);
      }
    });

    List<int> end() => (graph.findPath(bobPk) as RouteResult).pathBytes;

    test('one message their repeater passed on does not overrule it', () {
      graph.observeChannelSender(
          'Bob', path([0xA3, 0x77, 0xAA, 0x77, 0xA2, 0x77]), 2,
          messageId: 'channel:1');
      expect(end(), [0xA2, 0x77, 0xAA, 0x77],
          reason: 'a namesake packet passes through their repeater too');
    });

    test('two messages sent seconds apart, their copies mixed: the '
        'repeater that heard both has missed none', () {
      for (final (id, first) in [
        ('channel:1', 0xAA),
        ('channel:2', 0xAA),
        ('channel:1', 0xA3),
        ('channel:2', 0xA3),
      ]) {
        graph.observeChannelSender('Bob', path([first, 0x77, 0xA2, 0x77]), 2,
            messageId: id);
      }
      expect(end(), [0xA2, 0x77, 0xAA, 0x77]);
    });
  });

  test('a packet under my own key is an echo: first hop hears me, no slash',
      () {
    graph.reportSendResult(path([0xA2, 0x77]), true); // A277 proven, 3.0
    graph.reportSendResult(path([0xA2, 0x77]), true); // 6.0

    // My own advert echoed back with BEEF as first forwarder.
    graph.observePath(path([0xBE, 0xEF, 0xA2, 0x77]), 2,
        ObservationOrigin.pubkeyConfirmed(selfPk));
    graph.observeContactSender(selfPk, path([0xBE, 0xEF, 0xA2, 0x77]), 2,
        confirmed: true);

    final mine = {for (final c in graph.egressCandidates()) c.repeaterHash: c};
    expect(mine['A277']!.weight, closeTo(6.0, 0.01),
        reason: 'my own list is never halved by my own echoes');
    expect(mine['BEEF']!.proven, isTrue, reason: 'BEEF did hear me');
    expect(mine.containsKey(directHash), isFalse);

    // A zero-hop copy under my key is nothing, not "direct".
    graph.observePath(Uint8List(0), 2, ObservationOrigin.pubkeyConfirmed(selfPk));
    graph.observeContactSender(selfPk, Uint8List(0), 2, confirmed: true);
    expect(graph.egressCandidates().any((c) => c.repeaterHash == directHash),
        isFalse);
  });

  test('my own advert in uppercase is still mine; each copy proves once, '
      'and its path is still a heard corridor', () {
    // Audit: adverts reached the graph uppercase, so my own advert missed
    // the self check and was filed as a contact sighting of myself.
    final upper = selfPk.toUpperCase();
    for (var i = 0; i < 2; i++) {
      graph.observePath(path([0xBE, 0xEF, 0xA2, 0x77]), 2,
          ObservationOrigin.pubkeyConfirmed(upper),
          messageId: 'advert-1');
    }
    final mine = {for (final c in graph.egressCandidates()) c.repeaterHash: c};
    expect(mine['BEEF']!.proven, isTrue);
    expect(mine['BEEF']!.provenCount, 1, reason: 'one packet, one proof');
    expect(graph.snapshot().edges.containsKey(('BEEF', 'A277')), isTrue);
  });

  test('a decrypted DM credits the sender\'s doorstep, confirmed', () {
    graph.observeContactSender(bobPk, path([0xA2, 0x77, 0x88, 0xA9]), 2,
        confirmed: true);
    final bobs = graph.ingressCandidates(bobPk).single;
    expect(bobs.repeaterHash, 'A277');
    expect(bobs.weight, 3.0, reason: 'the MAC proved the key');
    expect(bobs.heard, isTrue);
    expect(bobs.proven, isFalse, reason: 'heard from, not delivered to');
    expect(graph.snapshot().edges, isEmpty,
        reason: 'edges came from the raw feed already');
    expect(graph.egressCandidates(), isEmpty,
        reason: 'no second last-hop tally for me');

    graph.observeContactSender(bobPk, Uint8List(0), 2, confirmed: true);
    expect(graph.ingressCandidates(bobPk).map((c) => c.repeaterHash),
        contains(directHash));

    final narrow = graph.counters.droppedNarrow;
    graph.observeContactSender(bobPk, path([0xA2, 0x77]), 1, confirmed: true);
    expect(graph.counters.droppedNarrow, narrow + 1);
  });

  test('two packets heard first elsewhere put the end in use in doubt: a '
      'move takes over', () {
    for (var i = 0; i < 3; i++) {
      graph.observePath(path([0xA2, 0x77, 0x5B, 0x98]), 2,
          const ObservationOrigin.pubkeyConfirmed(bobPk));
    }
    expect(graph.ingressCandidates(bobPk).single.showings, 3);

    graph.observePath(path([0x5C, 0xBB, 0x5B, 0x98]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    expect(graph.endInUse(bobPk), 'A277', reason: 'one is no doubt');
    for (var i = 0; i < 2; i++) {
      graph.observePath(path([0x5C, 0xBB, 0x5B, 0x98]), 2,
          const ObservationOrigin.pubkeyConfirmed(bobPk));
    }
    expect(graph.endInUse(bobPk), '5CBB');
    final ranked = graph.ingressCandidates(bobPk);
    expect(ranked.first.repeaterHash, '5CBB', reason: 'the end in use first');
    expect(ranked.first.showings, 3);
    expect(ranked.last.repeaterHash, 'A277');
    expect(ranked.last.showings, 3, reason: 'nothing is taken from it');
  });

  test('a first hop far from the end in use is one showing like any other: '
      'nothing is erased', () {
    // The list used to be wiped here. A far doorstep now comes last in the
    // route order instead (doorstep_ladder_test), and keeps its record.
    graph.ingestNode('A277', lat: 36.97, lon: -121.73); // Watsonville
    graph.ingestNode('5CBB', lat: 37.77, lon: -122.42); // San Francisco
    graph.observePath(path([0xA2, 0x77, 0x5B, 0x98]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    graph.observePath(Uint8List(0), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk)); // heard direct too
    expect(graph.ingressCandidates(bobPk), hasLength(2));

    graph.observePath(path([0x5C, 0xBB, 0x5B, 0x98]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    final byHash = {
      for (final c in graph.ingressCandidates(bobPk))
        c.repeaterHash: c.showings
    };
    expect(byHash['5CBB'], 1);
    expect(byHash['A277'], 1, reason: 'still there, nothing taken');
    // The packet heard with no repeater was heard first by no other
    // repeater: one packet elsewhere, no doubt.
    expect(graph.endInUse(bobPk), 'A277');
  });

  test('without positions a far move is one showing', () {
    graph.observePath(path([0xA2, 0x77, 0x5B, 0x98]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    graph.observePath(path([0x5C, 0xBB, 0x5B, 0x98]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    expect(graph.endInUse(bobPk), 'A277');
    final byHash = {
      for (final c in graph.ingressCandidates(bobPk))
        c.repeaterHash: c.showings
    };
    expect(byHash, {'5CBB': 1, 'A277': 1});
  });

  // Owner, 2026-11-28: "I may not talk with my brother whose doorstep is
  // AA77 for a week, but it doesn't mean that his doorstep disappeared."
  // It faded in 12 hours. Owner, 2026-12-16: nothing fades; only the
  // 30-day clean-up deletes a row, whole.
  test("a contact's doorstep is still there after weeks of silence", () {
    graph.observePath(path([0xA2, 0x77, 0x5B, 0x98]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    final share = graph.ingressCandidates(bobPk).single.share;
    const day = 24 * 60 * 60 * 1000;
    nowMillis += 7 * day;
    final afterAWeek = graph.ingressCandidates(bobPk).single;
    expect(afterAWeek.repeaterHash, 'A277');
    expect(afterAWeek.share, closeTo(2 / 3, 1e-9),
        reason: 'one showing, from an even start');
    expect(afterAWeek.share, share);
    nowMillis += 21 * day;
    expect(graph.ingressCandidates(bobPk).single.share, share);
    // A year on, 31 days of it listening: the 30 days count only then.
    nowMillis += 365 * day;
    for (var i = 0; i < 31 * 144; i++) {
      nowMillis += 10 * 60 * 1000;
      graph.ingestNode('F5EE');
    }
    graph.sweepStale();
    expect(graph.ingressCandidates(bobPk), isEmpty,
        reason: 'unseen for over 30 days: the clean-up deletes it, whole');
  });

  test('hearing them somewhere else still moves them at once', () {
    graph.observePath(path([0xA2, 0x77, 0x5B, 0x98]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk), messageId: 'one');
    nowMillis += 7 * 24 * 60 * 60 * 1000;
    for (final id in ['two', 'three', 'four']) {
      graph.observePath(path([0x5C, 0xBB, 0x5B, 0x98]), 2,
          const ObservationOrigin.pubkeyConfirmed(bobPk), messageId: id);
    }
    final rows = graph.ingressCandidates(bobPk);
    expect(rows.first.repeaterHash, '5CBB');
  });

  test('allowInferredEndpoints restores the guess, flagged', () async {
    final g = PathGraph(NativeDatabase.memory(),
        config: const PathGraphConfig(
            newCodeConfirmMinutes: 0, allowInferredEndpoints: true));
    await g.init();
    g.setRadioIdentity(selfPk, 2);
    g.observePath(path([0xA2, 0x77]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    g.reportSendResult(path([0xA2, 0x77]), true);
    final route = g.findPath(bobPk) as RouteResult;
    expect(route.egressProven, isTrue);
    expect(route.ingressProven, isFalse);
    await g.dispose();
  });

  test('uniqueName attribution weighs less than pubkey-confirmed', () {
    graph.observePath(path([0xA2, 0x77, 0x88, 0xA9]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    graph.observePath(path([0xFA, 0x57, 0x88, 0xA9]), 2,
        const ObservationOrigin.uniqueName(bobPk));
    final ingress = graph.ingressCandidates(bobPk);
    expect(ingress.first.repeaterHash, 'A277');
    expect(ingress.first.weight, greaterThan(ingress.last.weight));
  });

  test('anonymous traffic never writes ingress, still counts edges', () {
    graph.observePath(path([0xA2, 0x77, 0x88, 0xA9]), 2,
        const ObservationOrigin.anonymous());
    expect(graph.ingressCandidates(bobPk), isEmpty);
    expect(graph.snapshot().edges.length, 1);
  });

  test('self last-hop tally: final position votes, hub gets demoted', () {
    // 88A9 is the doorstep: mostly final. A277 is the hub: penultimate.
    for (var i = 0; i < 5; i++) {
      graph.observePath(path([0x5C, 0xBB, 0xA2, 0x77, 0x88, 0xA9]), 2,
          const ObservationOrigin.anonymous());
    }
    graph.observePath(path([0x5C, 0xBB, 0xA2, 0x77]), 2,
        const ObservationOrigin.anonymous()); // A277 final once
    final egress = graph.egressCandidates();
    expect(egress.first.repeaterHash, '88A9');
    final hub = egress.firstWhere((c) => c.repeaterHash == 'A277');
    expect(hub.weight, lessThan(egress.first.weight),
        reason: 'penultimate-heavy hub demoted');
  });

  test('direct: hearing them at zero hops is as good as a delivered send',
      () {
    graph.observePath(
        Uint8List(0), 2, const ObservationOrigin.pubkeyConfirmed(bobPk));
    expect(graph.findPath(bobPk), isA<DirectResult>(),
        reason: 'two handhelds: if I hear them, they hear me');

    nowMillis += 31 * 60 * 1000; // beyond directFreshMinutes
    expect(graph.findPath(bobPk), isA<FloodResult>());

    graph.reportSendResult(Uint8List(0), true, contactPubkey: bobPk);
    expect(graph.findPath(bobPk), isA<DirectResult>());
  });

  // Field 2026-11-28: the app was restarted 9 km from a radio it had been
  // beside 25 minutes before. The time of that direct reception is saved,
  // the news that they have since come through repeaters is not: three
  // first tries went out with no repeater, and two messages were lost.
  group('direct is for a radio heard directly since the graph was opened',
      () {
    test('after a restart it waits to be heard again', () async {
      graph.reportSendResult(Uint8List(0), true, contactPubkey: bobPk);
      expect(graph.findPath(bobPk), isA<DirectResult>());
      final saved = graph.saveSession();

      nowMillis += 10 * 60 * 1000;
      await graph.loadSession(saved); // as a restart: memory gone
      expect(graph.findPath(bobPk), isNot(isA<DirectResult>()),
          reason: 'a time on file is not being beside them now');
      graph.observePath(
          Uint8List(0), 2, const ObservationOrigin.pubkeyConfirmed(bobPk));
      expect(graph.findPath(bobPk), isA<DirectResult>());
    });

    test('a direct send that got no answer ends it at once', () {
      graph.reportSendResult(Uint8List(0), true, contactPubkey: bobPk);
      graph.reportSendResult(Uint8List(0), false, contactPubkey: bobPk);
      expect(graph.findPath(bobPk), isNot(isA<DirectResult>()),
          reason: 'not tried twice in one message');
      graph.reportSendResult(Uint8List(0), true, contactPubkey: bobPk);
      expect(graph.findPath(bobPk), isA<DirectResult>());
    });
  });

  // Field 2026-10-16: delivered direct at home, then walking away; their
  // DMs came over 2-5 hops while "direct" won for half an hour.
  group('direct ends when they come only through a repeater', () {
    void heardDirect() =>
        graph.reportSendResult(Uint8List(0), true, contactPubkey: bobPk);
    bool relayed({bool confirmed = true}) => graph.observeContactSender(
        bobPk, path([0xA2, 0x77]), 2,
        confirmed: confirmed);

    test('a later DM of theirs over a repeater ends it at once', () {
      heardDirect();
      nowMillis += 5 * 60 * 1000;
      relayed();
      expect(graph.findPath(bobPk), isNot(isA<DirectResult>()));
    });

    test('a relayed copy of the packet that came direct does not', () {
      heardDirect();
      nowMillis += 15 * 1000;
      relayed();
      expect(graph.findPath(bobPk), isA<DirectResult>());
    });

    test('a name match proves nothing, either way', () {
      heardDirect();
      nowMillis += 5 * 60 * 1000;
      relayed(confirmed: false);
      expect(graph.findPath(bobPk), isA<DirectResult>());
    });

    test('a channel message under their name, heard over a repeater, does '
        'not end it', () {
      graph.ingestContact(bobPk, 'Bob');
      heardDirect();
      nowMillis += 5 * 60 * 1000;
      // Its copy with no repeater says nothing (a name is not a key), so
      // the copy a repeater passed on must not count against it either.
      expect(graph.observeChannelSender('Bob', Uint8List(0), 2), isFalse);
      graph.observeChannelSender('Bob', path([0xA2, 0x77]), 2,
          messageId: 'channel:1');
      expect(graph.findPath(bobPk), isA<DirectResult>());
    });

    test('hearing them direct again brings it back', () {
      heardDirect();
      nowMillis += 5 * 60 * 1000;
      relayed();
      nowMillis += 60 * 1000;
      graph.observeContactSender(bobPk, Uint8List(0), 2, confirmed: true);
      expect(graph.findPath(bobPk), isA<DirectResult>());
    });
  });

  test('the level I heard the last hop at is kept as its downlink', () {
    graph.observePath(path([0xA2, 0x77, 0x88, 0xA9]), 2,
        const ObservationOrigin.anonymous(), rxSnr: 5.0);
    expect(graph.egressCandidates().single.downlinkSnr, 5.0);
    graph.observePath(path([0xA2, 0x77, 0x88, 0xA9]), 2,
        const ObservationOrigin.anonymous(), rxSnr: 0.0);
    expect(graph.egressCandidates().single.downlinkSnr, closeTo(3.0, 1e-9));
  });

  test('doorstep confidence: a measured weak link ranks below a good tally',
      () {
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: '1000', uplinkSnr: -12)]);
    for (var i = 0; i < 5; i++) {
      graph.reportSendResult(path([0xA2, 0x77]), true);
    }
    final byHash = {
      for (final c in graph.egressCandidates()) c.repeaterHash: c
    };
    expect(byHash['1000']!.proven, isTrue, reason: 'it answered');
    expect(graph.doorstepConfidence(byHash['1000']!),
        lessThan(graph.doorstepConfidence(byHash['A277']!)));
  });

  // Field 2026-10-17: +11.6 dB measured at home kept the home repeater
  // ranked first 40 km away through two halvings.
  group('a measured level belongs to where it was measured', () {
    double tallyOnly(double w) => w / (w + 2);

    // Owner, 2026-12-15: a dB reading is one packet of the record, and the
    // share never fades (dm-rules.md, "Its record").
    test('it does not fade with the age of the last proof', () {
      graph.observeDiscoverResults(
          [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 11.6)]);
      Candidate home() => graph
          .egressCandidates()
          .firstWhere((c) => c.repeaterHash == 'A277');
      final fresh = graph.doorstepConfidence(home());
      nowMillis += 180 * 60 * 1000;
      // Proved somewhere else since.
      graph.observeOwnEcho(path([0x10, 0x00]), 2);
      expect(graph.doorstepConfidence(home()), closeTo(fresh, 1e-9));
      expect(fresh, closeTo(home().share, 1e-9));
    });

    // Owner's review, 2026-11-28. A proof is old by the newest proof among
    // my doorsteps, not by the clock. Field graph: +10.4 dB, 2,251
    // deliveries, no failure, last proven two hours before, rated 34%.
    test('a quiet mesh ages nothing: the only doorstep, proven hours ago',
        () {
      graph.observeDiscoverResults(
          [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 10.4)]);
      final fresh = graph.doorstepConfidence(graph.egressCandidates().single);
      nowMillis += 2 * 60 * 60 * 1000;
      final later = graph.egressCandidates().single;
      expect(graph.doorstepConfidence(later), closeTo(later.share, 1e-9),
          reason: 'a self row is rated by its share');
      expect(graph.doorstepConfidence(later), closeTo(fresh, 1e-9));
    });

    // Audit, 2026-11-28: the clock took "last seen" for a doorstep never
    // proven, so one packet heard by way of any other repeater made the
    // measured one old: 54% to 21%.
    test('hearing a repeater that never proved it hears me ages nothing',
        () {
      graph.observeDiscoverResults(
          [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 10.4)]);
      nowMillis += 2 * 60 * 60 * 1000;
      Candidate home() => graph
          .egressCandidates()
          .firstWhere((c) => c.repeaterHash == 'A277');
      final before = graph.doorstepConfidence(home());
      graph.observePath(path([0xBE, 0xEF, 0x10, 0x00]), 2,
          const ObservationOrigin.anonymous());
      expect(graph.egressCandidates().map((c) => c.repeaterHash),
          contains('1000'), reason: 'the other repeater is a row of mine');
      expect(graph.doorstepConfidence(home()), closeTo(before, 1e-9));
      expect(graph.doorstepConfidence(home()), closeTo(home().share, 1e-9),
          reason: 'a self row is rated by its share');
    });

    // Their newest list leads, and its levels do not fade (dm-rules.md,
    // "Where a route may end"; "What decides nothing": how long ago a
    // contact was last heard lowers nothing). What these pin is what a
    // sighting must NOT do to a level they gave.
    test('a level a contact reported a day ago counts in full', () {
      for (var i = 0; i < 40; i++) {
        graph.observeContactHears(bobPk, 'A277', snr: 10);
        nowMillis += 60 * 1000;
      }
      graph.observeContactBest(bobPk, ['A277']);
      Candidate home() => graph
          .ingressCandidates(bobPk)
          .firstWhere((c) => c.repeaterHash == 'A277');
      final fresh = graph.doorstepConfidence(home());
      expect(fresh, greaterThan(0.9));
      nowMillis += 24 * 60 * 60 * 1000;
      expect(graph.doorstepConfidence(home()), closeTo(fresh, 1e-9));
    });

    test('a routed packet of theirs by another repeater, or hearing them '
        'with no repeater between us, takes nothing from a fresh level', () {
      for (var i = 0; i < 40; i++) {
        graph.observeContactHears(bobPk, 'A277', snr: 10);
        nowMillis += 60 * 1000;
      }
      Candidate row() => graph
          .ingressCandidates(bobPk)
          .firstWhere((c) => c.repeaterHash == 'A277');
      final before = graph.doorstepConfidence(row());
      expect(before, greaterThan(tallyOnly(row().weight)),
          reason: 'the level is alive: there is something to take');
      graph.observeContactSender(bobPk, path([0xC0, 0xDE]), 2,
          confirmed: true, addressed: true);
      expect(graph.doorstepConfidence(row()), closeTo(before, 1e-9));
      graph.observeContactSender(bobPk, Uint8List(0), 2, confirmed: true);
      expect(graph.doorstepConfidence(row()), closeTo(before, 1e-9));
    });

    // Third review, 2026-11-29: with a clock moved by their floods, a flood
    // heard first by the very doorstep took its level from 99% to 30%.
    test('a flood of theirs heard by the doorstep itself takes nothing from '
        'its fresh level', () {
      for (var i = 0; i < 40; i++) {
        graph.observeContactHears(bobPk, 'A277', snr: 10);
        nowMillis += 60 * 1000;
      }
      double home() => graph.doorstepConfidence(graph
          .ingressCandidates(bobPk)
          .firstWhere((c) => c.repeaterHash == 'A277'));
      final before = home();
      graph.observeContactSender(bobPk, path([0xA2, 0x77]), 2,
          confirmed: true, messageId: 'flood');
      expect(home(), greaterThanOrEqualTo(before - 1e-9));
    });

    // Field 2026-10-17: +11.6 dB measured at home kept the home doorstep
    // first 40 km away.
    // An echo proves 1000 and leaves every other record alone (dm-rules.md,
    // "Its record"). The start moves only because A277, unheard for 40
    // minutes, is silent: in doubt, and 1000 proved since.
    test('proven somewhere this doorstep did not answer, its record is '
        'unchanged', () {
      graph.observeDiscoverResults(
          [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 11.6)]);
      nowMillis += 40 * 60 * 1000;
      // An echo of a flood of mine, 40 km on: 1000 heard it, A277 did not.
      graph.observeOwnEcho(path([0x10, 0x00]), 2);
      final rows = {
        for (final c in graph.egressCandidates()) c.repeaterHash: c
      };
      expect(rows['A277']!.share, closeTo(2 / 3, 1e-9),
          reason: 'one dB reading at +11.6, carried in full');
      expect(graph.startState().inUse, '1000');
    });

    // How loud a repeater is heard never rates an outgoing repeater; an end
    // their list does not name is rated by its share (dm-rules.md).
    test('my doorstep ranks on how it hears me, never on how I hear it', () {
      graph.observeRepeaterHeard('A277', rxSnr: 10);
      graph.observeOwnEcho(path([0xA2, 0x77]), 2);
      final home = graph
          .egressCandidates()
          .firstWhere((c) => c.repeaterHash == 'A277');
      expect(graph.doorstepConfidence(home), closeTo(home.share, 1e-9),
          reason: 'its share, whatever its downlink');
      graph.observePath(path([0xBE, 0xEF, 0xA2, 0x77]), 2,
          const ObservationOrigin.pubkeyConfirmed(bobPk), rxSnr: 10);
      final theirs = graph
          .ingressCandidates(bobPk)
          .firstWhere((c) => c.repeaterHash == 'BEEF');
      expect(graph.doorstepConfidence(theirs), closeTo(theirs.share, 1e-9),
          reason: 'not on their list: its share');
    });
  });

  test('an echo of my own flood confirms its first hop, nothing after it',
      () {
    // My message came back A277 -> BBBB -> BEEF -> A377. A277 heard me;
    // the rest forwarded each other.
    graph.observeOwnEcho(path([0xA2, 0x77, 0xBB, 0xBB, 0xBE, 0xEF, 0xA3, 0x77]), 2);
    final mine = graph.egressCandidates().single;
    expect(mine.repeaterHash, 'A277');
    expect(mine.proven, isTrue);
    expect(mine.uplinkSnr, isNull, reason: 'a repeater never reports the level');
    expect(graph.snapshot().edges, isEmpty,
        reason: 'the corridor came from the raw feed already');

    // A second echo through another first hop confirms a second doorstep.
    graph.observeOwnEcho(path([0x10, 0x00, 0xA3, 0x77]), 2);
    expect(graph.egressCandidates().map((c) => c.repeaterHash),
        containsAll(['A277', '1000']));
    expect(graph.egressCandidates().every((c) => c.proven), isTrue);

    graph.observeOwnEcho(path([0x5C]), 1); // 1-byte hashes: unusable
    expect(graph.counters.droppedNarrow, 1);
    graph.observeOwnEcho(Uint8List(0), 2); // no repeater involved
    expect(graph.egressCandidates(), hasLength(2));
  });

  test('delivered send upgrades first hop to proven egress', () {
    graph.reportSendResult(path([0xA2, 0x77, 0x88, 0xA9]), true);
    final egress = graph.egressCandidates();
    expect(egress.single.repeaterHash, 'A277');
    expect(egress.single.tier, EvidenceTier.proven);
  });

  // A Discover's answers prove who answered, and leave every other
  // record alone (dm-rules.md, "Its record").
  test('discover: neither a proactive refresh nor a failure episode slashes',
      () {
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 8)]);
    Candidate a277() => graph
        .egressCandidates()
        .firstWhere((c) => c.repeaterHash == 'A277');
    expect(a277().carried, 1);

    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: '5B98', uplinkSnr: 8)]);
    expect(graph.egressCandidates().length, 2);

    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: '4273', uplinkSnr: 8)]);
    expect(a277().carried, 1);
    expect(a277().notHeard, 0);
    expect(graph.egressCandidates().first.repeaterHash, 'A277',
        reason: 'the one in use: an equal share took nothing from it');
  });

  test('discover stores measured dB both ways and it outranks a tally', () {
    // A weak-but-familiar doorstep vs a freshly measured strong one.
    for (var i = 0; i < 6; i++) {
      graph.observePath(path([0xFA, 0x57, 0x88, 0xA9]), 2,
          const ObservationOrigin.anonymous());
    }
    graph.observeDiscoverResults([
      const DiscoverResponse(
          repeaterHash: '88A9', uplinkSnr: -15, rxSnr: -14), // weak link
      const DiscoverResponse(
          repeaterHash: 'A277', uplinkSnr: 9, rxSnr: 8), // strong link
    ]);

    final byHash = {
      for (final c in graph.egressCandidates()) c.repeaterHash: c
    };
    expect(byHash['A277']!.uplinkSnr, 9);
    expect(byHash['A277']!.downlinkSnr, 8);
    expect(byHash['88A9']!.uplinkSnr, -15);

    // The strong measured link must win the first hop even though 88A9
    // has more accumulated tally weight.
    graph.observePath(path([0xA2, 0x77, 0xEC, 0x34]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    graph.observePath(path([0xEC, 0x34, 0xA2, 0x77]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    graph.observePath(path([0x88, 0xA9, 0xEC, 0x34]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    graph.observePath(path([0xEC, 0x34, 0x88, 0xA9]), 2,
        const ObservationOrigin.anonymous(), lastHopHeard: false);
    final route = graph.findPathToRepeater('EC34');
    expect(route, isA<RouteResult>());
    expect((route as RouteResult).pathBytes.sublist(0, 2), [0xA2, 0x77],
        reason: 'measured strong uplink beats a bigger tally');
  });

  test('empty discover result is no information', () {
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 8)]);
    final before = graph.egressCandidates().single.weight;
    graph.observeDiscoverResults(const []);
    expect(graph.egressCandidates().single.weight, before);
  });

  test('egress survives a coffee break', () {
    graph.observePath(path([0xA2, 0x77, 0x5B, 0x98]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));

    nowMillis += 30 * 60 * 1000; // half an hour away from the bench
    expect(graph.egressCandidates(), isNotEmpty,
        reason: 'evidence must not evaporate between test runs');
  });

  test('proven egress outlives an inferred guess', () {
    graph.observePath(path([0x42, 0x73, 0x5B, 0x98]), 2,
        const ObservationOrigin.anonymous()); // inferred 5B98
    graph.reportSendResult(path([0xA2, 0x77, 0xAA, 0x77]), true); // proven A277

    nowMillis += 4 * 60 * 60 * 1000;
    final survivors =
        graph.egressCandidates().map((c) => c.repeaterHash).toList();
    expect(survivors, contains('A277'));
  });

  test('resolveName: unique → uniqueName, duplicate → anonymous', () {
    graph.ingestContact(bobPk, 'Bob');
    expect(graph.resolveName('Bob'), isA<UniqueNameOrigin>());
    graph.ingestContact('cc' 'cc' 'cc', 'Bob');
    expect(graph.resolveName('Bob'), isA<AnonymousOrigin>());
    expect(graph.resolveName('Nobody'), isA<AnonymousOrigin>());
  });

  test('evidence survives flush and reload', () async {
    final executor = NativeDatabase.memory();
    final first = PathGraph(executor,
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await first.init();
    first.setRadioIdentity(selfPk, 2);
    first.observePath(path([0xA2, 0x77, 0x88, 0xA9]), 2,
        const ObservationOrigin.pubkeyConfirmed(bobPk));
    first.ingestContact(bobPk, 'Bob');
    await first.flush();

    final second = PathGraph(executor,
        now: () => DateTime.fromMillisecondsSinceEpoch(nowMillis),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await second.init();
    second.setRadioIdentity(selfPk, 2);
    expect(second.ingressCandidates(bobPk).single.repeaterHash, 'A277');
    expect(second.resolveName('Bob'), isA<UniqueNameOrigin>());
    await second.dispose();
  });

  test('provenCount counts every proof and the display tallies are exposed',
      () {
    graph.reportSendResult(path([0xA2, 0x77, 0x88, 0xA9]), true,
        contactPubkey: bobPk);
    nowMillis += 1000;
    graph.reportSendResult(path([0xA2, 0x77, 0x88, 0xA9]), true,
        contactPubkey: bobPk);
    var mine = graph.egressCandidates().single;
    expect(mine.provenCount, 2);
    expect(mine.provenAt, nowMillis);
    expect(mine.lastSeen, nowMillis);
    expect(graph.ingressCandidates(bobPk).single.provenCount, 2,
        reason: 'the last hop reached Bob twice');

    nowMillis += 1000;
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'A277', uplinkSnr: 9, rxSnr: 7)]);
    mine = graph.egressCandidates().single;
    expect(mine.provenCount, 3);

    // Only hearing a repeater proves nothing in the sending direction.
    graph.observePath(path([0xBE, 0xEF]), 2,
        const ObservationOrigin.anonymous());
    final beef = graph
        .egressCandidates()
        .firstWhere((c) => c.repeaterHash == 'BEEF');
    expect(beef.provenCount, 0);
    expect(beef.finalCount, 1);
    expect(beef.provenAt, isNull);
  });

  // dm-rules.md, "What decides nothing": how a repeater is heard rates an
  // incoming repeater, never an outgoing one. A route back to this radio
  // ends at one it hears (review, 2026-12-16).
  test('a route back to this radio ends at the one it hears most, not at '
      'the one with the better record', () {
    for (final to in [
      [0xA2, 0x77],
      [0xAA, 0x77],
    ]) {
      for (var i = 0; i < 30; i++) {
        graph.observePath(path([0x10, 0x00, ...to]), 2,
            const ObservationOrigin.anonymous(),
            lastHopHeard: false, messageId: 'link$to$i');
      }
    }
    // A277 heard ten times, never proved; AA77 heard once, and it answered
    // a Discover.
    for (var i = 0; i < 10; i++) {
      graph.observeRepeaterHeard('A277', rxSnr: 10);
    }
    graph.observeRepeaterHeard('AA77', rxSnr: -10);
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'AA77', uplinkSnr: 8)]);
    expect((graph.findReturnPathFromRepeater('1000') as RouteResult).pathBytes,
        [0x10, 0x00, 0xA2, 0x77]);
  });
}
