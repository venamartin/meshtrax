import 'dart:typed_data';

import 'layout.dart';
import 'packets.dart';
import 'request.dart';
import 'rules.dart';

/// A transfer of mine, kept for [DtpRules.keepFor] so the packets a receiver
/// asks for can go again, and what it answers.
class DtpSent {
  DtpSent({
    required this.layout,
    required this.id,
    required this.blobs,
    required this.hasRepair,
    required this.startedAt,
  }) : sends = List.filled(blobs.length, 0);

  final DtpLayout layout;
  final int id;

  /// Its packets as they first went, the repair packet last if [hasRepair].
  final List<Uint8List> blobs;
  final bool hasRepair;

  /// When its first packet went.
  DateTime startedAt;

  /// How many of its own copies of each packet went; an answer to an ask
  /// ([answerCopy]) is not one.
  final List<int> sends;

  /// [packet] of this transfer as its own copy goes now: its retry count
  /// counts every copy of it that went before, so no two copies are one
  /// packet on the air, which repeaters would pass on only once. Null once
  /// its own counts, 0 to [DtpLayout.lastOwnCopy], were all used: the rest
  /// are answers' ([DtpLayout.firstAnswerNumber]), and a copy now would be
  /// one the repeaters already had.
  Uint8List? copy(Uint8List packet) {
    final index = layout.read(packet)?.index;
    if (index == null || index >= sends.length) return packet;
    if (sends[index] > DtpLayout.lastOwnCopy) return null;
    return layout.again(packet, sends[index]);
  }

  /// Whether every one of its packets can still go as a copy of its own
  /// ([copy]): sending it whole again sends something of each. A transfer
  /// kept from 1.15.0, whose copies counted on to 15, may have none left.
  bool get hasCopiesLeft => sends.every((n) => n <= DtpLayout.lastOwnCopy);

  /// When each packet last went again because it was asked for, or was
  /// heard going in answer to an ask ([heard]).
  final Map<int, DateTime> answered = {};

  /// Packets asked for, one bit each, waiting for [DtpRules.askGather] to
  /// pass.
  int asked = 0;

  /// For each packet [asked]: when the first ask for it came, and the
  /// answer number of the latest ([DtpRequest.answerNumberFor]), which its
  /// answer goes with ([answerCopy]).
  final Map<int, DateTime> askedAt = {};
  final Map<int, int> answerNumbers = {};

  /// When a copy of each packet another phone sent was last heard.
  final Map<int, DateTime> heardAt = {};

  /// For each packet taken to answer ([takeAsked]): when the ask it answers
  /// first came, to tell a copy heard since ([answeredSinceAsk]).
  final Map<int, DateTime> answeringSince = {};

  /// The answer number of each packet's answer copy made ([answerCopy]) but
  /// not yet gone ([answerWent]): a copy with it heard meanwhile is another
  /// phone's, as this one hasn't sent it.
  final Map<int, int> unsentAnswer = {};

  /// Times packets went again because they were asked for.
  int rounds = 0;

  int get dataPackets => hasRepair ? blobs.length - 1 : blobs.length;

  /// Whether its receivers may still keep the rest at [now]: after that it
  /// answers no ask.
  bool keptAt(DateTime now, DtpRules rules) =>
      now.difference(startedAt) < rules.keepFor;

  /// The asks it took, by asker and request id ([ask]).
  final Set<(int asker, int requestId)> took = {};

  /// A receiver asks for packets of it at [now] ([request], request
  /// [requestId] of the phone whose public key starts with [asker]): the
  /// ones it has, one bit each, now [asked]. 0, and nothing asked, when the
  /// request names another count of data packets, its receivers no longer
  /// keep the rest, or it took that request already ([took]): a copy of it
  /// read late from the radio's queue is not a new ask.
  int ask(
    DtpRequest request,
    DateTime now,
    DtpRules rules, {
    required int requestId,
    required int asker,
  }) {
    if (!took.add((asker, requestId))) return 0;
    if (dataPackets != request.total || !keptAt(now, rules)) return 0;
    final wanted = request.missing & ((1 << blobs.length) - 1);
    final number = request.answerNumberFor(requestId: requestId, asker: asker);
    for (final i in packetIndexes(wanted)) {
      if (asked & (1 << i) == 0) askedAt[i] = now;
      answerNumbers[i] = number;
    }
    asked |= wanted;
    return wanted;
  }

  /// A copy of its packet [index] another phone sent was heard at [at]: an
  /// answer to an ask by a phone that holds it. Asked for before that, the
  /// packet doesn't go again ([takeAsked]).
  void heard(int index, DateTime at) {
    final last = heardAt[index];
    if (last == null || at.isAfter(last)) heardAt[index] = at;
  }

  /// The answer numbers its own answers went with, by packet ([answerCopy]).
  final Map<int, Set<int>> answeredWith = {};

  /// A copy of its packet [index] with retry count [retry] was heard at
  /// [at]: another phone's answer ([heard]) when [retry] is an answer
  /// number its own answers didn't go with. Its own copies (0 to
  /// [DtpLayout.lastOwnCopy]) and its own answers, passed on by repeaters,
  /// are not. True when it was another phone's.
  bool copyHeard(int index, int retry, DateTime at) {
    if (!DtpLayout.isAnswerNumber(retry) || ownAnswer(index, retry)) {
      return false;
    }
    heard(index, at);
    return true;
  }

  /// Whether a copy of packet [index] with answer number [retry] is its own
  /// answer passed on: one of [answeredWith] whose copy has gone
  /// ([answerWent]). Before it goes, a copy with that number, the same
  /// bytes, can only be another phone's answer to the same ask.
  bool ownAnswer(int index, int retry) =>
      (answeredWith[index]?.contains(retry) ?? false) &&
      unsentAnswer[index] != retry;

  /// Whether packet [index], about to go in answer, was heard in another
  /// phone's answer since the ask it answers ([heard]): then it doesn't go,
  /// checked just before the radio takes it, as a helper's packet is.
  bool answeredSinceAsk(int index) {
    final since = answeringSince[index];
    final heard = heardAt[index];
    return since != null && heard != null && !heard.isBefore(since);
  }

  /// Its answer copy of packet [index] went: the radio has it.
  void answerWent(int index) => unsentAnswer.remove(index);

  /// The packets [asked] that may go again at [now], by index: not one
  /// heard since it was asked for, which counts as answered then; each at
  /// most once per [DtpRules.askRest]; none once its receivers no longer
  /// keep the rest. Nothing is [asked] after it.
  List<int> takeAsked(DateTime now, DtpRules rules) {
    final indexes = <int>[];
    for (final i in packetIndexes(asked)) {
      final heard = heardAt[i];
      final since = askedAt.remove(i);
      if (heard != null && since != null && !heard.isBefore(since)) {
        final last = answered[i];
        if (last == null || heard.isAfter(last)) answered[i] = heard;
        continue;
      }
      final last = answered[i];
      if (last == null || now.difference(last) >= rules.askRest) {
        indexes.add(i);
        if (since != null) answeringSince[i] = since;
      }
    }
    asked = 0;
    return keptAt(now, rules) ? indexes : const [];
  }

  /// Packet [index] as it goes in answer to an ask: once, with the answer
  /// number the latest ask for it named, so it is one packet on the air
  /// with every other phone's answer to that ask ([answeredWith]).
  Uint8List answerCopy(int index) {
    final number = answerNumbers[index] ?? DtpLayout.firstAnswerNumber;
    (answeredWith[index] ??= {}).add(number);
    unsentAnswer[index] = number;
    return layout.again(blobs[index], number);
  }

  /// Notes that packets [indexes] go again at [now] because they were asked
  /// for. False, and nothing noted, once packets went again so
  /// [DtpRules.askRounds] times.
  bool answer(List<int> indexes, DateTime now, DtpRules rules) {
    if (rounds >= rules.askRounds) return false;
    rounds++;
    for (final i in indexes) {
      answered[i] = now;
    }
    return true;
  }

  /// Until when the packets of an answer starting at [now] may go again
  /// with no repeat heard: as long as its own packets may from its first
  /// ([DtpRules.againWithin]), and never past its receivers' keeping the
  /// rest.
  DateTime againUntil(DateTime now, DtpRules rules) {
    final again = now.add(rules.againWithin);
    final kept = startedAt.add(rules.keepFor);
    return again.isBefore(kept) ? again : kept;
  }
}
