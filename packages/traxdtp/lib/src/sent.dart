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

  /// How many copies of each packet went: its own sends and the ones asked
  /// for alike.
  final List<int> sends;

  /// [packet] of this transfer as it goes now: its retry byte counts every
  /// copy of it that went before, so no two copies are one packet on the
  /// air, which repeaters would pass on only once. Null once the byte's 16
  /// counts were all used: a copy now would be one the repeaters already
  /// had.
  Uint8List? copy(Uint8List packet) {
    final index = layout.read(packet)?.index;
    if (index == null || index >= sends.length) return packet;
    if (sends[index] > 15) return null;
    return layout.again(packet, sends[index]);
  }

  /// When each packet last went again because it was asked for.
  final Map<int, DateTime> answered = {};

  /// Packets asked for, one bit each, waiting for [DtpRules.askGather] to
  /// pass.
  int asked = 0;

  /// Times packets went again because they were asked for.
  int rounds = 0;

  int get dataPackets => hasRepair ? blobs.length - 1 : blobs.length;

  /// Whether its receivers may still keep the rest at [now]: after that it
  /// answers no ask.
  bool keptAt(DateTime now, DtpRules rules) =>
      now.difference(startedAt) < rules.keepFor;

  /// A receiver asks for packets of it at [now] ([request]): the ones it
  /// has, one bit each, now [asked]. 0, and nothing asked, when the request
  /// names another count of data packets or its receivers no longer keep
  /// the rest.
  int ask(DtpRequest request, DateTime now, DtpRules rules) {
    if (dataPackets != request.total || !keptAt(now, rules)) return 0;
    final wanted = request.missing & ((1 << blobs.length) - 1);
    asked |= wanted;
    return wanted;
  }

  /// The packets [asked] that may go again at [now], by index, each at most
  /// once per [DtpRules.askRest]; none once its receivers no longer keep
  /// the rest. Nothing is [asked] after it.
  List<int> takeAsked(DateTime now, DtpRules rules) {
    final indexes = [
      for (final i in packetIndexes(asked))
        if (answered[i] == null ||
            now.difference(answered[i]!) >= rules.askRest)
          i,
    ];
    asked = 0;
    return keptAt(now, rules) ? indexes : const [];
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
