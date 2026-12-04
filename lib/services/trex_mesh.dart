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
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../models/contact.dart';
import '../models/channel_datagram.dart';
import '../models/trex.dart';
import '../utils/app_logger.dart';
import 'photo_rules.dart' show photoPacketGap, photoPacketGapFlood;

/// Where a Trex being sent is: "Packet 2 of 5", or failed.
class TrexSendState {
  const TrexSendState(this.packet, this.packets, {this.failed = false});

  final int packet;
  final int packets;
  final bool failed;
}

/// Trex over the radio (docs/technical/trex-plan.md, R5): a Trex goes as
/// MeshTrax packets of kind 5 on a channel, paced and checked like a
/// photo's, and comes in as a chat row whose card can save it. Packets of
/// one share are put together for 20 minutes; the repair packet rebuilds
/// any one lost.
class TrexMesh {
  TrexMesh(this.connector, {TrexShareStore? shares, Random? random})
    : shares = shares ?? TrexShareStore(),
      _random = random ?? Random.secure();

  final MeshCoreConnector connector;
  final TrexShareStore shares;
  final Random _random;

  /// How long a share's packets are put together for, as for a photo.
  static const window = Duration(minutes: 20);

  /// The Trex being sent, by chat row.
  static final sending = ValueNotifier<Map<String, TrexSendState>>({});

  final _assemblies = <String, _Incoming>{};
  final _filed = <String, DateTime>{};
  StreamSubscription<ChannelDatagram>? _datagrams;
  Timer? _sweep;

  void start() {
    _datagrams = connector.channelDatagrams.listen(
      (d) => _take(d.channel.index, d.dataType, d.payload),
    );
    connector.rawChannelDataListeners.add(_raw);
    _sweep = Timer.periodic(const Duration(minutes: 1), (_) => _forgetOld());
  }

  void dispose() {
    unawaited(_datagrams?.cancel());
    connector.rawChannelDataListeners.remove(_raw);
    _sweep?.cancel();
  }

  /// Whether a chat row is a Trex's: its packet hash says so.
  static bool isTrexMessage(ChannelMessage m) =>
      m.packetHash?.startsWith('trex:') ?? false;

  /// How many packets [t] takes, the repair packet included.
  static int packetsFor(Trex t) => _packets(t, 0, 0).all.length;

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
    final id = await connector.ingestPhotoMessage(
      channelIndex: channel.index,
      senderName: sender,
      text: _text(t.name, shareId),
      isOutgoing: true,
      packetHash: 'trex:own:$shareId:${now.millisecondsSinceEpoch}',
      messageId: messageId,
    );
    if (id == null) return null;
    await shares.save(id, packets);
    connector.waitForRepeats(id, waiting: true);
    unawaited(_send(channel, id, packets));
    return id;
  }

  Future<void> _send(
    Channel channel,
    String id,
    List<Uint8List> packets,
  ) async {
    final zeroHop = connector.isNearbyOnlyChannel(channel.index);
    final airtime = Duration(
      milliseconds: connector.estimatePacketAirtimeMs(trexPacketBytes + 8),
    );
    final gap = zeroHop
        ? photoPacketGap(airtime)
        : photoPacketGapFlood(airtime, packets: packets.length);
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
        again: trexPacketAgain,
        same: sameTrexPacket,
        gap: gap,
        zeroHop: zeroHop,
        againWithin: window * 0.75,
        onPacket: (index, step) {
          if (step == ChannelPacketStep.done) {
            if (index == packets.length - 1) say(null);
          } else {
            say(TrexSendState(index + 1, packets.length));
          }
        },
      );
    } on ChannelPacketsStopped {
      say(null);
    } on ChannelPacketsFailed catch (why) {
      appLogger.warn('Trex $id not sent: $why', tag: 'Trex');
      say(TrexSendState(0, packets.length, failed: true));
      await connector.failOwnSend(id);
    }
    connector.waitForRepeats(id, waiting: false);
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
    );
    final packet = Uint8List.fromList(blob);
    if (!entry.assembly.add(packet)) return;
    entry.packets.add(packet);
    final share = entry.assembly.decode();
    if (share == null) return;
    _assemblies.remove(k);
    _filed[k] = DateTime.now();
    unawaited(_file(channelIndex, share, entry.packets));
  }

  Future<void> _file(
    int channelIndex,
    TrexShare share,
    List<Uint8List> packets,
  ) async {
    final now = DateTime.now();
    final id = await connector.ingestPhotoMessage(
      channelIndex: channelIndex,
      senderName: _senderName(share.senderPrefix),
      text: _text(share.name, share.shareId),
      isOutgoing: false,
      packetHash:
          'trex:${share.senderPrefix}:${share.shareId}:${now.millisecondsSinceEpoch}',
    );
    if (id != null) await shares.save(id, packets);
  }

  void _forgetOld() {
    final now = DateTime.now();
    _assemblies.removeWhere((_, e) => now.difference(e.started) > window);
    _filed.removeWhere((_, at) => now.difference(at) > window);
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
  _Incoming(this.assembly);

  final TrexAssembly assembly;
  final started = DateTime.now();
  final packets = <Uint8List>[];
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
