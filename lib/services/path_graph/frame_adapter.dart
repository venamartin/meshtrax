// path_lab frame adapter — ALL low-level packet parsing for the
// verification harness lives here, NOT in the path_graph module and NOT
// (yet) in the app. At Phase 3 this file's parsers migrate into the
// connector unchanged. Wire layouts verified against MeshCore firmware
// (Packet.h, AdvertDataHelpers.h, simple_repeater/MyMesh.cpp) and
// docs/technical/meshcore-protocol.md.

import 'dart:convert';
import 'dart:typed_data';

import 'package:path_graph/path_graph.dart';

import '../../connector/meshcore_protocol.dart' show cmdSendPathDiscoveryReq;
import '../../helpers/advert_signature.dart';
import '../../helpers/path_helper.dart';
import '../../utils/app_logger.dart';

// Packet header (Packet.h).
const int _phRouteMask = 0x03;
const int _maxPathBytes = 64; // MAX_PATH_SIZE
const int _phTypeShift = 2;
const int _phTypeMask = 0x0F;
const int _routeTransportFlood = 0x00;
const int _routeFlood = 0x01;
const int _routeTransportDirect = 0x03;

const int _payloadTypeTxtMsg = 0x02;
const int _payloadTypeAck = 0x03;
const int _payloadTypeAnonReq = 0x07;
const int _payloadTypePath = 0x08;
const int _payloadTypeAdvert = 0x04;
const int _payloadTypeTrace = 0x09;

/// Plain-word label per payload type (Packet.h PAYLOAD_TYPE_*).
String packetKind(int payloadType) => switch (payloadType) {
      0x00 => 'request',
      0x01 => 'response',
      0x02 => 'dm',
      0x03 => 'ack',
      _payloadTypeAdvert => 'advert',
      0x05 => 'channel',
      0x06 => 'channel data',
      0x07 => 'anon request',
      0x08 => 'path reply',
      _payloadTypeTrace => 'trace',
      0x0A => 'multipart',
      _ => 'type 0x${payloadType.toRadixString(16)}',
    };

/// One packet the radio logged and what the graph did with it, for the
/// debug screen: the user cannot tell "not recorded" from "recorded but
/// not shown" without this.
class PacketLogEntry {
  PacketLogEntry({
    required this.at,
    required this.kind,
    required this.path,
    required this.verdict,
    required this.rxSnr,
  });

  final DateTime at;
  final String kind;

  /// Hops at the packet's own hash width, `›`-joined; empty = direct.
  final String path;
  final String verdict;
  final double rxSnr;
}

// Advert app_data flags (AdvertDataHelpers.h).
const int _advTypeMask = 0x0F;
const int _advTypeChat = 1;
const int _advTypeRepeater = 2;
const int _advTypeRoom = 3;
const int _advLatLonMask = 0x10;
const int _advFeat1Mask = 0x20;
const int _advFeat2Mask = 0x40;
const int _advNameMask = 0x80;

// Companion push codes.
const int pushAdvert = 0x80;
const int pushNewAdvert = 0x8A;
const int pushLogRxData = 0x88;
const int pushTraceData = 0x89;
const int pushPathDiscoveryResponse = 0x8D;
const int pushControlData = 0x8E;
const int _ctlNodeDiscoverResp = 0x90;

/// `[52][0][pubkey x32]` — firmware forces a flood telemetry REQ to the
/// contact and reports both proven paths when the response returns.
Uint8List buildPathDiscoveryReq(Uint8List contactPubkey) =>
    Uint8List.fromList([cmdSendPathDiscoveryReq, 0, ...contactPubkey]);

String _hex(List<int> bytes) => bytes
    .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
    .join();

/// Stable id over payload bytes for variant dedup (FNV-1a).
String payloadFingerprint(Uint8List payload) {
  var h = 0x811c9dc5;
  for (final b in payload) {
    h = ((h ^ b) * 0x01000193) & 0xFFFFFFFF;
  }
  return h.toRadixString(16);
}

/// A flooded DM or room post addressed to me, logged raw and waiting for
/// the decoded message that names its sender.
class _FloodAck {
  _FloodAck(this.at, this.hash, this.snrByte, this.pathBytes, this.stride);
  final DateTime at;
  final int hash;
  final int snrByte;
  final Uint8List pathBytes;
  final int stride;
}

class _PendingDiscovery {
  _PendingDiscovery(this.pubkey, this.expiresAt);
  final String pubkey;
  DateTime expiresAt;

  /// The radio already answered the request with SENT or ERR; any later
  /// one belongs to another command.
  bool ackSeen = false;
}

class _HeldAdvert {
  _HeldAdvert(this.at, this.advert, this.packet);
  final DateTime at;
  final ParsedAdvert advert;
  final RawPacket packet;
}

class _Attempt {
  _Attempt(this.at, this.contactByte, this.index);
  final DateTime at;
  final int contactByte;
  final int index;
  final Set<String> credited = {};

  /// A newer attempt to the same contact started, or their ACK arrived:
  /// no further echo is credited to this one. What it already credited
  /// still counts for [PathLabAdapter.echoAlreadyProved].
  bool closed = false;
}

class _FloodMessage {
  _FloodMessage(this.at, this.payloadType, this.srcHash, this.snrByte,
      this.pathBytes, this.stride, this.payload);
  final DateTime at;
  final int payloadType;

  /// Identical in every copy of one flood (only the path grows), so it
  /// tells copies of one packet from a different packet.
  final Uint8List payload;
  // The sender's first key byte and the frame's signed SNR byte: with the
  // hop count and width, the keys the decoded message is matched on.
  final int srcHash;
  final int snrByte;
  final Uint8List pathBytes;
  final int stride;
}

class RawPacket {
  RawPacket(this.routeType, this.payloadType, this.stride, this.pathBytes,
      this.payload);
  final int routeType;
  final int payloadType;
  final int stride;
  final Uint8List pathBytes;
  final Uint8List payload;
}

/// [header][transport 4?][path_len][path...][payload] (Packet.h).
RawPacket? parseRawPacket(Uint8List raw) {
  if (raw.length < 2) return null;
  var i = 0;
  final header = raw[i++];
  // The firmware drops these before anything else sees them
  // (Dispatcher::tryParsePacket): a newer payload version, the reserved
  // path mode, and a path longer than it can hold.
  if (header >> 6 != 0) return null;
  final routeType = header & _phRouteMask;
  if (routeType == _routeTransportFlood || routeType == _routeTransportDirect) {
    i += 4;
  }
  if (i >= raw.length) return null;
  final pathLenRaw = raw[i++];
  if (pathLenRaw >> 6 == 3) return null;
  final stride = PathHelper.pathLenWidth(pathLenRaw);
  final pathByteLen = PathHelper.pathLenBytes(pathLenRaw);
  if (pathByteLen > _maxPathBytes || i + pathByteLen > raw.length) {
    return null;
  }
  final path = Uint8List.sublistView(raw, i, i + pathByteLen);
  i += pathByteLen;
  return RawPacket(routeType, (header >> _phTypeShift) & _phTypeMask, stride,
      path, Uint8List.sublistView(raw, i));
}

class ParsedAdvert {
  ParsedAdvert(this.pubkey, this.type, this.name, this.lat, this.lon);
  final Uint8List pubkey;

  /// Lowercase, like every other pubkey in the app and the graph.
  String get pubkeyHex => _hex(pubkey).toLowerCase();

  /// The node's on-air hash at [width] bytes (uppercase, as the graph
  /// keys repeaters).
  String nodeHash(int width) =>
      PathHelper.hopHex(PathHelper.pubKeyPrefix(pubkey, stride: width));
  final int type;
  final String? name;
  final double? lat;
  final double? lon;
}

/// pubkey(32) + timestamp(4) + signature(64) + app_data (flags, latlon?,
/// feats?, name). Signature NOT verified here, and the radio logs the raw
/// packet before it verifies anything: who sent an advert is trusted only
/// once the radio pushes PUSH_CODE_ADVERT / NEW_ADVERT for that key.
ParsedAdvert? parseAdvert(Uint8List payload) {
  if (payload.length < 32 + 4 + 64 + 1) return null;
  final pubkey = Uint8List.fromList(payload.sublist(0, 32));
  var i = 32 + 4 + 64;
  final flags = payload[i++];
  double? lat, lon;
  if (flags & _advLatLonMask != 0) {
    if (i + 8 > payload.length) return null;
    final bd = ByteData.sublistView(payload, i, i + 8);
    lat = bd.getInt32(0, Endian.little) / 1e6;
    lon = bd.getInt32(4, Endian.little) / 1e6;
    i += 8;
  }
  if (flags & _advFeat1Mask != 0) i += 2;
  if (flags & _advFeat2Mask != 0) i += 2;
  String? name;
  if (flags & _advNameMask != 0 && i < payload.length) {
    name = utf8.decode(payload.sublist(i), allowMalformed: true);
  }
  return ParsedAdvert(pubkey, flags & _advTypeMask, name, lat, lon);
}

/// Trace response (0x89):
/// [code][reserved][path_len][flag][tag x4][auth x4][path][snr per hop][snr final]
/// Each SNR byte is signed, quarter-dB: the level at which that hop
/// heard the *previous* transmission (snr[0] = hop 1 heard us). The
/// firmware appends one extra byte, the level at which THIS radio heard
/// the last hop (companion MyMesh.cpp onTraceRecv), so `snrs` is one
/// longer than `hops`.
///
/// The hash width is the trace's own (flags & 3 = log2 width, companion
/// MyMesh.cpp onTraceRecv), never the radio's: a 1-byte trace on a 2-byte
/// radio would otherwise glue two hops into one phantom hash. A trace
/// narrower than the graph's [bucketBytes] comes back with no hops.
({List<String> hops, List<double> snrs, int width})? parseTraceResponse(
    Uint8List frame, int bucketBytes) {
  const headerLen = 12;
  if (frame.length < headerLen) return null;
  final pathLen = frame[2];
  final width = 1 << (frame[3] & 0x03);
  final snrCount = (pathLen ~/ width) + 1;
  if (headerLen + pathLen + snrCount > frame.length) return null;
  final snrs = frame
      .sublist(headerLen + pathLen, headerLen + pathLen + snrCount)
      .map((b) => b.toSigned(8) / 4.0)
      .toList();
  if (width < bucketBytes) return (hops: <String>[], snrs: snrs, width: width);
  final pathBytes = frame.sublist(headerLen, headerLen + pathLen);
  final hops = [
    for (final hop in PathHelper.getHops(pathBytes, stride: width))
      if (hop.length == width) PathHelper.hopHex(hop.sublist(0, bucketBytes))
  ];
  return (hops: hops, snrs: snrs, width: width);
}

/// Path-discovery response (0x8D):
/// `[code][reserved][pubkey_prefix x6][out_len][out_path][in_len][in_path]`
/// where each `*_len` is the raw path_len byte (stride in bits 7:6,
/// hop count in bits 5:0). out_path = the route our flood took TO them
/// (forward-proven); in_path = the route the response came BACK
/// (reverse-proven; its path[0] is THEIR doorstep).
({String pubkeyPrefix, Uint8List outPath, int outStride, Uint8List inPath,
    int inStride})? parsePathDiscovery(Uint8List frame) {
  if (frame.length < 9) return null;
  var i = 2;
  final prefix = _hex(frame.sublist(i, i + 6));
  i += 6;

  (Uint8List, int)? readPath() {
    if (i >= frame.length) return null;
    final raw = frame[i++];
    final stride = PathHelper.pathLenWidth(raw);
    final bytes = PathHelper.pathLenBytes(raw);
    if (i + bytes > frame.length) return null;
    final path = Uint8List.sublistView(frame, i, i + bytes);
    i += bytes;
    return (path, stride);
  }

  final out = readPath();
  if (out == null) return null;
  final back = readPath();
  if (back == null) return null;
  return (
    pubkeyPrefix: prefix,
    outPath: out.$1,
    outStride: out.$2,
    inPath: back.$1,
    inStride: back.$2
  );
}

/// Feeds parsed frames into the module. The harness owns windowing of
/// discover responses (they arrive one push per responder).
class PathLabAdapter {
  PathLabAdapter(this.graph, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final PathGraph graph;
  final DateTime Function() _now;

  /// Whether a DM read off the air is one this radio sent, opened with its
  /// key; null when it cannot tell ([MeshCoreConnector.isOwnDm]).
  bool? Function(List<int> payload)? isOwnDm;

  /// Answers to my current (or last) Discover request, each already filed
  /// with the graph as it arrived; the bench and the screen read this.
  final List<DiscoverResponse> pendingDiscover = [];

  /// Tag of the repeater-discovery request this radio has out, if any;
  /// replies carrying any other tag answer someone else. A new request
  /// starts a fresh answer list.
  int? get expectedDiscoverTag => _expectedDiscoverTag;
  int? _expectedDiscoverTag;
  set expectedDiscoverTag(int? tag) {
    if (tag == _expectedDiscoverTag) return;
    _expectedDiscoverTag = tag;
    if (tag != null) pendingDiscover.clear();
  }

  /// Tag of the trace this app has out, if any. The radio pushes every
  /// finished trace it hears — other people's too — and only the tag
  /// says which one I sent.
  int? expectedTraceTag;

  /// The tags of the other tries of that trace, and of traces sent
  /// lately: an answer to any of them is mine too.
  Set<int> expectedTraceTags = const {};
  int framesSeen = 0;
  int tracesSkipped = 0;
  int messagesAttributed = 0;

  /// Newest first, bounded.
  final List<PacketLogEntry> packetLog = [];
  static const int _packetLogCap = 40;

  /// Oldest first. The radio logs the raw packet at once but hands the
  /// decoded message over one sync round-trip later (MSG_WAITING, then
  /// SYNC_NEXT_MESSAGE), with any number of other packets in between.
  final List<_FloodMessage> _floodMessages = [];
  static const int _floodMessageCap = 32;
  static const Duration _floodMessageWindow = Duration(seconds: 60);

  /// Flooded DMs and room posts the app opened itself and credited at once
  /// ([attributeOpenedCopy]), by payload fingerprint, and when.
  final Map<String, DateTime> _openedCopies = {};

  /// Per contact (lowercase pubkey hex): how many hops their last flooded
  /// DM or post took to reach me, and when. The decoded message's own
  /// path_len byte, so it is known even when no raw packet matched.
  final Map<String, ({int hops, DateTime at})> _lastFloodHops = {};

  /// Hops the contact's last flood took to reach me, if one arrived
  /// within [within]; their distance for sizing a flood's ACK wait.
  int? lastFloodHopsFor(String contactPubkeyHex,
      {Duration within = const Duration(hours: 1)}) {
    final last = _lastFloodHops[contactPubkeyHex.toLowerCase()];
    if (last == null || _now().difference(last.at) > within) {
      return null;
    }
    return last.hops;
  }

  /// PATH_UPDATED follows the logged reply within a second or two (the
  /// log is pushed before the radio decrypts, and the app fetches the
  /// contact before telling us). Ten seconds covers a slow link; a longer
  /// window would let a same-first-byte stranger's reply be filed as theirs.
  static const Duration _pathReplyWindow = Duration(seconds: 10);

  /// Sender byte → until when: copies of a PATH reply already attributed
  /// (or refused) are not kept for the next one.
  // Per sender byte: the PATH reply just credited — until when later
  // copies of it count as the same reply, whose contact, and its payload
  // fingerprint. A copy arriving after the radio told us about the first
  // one (0.6 s later in the simulator, two seconds in the field) is the
  // same reply heard the long way round: its links, nothing else.
  final Map<int, ({DateTime until, String contact, String fingerprint})>
      _consumedPathReplies = {};

  /// PATH packets addressed to me that came direct (a reciprocal path, a
  /// return-path retry). They carry no hops to credit, but the radio
  /// decodes them too: one beside a flooded reply means two packets.
  final List<({DateTime at, int srcHash, Uint8List payload})> _directPaths =
      [];

  /// Why the graph filed nothing for a matched packet, in plain words.
  String _notFiled(List<int> pathBytes, int stride) =>
      stride < graph.hashWidthBytes
          ? 'dropped — $stride-byte hashes, the graph needs '
              '${graph.hashWidthBytes}'
          : 'malformed — path is not a whole number of hops';

  /// Flooded ACKs, oldest first, keyed by their hash: an ACK carries no
  /// address, so only the hash the radio later confirms can say whose it is.
  final List<_FloodAck> _floodAcks = [];
  static const int _floodAckCap = 32;

  /// DM / post attempts the retry ladder has in flight, oldest first. A
  /// flooded copy of my own DM comes back with only two address bytes in
  /// clear; the attempt is the gate that makes them mine.
  final List<_Attempt> _attempts = [];
  static const int _attemptCap = 16;
  static const Duration _attemptWindow = Duration(seconds: 60);
  // How long after a send's first copy its other copies come.
  static const Duration _copiesWithin = Duration(seconds: 3);

  /// First hops credited from a login echo, hop → when: copies of one
  /// login that share a first hop are one proof, and the firmware route
  /// that follows must not prove the same hop a second time.
  final Map<String, DateTime> _loginEchoCredited = {};

  /// The retry ladder is about to flood [attemptIndex] to the contact
  /// whose first key byte is [contactByte]. Only floods come back as
  /// echoes; a direct send never opens a window.
  void noteAttempt(int contactByte, int attemptIndex) {
    final now = _now();
    _attempts.removeWhere((a) => now.difference(a.at) > _attemptWindow);
    _closeAttempts(contactByte);
    _attempts.add(_Attempt(now, contactByte, attemptIndex));
    if (_attempts.length > _attemptCap) _attempts.removeAt(0);
  }

  void _closeAttempts(int contactByte) {
    for (final a in _attempts) {
      if (a.contactByte == contactByte) a.closed = true;
    }
  }

  /// Did an echo already prove [hopHex] hears me for a send to
  /// [contactPubkeyHex] (or a login) within the attempt window? The
  /// firmware route or delivery that follows refreshes the proof instead
  /// of counting it again.
  bool echoAlreadyProved(String contactPubkeyHex, String hop) {
    final hopHex = hop.toUpperCase();
    final now = _now();
    final byte = int.parse(contactPubkeyHex.substring(0, 2), radix: 16);
    final login = _loginEchoCredited[hopHex];
    if (login != null && now.difference(login) <= _attemptWindow) return true;
    return _attempts.any((a) =>
        a.contactByte == byte &&
        a.credited.contains(hopHex) &&
        now.difference(a.at) <= _attemptWindow);
  }

  bool _isFlood(RawPacket p) =>
      p.routeType == _routeFlood || p.routeType == _routeTransportFlood;

  /// The first hop of [pathBytes] as the graph identifies it: the hop at
  /// the path's own [stride], cut to the graph's width. PathHelper owns the
  /// slicing; nothing here reads bytes by hand. Null for an empty path or
  /// one narrower than the graph (those are dropped, never guessed).
  String? _firstHopId(List<int> pathBytes, int stride) {
    if (stride < graph.hashWidthBytes) return null;
    final hop = PathHelper.firstHopHex(pathBytes, stride: stride);
    return hop?.substring(0, graph.hashWidthBytes * 2);
  }

  /// A flood under my own key is an echo of my own packet: its first hop
  /// heard me. A DM/post shows only two address bytes in clear, so it is
  /// mine only while an attempt to that contact is in flight (and each
  /// first hop counts once per attempt). A login (anon request) carries my
  /// whole public key in clear, so it is mine on sight.
  void _observeOwnEcho(RawPacket packet) {
    final self = graph.selfPubkey;
    if (self == null || !_isFlood(packet)) return;
    final firstHop = _firstHopId(packet.pathBytes, packet.stride);
    if (firstHop == null) return;
    final myByte = int.parse(self.substring(0, 2), radix: 16);
    final now = _now();

    if (packet.payloadType == _payloadTypeAnonReq) {
      if (packet.payload.length < 33) return;
      final key = _hex(packet.payload.sublist(1, 33)).toLowerCase();
      if (key != self.toLowerCase()) return;
      final last = _loginEchoCredited[firstHop];
      if (last != null && now.difference(last) <= _attemptWindow) return;
      _loginEchoCredited[firstHop] = now;
      graph.observeOwnEcho(packet.pathBytes, packet.stride);
      appLogger.info('own login echo via $firstHop — it heard me',
          tag: 'PathGraph');
      return;
    }

    if (packet.payloadType != _payloadTypeTxtMsg) return;
    if (packet.payload.length < 2 || packet.payload[1] != myByte) return;
    // [X][X]: a contact sharing my first byte sends me the same two bytes
    // as I send them. It cannot be told apart, so it proves nothing.
    if (packet.payload[0] == myByte) return;
    // Opened, where this radio can: a stranger sharing my first byte, to a
    // contact or room of mine, reads the same (rule audit, 2026-12-12).
    if (isOwnDm?.call(packet.payload) == false) return;
    _creditDmEcho(packet.payload[0], packet.pathBytes, packet.stride, firstHop);
  }

  /// The echo of a flooded DM of mine to the contact whose key starts with
  /// [contactByte]: its first hop heard me, once per attempt in flight.
  void _creditDmEcho(
      int contactByte, Uint8List pathBytes, int stride, String firstHop) {
    final now = _now();
    _attempts.removeWhere((a) => now.difference(a.at) > _attemptWindow);
    final attempt = _attempts
        .where((a) => a.contactByte == contactByte && !a.closed)
        .lastOrNull;
    if (attempt == null || attempt.credited.contains(firstHop)) return;
    attempt.credited.add(firstHop);
    graph.observeOwnEcho(pathBytes, stride);
    appLogger.info(
        'own DM echo via $firstHop (attempt ${attempt.index}) — it heard me',
        tag: 'PathGraph');
  }

  /// The echo of a flooded MeshTrax DM of mine, which the connector opened
  /// and knows for mine: what [_observeOwnEcho] learns from the echo of a
  /// firmware DM, which it can read off the packet (audit, 2026-11-28: a
  /// MeshTrax flood proved no doorstep).
  void observeOwnMeshTraxEcho(
      int contactByte, Uint8List pathBytes, int stride) {
    if (graph.selfPubkey == null) return;
    final firstHop = _firstHopId(pathBytes, stride);
    if (firstHop == null) return;
    _creditDmEcho(contactByte, pathBytes, stride, firstHop);
  }

  /// The echo of a flooded ACK of mine, of any kind (a MeshTrax ACK, the
  /// radio's own ACK or path reply, a second ACK), [ack] telling one from
  /// another: its first hop heard me and is proved, once per ACK and
  /// repeater; it is not heard, only the last hop is (dm-rules.md,
  /// "Heard"). The connector knows it for mine, so no DM of mine need be in
  /// flight ([_creditDmEcho]).
  void observeOwnAckEcho(String ack, Uint8List pathBytes, int stride) {
    if (graph.selfPubkey == null) return;
    final firstHop = _firstHopId(pathBytes, stride);
    if (firstHop == null) return;
    final now = _now();
    _ackEchoCredited.removeWhere((_, at) => now.difference(at) > _attemptWindow);
    if (_ackEchoCredited.containsKey('$ack $firstHop')) return;
    _ackEchoCredited['$ack $firstHop'] = now;
    graph.observeOwnEcho(pathBytes, stride);
    appLogger.info('own ACK echo via $firstHop — it heard me',
        tag: 'PathGraph');
  }

  final Map<String, DateTime> _ackEchoCredited = {};

  void _log(String kind, String path, String verdict, double rxSnr) {
    packetLog.insert(
        0,
        PacketLogEntry(
            at: _now(),
            kind: kind,
            path: path,
            verdict: verdict,
            rxSnr: rxSnr));
    if (packetLog.length > _packetLogCap) packetLog.removeLast();
  }

  String _fmtHops(Uint8List bytes, int stride) =>
      PathHelper.getHops(bytes, stride: stride).map(PathHelper.hopHex).join(' › ');

  /// Last trace result, for the harness to display.
  ({List<String> hops, List<double> snrs})? lastTrace;
  void Function()? onTrace;

  /// Path-discovery status per contact (lowercase pubkey), for the
  /// Pathfinder screen to show under that contact.
  final Map<String, String> discoveryStatus = {};
  void Function()? onPathDiscovery;

  /// A repeater's key heard on the air (a verified advert, or a Discover
  /// answer to anyone), just before the graph takes it in, and whether the
  /// graph already knew that repeater: the service's "a different mesh?"
  /// check.
  void Function(String pubkey, bool known)? onRepeaterKeyHeard;

  /// The contact we probed: the 0x8D push carries only a 6-byte prefix,
  /// and ingress attribution needs the whole key.
  _PendingDiscovery? _pendingDiscovery;

  /// Until the radio acknowledges the request; then its own estimate.
  static const Duration _discoveryAckWait = Duration(seconds: 10);

  String? get pendingDiscoveryPubkey => _liveDiscovery()?.pubkey;

  _PendingDiscovery? _liveDiscovery() {
    final p = _pendingDiscovery;
    if (p != null && _now().isAfter(p.expiresAt)) {
      _pendingDiscovery = null;
      if (discoveryStatus[p.pubkey]?.startsWith('asking') == true ||
          discoveryStatus[p.pubkey]?.startsWith('accepted') == true) {
        discoveryStatus[p.pubkey] = 'no answer — try again later';
      }
      return null;
    }
    return p;
  }

  /// Call right after the CMD 52 frame for [pubkey] is written.
  void beginDiscovery(String pubkey, String status) {
    final pk = pubkey.toLowerCase();
    _pendingDiscovery =
        _PendingDiscovery(pk, _now().add(_discoveryAckWait));
    discoveryStatus[pk] = status;
  }

  /// The request never went out, or the link dropped.
  void cancelDiscovery([String? status]) {
    final p = _pendingDiscovery;
    _pendingDiscovery = null;
    if (p != null && status != null) discoveryStatus[p.pubkey] = status;
  }

  /// The radio's answer to the discovery request itself
  /// ([MeshCoreConnector.sentFor]): RESP_CODE_SENT (accepted, with the
  /// estimated timeout) or an error, most usefully ERR_CODE_NOT_FOUND,
  /// which means the radio has no such contact in its own list (auto-add
  /// off). Null: no answer came.
  void discoveryAnswered(Uint8List? frame) {
    final pending = _liveDiscovery();
    if (frame == null || frame.isEmpty) return;
    if (pending != null && !pending.ackSeen) {
      if (frame[0] == 6 && frame.length >= 10) {
        pending.ackSeen = true;
        final estTimeout =
            ByteData.sublistView(frame, 6, 10).getUint32(0, Endian.little);
        pending.expiresAt = _now()
            .add(Duration(milliseconds: estTimeout) + const Duration(seconds: 5));
        discoveryStatus[pending.pubkey] =
            'accepted — waiting up to ${(estTimeout / 1000).round()}s for '
            'the contact to answer';
        onPathDiscovery?.call();
      } else if (frame[0] == 1) {
        final err = frame.length > 1 ? frame[1] : 0;
        discoveryStatus[pending.pubkey] = switch (err) {
          2 => 'REJECTED: contact not in the radio\'s list — add the '
              'contact on the radio first (auto-add is off)',
          3 => 'REJECTED: radio request table full — retry shortly',
          _ => 'REJECTED by radio (err $err)',
        };
        _pendingDiscovery = null;
        onPathDiscovery?.call();
      }
    }
  }

  void handleFrame(Uint8List frame) {
    if (frame.isEmpty) return;
    switch (frame[0]) {
      case pushAdvert:
      case pushNewAdvert:
        _onAdvertVerified(frame);
      case pushLogRxData:
        _handleRawRx(frame);
      case pushTraceData:
        _handleTraceData(frame);
      case pushPathDiscoveryResponse:
        _handlePathDiscovery(frame);
      case pushControlData:
        _handleControlData(frame);
    }
  }

  /// The radio answers only its own pending request (matched by tag), so
  /// both paths are this app's exchange:
  ///  * out_path is the route my flood took to them, and they answered:
  ///    its first hop heard me and its last hop reached them. One
  ///    exchange is not a tally of the corridor's links.
  ///  * in_path came back as a flood the raw feed already filed (links
  ///    and the hop I heard last); here only their doorstep is credited.
  /// The contact is the one asked only when the reply's key prefix is
  /// theirs.
  void _handlePathDiscovery(Uint8List frame) {
    final parsed = parsePathDiscovery(frame);
    if (parsed == null) return;
    final pending = _liveDiscovery();
    final contact = pending != null &&
            pending.pubkey.startsWith(parsed.pubkeyPrefix.toLowerCase())
        ? pending.pubkey
        : null;

    if (parsed.outPath.isNotEmpty) {
      graph.reportSendResult(parsed.outPath, true,
          contactPubkey: contact, stride: parsed.outStride, tally: false);
    }
    if (contact != null) {
      graph.observeContactSender(contact, parsed.inPath, parsed.inStride,
          confirmed: true);
    }

    String fmt(Uint8List p, int stride) =>
        p.isEmpty ? '(direct)' : PathHelper.formatPathHex(p, stride: stride);

    final summary = 'to ${parsed.pubkeyPrefix}: '
        'out ${fmt(parsed.outPath, parsed.outStride)} · '
        'back ${fmt(parsed.inPath, parsed.inStride)}';
    if (contact != null) {
      discoveryStatus[contact] = summary;
      _pendingDiscovery = null;
    }
    // Every event that can prove a doorstep leaves a trail: the first
    // hop of out_path is credited as hearing me.
    _log('discover path', fmt(parsed.outPath, parsed.outStride),
        'their reply: out = the route my flood took to them · back = the route their reply took', 0);
    appLogger.info(
        'path discovery $summary${contact == null ? ' (not the contact asked)' : ''}',
        tag: 'PathGraph');
    onPathDiscovery?.call();
  }

  /// Trace results are top-grade evidence: per-hop SNR in the traversal
  /// direction (round-trip paths fill both directions naturally).
  void _handleTraceData(Uint8List frame) {
    final parsed = parseTraceResponse(frame, graph.hashWidthBytes);
    if (parsed == null) return;
    if (parsed.width < graph.hashWidthBytes) {
      _log('trace', '(${parsed.width}-byte hashes)',
          'dropped — ${parsed.width}-byte hashes are too narrow to tell repeaters apart',
          parsed.snrs.isEmpty ? 0 : parsed.snrs.last);
      return;
    }
    if (parsed.hops.isEmpty) return;
    final levels = parsed.snrs.map((s) => s.toStringAsFixed(1)).join(' ');
    final tag = ByteData.sublistView(frame, 4, 8).getUint32(0, Endian.little);
    if (tag != expectedTraceTag && !expectedTraceTags.contains(tag)) {
      // Someone else's trace ended on a repeater I can hear: its last hop
      // reached me, at a measured level. Its first hop heard THEM, not me.
      final rx = parsed.snrs.isEmpty ? null : parsed.snrs.last;
      graph.observeRepeaterHeard(parsed.hops.last, rxSnr: rx);
      _log('trace', parsed.hops.join(','),
          'a trace that is not mine — counts as I hear its last hop only',
          rx ?? 0);
      return;
    }
    lastTrace = (hops: parsed.hops, snrs: parsed.snrs);
    _log('trace', parsed.hops.join(','),
        'first hop ${parsed.hops.first} heard me at ${levels.split(' ').first} dB · levels $levels',
        parsed.snrs.isEmpty ? 0 : parsed.snrs.last);
    appLogger.info(
        'trace ${parsed.hops.join(',')} levels $levels', tag: 'PathGraph');
    graph.observeTrace(parsed.hops, parsed.snrs);
    onTrace?.call();
  }

  /// [0x88][snr][rssi][raw packet] — 3-byte header per connector.
  void _handleRawRx(Uint8List frame) {
    if (frame.length < 4) return;
    framesSeen++;
    final rxSnr = frame[1].toSigned(8) / 4.0;
    final packet = parseRawPacket(Uint8List.sublistView(frame, 3));
    if (packet == null) {
      _log('unparsed', '', 'malformed — could not read the packet header',
          rxSnr);
      return;
    }
    final kind = packetKind(packet.payloadType);

    if (packet.payloadType == _payloadTypeTrace) {
      tracesSkipped++; // TRACE path bytes are SNRs, never hashes
      _log(
          kind,
          '(${packet.pathBytes.length} SNR bytes)',
          'skipped — a trace packet carries signal levels, not hashes; '
              'the trace result is learned from the radio\'s report instead',
          rxSnr);
      return;
    }

    // A direct packet's path is the hops still AHEAD of it; every
    // forwarder strips its own hash (Mesh.cpp removeSelfFromPath). Nothing
    // in one copy says who transmitted it or which links were travelled,
    // and the plan it carries is the originator's stored route — a guess
    // some app may have written. Only a later copy of it says more.
    if (!_isFlood(packet)) {
      // Except a zero-hop advert: the firmware sends it direct with an
      // empty path (Mesh.cpp sendZeroHop), and an advert is never routed,
      // so it came straight from its sender: they were heard with no
      // repeater between us (path-graph-design.md: "hearing them at zero
      // hops is a fresh DIRECT"). Held like a flood advert until the radio
      // verifies it (bench 2026-12-01: a neighbour known by its zero-hop
      // adverts got a flood, never a direct send).
      if (packet.payloadType == _payloadTypeAdvert &&
          packet.pathBytes.isEmpty) {
        final advert = parseAdvert(packet.payload);
        if (advert != null && advert.pubkeyHex != graph.selfPubkey) {
          _holdAdvert(advert, packet);
        }
      }
      _rememberDirectPath(packet);
      _log(
          kind,
          _fmtHops(packet.pathBytes, packet.stride),
          _observeCopyChain(packet, rxSnr) ??
              'direct — carries the hops ahead, not the ones travelled; '
                  'nothing to learn',
          rxSnr);
      return;
    }

    final edgesBefore = graph.edgeCount;
    final narrowBefore = graph.counters.droppedNarrow;
    final heldBefore = graph.counters.linksHeld;
    _observe(packet, rxSnr);
    _observeOwnEcho(packet);
    _rememberFloodMessage(packet, frame[1].toSigned(8));
    _log(kind, _fmtHops(packet.pathBytes, packet.stride),
        _verdict(packet, edgesBefore, narrowBefore, heldBefore), rxSnr);
  }

  /// Keeps a flooded DM or room post addressed to me (the payload's first
  /// byte is my first key byte) until its decoded message arrives. Own
  /// echoes and other people's messages fail that test and are not kept.
  void _rememberFloodMessage(RawPacket packet, int snrByte) {
    final self = graph.selfPubkey;
    if (self == null || !_isFlood(packet)) return;
    if (packet.payloadType == _payloadTypeAck) {
      if (packet.payload.length < 4) return;
      final now = _now();
      _floodAcks.removeWhere((a) => now.difference(a.at) > _floodMessageWindow);
      _floodAcks.add(_FloodAck(
          now,
          ByteData.sublistView(packet.payload, 0, 4).getUint32(0, Endian.little),
          snrByte,
          packet.pathBytes,
          packet.stride));
      if (_floodAcks.length > _floodAckCap) _floodAcks.removeAt(0);
      return;
    }
    if (packet.payloadType != _payloadTypeTxtMsg &&
        packet.payloadType != _payloadTypePath) {
      return;
    }
    final myByte = int.parse(self.substring(0, 2), radix: 16);
    if (packet.payload.length < 2 || packet.payload[0] != myByte) return;
    // From a contact sharing my first byte it looks exactly like my own
    // echo to them: it says nothing about whose doorstep it crossed.
    if (packet.payload[1] == myByte) return;
    final now = _now();
    if (packet.payloadType == _payloadTypePath) {
      final consumed = _consumedPathReplies[packet.payload[1]];
      if (consumed != null && now.isBefore(consumed.until)) {
        if (payloadFingerprint(packet.payload) == consumed.fingerprint) {
          graph.observeInboundCopy(
              consumed.contact, packet.pathBytes, packet.stride);
          _log('path reply', _fmtHops(packet.pathBytes, packet.stride),
              'late copy of the reply already credited', snrByte / 4.0);
        }
        return;
      }
    }
    _floodMessages.removeWhere(
        (m) => now.difference(m.at) > _floodMessageWindow);
    _floodMessages.add(_FloodMessage(now, packet.payloadType,
        packet.payload[1], snrByte, packet.pathBytes, packet.stride,
        Uint8List.fromList(packet.payload)));
    if (_floodMessages.length > _floodMessageCap) _floodMessages.removeAt(0);
  }

  void _rememberDirectPath(RawPacket packet) {
    final self = graph.selfPubkey;
    if (self == null ||
        packet.payloadType != _payloadTypePath ||
        packet.payload.length < 2 ||
        packet.payload[0] != int.parse(self.substring(0, 2), radix: 16)) {
      return;
    }
    final now = _now();
    _directPaths.removeWhere((p) => now.difference(p.at) > _pathReplyWindow);
    _directPaths.add((
      at: now,
      srcHash: packet.payload[1],
      payload: Uint8List.fromList(packet.payload),
    ));
  }

  /// Routed copies heard lately, oldest first, for [_observeCopyChain].
  final List<_RoutedCopy> _routedCopies = [];
  static const int _routedCopyCap = 32;
  static const Duration _routedCopyKeep = Duration(seconds: 30);

  /// How long one hop may take to pass a routed packet on. A repeater waits
  /// up to 5 × airtime × direct_tx_delay_factor (0.3 by default, at most 2;
  /// simple_repeater MyMesh.cpp) before sending it. A copy later than this
  /// per hop is taken for a resend of the same bytes, which may be on
  /// another route and so name the wrong transmitter (no nonce: the same
  /// text, timestamp and attempt encrypt the same).
  static const Duration copyChainHopWindow = Duration(seconds: 8);

  /// Routed types whose bytes belong to one send on one route. ACKs are
  /// left out: one ACK hash can go out on two routes at once (an app's
  /// second ACK), and a repeater rebuilds the ACKs it passes on.
  static const Set<int> _chainTypes = {
    0x00, // request
    0x01, // response
    _payloadTypeTxtMsg,
    _payloadTypeAnonReq,
    _payloadTypePath,
  };

  /// Two copies of one routed packet are a chain. The repeater named first
  /// in a routed path takes itself off the front and sends the packet on
  /// (Mesh.cpp onRecvPacket, removeSelfFromPath), so the hops a later copy
  /// lacks were travelled, in order, and the last of them transmitted it:
  /// A277›AD77›BEEF then AD77›BEEF says A277 sent the second and I hear
  /// A277; BEEF next says AD77 passed it from A277. Filed like a flood copy
  /// over those hops, once per copy. The first copy's transmitter stays
  /// unknown, and nothing here says who hears me.
  String? _observeCopyChain(RawPacket packet, double rxSnr) {
    if (!_chainTypes.contains(packet.payloadType)) return null;
    final now = _now();
    _routedCopies.removeWhere((c) => now.difference(c.at) > _routedCopyKeep);
    final same = _routedCopies
        .where((c) =>
            c.routeType == packet.routeType &&
            c.stride == packet.stride &&
            _sameBytes(c.payload, packet.payload))
        .toList();
    _routedCopies.add(_RoutedCopy(now, packet.routeType, packet.stride,
        Uint8List.fromList(packet.pathBytes),
        Uint8List.fromList(packet.payload)));
    if (_routedCopies.length > _routedCopyCap) _routedCopies.removeAt(0);

    final path = packet.pathBytes;
    final stride = packet.stride;
    Uint8List? before(List<int> longer, List<int> tail) =>
        PathHelper.hopsBefore(longer, tail, stride: stride);
    // The same bytes on two routes that are not one plan shrinking, now or
    // between copies heard before: a resend on another route, so no copy
    // of it can be placed.
    final paths = [for (final c in same) c.pathBytes, path];
    for (var i = 0; i < paths.length; i++) {
      for (var j = i + 1; j < paths.length; j++) {
        if (before(paths[i], paths[j]) == null &&
            before(paths[j], paths[i]) == null) {
          return 'direct — the same packet on two routes; nothing to learn';
        }
      }
    }
    // Hops passed on since each earlier copy, for those recent enough that
    // this copy is the same send.
    final travelled = [
      for (final c in same)
        if (before(c.pathBytes, path) case final hops?
            when hops.isNotEmpty &&
                now.difference(c.at) <=
                    copyChainHopWindow *
                        PathHelper.getHopCount(hops, stride: stride))
          hops,
    ];
    // The longest chain names the most links; all end in the same hop.
    final hops = travelled.fold<Uint8List?>(
        null, (best, h) => best == null || h.length > best.length ? h : best);
    // None, or this very copy again (filed the first time).
    if (hops == null || same.any((c) => _sameBytes(c.pathBytes, path))) {
      return null;
    }
    graph.observePath(hops, stride, const ObservationOrigin.anonymous(),
        rxSnr: rxSnr, messageId: payloadFingerprint(packet.payload));
    if (stride < graph.hashWidthBytes) {
      return 'direct — later copy of one heard before; '
          '${_notFiled(hops, stride)}';
    }
    final sender = PathHelper.lastHopHex(hops, stride: stride);
    return 'direct — later copy of one heard before: '
        '${_fmtHops(hops, stride)} passed it on, so I hear $sender';
  }

  /// The radio confirmed delivery to [contactPubkeyHex] with [ackHash]
  /// (uint32, as the push carries it). If the ACK came back as a flood it
  /// was logged under that hash a moment earlier, and its first hop is a
  /// repeater that heard THEM. The hash is a per-message digest, so the
  /// match is exact. A direct ACK, or one carried inside a PATH reply,
  /// leaves no flood to find.
  void attributeAck(String contactPubkeyHex, int ackHash) {
    final who = contactPubkeyHex.substring(0, 12).toUpperCase();
    final now = _now();
    // Delivered: later floods matching these bytes are not this send.
    _closeAttempts(int.parse(contactPubkeyHex.substring(0, 2), radix: 16));
    _floodAcks.removeWhere((a) => now.difference(a.at) > _floodMessageWindow);
    final matches = _floodAcks.where((a) => a.hash == ackHash).toList();
    if (matches.isEmpty) {
      _log('ack', '',
          'from $who — came back direct or inside a path reply; no flood to '
          'learn from', 0);
      return;
    }
    final first = matches.first;
    _floodAcks.removeWhere(matches.contains);
    if (!graph.observeContactSender(
        contactPubkeyHex, first.pathBytes, first.stride,
        confirmed: true)) {
      _log('ack', _fmtHops(first.pathBytes, first.stride),
          'from $who — ${_notFiled(first.pathBytes, first.stride)}',
          first.snrByte / 4.0);
      return;
    }
    messagesAttributed++;
    for (final m in matches.skip(1)) {
      graph.observeInboundCopy(contactPubkeyHex, m.pathBytes, m.stride);
    }
    final others = matches.skip(1).map((m) => _fmtHops(m.pathBytes, m.stride));
    _log(
        'ack',
        _fmtHops(first.pathBytes, first.stride),
        'from $who — ${first.pathBytes.isEmpty ? "heard directly" : "its first hop heard them"}'
        '${others.isEmpty ? "" : " · also heard via ${others.join(" | ")}"}',
        first.snrByte / 4.0);
    appLogger.info(
        'flooded ack from $who via ${_fmtHops(first.pathBytes, first.stride)} '
        '— first hop credited as hearing them',
        tag: 'PathGraph');
  }

  /// The radio stored a route it was handed in a PATH reply from
  /// [contactPubkeyHex] (PATH_UPDATED). That reply was a flood from them,
  /// logged seconds earlier under their first key byte: its first hop is
  /// a repeater that heard THEM — the fact "routes back" needs, which the
  /// encrypted payload never gives the app by itself. Every logged copy is
  /// genuinely theirs; the earliest is the one the radio acted on and the
  /// one credited (field: a room's reply arrived BEEF then 1000,
  /// AD77, A277 two seconds apart).
  void attributePathReply(String contactPubkeyHex) {
    final srcHash = int.parse(contactPubkeyHex.substring(0, 2), radix: 16);
    final who = contactPubkeyHex.substring(0, 12).toUpperCase();
    final now = _now();
    final matches = _floodMessages
        .where((m) =>
            m.payloadType == _payloadTypePath &&
            m.srcHash == srcHash &&
            now.difference(m.at) <= _pathReplyWindow)
        .toList();
    final direct = _directPaths
        .where((p) =>
            p.srcHash == srcHash && now.difference(p.at) <= _pathReplyWindow)
        .toList();
    _directPaths.removeWhere(direct.contains);
    if (matches.isEmpty) {
      _log('path reply', '',
          'from $who — no logged flood to match (decoded while the app '
          'was away, or sent direct)', 0);
      return;
    }
    final first = matches.first;
    // Later copies of this reply are the same reply: never a second one.
    _floodMessages.removeWhere(matches.contains);
    _consumedPathReplies[srcHash] = (
      until: now.add(_pathReplyWindow),
      contact: contactPubkeyHex,
      fingerprint: payloadFingerprint(first.payload),
    );
    // A logged reply shows only the sender's first key byte, but the
    // radio logs every packet before it decodes one (Dispatcher.cpp
    // checkRecv), so the reply it just decoded is among those logged,
    // flooded or direct. Copies of one reply share their payload (each
    // first hop heard them; the earliest is credited). Two different
    // packets carrying that byte: only one is theirs, so nobody is
    // credited. Other contacts merely sharing the byte change nothing
    // unless they sent one too; on a full contact list nearly every byte
    // is shared (field: 9 of 2,037 known contacts shared one sender's
    // byte, and every reply from them was refused).
    final packets = {
      for (final m in matches) payloadFingerprint(m.payload),
      for (final p in direct) payloadFingerprint(p.payload),
    };
    if (packets.length > 1) {
      _log(
          'path reply',
          _fmtHops(first.pathBytes, first.stride),
          'from $who — ${packets.length} different replies carry that byte, '
          'credited nobody',
          first.snrByte / 4.0);
      return;
    }
    if (!graph.observeContactSender(
        contactPubkeyHex, first.pathBytes, first.stride,
        confirmed: true)) {
      _log('path reply', _fmtHops(first.pathBytes, first.stride),
          'from $who — ${_notFiled(first.pathBytes, first.stride)}',
          first.snrByte / 4.0);
      return;
    }
    messagesAttributed++;
    for (final m in matches.skip(1)) {
      graph.observeInboundCopy(contactPubkeyHex, m.pathBytes, m.stride);
    }
    final others = matches.skip(1).map((m) => _fmtHops(m.pathBytes, m.stride));
    _log(
        'path reply',
        _fmtHops(first.pathBytes, first.stride),
        'from $who — its first hop heard them'
        '${others.isEmpty ? "" : " · also heard via ${others.join(" | ")}"}',
        first.snrByte / 4.0);
    appLogger.info(
        'path reply from $who via ${_fmtHops(first.pathBytes, first.stride)} '
        '— first hop credited as hearing them',
        tag: 'PathGraph');
  }

  /// The app opened a flooded DM or room post from [contactPubkeyHex] (full
  /// key) itself, from the copy the radio logged on [pathBytes] with the
  /// signed SNR byte [snrByte]: the MAC proved the sender, and the path is
  /// that very copy's, so its first repeater heard them. Credited at once,
  /// a sync round-trip before the radio's decoded message, which then finds
  /// it done ([attributeContactMessage]). A later copy of the same send has
  /// the same bytes, so it is surely theirs: its first repeater shows too,
  /// once a packet (owner, 2026-12-16).
  ///
  /// [routed]: a routed packet of theirs the app opened (a MeshTrax DM or
  /// ACK), addressed to its first repeater alone
  /// ([PathGraph.observeContactSender]). Its route is the one their phone
  /// picked, not the way back their radio stores: it says only how far
  /// away they are (dm-rules.md, "Their way back"). [wholeWay] false: a
  /// long route carried as its ends only, whose middle the packet does not
  /// name, which says not even that.
  void attributeOpenedCopy(String contactPubkeyHex, Uint8List pathBytes,
      int stride, int snrByte, Uint8List payload,
      {bool routed = false, bool wholeWay = true}) {
    // From a contact sharing my first key byte it reads exactly like my own
    // DM to them heard back, whose first repeater heard me, not them: the
    // same rule as [_rememberFloodMessage].
    final self = graph.selfPubkey;
    if (self == null ||
        contactPubkeyHex.substring(0, 2).toLowerCase() ==
            self.substring(0, 2).toLowerCase()) {
      return;
    }
    final now = _now();
    _openedCopies
        .removeWhere((_, at) => now.difference(at) > _floodMessageWindow);
    final fingerprint = payloadFingerprint(payload);
    final first = _openedCopies[fingerprint];
    // Every copy within seconds of the first: the one heard best is the way
    // back ([PathGraph.findPath]). One later still came the long way round,
    // and takes no one's place (second review, 2026-12-12).
    if (wholeWay &&
        (first == null || now.difference(first) <= _copiesWithin)) {
      graph.observeTheirWay(contactPubkeyHex, pathBytes, stride,
          snr: snrByte.toSigned(8) / 4.0, routed: routed);
    }
    if (first != null) {
      graph.observeInboundCopy(contactPubkeyHex, pathBytes, stride,
          message: true);
      return;
    }
    _openedCopies[fingerprint] = now;
    // How far their flood came, by its first copy: the radio's decoded
    // message says it again for a firmware DM ([attributeContactMessage]),
    // and nothing else does for a MeshTrax one.
    if (!routed && pathBytes.isNotEmpty && pathBytes.length % stride == 0) {
      _lastFloodHops[contactPubkeyHex.toLowerCase()] =
          (hops: pathBytes.length ~/ stride, at: now);
    }
    final who = contactPubkeyHex.substring(0, 12).toUpperCase();
    if (!graph.observeContactSender(contactPubkeyHex, pathBytes, stride,
        confirmed: true, addressed: routed)) {
      _log('dm', _fmtHops(pathBytes, stride),
          'from $who — ${_notFiled(pathBytes, stride)}', snrByte / 4.0);
      return;
    }
    messagesAttributed++;
    _log(
        'dm',
        _fmtHops(pathBytes, stride),
        pathBytes.isEmpty
            ? 'attributed — $who reached me with no repeater between us'
            : 'attributed — $who heard by '
                '${PathHelper.firstHopHex(pathBytes, stride: stride)}',
        snrByte / 4.0);
  }

  /// The radio decoded a DM or room post from [contactPubkeyHex] (full
  /// key) that arrived with the raw path_len byte [pathLenRaw] and the
  /// signed SNR byte [snrByte] (null on the pre-V3 frame). Finds the
  /// logged packet it came from — same sender byte, hop count, width and
  /// signal — and credits the sender's doorstep. Every logged copy with its
  /// bytes is surely theirs too: each copy's first repeater shows once
  /// (owner, 2026-12-16). Packets with other bytes that match as well leave
  /// it unknown which one the radio opened, and credit nobody. A direct
  /// message (0xFF) carries no path: the hops were stripped on the way.
  void attributeContactMessage(
      String contactPubkeyHex, int pathLenRaw, int? snrByte) {
    final hops = PathHelper.pathLenHops(pathLenRaw);
    if (hops < 0) return;
    if (hops > 0) {
      _lastFloodHops[contactPubkeyHex.toLowerCase()] =
          (hops: hops, at: _now());
    }
    final width = PathHelper.pathLenWidth(pathLenRaw);
    final srcHash = int.parse(contactPubkeyHex.substring(0, 2), radix: 16);
    final who = contactPubkeyHex.substring(0, 12).toUpperCase();
    final now = _now();
    _floodMessages.removeWhere(
        (m) => now.difference(m.at) > _floodMessageWindow);
    final matches = _floodMessages
        .where((m) =>
            m.payloadType == _payloadTypeTxtMsg &&
            m.srcHash == srcHash &&
            m.stride == width &&
            m.pathBytes.length ~/ width == hops &&
            (snrByte == null || m.snrByte == snrByte))
        .toList();
    // The app opened this message's copy itself: its doorstep is credited.
    final opened = matches
        .where((m) => _openedCopies.containsKey(payloadFingerprint(m.payload)))
        .toList();
    if (opened.isNotEmpty) {
      _floodMessages.removeWhere(opened.contains);
      return;
    }
    if (matches.isEmpty) {
      _log('dm', '',
          'from $who — no logged packet to match (decoded while the app '
          'was away, or longer than the radio logs)', 0);
      return;
    }
    String doorstep(_FloodMessage m) =>
        PathHelper.firstHopHex(m.pathBytes, stride: m.stride) ?? '';
    final first = matches.first;
    if (matches.any((m) => !_sameBytes(m.payload, first.payload))) {
      _log('dm', _fmtHops(first.pathBytes, first.stride),
          'from $who — ${matches.length} logged packets with other bytes '
          'could be this message, credited nobody',
          first.snrByte / 4.0);
      return;
    }
    final copies = [
      for (final m in _floodMessages)
        if (m.srcHash == srcHash && _sameBytes(m.payload, first.payload)) m,
    ];
    _floodMessages.removeWhere(copies.contains);
    for (final m in matches) {
      graph.observeTheirWay(contactPubkeyHex, m.pathBytes, m.stride,
          snr: m.snrByte.toSigned(8) / 4.0);
    }
    if (!graph.observeContactSender(
        contactPubkeyHex, first.pathBytes, first.stride,
        confirmed: true)) {
      _log('dm', _fmtHops(first.pathBytes, first.stride),
          'from $who — ${_notFiled(first.pathBytes, first.stride)}',
          first.snrByte / 4.0);
      return;
    }
    messagesAttributed++;
    for (final m in copies) {
      if (m == first) continue;
      graph.observeInboundCopy(contactPubkeyHex, m.pathBytes, m.stride,
          message: true);
    }
    _log(
        'dm',
        _fmtHops(first.pathBytes, first.stride),
        first.pathBytes.isEmpty
            ? 'attributed — $who reached me with no repeater between us'
            : 'attributed — $who heard by ${doorstep(first)}',
        first.snrByte / 4.0);
  }

  String _verdict(
      RawPacket packet, int edgesBefore, int narrowBefore, int heldBefore) {
    if (graph.counters.droppedNarrow > narrowBefore) {
      return 'dropped — ${packet.stride}-byte hashes, the graph needs '
          '${graph.hashWidthBytes}';
    }
    if (packet.pathBytes.isEmpty) return 'direct — no repeater in the path';
    if (packet.pathBytes.length % packet.stride != 0) {
      return 'malformed — path is not a whole number of hops';
    }
    if (packet.pathBytes.length ~/ packet.stride == 1) {
      return 'recorded — one repeater, no link to learn';
    }
    final added = graph.edgeCount - edgesBefore;
    final held = graph.counters.linksHeld - heldBefore;
    final waiting = held == 1
        ? '1 link to a repeater code never heard before waits until heard '
            'again'
        : '$held links to repeater codes never heard before wait until '
            'heard again';
    if (added > 0) {
      final recorded = 'recorded — $added new link${added == 1 ? "" : "s"}';
      return held > 0 ? '$recorded; $waiting' : recorded;
    }
    return held > 0 ? 'held — $waiting' : 'recorded — links already known';
  }

  void _observe(RawPacket packet, double rxSnr) {
    if (packet.payloadType == _payloadTypeAdvert) {
      final advert = parseAdvert(packet.payload);
      // My own advert gets no push (the firmware ignores its own key); it
      // is filed as an echo of my flood, as before.
      if (advert != null && advert.pubkeyHex == graph.selfPubkey) {
        graph.observePath(packet.pathBytes, packet.stride,
            ObservationOrigin.pubkeyConfirmed(advert.pubkeyHex),
            rxSnr: rxSnr, messageId: payloadFingerprint(packet.payload));
        return;
      }
      if (advert != null) _holdAdvert(advert, packet);
    }

    // Every path, adverts included: anonymous edge harvest (paths are cleartext even
    // when payloads aren't decryptable). Attribution upgrades (channel
    // name resolution, DM correlation) come later in the harness.
    graph.observePath(packet.pathBytes, packet.stride,
        const ObservationOrigin.anonymous(),
        rxSnr: rxSnr, messageId: payloadFingerprint(packet.payload));
  }

  /// Adverts logged but not yet verified, by pubkey: the path is already
  /// filed as an anonymous corridor; who sent it waits for the radio.
  final Map<String, List<_HeldAdvert>> _heldAdverts = {};

  /// Payloads the radio verified, by pubkey: later flood copies of the
  /// same advert (the radio drops duplicates without a second push) are
  /// attributed when their bytes match exactly.
  final Map<String, ({Uint8List payload, DateTime at})> _verifiedAdverts = {};
  static const Duration _advertVerifyWindow = Duration(seconds: 5);
  static const Duration _advertCopyWindow = Duration(seconds: 60);

  void _holdAdvert(ParsedAdvert advert, RawPacket packet) {
    // A repeater's advert is a sighting of it whether the radio files it or
    // not: the radio drops one no newer than the last it holds of that key
    // (MeshCore BaseChatMesh::onAdvertRecv), and a repeater whose clock
    // starts again at the same time after each restart sends only such
    // (dm-rules.md, "Offline repeaters").
    if ((advert.type == _advTypeRepeater || advert.type == _advTypeRoom) &&
        advertSignatureValid(packet.payload)) {
      graph.observeAdvertSeen(advert.nodeHash(graph.hashWidthBytes));
    }
    final key = advert.pubkeyHex;
    final now = _now();
    final verified = _verifiedAdverts[key];
    if (verified != null &&
        now.difference(verified.at) <= _advertCopyWindow &&
        _sameBytes(verified.payload, packet.payload)) {
      _attributeAdvert(advert, packet);
      return;
    }
    _heldAdverts.removeWhere((_, held) =>
        held.every((h) => now.difference(h.at) > _advertVerifyWindow));
    (_heldAdverts[key] ??= []).add(_HeldAdvert(now, advert, packet));
  }

  /// [PUSH_CODE_ADVERT][pubkey ×32] or [PUSH_CODE_NEW_ADVERT][contact…]:
  /// the radio checked the signature (and that it is not a replay).
  void _onAdvertVerified(Uint8List frame) {
    if (frame.length < 33) return;
    final key = _hex(frame.sublist(1, 33)).toLowerCase();
    final held = _heldAdverts.remove(key);
    if (held == null) return;
    final now = _now();
    final fresh =
        held.where((h) => now.difference(h.at) <= _advertVerifyWindow).toList();
    if (fresh.isEmpty) return;
    // The radio verified one advert; copies with other bytes are not it.
    final payload = fresh.first.packet.payload;
    _verifiedAdverts[key] = (payload: Uint8List.fromList(payload), at: now);
    if (_verifiedAdverts.length > 64) {
      _verifiedAdverts.remove(_verifiedAdverts.keys.first);
    }
    for (final h in fresh) {
      if (_sameBytes(payload, h.packet.payload)) {
        _attributeAdvert(h.advert, h.packet);
      }
    }
  }

  void _attributeAdvert(ParsedAdvert advert, RawPacket packet) {
    if (advert.type == _advTypeRepeater || advert.type == _advTypeRoom) {
      final hash = advert.nodeHash(graph.hashWidthBytes);
      onRepeaterKeyHeard?.call(advert.pubkeyHex,
          graph.knowsRepeater(hash, pubkey: advert.pubkeyHex));
      graph.ingestNode(hash,
          name: advert.name,
          pubkey: advert.pubkeyHex,
          lat: advert.lat,
          lon: advert.lon);
    } else if (advert.type == _advTypeChat && advert.name != null) {
      graph.ingestContact(advert.pubkeyHex, advert.name!);
    }
    // Every flood copy of one advert comes here: one sighting, heard by
    // each copy's first hop.
    graph.observeContactSender(
        advert.pubkeyHex, packet.pathBytes, packet.stride,
        confirmed: true, messageId: payloadFingerprint(packet.payload));
  }

  static bool _sameBytes(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Wire layout (verified against the connector's own handler):
  ///   [0x8E][our RX snr][rssi][path_len][ctl payload…]
  /// ctl payload: [type|node_type][UPLINK snr][tag ×4][pubkey…]
  /// Byte 1 of the payload is the firmware's "let sender know the
  /// inbound SNR" — how well the repeater heard US, which is the
  /// ranking signal we want (the app currently discards it).
  void _handleControlData(Uint8List frame) {
    if (frame.length < 11) return;
    final ctl = frame.sublist(4);
    if (ctl[0] & 0xF0 != _ctlNodeDiscoverResp) return;
    if (ctl[0] & 0x0F != _advTypeRepeater) return;
    final uplinkSnr = ctl[1].toSigned(8) / 4.0;
    final rxSnr = frame[1].toSigned(8) / 4.0; // how well WE heard them
    final pubkey = ctl.sublist(6);
    if (pubkey.length < graph.hashWidthBytes) return;
    final hash = PathHelper.hopHex(
        PathHelper.pubKeyPrefix(pubkey, stride: graph.hashWidthBytes));
    final keyHex = _hex(pubkey).toLowerCase();
    onRepeaterKeyHeard?.call(
        keyHex, graph.knowsRepeater(hash, pubkey: keyHex));
    // Replies are zero-hop, so every one a radio hears is pushed to the
    // app — including answers to OTHER people's requests. Only the tag
    // says whose request a repeater heard; without it a mountaintop
    // answering a neighbour at +11 dB is filed as hearing ME at +11 dB.
    final tag = ByteData.sublistView(ctl, 2, 6).getUint32(0, Endian.little);
    if (expectedDiscoverTag == null || tag != expectedDiscoverTag) {
      // Still worth something: its zero-hop reply reached me, so I hear
      // it, at a measured level. Not a word about it hearing me.
      graph.observeRepeaterHeard(hash, rxSnr: rxSnr);
      _log('discover reply', hash,
          'answering a request that is not mine — counts as I hear it only',
          rxSnr);
      return;
    }
    final response = DiscoverResponse(
        repeaterHash: hash, uplinkSnr: uplinkSnr, rxSnr: rxSnr);
    pendingDiscover.add(response);
    // Filed at once (owner, 2026-10-17): a send right after a Discover
    // used to route on the old ranking for up to 30 s. One answer at a
    // time ends where the answers as one moment would: each takes the
    // start only with a better share than the one in use, so the best
    // share among them is in use after the last (dm-rules.md, "How another
    // repeater takes the start").
    graph.observeDiscoverResults([response]);
    // The full key prefix tells two repeaters sharing a short hash apart.
    final key = _hex(pubkey.sublist(0, pubkey.length < 8 ? pubkey.length : 8));
    final verdict = 'heard my request at ${uplinkSnr.toStringAsFixed(1)} dB · '
        'key $key · hops on arrival ${frame[3]}';
    _log('discover reply', hash, verdict, rxSnr);
    appLogger.info('discover reply $hash $verdict · I heard it at '
        '${rxSnr.toStringAsFixed(1)} dB', tag: 'PathGraph');
  }

  /// The answer window closed. Every answer was filed as it arrived; this
  /// only clears the list the bench and the screen read.
  void commitDiscover() {
    pendingDiscover.clear();
  }
}

/// A routed packet as logged, for chaining with its later copies.
class _RoutedCopy {
  _RoutedCopy(
      this.at, this.routeType, this.stride, this.pathBytes, this.payload);
  final DateTime at;
  final int routeType;
  final int stride;
  final Uint8List pathBytes;
  final Uint8List payload;
}
