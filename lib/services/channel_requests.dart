import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:traxproto/traxproto.dart';

import '../connector/meshcore_connector.dart';
import '../models/channel.dart';
import '../models/channel_datagram.dart';
import '../models/channel_request.dart';
import '../utils/app_build.dart';
import '../utils/app_logger.dart';

/// How a request was heard. [live]: the radio's raw log carried it the
/// moment it was heard, which says how far it came ([hops]: the repeaters
/// it came through, 0 direct or zero hop) and whether this radio sends on
/// its channel as it came ([sendModeMatches]: zero hop, or a flood with the
/// same region or none). Else it came only as a channel datagram from the
/// radio's queue, and says neither. [at]: when this app had it.
typedef ChannelRequestHeard = ({
  bool live,
  int hops,
  bool sendModeMatches,
  DateTime at,
});

/// What takes the requests of a kind: the channel each came on, the
/// request, and how it was heard.
typedef ChannelRequestHandler = void Function(
  Channel channel,
  ChannelRequest request,
  ChannelRequestHeard heard,
);

/// Requests MeshTrax nodes make of each other on a channel
/// ([ChannelRequest]): sends them through the chat, and hands each
/// one asked of this radio to whoever registered for its kind, and each one
/// asked of another node to whoever overhears it. It knows no kind itself.
/// One per app run.
///
/// A request comes twice: in the radio's raw log as it is heard (live), and
/// as a channel datagram once the app reads the radio's queue. Its live
/// copy goes on, and its datagram only when no live copy came before it;
/// a live copy that comes after its datagram goes on too, as live. Copies
/// within [sameFor] of a live one are that request again.
class ChannelRequests {
  static ChannelRequests? _instance;

  static ChannelRequests of(MeshCoreConnector connector) =>
      _instance ??= ChannelRequests._(connector);

  /// A fresh one for the next [of], for tests with a connector of their own.
  @visibleForTesting
  static void resetForTest() {
    final instance = _instance;
    instance?._datagrams.cancel();
    instance?.connector.rawChannelDataListeners.remove(instance._onRaw);
    _instance = null;
  }

  /// Copies of one request heard within this of the first are that request
  /// again: its datagram can come from the radio's queue minutes after its
  /// live copy.
  static const Duration sameFor = Duration(minutes: 10);

  final MeshCoreConnector connector;
  late final StreamSubscription<ChannelDatagram> _datagrams;
  final Map<int, ChannelRequestHandler> _handlers = {};
  final Map<int, ChannelRequestHandler> _overhearers = {};
  int _nextId = math.Random().nextInt(256);

  /// The requests heard live lately, by channel and bytes: when.
  final Map<String, DateTime> _live = {};

  /// This app's build, which every request carries
  /// ([ChannelRequest.build]).
  final Future<int> _build = appBuild();

  ChannelRequests._(this.connector) {
    _datagrams = connector.channelDatagrams.listen(_onDatagram);
    connector.rawChannelDataListeners.add(_onRaw);
  }

  /// [handler] takes the requests of [kind] asked of this radio, with the
  /// channel they came on.
  void register(int kind, ChannelRequestHandler handler) =>
      _handlers[kind] = handler;

  /// [handler] takes the requests of [kind] that others asked of another
  /// node, with the channel they came on: what someone else already asked
  /// for needn't be asked for again, and a node that holds what was asked
  /// for may answer in its place.
  void overhear(int kind, ChannelRequestHandler handler) =>
      _overhearers[kind] = handler;

  /// The first 2 bytes of this radio's public key, which requests name it
  /// by; null while it isn't known.
  int? get selfPrefix {
    final key = connector.selfPublicKey;
    if (key == null || key.length < 2) return null;
    return (key[0] << 8) | key[1];
  }

  /// Asks [asked] (or anyone) on [channel] for a [kind] with [body], through
  /// the chat: once and at once, as a flood like a message, or zero hop on a
  /// Nearby only channel. Returns the request, or null when this radio's key
  /// isn't known yet. Throws [ChannelPacketsFailed] when the radio didn't
  /// take it.
  Future<ChannelRequest?> send(
    Channel channel, {
    required int kind,
    required Uint8List body,
    int asked = ChannelRequest.anyone,
  }) async {
    final build = await _build;
    final asker = selfPrefix;
    if (asker == null) return null;
    final request = ChannelRequest(
      kind: kind,
      id: _nextId,
      asker: asker,
      asked: asked,
      build: build,
      body: body,
    );
    _nextId = (_nextId + 1) & 0xFF;
    appLogger.info('Asking: $request', tag: 'Requests');
    await connector.sendChannelPackets(
      channel: channel,
      groupId: 'request-${request.id}',
      dataType: meshTraxDataType,
      packets: [request.encode()],
      once: true,
      ahead: true,
    );
    return request;
  }

  void _onRaw(RawChannelDatagram d) {
    if (d.dataType != meshTraxDataType) return;
    final channel = connector.channels
        .where((c) => c.index == d.channelIndex)
        .firstOrNull;
    if (channel == null) return;
    _take(channel, d.blob, (
      live: true,
      hops: d.hops,
      sendModeMatches: d.sendModeMatches,
      at: d.heardAt,
    ));
  }

  void _onDatagram(ChannelDatagram d) {
    if (d.dataType != meshTraxDataType) return;
    _take(d.channel, d.payload, (
      live: false,
      hops: 0,
      sendModeMatches: false,
      at: d.receivedAt,
    ));
  }

  void _take(Channel channel, Uint8List bytes, ChannelRequestHeard heard) {
    final request = ChannelRequest.decode(bytes);
    final self = selfPrefix;
    if (request == null || self == null || request.asker == self) return;
    final mine = request.isFor(self);
    final handler = (mine ? _handlers : _overhearers)[request.kind];
    if (handler == null || !_first(channel, bytes, heard)) return;
    final how = heard.live ? ' live, ${heard.hops} hops' : '';
    appLogger.info(
      '${mine ? 'Asked' : 'Overheard'}$how: $request',
      tag: 'Requests',
    );
    handler(channel, request, heard);
  }

  /// Whether the request [bytes] on [channel], heard as [heard] says, goes
  /// on: its live copy didn't, within [sameFor] (another repeater's copy,
  /// or its datagram from the radio's queue).
  bool _first(Channel channel, Uint8List bytes, ChannelRequestHeard heard) {
    final now = heard.at;
    _live.removeWhere((_, at) => now.difference(at).abs() >= sameFor);
    final id = '${channel.index}:${bytes.join(',')}';
    if (_live.containsKey(id)) return false;
    if (heard.live) _live[id] = now;
    return true;
  }
}
