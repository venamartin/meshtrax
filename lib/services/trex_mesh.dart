import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:traxdtp/traxdtp.dart';
import 'package:traxpix/traxpix.dart' show kPhotoPacketAirBytes;
import 'package:traxtrex/traxtrex.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/path_helper.dart';
import '../models/channel.dart';
import '../models/channel_datagram.dart';
import '../models/channel_message.dart';
import '../models/channel_request.dart';
import '../models/trex.dart';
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
import 'sender_names.dart';

/// Where a Trex being sent is: waiting its turn (packet 0), "Packet 2 of
/// 5", or failed and why.
class TrexSendState {
  const TrexSendState(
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

/// A Trex coming in on a channel, for the strip in its chat: [senderName]'s
/// transfer [key], with [received] of its [total] parts in, and of asking
/// for the rest what a photo's strip says ([DtpIncoming]). [incompleteSince]:
/// when its time to come together ran out; its parts are kept, and the rest
/// can still be asked for.
typedef TrexIncoming = ({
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

/// Trex over the radio (docs/technical/trex-plan.md, R5): a Trex goes as
/// MeshTrax packets of kind 5 on a channel and comes in as a chat row whose
/// card can save it. traxtrex makes the packets' bodies and reads them, and
/// [DtpMesh] takes the packets to and from the radio, as it does a photo's:
/// paced and checked alike, one lost packet rebuilt from the repair packet,
/// the rest asked for under the same rules ([PhotoMesh.rules]), and what is
/// still coming in or can still be asked for kept across a restart.
class TrexMesh {
  /// A Trex can go on a private or a hashtag channel, never Public. On a
  /// hashtag channel the sender is warned first: anyone can join it.
  static bool canShareOn(Channel channel) =>
      !channel.isEmpty && !channel.isPublicChannel;

  TrexMesh(
    this.connector, {
    TrexShareStore? shares,
    DtpRules Function()? rules,
    this.lostFor = const Duration(hours: 1),
  }) : shares = shares ?? TrexShareStore(),
       _rules = rules ?? (() => PhotoMesh.rules);

  final MeshCoreConnector connector;
  final TrexShareStore shares;

  /// The times a Trex's packets keep: a photo's, unless a test shortens
  /// them.
  final DtpRules Function() _rules;

  /// How long a Trex that didn't all arrive stays in its strip after its
  /// time to come together ran out, unless put away sooner.
  final Duration lostFor;

  /// The Trex being sent, by chat row.
  static final sending = ValueNotifier<Map<String, TrexSendState>>({});

  /// The Trex coming in, for the strip in their chat.
  static final receiving = ValueNotifier<List<TrexIncoming>>(const []);

  DtpMesh? _dtp;
  Timer? _sweep;

  /// The Trex coming in that were put away ([dismiss]).
  final _dismissed = <DtpKey>{};

  void start() {
    _dtp = DtpMesh(
      connector,
      layout: trexLayout,
      requestKind: ChannelRequestKind.trexParts,
      rules: _rules,
      newReassembler: (prefix) => DtpReassembler(
        layout: trexLayout,
        selfPrefix: prefix,
        ttl: _rules().window,
        keepFor: _rules().keepFor,
        onDone: (received) => unawaited(_file(received)),
      ),
      onReceiving: _publish,
      log: (line) => appLogger.info(line, tag: 'Trex'),
      keptFile: 'trex_packets.json',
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

  /// Whether the radio can carry a Trex ([DtpMesh.radioSupported]).
  bool get radioSupported => _dtp?.radioSupported ?? false;

  /// What was kept across the last restart has been read ([DtpMesh.loaded]).
  @visibleForTesting
  Future<void> get loaded => _dtp?.loaded ?? Future<void>.value();

  /// Every few seconds: a Trex past its time to come together is said so,
  /// mine past the rules' keeping are forgotten, and with them Send again;
  /// what a restart must not lose is written ([DtpMesh.sweep]); and Trex and
  /// photos filed under a stand-in take their sender's name once one is
  /// known ([SenderNames.renameUnknown]), on a phone without photos too.
  @visibleForTesting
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
    unawaited(connector.senderNames.renameUnknown());
    return written;
  }

  /// A Trex's chat row was deleted: it stops going, requests for its
  /// parts get no answer, and what its card was drawn from leaves the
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
    unawaited(shares.delete(messageId));
  }

  /// Whether a chat row is a Trex's: its packet hash says so.
  static bool isTrexMessage(ChannelMessage m) =>
      m.packetHash?.startsWith('trex:') ?? false;

  /// [t]'s bodies before the sender's name goes in ([send]), as many as a
  /// share of it sends.
  static TrexBodies bodiesFor(Trex t) => trexBodies(
    name: t.name,
    line: t.line,
    waypoints: [
      for (final w in t.waypoints)
        TrexEditWaypoint(w.position, name: w.name, symbol: w.symbol),
    ],
  );

  /// Sends [t] on [channel]: files it in the chat at once, then sends its
  /// packets one at a time, as a photo's go. Returns the chat row, or null
  /// when no radio is connected, or its firmware is too old to carry one.
  Future<String?> send(Channel channel, Trex t) async {
    final dtp = _dtp;
    final prefix = senderPrefixFromKey(connector.selfPublicKey);
    if (dtp == null ||
        prefix == null ||
        !connector.isConnected ||
        !dtp.radioSupported) {
      return null;
    }
    final shareId = dtp.takeId();
    // The sender's name goes only where a part has room for it. Sent again,
    // or as asked for, the packets go as they were made here.
    final bodies = withSenderName(
      bodiesFor(t).bodies,
      SenderNames.toSend(connector.selfName),
    );
    final packets = trexLayout.build(
      bodies: bodies,
      senderPrefix: prefix,
      id: shareId,
    );
    final now = DateTime.now();
    final sender = connector.selfName ?? 'Me';
    final messageId =
        '${now.millisecondsSinceEpoch}_${sender.hashCode}_trex$shareId';
    // Saved before the chat row, so its card finds them.
    await shares.save(messageId, bodies, from: t.id);
    final id = await connector.ingestPhotoMessage(
      channelIndex: channel.index,
      senderName: sender,
      text: _text(t.name, shareId),
      isOutgoing: true,
      packetHash: 'trex:own:$shareId:${now.millisecondsSinceEpoch}',
      messageId: messageId,
    );
    if (id == null) {
      await shares.delete(messageId);
      return null;
    }
    connector.waitForRepeats(id, waiting: true);
    final zeroHop = connector.isNearbyOnlyChannel(channel.index);
    final airtime = Duration(
      milliseconds: connector.estimatePacketAirtimeMs(kPhotoPacketAirBytes),
    );
    final repeats = zeroHop
        ? null
        : PhotoRepeats(packets: packets.length, hasRepair: true, messageId: id);
    unawaited(
      _go(
        id,
        packets.length,
        zeroHop: zeroHop,
        (onPacket) => dtp.send(
          channel: channel,
          messageId: id,
          id: shareId,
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
    return id;
  }

  /// Whether my Trex [messageId], not sent, can go again: its packets are
  /// still kept, and it is not going now.
  bool canSendAgain(String messageId) => _dtp?.canSendAgain(messageId) ?? false;

  /// Sends my Trex [messageId] again after it failed, every packet a new
  /// copy so repeaters pass it on. Its row says it waits at once, so a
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
    _say(messageId, TrexSendState(0, sent.blobs.length));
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

  /// What my Trex [id] is doing, for its chat row; null once it has gone.
  static void _say(String id, TrexSendState? state) {
    final next = Map.of(sending.value);
    if (state == null) {
      next.remove(id);
    } else {
      next[id] = state;
    }
    sending.value = next;
  }

  /// Runs [send], which hands the [packets] of my Trex [id] to the chat,
  /// and says on its row where they are: waiting its turn until the first
  /// goes.
  Future<void> _go(
    String id,
    int packets,
    Future<void> Function(
      void Function(int index, ChannelPacketStep step) onPacket,
    )
    send, {
    required bool zeroHop,
  }) async {
    void say(TrexSendState? s) => _say(id, s);
    say(TrexSendState(0, packets));
    try {
      await send((index, step) {
        if (index == 0 && step == ChannelPacketStep.sending && !zeroHop) {
          unawaited(_count(packets));
        }
        if (step == ChannelPacketStep.done) {
          if (index == packets - 1) say(null);
        } else {
          say(TrexSendState(index + 1, packets));
        }
      });
    } on ChannelPacketsStopped {
      say(null);
    } on ChannelPacketsFailed catch (why) {
      appLogger.warn('Trex $id not sent: $why', tag: 'Trex');
      say(
        TrexSendState(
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

  /// On a MeshCore frequency, a Trex of [packets] through repeaters counts
  /// against the same waits as a photo's: they share the air
  /// (photo_rules.dart).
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

  /// A repeater passed on part [index] of a Trex of mine: its row gets the
  /// repeats, and the Delivered tick once every part a receiver needs was
  /// carried.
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

  /// Asks the sender of [incoming] for the parts known lost, as a photo's
  /// rest is asked for ([DtpMesh.askForRest]). False when nothing can be
  /// asked for, or the radio didn't take the ask.
  Future<bool> askForRest(TrexIncoming incoming) async =>
      await _dtp?.askForRest(incoming.key) ?? false;

  /// Puts away a Trex that didn't all arrive: it leaves its strip. Its
  /// parts stay kept, and it is still filed if the rest comes.
  void dismiss(TrexIncoming incoming) {
    _dismissed.add(incoming.key);
    _publish();
  }

  /// The Trex coming in, for their strips.
  void _publish() {
    final now = DateTime.now();
    final all = _dtp?.receiving ?? const <DtpIncoming>[];
    final names = connector.senderNames;
    _dismissed.removeWhere((key) => !all.any((r) => r.key == key));
    final next = <TrexIncoming>[
      for (final r in all)
        if (!_dismissed.contains(r.key) &&
            !names.isBlocked(
              r.key.senderPrefix,
              names.label(r.key.senderPrefix),
            ) &&
            (r.incompleteSince == null ||
                now.difference(r.incompleteSince!) < lostFor))
          (
            key: r.key,
            senderName: names.label(r.key.senderPrefix),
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

  /// A Trex came whole: it is filed in its channel's chat, its packets'
  /// bodies kept for its card. One that can't be read is filed too,
  /// quietly, and its card says so. A blocked sender's is not kept at all,
  /// not just hidden.
  Future<void> _file(DtpReceived received) async {
    final key = received.key;
    final bodies = received.rebuilt.bodies;
    final share = readTrexBodies(bodies);
    final names = connector.senderNames;
    final carried = SenderNames.received(share?.senderName);
    if (carried != null) names.learn(key.senderPrefix, carried);
    final sender = names.label(key.senderPrefix, carried: carried);
    if (names.isBlocked(key.senderPrefix, sender)) {
      appLogger.info('dropped a Trex from blocked $sender', tag: 'Trex');
      return;
    }
    if (share == null) {
      appLogger.warn('a Trex from $sender could not be read', tag: 'Trex');
    }
    final now = DateTime.now();
    final messageId =
        '${now.millisecondsSinceEpoch}_${sender.hashCode}_trex${key.id}';
    // Saved before the chat row, so its card finds them.
    await shares.save(messageId, bodies);
    final id = await connector.ingestPhotoMessage(
      channelIndex: key.channelIndex,
      senderName: sender,
      text: _text(share?.name ?? '', key.id),
      isOutgoing: false,
      hops: received.fewestHops,
      packetHash:
          'trex:${key.senderPrefix}:${key.id}:${now.millisecondsSinceEpoch}',
      messageId: messageId,
      notify: share != null,
    );
    if (id == null) await shares.delete(messageId);
  }

  /// The row's text, for the chat list and notifications; the share's id
  /// keeps two of the same name apart (same-text rows within five minutes
  /// are merged). As a photo's, it has no "#" before it, which the chat
  /// would draw as a hashtag channel.
  static String _text(String name, int shareId) => name.isEmpty
      ? '🗺 TREX ${PhotoMesh.idText(shareId)}'
      : '🗺 TREX: $name ${PhotoMesh.idText(shareId)}';
}

/// The bodies of the packets of every Trex shared in chats, by chat row:
/// enough to show its card and save it, and for a row of mine the Trex it
/// was made from. Files in the app's support folder.
class TrexShareStore {
  TrexShareStore({Future<Directory> Function()? folder})
    : _folder = folder ?? (() async => getApplicationSupportDirectory());

  final Future<Directory> Function() _folder;
  final _cache = <String, TrexShare?>{};
  final _sentFrom = <String, String?>{};

  Future<File> _file(String id) async {
    final dir = Directory('${(await _folder()).path}/trex_shares');
    await dir.create(recursive: true);
    return File('${dir.path}/${id.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_')}');
  }

  /// [from]: the Trex of mine that the row sends. What goes over the radio
  /// is a thinned line, so it can't be matched to that Trex afterwards.
  Future<void> save(String id, List<Uint8List> bodies, {String? from}) async {
    final b = BytesBuilder();
    for (final body in bodies) {
      b
        ..addByte(body.length)
        ..add(body);
    }
    final f = await _file(id);
    await f.writeAsBytes(b.toBytes(), flush: true);
    if (from != null) await _from(f).writeAsString(from, flush: true);
    _cache.remove(id);
    _sentFrom[id] = from;
  }

  Future<void> delete(String id) async {
    final f = await _file(id);
    for (final file in [f, _from(f)]) {
      if (await file.exists()) await file.delete();
    }
    _cache.remove(id);
    _sentFrom.remove(id);
  }

  File _from(File share) => File('${share.path}.from');

  /// The id of the Trex of mine that the chat row [id] sent; null for one
  /// that came in.
  Future<String?> sentFrom(String id) async {
    if (_sentFrom.containsKey(id)) return _sentFrom[id];
    final f = _from(await _file(id));
    return _sentFrom[id] = await f.exists() ? await f.readAsString() : null;
  }

  /// The Trex of the chat row [id]; null when it isn't here, or can't be
  /// read.
  Future<TrexShare?> load(String id) async {
    if (_cache.containsKey(id)) return _cache[id];
    final f = await _file(id);
    TrexShare? share;
    if (await f.exists()) {
      final bytes = await f.readAsBytes();
      final bodies = <Uint8List>[];
      for (var o = 0; o < bytes.length;) {
        final n = bytes[o++];
        if (o + n > bytes.length) break;
        bodies.add(Uint8List.sublistView(bytes, o, o + n));
        o += n;
      }
      share = readTrexBodies(bodies);
    }
    return _cache[id] = share;
  }
}
