import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:traxdtp/traxdtp.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/path_helper.dart';
import '../helpers/reaction_helper.dart';
import '../models/channel.dart';
import '../models/channel_datagram.dart';
import '../models/channel_message.dart';
import '../storage/prefs_manager.dart';
import '../utils/app_logger.dart';
import 'dtp_mesh.dart';
import 'packet_hold.dart';
import 'photo_mesh.dart' show PhotoMesh, PhotoSendException;
import 'photo_repeats.dart';
import 'sender_names.dart';
import 'photo_rules.dart'
    show notePhotoSent, photoGapRepeaters, photoRulesApply;

/// Where a transfer of mine being sent is: waiting its turn (packet 0),
/// "Packet 2 of 5", or failed and why. Of the packet going: the [copies]
/// heard so far, and [passedOn] once a repeater was heard passing it on; its
/// row shows them while it goes, as a photo's does.
class DtpSendState {
  const DtpSendState(
    this.packet,
    this.packets, {
    this.failed = false,
    this.error,
    this.copies = 0,
    this.passedOn = false,
  });

  final int packet;
  final int packets;
  final bool failed;
  final PhotoSendException? error;
  final int copies;
  final bool passedOn;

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

/// How a kind files one that didn't all arrive in its time (voice notes):
/// [keep] keeps the packets that came under its row (a lost one null), [has]
/// says whether a row's packets are still kept (not deleted), [text] is the
/// row's text.
typedef DtpChatIncomplete = ({
  Future<void> Function(String messageId, List<Uint8List?> bodies) keep,
  Future<bool> Function(String messageId) has,
  String Function(List<Uint8List?> bodies, int id) text,
});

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
    this.incomplete,
    this.carriedName,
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

  /// Keeps a packet just done on its row a moment before the next shows.
  final _hold = PacketHold();

  /// Those coming in, for the strip in their chat.
  final ValueNotifier<List<DtpChatIncoming>> receiving;

  /// What the row of one that came whole from [sender], with its packets'
  /// [bodies], says.
  final DtpChatFiled Function(List<Uint8List> bodies, int id, String sender)
  file;

  /// The sender's name the [bodies] of one that came whole carry, if its
  /// kind carries one ([SenderNames]).
  final String? Function(List<Uint8List> bodies)? carriedName;

  /// Keeps the [bodies] of chat row [messageId], for its card.
  final Future<void> Function(String messageId, List<Uint8List> bodies) keep;

  /// Chat row [messageId] is gone: what was kept for it goes too.
  final Future<void> Function(String messageId) forget;

  /// The times its packets keep: a photo's, unless a test shortens them.
  final DtpRules Function() _rules;

  /// How long one that didn't all arrive stays in its strip after its time
  /// to come together ran out, unless put away sooner.
  final Duration lostFor;

  /// Set: one that didn't all arrive in its time is filed too, quietly,
  /// with the packets that came, as a photo's incomplete line is; if the
  /// rest comes, that row's packets are completed in place. Unset (TREX):
  /// it stays in its strip for [lostFor].
  final DtpChatIncomplete? incomplete;

  /// Something about those coming in changed (packets, asks), for a row
  /// filed incomplete ([incomingOf]).
  final changed = ValueNotifier<int>(0);

  /// The ones filed incomplete this run.
  final _filedIncomplete = <DtpKey>{};

  DtpMesh? _dtp;
  Timer? _sweep;

  void start() {
    _dtp = DtpMesh(
      connector,
      layout: layout,
      requestKind: requestKind,
      name: name,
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
    _hold.clear();
    changed.dispose();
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
  /// restart must not lose is written ([DtpMesh.sweep]); and rows filed under
  /// a stand-in take their sender's name once one is known
  /// ([SenderNames.renameUnknown]), on a phone without photos too.
  Future<void> sweep() {
    final dtp = _dtp;
    if (dtp == null) return Future<void>.value();
    final written = dtp.sweep();
    unawaited(connector.senderNames.renameUnknown());
    if (incomplete != null) {
      for (final r in dtp.receiving) {
        if (r.incompleteSince != null && _filedIncomplete.add(r.key)) {
          unawaited(_fileIncomplete(r));
        }
      }
    }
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
    _hold.end(messageId);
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
      packetHash: '$name:own:$id:${now.millisecondsSinceEpoch}:'
          '${ReactionHelper.computeTransferHash(name, prefix, id)}',
      messageId: messageId,
    );
    if (row == null) {
      await forget(messageId);
      return null;
    }
    connector.waitForRepeats(row, waiting: true);
    final zeroHop = connector.isNearbyOnlyChannel(channel.index);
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
        repeats: repeats,
        (onPacket) => dtp.send(
          channel: channel,
          messageId: row,
          id: id,
          packets: packets,
          hasRepair: true,
          gap: dtp.gap(packets.length, zeroHop: zeroHop),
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
  /// first goes, then the packet going with what [repeats] heard of it, the
  /// one just done kept a moment first ([PacketHold]).
  Future<void> _go(
    String id,
    int packets,
    Future<void> Function(
      void Function(int index, ChannelPacketStep step) onPacket,
    )
    send, {
    required bool zeroHop,
    PhotoRepeats? repeats,
  }) async {
    void say(DtpSendState? s) => _say(id, s);
    say(DtpSendState(0, packets));
    try {
      await send((index, step) {
        if (index == 0 && step == ChannelPacketStep.sending && !zeroHop) {
          unawaited(_count(packets));
        }
        if (step == ChannelPacketStep.done) {
          _hold.done(id);
          if (index == packets - 1) {
            _hold.end(id);
            say(null);
          }
        } else {
          _hold.show(id, () => say(_going(index, packets, repeats)));
        }
      });
    } on ChannelPacketsStopped {
      _hold.end(id);
      say(null);
    } on ChannelPacketsFailed catch (why) {
      _hold.end(id);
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

  /// Packet [index] of [packets] going, with what [repeats] heard of it.
  static DtpSendState _going(int index, int packets, PhotoRepeats? repeats) =>
      DtpSendState(
        index + 1,
        packets,
        copies: repeats?.copiesOf(index) ?? 0,
        passedOn: repeats?.passedOn(index) ?? false,
      );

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
    // The row shows the packet going; a late copy of an earlier one counts
    // for the whole only.
    final going = sending.value[repeats.messageId];
    if (going != null && !going.failed && going.packet == index + 1) {
      _say(repeats.messageId, _going(index, going.packets, repeats));
    }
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

  /// The user cancelled [incoming], coming in or incomplete: its strip and
  /// its "incomplete" row go, what came of it is deleted, and later packets
  /// of it are ignored ([DtpMesh.cancel]).
  Future<void> cancel(DtpChatIncoming incoming) async {
    final key = incoming.key;
    _dtp?.cancel(key);
    if (incoming.incompleteSince case final since?) {
      await connector.removePhotoLine(
        channelIndex: key.channelIndex,
        packetHash: _incompleteHash(key, since),
      );
      await forget(_incompleteId(key, since));
    }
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
    final next = <DtpChatIncoming>[
      for (final r in all)
        if (!_blocked(r.key.senderPrefix, senderName(r.key.senderPrefix)) &&
            (r.incompleteSince == null ||
                now.difference(r.incompleteSince!) < lostFor))
          _incoming(r),
    ];
    changed.value++;
    if (next.isEmpty && receiving.value.isEmpty) return;
    receiving.value = next;
  }

  DtpChatIncoming _incoming(DtpIncoming r) => (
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
  );

  /// The packet hash of the row one that didn't all arrive is filed under.
  String _incompleteHash(DtpKey key, DateTime since) =>
      '$name:incomplete:${key.senderPrefix}:${key.id}:'
      '${since.millisecondsSinceEpoch}';

  /// The row one that didn't all arrive is filed under: the same each time,
  /// so the rest finds it.
  String _incompleteId(DtpKey key, DateTime since) =>
      '${since.millisecondsSinceEpoch}_${key.senderPrefix}_$name${key.id}'
      '_${key.channelIndex}';

  /// What came of the one filed incomplete as chat row [messageId], while
  /// its packets are kept and the rest can be asked for; null once it came
  /// whole or was forgotten.
  DtpChatIncoming? incomingOf(String messageId) {
    for (final r in _dtp?.receiving ?? const <DtpIncoming>[]) {
      final since = r.incompleteSince;
      if (since != null && _incompleteId(r.key, since) == messageId) {
        return _incoming(r);
      }
    }
    return null;
  }

  String get _filedKey => '${name}_incomplete_filed';

  /// Files [r], whose time to come together ran out, with the packets that
  /// came: quietly, once, also across restarts; a row deleted is not filed
  /// again.
  Future<void> _fileIncomplete(DtpIncoming r) async {
    final inc = incomplete!;
    final key = r.key;
    final sender = senderName(key.senderPrefix);
    if (_blocked(key.senderPrefix, sender)) return;
    final since = r.incompleteSince!;
    final messageId = _incompleteId(key, since);
    final prefs = PrefsManager.instance;
    final filed = prefs.getStringList(_filedKey) ?? const <String>[];
    if (filed.contains(messageId)) return;
    // what was filed longer ago than the rules keep a transfer is dropped
    final now = DateTime.now().millisecondsSinceEpoch;
    final keep = (_rules().keepFor + const Duration(hours: 1)).inMilliseconds;
    await prefs.setStringList(_filedKey, [
      for (final id in filed)
        if (now - (int.tryParse(id.split('_').first) ?? 0) < keep) id,
      messageId,
    ]);
    final held = this.held(key);
    final bodies = [for (var i = 0; i < r.total; i++) held[i]];
    await inc.keep(messageId, bodies);
    final row = await connector.ingestPhotoMessage(
      channelIndex: key.channelIndex,
      senderName: sender,
      text: inc.text(bodies, key.id),
      isOutgoing: false,
      packetHash: _incompleteHash(key, since),
      messageId: messageId,
      notify: false,
    );
    if (row == null) await forget(messageId);
  }

  /// One came whole: it is filed in its channel's chat, its packets' bodies
  /// kept for its card. One that can't be read is filed too, quietly, and
  /// its card says so. A blocked sender's is not kept at all, not just
  /// hidden.
  Future<void> _file(DtpReceived received) async {
    final key = received.key;
    final bodies = received.rebuilt.bodies;
    final names = connector.senderNames;
    final carried = SenderNames.received(carriedName?.call(bodies));
    if (carried != null) names.learn(key.senderPrefix, carried);
    final sender = names.label(key.senderPrefix, carried: carried);
    if (_blocked(key.senderPrefix, sender)) {
      appLogger.info('dropped a $tag from blocked $sender', tag: tag);
      return;
    }
    // its row filed incomplete, if still there, is completed in place
    final since = received.incompleteSince;
    if (incomplete case final inc? when since != null) {
      final id = _incompleteId(key, since);
      if (await inc.has(id)) {
        await inc.keep(id, bodies);
        return;
      }
    }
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

  /// Who sent one from [prefix], when it carried no name ([SenderNames]).
  String senderName(int prefix) => connector.senderNames.label(prefix);

  bool _blocked(int prefix, String name) =>
      connector.senderNames.isBlocked(prefix, name);
}
