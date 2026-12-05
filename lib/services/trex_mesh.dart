import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:traxpix/traxpix.dart' show senderPrefixFromKey;
import 'package:traxproto/traxproto.dart' show MeshTraxKind, meshTraxDataType;
import 'package:traxtrex/traxtrex.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/path_helper.dart';
import '../models/channel.dart';
import '../models/channel_request.dart';
import '../models/channel_message.dart';
import '../models/contact.dart';
import '../models/channel_datagram.dart';
import '../models/trex.dart';
import '../utils/app_logger.dart';
import 'channel_requests.dart';
import 'photo_mesh.dart' show PhotoSendException;
import 'photo_repeats.dart';
import 'photo_rules.dart'
    show
        notePhotoSent,
        photoGapRepeaters,
        photoPacketGap,
        photoPacketGapFlood,
        photoRulesApply;

/// Where a Trex being sent is: "Packet 2 of 5", or failed and why.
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
}

/// A Trex coming in on a channel, for the strip in its chat.
class TrexIncoming {
  const TrexIncoming({
    required this.channelIndex,
    required this.sender,
    required this.shareId,
    required this.senderName,
    required this.have,
    required this.count,
    required this.asked,
    this.lost = false,
  });

  final int channelIndex;
  final int sender;
  final int shareId;
  final String senderName;

  /// Data parts here, and in all (null until a packet has said).
  final int have;
  final int? count;

  /// The rest was asked for.
  final bool asked;

  /// Its time to come together ran out with parts missing: it won't
  /// come now.
  final bool lost;
}

/// Trex over the radio (docs/technical/trex-plan.md, R5): a Trex goes as
/// MeshTrax packets of kind 5 on a channel, paced and checked like a
/// photo's, and comes in as a chat row whose card can save it. Packets of
/// one share are put together for 20 minutes; the repair packet rebuilds
/// any one lost.
class TrexMesh {
  TrexMesh(
    this.connector, {
    TrexShareStore? shares,
    Random? random,
    DateTime Function()? clock,
  }) : shares = shares ?? TrexShareStore(),
       _random = random ?? Random.secure(),
       _now = clock ?? DateTime.now;

  final MeshCoreConnector connector;
  final TrexShareStore shares;
  final Random _random;
  final DateTime Function() _now;

  /// How long a share's packets are put together for, as for a photo.
  static const window = Duration(minutes: 20);

  /// How long a share that didn't all arrive stays in its strip, unless
  /// put away sooner.
  static const lostFor = Duration(hours: 1);

  /// The Trex being sent, by chat row.
  static final sending = ValueNotifier<Map<String, TrexSendState>>({});

  /// The Trex coming in, for the strip in their chat.
  static final receiving = ValueNotifier<List<TrexIncoming>>(const []);

  /// How long requests for parts are gathered before the answer goes,
  /// how soon a part is sent again for another request, and how many
  /// answers a share gets: as for a photo.
  static const askGather = Duration(seconds: 2);
  static const askRest = Duration(minutes: 1);
  static const askRounds = 3;

  final _sent = <int, _SentTrex>{};
  final _assemblies = <String, _Incoming>{};
  final _filed = <String, DateTime>{};
  StreamSubscription<ChannelDatagram>? _datagrams;
  Timer? _sweep;

  void start() {
    _datagrams = connector.channelDatagrams.listen(
      (d) => _take(d.channel.index, d.dataType, d.payload),
    );
    connector.rawChannelDataListeners.add(_raw);
    connector.channelMessageDeletedListeners.add(_onDeleted);
    ChannelRequests.of(connector)
        .register(ChannelRequestKind.trexParts, _onAsked);
    _sweep = Timer.periodic(const Duration(minutes: 1), (_) => forgetOld());
  }

  void dispose() {
    unawaited(_datagrams?.cancel());
    connector.rawChannelDataListeners.remove(_raw);
    connector.channelMessageDeletedListeners.remove(_onDeleted);
    _sweep?.cancel();
    for (final s in _sent.values) {
      s.gather?.cancel();
    }
  }

  /// A Trex's chat row was deleted: it stops going, requests for its
  /// parts get no answer, and its packets leave the phone.
  void _onDeleted(String messageId) {
    final mine = _sent.values.any((s) => s.messageId == messageId);
    if (mine) connector.stopChannelPackets(messageId);
    _sent.removeWhere((_, s) {
      if (s.messageId != messageId) return false;
      s.gather?.cancel();
      return true;
    });
    if (sending.value.containsKey(messageId)) {
      sending.value = Map.of(sending.value)..remove(messageId);
    }
    unawaited(shares.delete(messageId));
  }

  /// Whether a chat row is a Trex's: its packet hash says so.
  static bool isTrexMessage(ChannelMessage m) =>
      m.packetHash?.startsWith('trex:') ?? false;

  /// [t]'s packets, as a share would send them.
  static TrexPackets packetsFor(Trex t) => _packets(t, 0, 0);

  static TrexPackets _packets(Trex t, int sender, int shareId) =>
      buildTrexPackets(
        name: t.name,
        line: t.line,
        waypoints: [
          for (final w in t.waypoints)
            TrexEditWaypoint(w.position, name: w.name, symbol: w.symbol),
        ],
        senderPrefix: sender,
        shareId: shareId,
      );

  /// Sends [t] on [channel]: files it in the chat at once, then sends its
  /// packets one at a time, as a photo's go. Returns the chat row, or null
  /// when no radio is connected.
  Future<String?> send(Channel channel, Trex t) async {
    final prefix = senderPrefixFromKey(connector.selfPublicKey);
    if (prefix == null || !connector.isConnected) return null;
    final shareId = _random.nextInt(0x10000);
    final packets = _packets(t, prefix, shareId).all;
    final now = DateTime.now();
    final sender = connector.selfName ?? 'Me';
    final messageId =
        '${now.millisecondsSinceEpoch}_${sender.hashCode}_trex$shareId';
    // Saved before the chat row, so its card finds them.
    await shares.save(messageId, packets);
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
      milliseconds: connector.estimatePacketAirtimeMs(trexPacketBytes + 8),
    );
    final sent = _sent[shareId] = _SentTrex(
      startedAt: _now(),
      messageId: id,
      idKey: channel.idKey,
      packets: packets,
      zeroHop: zeroHop,
      gap: zeroHop
          ? photoPacketGap(airtime)
          : photoPacketGapFlood(airtime, packets: packets.length),
      repeats: zeroHop
          ? null
          : PhotoRepeats(
              packets: packets.length,
              hasRepair: true,
              messageId: id,
            ),
    );
    unawaited(_send(channel, sent));
    return id;
  }

  /// Whether my Trex [messageId], not sent, can go again: its packets are
  /// kept for the window.
  bool canSendAgain(String messageId) =>
      _sent.values.any((s) => s.messageId == messageId);

  /// Sends my Trex [messageId] again after it failed, every packet a new
  /// copy so repeaters pass it on.
  Future<void> sendAgain(String messageId) async {
    final sent = _sent.values
        .where((s) => s.messageId == messageId)
        .firstOrNull;
    final channel = sent == null
        ? null
        : connector.channels.where((c) => c.idKey == sent.idKey).firstOrNull;
    if (sent == null || channel == null || !connector.isConnected) return;
    await connector.markOwnSent(messageId);
    connector.waitForRepeats(messageId, waiting: true);
    unawaited(_send(channel, sent, again: true));
  }

  Future<void> _send(
    Channel channel,
    _SentTrex sent, {
    bool again = false,
  }) async {
    final id = sent.messageId;
    final packets = again
        ? [
            for (var i = 0; i < sent.packets.length; i++)
              trexPacketAgain(sent.packets[i], sent.sends[i]),
          ]
        : sent.packets;
    void say(TrexSendState? s) {
      final next = Map.of(sending.value);
      if (s == null) {
        next.remove(id);
      } else {
        next[id] = s;
      }
      sending.value = next;
    }

    try {
      await connector.sendChannelPackets(
        channel: channel,
        groupId: id,
        dataType: meshTraxDataType,
        packets: packets,
        again: (packet, _) => sent.again(packet),
        same: sameTrexPacket,
        gap: sent.gap,
        zeroHop: sent.zeroHop,
        againWithin: window * 0.75,
        onPacket: (index, step) {
          if (step == ChannelPacketStep.sending ||
              step == ChannelPacketStep.again) {
            sent.sends[index]++;
          }
          if (index == 0 && step == ChannelPacketStep.sending) {
            unawaited(_count(sent));
          }
          if (step == ChannelPacketStep.done) {
            if (index == packets.length - 1) say(null);
          } else {
            say(TrexSendState(index + 1, packets.length));
          }
        },
        onCopy: sent.repeats == null
            ? null
            : (index, path, width) => _heard(sent, index, path, width),
      );
    } on ChannelPacketsStopped {
      say(null);
    } on ChannelPacketsFailed catch (why) {
      appLogger.warn('Trex $id not sent: $why', tag: 'Trex');
      say(
        TrexSendState(
          0,
          packets.length,
          failed: true,
          error: PhotoSendException.from(why),
        ),
      );
      await connector.failOwnSend(id);
    }
    connector.waitForRepeats(id, waiting: false);
  }

  /// On a MeshCore frequency, a Trex through repeaters counts against the
  /// same waits as a photo's: they share the air (photo_rules.dart).
  Future<void> _count(_SentTrex sent) async {
    if (sent.zeroHop ||
        !photoRulesApply(connector.currentFreqHz) ||
        photoGapRepeaters(sent.packets.length) <= Duration.zero) {
      return;
    }
    await notePhotoSent(
      connector.selfPublicKeyHex,
      DateTime.now(),
      packets: sent.packets.length,
    );
  }

  /// A repeater passed on part [index] of [sent]: its row gets the repeats,
  /// and the Delivered tick once every part a receiver needs was carried.
  void _heard(_SentTrex sent, int index, Uint8List path, int width) {
    final repeats = sent.repeats!;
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
            sent.messageId,
            copies: repeats.copies,
            paths: repeats.paths,
            pathHashSize: repeats.pathHashSize,
            delivered: repeats.complete,
          )
          .catchError((Object _) {}),
    );
  }

  /// Someone asked this radio for parts of a Trex of mine: they're sent
  /// again once the requests have gathered.
  void _onAsked(Channel channel, ChannelRequest request) {
    final asked = readTrexPartsRequest(request.body);
    final sent = asked == null ? null : _sent[asked.shareId];
    if (asked == null ||
        sent == null ||
        sent.idKey != channel.idKey ||
        asked.count != sent.packets.length - 1 ||
        _now().difference(sent.startedAt) >= window) {
      return;
    }
    sent.asked.addAll(asked.missing.where((i) => i < asked.count));
    sent.gather ??= Timer(askGather, () => _answer(sent, channel));
  }

  void _answer(_SentTrex sent, Channel channel) {
    sent.gather = null;
    final now = _now();
    final indexes = [
      for (final i in sent.asked.toList()..sort())
        if (sent.answered[i] == null ||
            now.difference(sent.answered[i]!) >= askRest)
          i,
    ];
    sent.asked.clear();
    if (indexes.isEmpty ||
        sent.rounds >= askRounds ||
        now.difference(sent.startedAt) >= window) {
      return;
    }
    sent.rounds++;
    for (final i in indexes) {
      sent.answered[i] = now;
    }
    unawaited(
      connector
          .sendChannelPackets(
            channel: channel,
            groupId: '${sent.messageId}-asked${sent.rounds}',
            dataType: meshTraxDataType,
            packets: [for (final i in indexes) sent.packets[i]],
            again: (packet, _) => sent.again(packet),
            same: sameTrexPacket,
            gap: sent.gap,
            zeroHop: sent.zeroHop,
            againUntil: sent.startedAt.add(window * 0.75),
            onPacket: (n, step) {
              if (step == ChannelPacketStep.sending ||
                  step == ChannelPacketStep.again) {
                sent.sends[indexes[n]]++;
              }
            },
            onCopy: sent.repeats == null
                ? null
                : (n, path, width) => _heard(sent, indexes[n], path, width),
          )
          .catchError((Object e) {
            appLogger.warn('Trex parts not sent again: $e', tag: 'Trex');
          }),
    );
  }

  /// Asks the sender of [incoming] for the parts still missing.
  Future<void> askForRest(TrexIncoming incoming) async {
    final entry =
        _assemblies['${incoming.channelIndex}:${incoming.sender}:${incoming.shareId}'];
    final count = entry?.assembly.count;
    final channel = connector.channels
        .where((c) => c.index == incoming.channelIndex)
        .firstOrNull;
    if (entry == null || count == null || channel == null) return;
    await ChannelRequests.of(connector).send(
      channel,
      kind: ChannelRequestKind.trexParts,
      body: trexPartsRequest(incoming.shareId, count, entry.assembly.missing),
      asked: incoming.sender,
    );
    entry.asked = true;
    _publish();
  }

  /// Puts away a share that didn't all arrive.
  void dismiss(TrexIncoming incoming) {
    _assemblies.remove(
      '${incoming.channelIndex}:${incoming.sender}:${incoming.shareId}',
    );
    _publish();
  }

  /// The shares coming in, for their strips.
  void _publish() {
    receiving.value = [
      for (final MapEntry(:key, :value) in _assemblies.entries)
        TrexIncoming(
          channelIndex: int.parse(key.split(':').first),
          sender: value.assembly.sender,
          shareId: value.assembly.shareId,
          senderName: _senderName(value.assembly.sender),
          have: value.assembly.have,
          count: value.assembly.count,
          asked: value.asked,
          lost: value.lost,
        ),
    ];
  }

  void _raw(
    int channelIndex,
    int dataType,
    Uint8List blob,
    Uint8List path,
    int pathHashSize,
  ) => _take(channelIndex, dataType, blob);

  /// A packet heard on [channelIndex]: put with the rest of its share, and
  /// the Trex filed in the chat once whole.
  void _take(int channelIndex, int dataType, Uint8List blob) {
    if (dataType != meshTraxDataType ||
        MeshTraxKind.of(blob) != MeshTraxKind.trex) {
      return;
    }
    final key = trexPacketKey(blob);
    if (key == null) return;
    if (key.sender == senderPrefixFromKey(connector.selfPublicKey)) return;
    final k = '$channelIndex:${key.sender}:${key.shareId}';
    if (_filed.containsKey(k)) return;
    final entry = _assemblies[k] ??= _Incoming(
      TrexAssembly(key.sender, key.shareId),
      _now(),
    );
    final packet = Uint8List.fromList(blob);
    if (!entry.assembly.add(packet)) return;
    entry.packets.add(packet);
    entry.lost = false;
    final share = entry.assembly.decode();
    if (share == null) {
      _publish();
      return;
    }
    _assemblies.remove(k);
    _filed[k] = _now();
    _publish();
    unawaited(_file(channelIndex, share, entry.packets));
  }

  Future<void> _file(
    int channelIndex,
    TrexShare share,
    List<Uint8List> packets,
  ) async {
    final now = DateTime.now();
    final sender = _senderName(share.senderPrefix);
    final messageId =
        '${now.millisecondsSinceEpoch}_${sender.hashCode}_trex${share.shareId}';
    // Saved before the chat row, so its card finds them.
    await shares.save(messageId, packets);
    final id = await connector.ingestPhotoMessage(
      channelIndex: channelIndex,
      senderName: sender,
      text: _text(share.name, share.shareId),
      isOutgoing: false,
      packetHash:
          'trex:${share.senderPrefix}:${share.shareId}:${now.millisecondsSinceEpoch}',
      messageId: messageId,
    );
    if (id == null) await shares.delete(messageId);
  }

  /// A share whose window ran out stays in its strip as not all arrived,
  /// for [lostFor]; mine sent are forgotten, and with them Send again.
  @visibleForTesting
  void forgetOld() {
    final now = _now();
    _assemblies.removeWhere((_, e) => now.difference(e.started) > lostFor);
    for (final e in _assemblies.values) {
      if (now.difference(e.started) > window) e.lost = true;
    }
    _filed.removeWhere((_, at) => now.difference(at) > window);
    final gone = [
      for (final s in _sent.values)
        if (now.difference(s.startedAt) > window) s.messageId,
    ];
    _sent.removeWhere((_, s) => gone.contains(s.messageId));
    if (gone.any(sending.value.containsKey)) {
      sending.value = {
        for (final MapEntry(:key, :value) in sending.value.entries)
          if (!gone.contains(key)) key: value,
      };
    }
    _publish();
  }

  String _senderName(int prefix) {
    for (final c in <Contact>[
      ...connector.contacts,
      ...connector.discoveredContacts,
    ]) {
      if (senderPrefixFromKey(c.publicKey) == prefix) return c.name;
    }
    return prefix.toRadixString(16).padLeft(4, '0').toUpperCase();
  }

  /// The row's text, for the chat list and notifications; the share id
  /// keeps two of the same name apart (same-text rows within five minutes
  /// are merged).
  static String _text(String name, int shareId) =>
      '🗺 Trex: $name #${shareId.toRadixString(16)}';
}

/// A share coming in: its packets, put together, and kept to save.
class _Incoming {
  _Incoming(this.assembly, this.started);

  final TrexAssembly assembly;
  final DateTime started;
  final packets = <Uint8List>[];
  var asked = false;
  var lost = false;
}

/// A Trex of mine sent, kept for the window to answer requests for parts.
class _SentTrex {
  _SentTrex({
    required this.startedAt,
    required this.messageId,
    required this.idKey,
    required this.packets,
    required this.zeroHop,
    required this.gap,
    required this.repeats,
  }) : sends = List.filled(packets.length, 0);

  final String messageId;
  final String idKey;
  final List<Uint8List> packets;
  final bool zeroHop;
  final Duration gap;
  final PhotoRepeats? repeats;
  final DateTime startedAt;

  /// Copies of each part sent so far: the next copy's retry byte, so every
  /// copy is a new packet to the repeaters.
  final List<int> sends;
  final asked = <int>{};
  final answered = <int, DateTime>{};
  var rounds = 0;
  Timer? gather;

  Uint8List again(Uint8List packet) {
    final i = packets.indexWhere((p) => sameTrexPacket(packet, p));
    return trexPacketAgain(packet, i < 0 ? 0 : sends[i]);
  }
}

/// The packets of every Trex shared in chats, by chat row: enough to show
/// its card and save it. Files in the app's support folder.
class TrexShareStore {
  TrexShareStore({Future<Directory> Function()? folder})
    : _folder = folder ?? (() async => getApplicationSupportDirectory());

  final Future<Directory> Function() _folder;
  final _cache = <String, TrexShare?>{};

  Future<File> _file(String id) async {
    final dir = Directory('${(await _folder()).path}/trex_shares');
    await dir.create(recursive: true);
    return File('${dir.path}/${id.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_')}');
  }

  Future<void> save(String id, List<Uint8List> packets) async {
    final b = BytesBuilder();
    for (final p in packets) {
      b
        ..addByte(p.length)
        ..add(p);
    }
    await (await _file(id)).writeAsBytes(b.toBytes(), flush: true);
    _cache.remove(id);
  }

  Future<void> delete(String id) async {
    final f = await _file(id);
    if (await f.exists()) await f.delete();
    _cache.remove(id);
  }

  /// The Trex of the chat row [id]; null when it isn't here.
  Future<TrexShare?> load(String id) async {
    if (_cache.containsKey(id)) return _cache[id];
    final f = await _file(id);
    TrexShare? share;
    if (await f.exists()) {
      final bytes = await f.readAsBytes();
      TrexAssembly? a;
      for (var o = 0; o < bytes.length;) {
        final n = bytes[o++];
        if (o + n > bytes.length) break;
        final p = Uint8List.sublistView(bytes, o, o + n);
        o += n;
        final key = trexPacketKey(p);
        if (key == null) continue;
        a ??= TrexAssembly(key.sender, key.shareId);
        a.add(p);
      }
      share = a?.decode();
    }
    return _cache[id] = share;
  }
}
