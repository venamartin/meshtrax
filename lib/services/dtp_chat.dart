import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:traxdtp/traxdtp.dart';
import 'package:traxpix/traxpix.dart' show kPhotoPacketAirBytes;

import '../connector/meshcore_connector.dart';
import '../helpers/path_helper.dart';
import '../models/channel.dart';
import '../models/channel_datagram.dart';
import '../models/channel_message.dart';
import '../models/contact.dart';
import '../utils/app_logger.dart';
import 'dtp_mesh.dart';
import 'photo_mesh.dart' show PhotoMesh, PhotoSendException;
import 'photo_repeats.dart';
import 'photo_rules.dart'
    show
        notePhotoSent,
        photoGapRepeaters,
        photoPacketGap,
        photoPacketGapFlood,
        photoRulesApply;

/// Where a transfer of mine being sent is: waiting its turn (packet 0),
/// "Packet 2 of 5", or failed and why.
class DtpSendState {
  const DtpSendState(
    this.packet,
    this.packets, {
    this.failed = false,
    this.error,
  });

  final int packet;
  final int packets;
  final bool failed;
  final PhotoSendException? error;

  /// Handed to the chat, none of its packets gone yet.
  bool get waiting => packet == 0 && !failed;
}

/// A transfer coming in on a channel, for the strip in its chat:
/// [senderName]'s transfer [key], with [received] of its [total] packets in,
/// and of asking for the rest what a photo's strip says ([DtpIncoming]).
/// [incompleteSince]: when its time to come together ran out; its packets
/// are kept, and the rest can still be asked for.
typedef DtpChatIncoming = ({
  DtpKey key,
  String senderName,
  int received,
  int total,
  int lost,
  bool canAsk,
  DateTime? askableAt,
  bool asking,
  bool othersAsked,
  int asked,
  DateTime? incompleteSince,
});

/// What a transfer that came whole is filed as: its chat row's [text], and
/// whether it could be [read] (one that can't is filed quietly, no
/// notification).
typedef DtpChatFiled = ({String text, bool read});

/// One kind of transfer shared in chats as a row of its own, a Trex or a
/// voice note: [DtpMesh] takes its packets to and from the radio, and this
/// files them in the chat. A transfer of mine is filed at once and its
/// packets go one at a time, as a photo's, counted against the same waits
/// (photo_rules.dart) and its row told where they are ([sending]); one
/// coming in has a strip ([receiving]) until it is whole, then it is filed.
/// What the kind's packets hold is its own: [file] says what a row says,
/// [keep] and [forget] keep its packets' bodies for the row's card.
class DtpChat {
  DtpChat(
    this.connector, {
    required this.layout,
    required this.requestKind,
    required this.name,
    required this.tag,
    required this.keptFile,
    required this.sending,
    required this.receiving,
    required this.file,
    required this.keep,
    required this.forget,
    DtpRules Function()? rules,
    this.lostFor = const Duration(hours: 1),
  }) : _rules = rules ?? (() => PhotoMesh.rules);

  final MeshCoreConnector connector;
  final DtpLayout layout;
  final int requestKind;

  /// The kind's name in its rows' ids and packet hashes ("trex").
  final String name;

  /// Its tag in the log ("Trex").
  final String tag;

  /// Where what it holds is kept across a restart ([DtpKept]).
  final String keptFile;

  /// Mine being sent, by chat row.
  final ValueNotifier<Map<String, DtpSendState>> sending;

  /// Those coming in, for the strip in their chat.
  final ValueNotifier<List<DtpChatIncoming>> receiving;

  /// What the row of one that came whole from [sender], with its packets'
  /// [bodies], says.
  final DtpChatFiled Function(List<Uint8List> bodies, int id, String sender)
  file;

  /// Keeps the [bodies] of chat row [messageId], for its card.
  final Future<void> Function(String messageId, List<Uint8List> bodies) keep;

  /// Chat row [messageId] is gone: what was kept for it goes too.
  final Future<void> Function(String messageId) forget;

  /// The times its packets keep: a photo's, unless a test shortens them.
  final DtpRules Function() _rules;

  /// How long one that didn't all arrive stays in its strip after its time
  /// to come together ran out, unless put away sooner.
  final Duration lostFor;

  DtpMesh? _dtp;
  Timer? _sweep;

  /// Those coming in that were put away ([dismiss]).
  final _dismissed = <DtpKey>{};

  void start() {
    _dtp = DtpMesh(
      connector,
      layout: layout,
      requestKind: requestKind,
      rules: _rules,
      newReassembler: (prefix) => DtpReassembler(
        layout: layout,
        selfPrefix: prefix,
        ttl: _rules().window,
        keepFor: _rules().keepFor,
        onDone: (received) => unawaited(_file(received)),
      ),
      onReceiving: _publish,
      log: (line) => appLogger.info(line, tag: tag),
      keptFile: keptFile,
    );
    connector.channelMessageDeletedListeners.add(_onDeleted);
    _sweep = Timer.periodic(
      const Duration(seconds: 5),
      (_) => unawaited(sweep()),
    );
  }

  void dispose() {
    connector.channelMessageDeletedListeners.remove(_onDeleted);
    _sweep?.cancel();
    _dtp?.dispose();
  }

  /// Whether the radio can carry one ([DtpMesh.radioSupported]).
  bool get radioSupported => _dtp?.radioSupported ?? false;

  /// What was kept across the last restart has been read ([DtpMesh.loaded]).
  Future<void> get loaded => _dtp?.loaded ?? Future<void>.value();

  /// Whether chat row [m] is one of this kind's: its packet hash says so.
  bool isMine(ChannelMessage m) => m.packetHash?.startsWith('$name:') ?? false;

  /// Every few seconds: one past its time to come together is said so, mine
  /// past the rules' keeping are forgotten, and with them Send again; what a
  /// restart must not lose is written ([DtpMesh.sweep]).
  Future<void> sweep() {
    final dtp = _dtp;
    if (dtp == null) return Future<void>.value();
    final written = dtp.sweep();
    final kept = {for (final s in dtp.sent.values) s.messageId};
    final gone = [
      for (final MapEntry(:key, :value) in sending.value.entries)
        if (value.failed && !kept.contains(key)) key,
    ];
    if (gone.isNotEmpty) {
      sending.value = {
        for (final MapEntry(:key, :value) in sending.value.entries)
          if (!gone.contains(key)) key: value,
      };
    }
    _publish();
    return written;
  }

  /// A chat row was deleted: one of mine stops going, requests for its
  /// packets get no answer, and what its card was drawn from leaves the
  /// phone. One that came in stays remembered by [DtpMesh] for the rules'
  /// keeping, as a photo does, so a late copy of a packet starts nothing.
  void _onDeleted(String messageId) {
    final dtp = _dtp;
    if (dtp != null && dtp.sent.values.any((s) => s.messageId == messageId)) {
      connector.stopChannelPackets(messageId);
      dtp.forgetSent(messageId);
    }
    if (sending.value.containsKey(messageId)) {
      sending.value = Map.of(sending.value)..remove(messageId);
    }
    unawaited(forget(messageId));
  }

  /// Sends packets with [bodies] on [channel]: files the row (its [text],
  /// given the transfer's id) in the chat at once, then sends the packets
  /// one at a time, as a photo's go. [save] keeps the bodies for the row's
  /// card, [keep] unless given. Returns the chat row, or null when no radio
  /// is connected, or its firmware is too old to carry one.
  Future<String?> send(
    Channel channel,
    List<Uint8List> bodies, {
    required String Function(int id) text,
    Future<void> Function(String messageId)? save,
  }) async {
    final dtp = _dtp;
    final prefix = senderPrefixFromKey(connector.selfPublicKey);
    if (dtp == null ||
        prefix == null ||
        !connector.isConnected ||
        !dtp.radioSupported) {
      return null;
    }
    final id = dtp.takeId();
    final packets = layout.build(bodies: bodies, senderPrefix: prefix, id: id);
    final now = DateTime.now();
    final sender = connector.selfName ?? 'Me';
    final messageId =
        '${now.millisecondsSinceEpoch}_${sender.hashCode}_$name$id';
    // Kept before the chat row, so its card finds them.
    await (save?.call(messageId) ?? keep(messageId, bodies));
    final row = await connector.ingestPhotoMessage(
      channelIndex: channel.index,
      senderName: sender,
      text: text(id),
      isOutgoing: true,
      packetHash: '$name:own:$id:${now.millisecondsSinceEpoch}',
      messageId: messageId,
    );
    if (row == null) {
      await forget(messageId);
      return null;
    }
    connector.waitForRepeats(row, waiting: true);
    final zeroHop = connector.isNearbyOnlyChannel(channel.index);
    final airtime = Duration(
      milliseconds: connector.estimatePacketAirtimeMs(kPhotoPacketAirBytes),
    );
    final repeats = zeroHop
        ? null
        : PhotoRepeats(
            packets: packets.length,
            hasRepair: true,
            messageId: row,
          );
    unawaited(
      _go(
        row,
        packets.length,
        zeroHop: zeroHop,
        (onPacket) => dtp.send(
          channel: channel,
          messageId: row,
          id: id,
          packets: packets,
          hasRepair: true,
          gap: zeroHop
              ? photoPacketGap(airtime)
              : photoPacketGapFlood(airtime, packets: packets.length),
          zeroHop: zeroHop,
          onPacket: onPacket,
          onCopy: repeats == null
              ? null
              : (index, path, width) => _heard(repeats, index, path, width),
        ),
      ),
    );
    return row;
  }

  /// Whether mine filed as [messageId], not sent, can go again: its packets
  /// are still kept, and it is not going now.
  bool canSendAgain(String messageId) => _dtp?.canSendAgain(messageId) ?? false;

  /// Sends mine filed as [messageId] again after it failed, every packet a
  /// new copy so repeaters pass it on. Its row says it waits at once, so a
  /// second tap does nothing.
  Future<void> sendAgain(String messageId) async {
    final dtp = _dtp;
    if (dtp == null ||
        sending.value[messageId]?.failed != true ||
        !dtp.canSendAgain(messageId) ||
        !connector.isConnected) {
      return;
    }
    final sent = dtp.sent.values.firstWhere((s) => s.messageId == messageId);
    if (!connector.channels.any((c) => c.idKey == sent.idKey)) return;
    _say(messageId, DtpSendState(0, sent.blobs.length));
    await connector.markOwnSent(messageId);
    connector.waitForRepeats(messageId, waiting: true);
    unawaited(
      _go(
        messageId,
        sent.blobs.length,
        zeroHop: sent.zeroHop,
        (onPacket) => dtp.sendAgain(messageId, onPacket: onPacket),
      ),
    );
  }

  /// What mine filed as [id] is doing, for its chat row; null once it has
  /// gone.
  void _say(String id, DtpSendState? state) {
    final next = Map.of(sending.value);
    if (state == null) {
      next.remove(id);
    } else {
      next[id] = state;
    }
    sending.value = next;
  }

  /// Runs [send], which hands the [packets] of mine filed as [id] to the
  /// chat, and says on its row where they are: waiting its turn until the
  /// first goes.
  Future<void> _go(
    String id,
    int packets,
    Future<void> Function(
      void Function(int index, ChannelPacketStep step) onPacket,
    )
    send, {
    required bool zeroHop,
  }) async {
    void say(DtpSendState? s) => _say(id, s);
    say(DtpSendState(0, packets));
    try {
      await send((index, step) {
        if (index == 0 && step == ChannelPacketStep.sending && !zeroHop) {
          unawaited(_count(packets));
        }
        if (step == ChannelPacketStep.done) {
          if (index == packets - 1) say(null);
        } else {
          say(DtpSendState(index + 1, packets));
        }
      });
    } on ChannelPacketsStopped {
      say(null);
    } on ChannelPacketsFailed catch (why) {
      appLogger.warn('$tag $id not sent: $why', tag: tag);
      say(
        DtpSendState(
          0,
          packets,
          failed: true,
          error: PhotoSendException.from(why),
        ),
      );
      await connector.failOwnSend(id);
    }
    connector.waitForRepeats(id, waiting: false);
  }

  /// On a MeshCore frequency, [packets] through repeaters count against the
  /// same waits as a photo's: they share the air (photo_rules.dart).
  Future<void> _count(int packets) async {
    if (!photoRulesApply(connector.currentFreqHz) ||
        photoGapRepeaters(packets) <= Duration.zero) {
      return;
    }
    await notePhotoSent(
      connector.selfPublicKeyHex,
      DateTime.now(),
      packets: packets,
    );
  }

  /// A repeater passed on packet [index] of mine: its row gets the repeats,
  /// and the Delivered tick once every packet a receiver needs was carried.
  void _heard(PhotoRepeats repeats, int index, Uint8List path, int width) {
    final repeaters = {
      for (final hop in PathHelper.getHops(path, stride: width))
        if (connector.isCarRepeater?.call(hop, width) != true)
          PathHelper.hopHex(hop),
    };
    repeats.note(index, path, width, repeaters: repeaters);
    if (repeats.firstThrough(path, width)) {
      connector.onOwnEchoHeard?.call(path, width);
    }
    unawaited(
      connector
          .recordOwnRepeats(
            repeats.messageId,
            copies: repeats.copies,
            paths: repeats.paths,
            pathHashSize: repeats.pathHashSize,
            delivered: repeats.complete,
          )
          .catchError((Object _) {}),
    );
  }

  /// Asks the sender of [incoming] for the packets known lost, as a photo's
  /// rest is asked for ([DtpMesh.askForRest]). False when nothing can be
  /// asked for, or the radio didn't take the ask.
  Future<bool> askForRest(DtpChatIncoming incoming) async =>
      await _dtp?.askForRest(incoming.key) ?? false;

  /// Puts away one that didn't all arrive: it leaves its strip. Its packets
  /// stay kept, and it is still filed if the rest comes.
  void dismiss(DtpChatIncoming incoming) {
    _dismissed.add(incoming.key);
    _publish();
  }

  /// The bodies of the data packets of [key] that came so far, by index;
  /// empty when nothing of it is held.
  Map<int, Uint8List> held(DtpKey key) =>
      _dtp?.reassembler?.held.where((h) => h.key == key).firstOrNull?.bodies ??
      const {};

  /// Those coming in, for their strips.
  void _publish() {
    final now = DateTime.now();
    final all = _dtp?.receiving ?? const <DtpIncoming>[];
    _dismissed.removeWhere((key) => !all.any((r) => r.key == key));
    final next = <DtpChatIncoming>[
      for (final r in all)
        if (!_dismissed.contains(r.key) &&
            !connector.isSenderBlocked(senderName(r.key.senderPrefix)) &&
            (r.incompleteSince == null ||
                now.difference(r.incompleteSince!) < lostFor))
          (
            key: r.key,
            senderName: senderName(r.key.senderPrefix),
            received: r.received,
            total: r.total,
            lost: r.lost,
            canAsk: r.canAsk,
            askableAt: r.askableAt,
            asking: r.asking,
            othersAsked: r.othersAsked,
            asked: r.asked,
            incompleteSince: r.incompleteSince,
          ),
    ];
    if (next.isEmpty && receiving.value.isEmpty) return;
    receiving.value = next;
  }

  /// One came whole: it is filed in its channel's chat, its packets' bodies
  /// kept for its card. One that can't be read is filed too, quietly, and
  /// its card says so. A blocked sender's is not kept at all, not just
  /// hidden.
  Future<void> _file(DtpReceived received) async {
    final key = received.key;
    final sender = senderName(key.senderPrefix);
    if (connector.isSenderBlocked(sender)) {
      appLogger.info('dropped a $tag from blocked $sender', tag: tag);
      return;
    }
    final bodies = received.rebuilt.bodies;
    final filed = file(bodies, key.id, sender);
    final now = DateTime.now();
    final messageId =
        '${now.millisecondsSinceEpoch}_${sender.hashCode}_$name${key.id}';
    // Kept before the chat row, so its card finds them.
    await keep(messageId, bodies);
    final row = await connector.ingestPhotoMessage(
      channelIndex: key.channelIndex,
      senderName: sender,
      text: filed.text,
      isOutgoing: false,
      hops: received.fewestHops,
      packetHash:
          '$name:${key.senderPrefix}:${key.id}:${now.millisecondsSinceEpoch}',
      messageId: messageId,
      notify: filed.read,
    );
    if (row == null) await forget(messageId);
  }

  /// The name of the contact whose public key starts with [prefix], or the
  /// prefix in hex.
  String senderName(int prefix) {
    for (final c in <Contact>[
      ...connector.contacts,
      ...connector.discoveredContacts,
    ]) {
      if (senderPrefixFromKey(c.publicKey) == prefix) return c.name;
    }
    return prefix.toRadixString(16).padLeft(4, '0').toUpperCase();
  }
}
