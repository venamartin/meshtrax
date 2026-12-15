import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:traxdtp/traxdtp.dart';
import 'package:traxproto/traxproto.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/path_helper.dart';
import '../models/channel.dart';
import '../models/channel_datagram.dart';
import '../models/channel_request.dart';
import 'channel_requests.dart';
import 'dtp_kept.dart';

/// A transfer being received, for its strip: transfer [key], with
/// [received] of its [total] data packets in. [lost] packets are known lost:
/// a later one came, or nothing came for [DtpRules.askSilence]. [canAsk]:
/// the rest can be asked for now; [askableAt]: when it can be if no more
/// comes ([DtpRules.askableAt]). [asking]: an ask waits its turn
/// ([DtpMesh.askForRest]). [othersAsked]: others had asked for every packet
/// lost, so this phone waits for that answer. [asked]: how many this phone
/// asked for last. [incompleteSince]: when it was reported incomplete, at
/// the end of its window; its packets are kept, and the rest can still be
/// asked for.
typedef DtpIncoming = ({
  DtpKey key,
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

/// A transfer of mine as the chat sends it: traxdtp's record of it
/// ([DtpSent]), and how its packets go.
class DtpMeshSent extends DtpSent {
  DtpMeshSent({
    required super.layout,
    required super.id,
    required super.blobs,
    required super.hasRepair,
    required super.startedAt,
    required this.messageId,
    required this.idKey,
    required this.gap,
    required this.zeroHop,
    this.onCopy,
  });

  /// Its chat row, which its packets went as a group under
  /// ([MeshCoreConnector.sendChannelPackets]).
  final String messageId;

  /// Its channel.
  final String idKey;

  final Duration gap;
  final bool zeroHop;

  /// Takes each copy of its packet [index] a repeater passed on; null zero
  /// hop, and after a restart.
  final void Function(int index, Uint8List path, int pathHashSize)? onCopy;

  /// Runs while what its receivers ask for is gathered
  /// ([DtpRules.askGather]).
  Timer? gather;
}

/// Ties traxdtp to the radio, for the transfers of one kind ([layout]): it
/// takes in their packets as the connector hands them out, sends mine
/// through the chat ([MeshCoreConnector.sendChannelPackets]) and keeps them,
/// asks a sender for a transfer's lost packets with a channel request of
/// [requestKind], and answers such asks. With a file to keep them in, the
/// transfers it holds outlast a restart of the app ([DtpKept]). What a
/// transfer holds, and what the chat shows of it, is its user's.
///
/// Kinds share a radio, each with a DtpMesh of its own: every one is handed
/// each packet the radio hears and takes its kind's, so two kinds come in
/// at once, and their sends go in turn, one group after the other
/// ([MeshCoreConnector.sendChannelPackets]).
class DtpMesh {
  DtpMesh(
    this.connector, {
    required this.layout,
    required this.requestKind,
    required this._rules,
    required this.newReassembler,
    required this.onReceiving,
    required this.log,
    String? keptFile,
  }) {
    _datagrams = connector.channelDatagrams.listen((d) {
      if (!_isMine(d.dataType, d.payload)) return;
      // Path length 0xFF: it came direct, which a transfer does only zero
      // hop.
      final hops = PathHelper.pathLenHops(d.pathLen);
      reassembler?.add(
        d.payload,
        channelIndex: d.channel.index,
        hops: hops < 0 ? 0 : hops,
      );
      _changed = true;
      onReceiving();
    });
    // The radio's raw log too: there a transfer sent through repeaters
    // reaches every radio along the way, not only the last. Packets heard
    // both ways arrive twice, which the reassembler ignores. The chat takes
    // copies of packets of mine it's still listening for before they get
    // here.
    connector.rawChannelDataListeners.add(_onRaw);
    ChannelRequests.of(connector)
      ..register(requestKind, _onAsked)
      ..overhear(requestKind, _onOverheard);
    loaded = keptFile == null
        ? Future<void>.value()
        : DtpKept.load(keptFile).then((kept) {
            _kept = kept;
            _takeKept();
          });
  }

  void _onRaw(
    int channelIndex,
    int dataType,
    Uint8List blob,
    Uint8List path,
    int width,
  ) {
    if (!_isMine(dataType, blob)) return;
    reassembler?.add(
      blob,
      channelIndex: channelIndex,
      hops: PathHelper.getHopCount(path, stride: width),
    );
    _changed = true;
    onReceiving();
  }

  final MeshCoreConnector connector;

  /// The packets of its kind.
  final DtpLayout layout;

  /// The channel request that asks for a transfer's lost packets
  /// ([ChannelRequestKind]).
  final int requestKind;

  /// Whether the radio can carry a transfer: companion firmware 1.15
  /// (version code 11) added channel datagrams, which its packets go as.
  bool get radioSupported => (connector.firmwareVerCode ?? 0) >= 11;

  /// The times its transfers keep, as they are now.
  DtpRules get rules => _rules();
  final DtpRules Function() _rules;

  /// Makes the reassembler for a radio whose public key starts with
  /// [selfPrefix].
  final DtpReassembler Function(int selfPrefix) newReassembler;

  /// What [receiving] gives may have changed.
  final void Function() onReceiving;

  final void Function(String line) log;

  late final StreamSubscription<ChannelDatagram> _datagrams;
  DtpReassembler? _reassembler;
  int? _reassemblerPrefix;
  bool _disposed = false;
  static final math.Random _random = math.Random();

  final DtpIdAllocator _ids = DtpIdAllocator();

  /// The id my next transfer gets once one is known, kept across restarts:
  /// a fresh start at random could land on one a receiver still holds.
  int? nextId;

  int takeId() {
    final id = nextId ?? _ids.next();
    nextId = (id + 1) & 0xFF;
    _changed = true;
    return id;
  }

  /// My transfers whose packets can still be asked for, by id.
  final Map<int, DtpMeshSent> sent = {};

  /// The transfers being received whose rest I asked for: when, and how
  /// many packets; none when others had asked for them all.
  final Map<DtpKey, ({DateTime at, int packets})> _asked = {};

  /// The transfers being received whose asks wait their turn.
  final Set<DtpKey> _asking = {};

  /// What others asked the senders of transfers being received here for.
  final Map<DtpKey, List<DtpAsked>> _othersAsks = {};

  /// Whether channel data of [dataType] is a packet of this kind, in its
  /// version: every MeshTrax kind shares the data type.
  bool _isMine(int dataType, List<int> blob) =>
      dataType == meshTraxDataType &&
      MeshTraxKind.of(blob) == layout.kind &&
      blob[0] == layout.firstByte;

  /// The reassembler for this radio's own sender prefix, made again when the
  /// radio changes; null while the radio's key is unknown.
  DtpReassembler? get reassembler {
    final prefix = senderPrefixFromKey(connector.selfPublicKey);
    if (prefix == null) return null;
    if (_reassembler == null || _reassemblerPrefix != prefix) {
      _reassemblerPrefix = prefix;
      _reassembler = newReassembler(prefix);
    }
    return _reassembler;
  }

  /// Transfers past their window are reported incomplete, and mine past
  /// [DtpRules.keepFor] forgotten; what was kept across the last restart is
  /// taken back as far as it can be by now, and what changed is written. The
  /// reassembler only gives up on a transfer when the next packet arrives,
  /// so its user calls this every few seconds.
  Future<void> sweep() {
    if (_reassembler?.evictExpired().isNotEmpty ?? false) _changed = true;
    final before = sent.length;
    sent.removeWhere((_, s) => !s.keptAt(DateTime.now(), rules));
    if (sent.length != before) _changed = true;
    _takeKept();
    return _keep();
  }

  /// What was kept across the last restart has been read.
  late final Future<void> loaded;

  /// What this phone keeps across a restart; null until read, or with no
  /// file to keep it in.
  DtpKept? _kept;

  /// The radio whose kept transfers are in hand, and its received ones still
  /// waiting for their channel to be known.
  String? _keptFor;
  List<Map<String, Object?>> _toRestore = const [];

  /// What a restart must not lose changed since it was last written: what
  /// the reassembler holds, [sent] or [nextId].
  bool _changed = false;

  /// For tests: makes transfer [id] of mine as if its first packet went
  /// [by] earlier.
  void ageSentForTest(int id, Duration by) {
    final transfer = sent[id]!;
    transfer.startedAt = transfer.startedAt.subtract(by);
    _changed = true;
  }

  /// Takes back what this radio kept before the app was last closed: its
  /// next transfer's id and the transfers it sent at once, the ones it was
  /// receiving as their channels become known.
  void _takeKept() {
    final kept = _kept;
    final radio = connector.selfPublicKeyHex;
    if (kept == null || radio.isEmpty || _disposed) return;
    final now = DateTime.now();
    if (_keptFor != radio) {
      // Another radio now: its own transfers and ids.
      if (_keptFor != null) forgetRadio();
      _keptFor = radio;
      nextId ??= kept.nextId(radio);
      for (final json in kept.sent(radio)) {
        final transfer = _sentFromJson(json);
        if (transfer != null && transfer.keptAt(now, rules)) {
          sent.putIfAbsent(transfer.id, () => transfer);
        }
      }
      _toRestore = kept.received(radio);
    }
    final reassembler = this.reassembler;
    if (_toRestore.isEmpty || reassembler == null) return;
    final waiting = <Map<String, Object?>>[];
    final held = <DtpHeld>[];
    for (final json in _toRestore) {
      final index = connector.channels
          .where((c) => c.idKey == json['c'])
          .firstOrNull
          ?.index;
      final transfer = index == null ? null : _heldFromJson(json, index);
      if (index == null) {
        waiting.add(json);
      } else if (transfer != null &&
          now.difference(transfer.completedAt ?? transfer.firstSeen) <
              rules.keepFor) {
        held.add(transfer);
      }
    }
    _toRestore = waiting;
    if (held.isEmpty) return;
    reassembler.restore(held);
    onReceiving();
  }

  /// Writes what this radio keeps, when it changed.
  Future<void> _keep() async {
    final kept = _kept;
    final radio = connector.selfPublicKeyHex;
    if (!_changed || kept == null || _keptFor != radio || _disposed) return;
    _changed = false;
    await kept.save(
      radio,
      received: [
        // The ones whose channel isn't known yet stay kept as they were.
        ..._toRestore,
        for (final transfer in _reassembler?.held ?? const <DtpHeld>[])
          if (channelOf(transfer.key) case final channel?)
            _heldToJson(transfer, channel.idKey),
      ],
      sent: [for (final transfer in sent.values) _sentToJson(transfer)],
      nextId: nextId,
    );
  }

  /// A transfer of mine as it is kept across a restart ([DtpKept]): what the
  /// repeaters passed on is not, which only its first sending shows.
  static Map<String, Object?> _sentToJson(DtpMeshSent transfer) => {
    'm': transfer.messageId,
    'i': transfer.id,
    'c': transfer.idKey,
    'b': [for (final blob in transfer.blobs) DtpKept.bytes(blob)],
    'r': transfer.hasRepair,
    'g': transfer.gap.inMilliseconds,
    'z': transfer.zeroHop,
    't': transfer.startedAt.millisecondsSinceEpoch,
    'n': transfer.rounds,
    's': transfer.sends,
  };

  DtpMeshSent? _sentFromJson(Map<String, Object?> json) {
    if (json case {
      'm': final String messageId,
      'i': final int id,
      'c': final String idKey,
      'b': final List<Object?> blobs,
      'r': final bool hasRepair,
      'g': final int gap,
      'z': final bool zeroHop,
      't': final int startedAt,
      'n': final int rounds,
      's': final List<Object?> sends,
    }) {
      final packets = [for (final blob in blobs) DtpKept.bytesOf(blob)];
      if (packets.contains(null) || sends.length != packets.length) return null;
      final transfer = DtpMeshSent(
        layout: layout,
        id: id,
        blobs: packets.cast<Uint8List>(),
        hasRepair: hasRepair,
        startedAt: DateTime.fromMillisecondsSinceEpoch(startedAt),
        messageId: messageId,
        idKey: idKey,
        gap: Duration(milliseconds: gap),
        zeroHop: zeroHop,
      )..rounds = rounds;
      for (var i = 0; i < sends.length; i++) {
        transfer.sends[i] = sends[i] is int ? sends[i]! as int : 0;
      }
      return transfer;
    }
    return null;
  }

  static Map<String, Object?> _heldToJson(DtpHeld transfer, String idKey) => {
    'p': transfer.key.senderPrefix,
    'i': transfer.key.id,
    'c': idKey,
    'n': transfer.total,
    'b': {
      for (final MapEntry(:key, :value) in transfer.bodies.entries)
        '$key': DtpKept.bytes(value),
    },
    if (transfer.parityBody case final parity?) 'r': DtpKept.bytes(parity),
    'f': transfer.firstSeen.millisecondsSinceEpoch,
    'l': transfer.lastSeen.millisecondsSinceEpoch,
    'x': transfer.highest,
    'h': ?transfer.fewestHops,
    's': ?transfer.incompleteSince?.millisecondsSinceEpoch,
    'd': ?transfer.completedAt?.millisecondsSinceEpoch,
  };

  DtpHeld? _heldFromJson(Map<String, Object?> json, int channelIndex) {
    DateTime? at(Object? ms) =>
        ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
    if (json case {
      'p': final int prefix,
      'i': final int id,
      'n': final int total,
      'b': final Map<String, Object?> bodies,
      'f': final int first,
      'l': final int last,
      'x': final int highest,
    }) {
      if (total < 1 || total > DtpLayout.maxDataPackets) return null;
      final data = <int, Uint8List>{};
      for (final MapEntry(:key, :value) in bodies.entries) {
        final index = int.tryParse(key);
        final body = DtpKept.bytesOf(value);
        if (index == null || index < 0 || index >= total || body == null) {
          return null;
        }
        data[index] = body;
      }
      return DtpHeld(
        key: DtpKey(
          kind: layout.kind,
          senderPrefix: prefix,
          id: id,
          channelIndex: channelIndex,
        ),
        total: total,
        bodies: data,
        parityBody: DtpKept.bytesOf(json['r']),
        firstSeen: at(first)!,
        lastSeen: at(last)!,
        highest: highest,
        fewestHops: json['h'] is int ? json['h']! as int : null,
        incompleteSince: at(json['s']),
        completedAt: at(json['d']),
      );
    }
    return null;
  }

  /// The transfers being received, for their strips.
  List<DtpIncoming> get receiving {
    final now = DateTime.now();
    final pending = _reassembler?.receiving ?? const <DtpReceiving>[];
    _asked.removeWhere((key, _) => !pending.any((r) => r.key == key));
    _othersAsks.removeWhere((key, _) => !pending.any((r) => r.key == key));
    return [
      for (final r in pending)
        () {
          final asked = _asked[r.key];
          final resting = rules.resting(asked?.at, now);
          final asking = _asking.contains(r.key);
          return (
            key: r.key,
            received: r.received,
            total: r.total,
            lost: packetCount(rules.lost(r, now)),
            canAsk: rules.canAsk(r, now, asking: asking, askedAt: asked?.at),
            askableAt: rules.askableAt(
              r,
              now,
              asking: asking,
              askedAt: asked?.at,
            ),
            asking: asking,
            othersAsked: resting && asked?.packets == 0,
            asked: asked?.packets ?? 0,
            incompleteSince: r.incompleteSince,
          );
        }(),
    ];
  }

  DtpReceiving? _receiving(DtpKey key) =>
      _reassembler?.receiving.where((r) => r.key == key).firstOrNull;

  /// The channel transfer [key] is on, while the radio has it.
  Channel? channelOf(DtpKey key) =>
      connector.channels.where((c) => c.index == key.channelIndex).firstOrNull;

  static String _hex4(int prefix) => prefix.toRadixString(16).padLeft(4, '0');

  static String _idText(int id) => id.toRadixString(16).padLeft(2, '0');

  /// The packets of [bits] as the log names them, from 1: "2, 3".
  static String _packetList(int bits) =>
      packetIndexes(bits).map((i) => i + 1).join(', ');

  /// Asks the sender of transfer [key], being received, for the packets
  /// known lost ([DtpIncoming.lost]), with one request through the chat. The
  /// ask first waits [DtpRules.askWaitLeast] to [DtpRules.askWaitMost], at
  /// random, and then leaves out the packets others asked for within
  /// [DtpRules.askRest] ([_onOverheard]): their answer brings those. So of
  /// the receivers missing the same packets, about one asks. With every
  /// packet lost asked for already, nothing goes, and the rest can be asked
  /// for again after [DtpRules.askRest], as after an ask. False when nothing
  /// can be asked for, or the radio didn't take the ask.
  Future<bool> askForRest(DtpKey key) async {
    if (_asking.contains(key)) return true;
    final r = _receiving(key);
    if (r == null ||
        channelOf(key) == null ||
        rules.lost(r, DateTime.now()) == 0) {
      return false;
    }
    final wait = rules.askWait(_random);
    _asking.add(key);
    onReceiving();
    log(
      'asking ${_hex4(key.senderPrefix)} for the rest of '
      '${_idText(key.id)} in ${wait.inSeconds} s, unless someone else '
      'does first',
    );
    await Future<void>.delayed(wait);
    _asking.remove(key);
    if (_disposed) return true;
    final now = DateTime.now();
    final transfer = _receiving(key);
    final channel = channelOf(key);
    final lost = transfer == null ? 0 : rules.lost(transfer, now);
    // In whole by now, or given up on: nothing to ask.
    if (transfer == null || lost == 0 || channel == null) {
      onReceiving();
      return channel != null;
    }
    final mine = rules.toAsk(lost, _othersAsks[key] ?? const [], now);
    final others = lost & ~mine;
    _asked[key] = (at: now, packets: packetCount(mine));
    onReceiving();
    if (mine == 0) {
      log(
        'someone asked ${_hex4(key.senderPrefix)} for packets '
        '${_packetList(lost)} of ${_idText(key.id)}: waiting for that '
        'answer',
      );
      return true;
    }
    log(
      'asking ${_hex4(key.senderPrefix)} for packets ${_packetList(mine)} of '
      '${_idText(key.id)}'
      '${others != 0 ? '; someone asked for ${_packetList(others)}' : ''}',
    );
    try {
      final sent = await ChannelRequests.of(connector).send(
        channel,
        kind: requestKind,
        asked: key.senderPrefix,
        body: DtpRequest(
          id: key.id,
          total: transfer.total,
          missing: mine,
        ).encode(),
      );
      if (sent != null) return true;
    } on ChannelPacketsFailed catch (why) {
      log('could not ask for the rest of ${_idText(key.id)}: $why');
    }
    // Nothing went, so the rest can be asked for again at once.
    _asked.remove(key);
    onReceiving();
    return false;
  }

  /// Another receiver on [channel] asked the sender of a transfer coming in
  /// here too for some of its packets: an ask of mine leaves those to that
  /// answer ([askForRest]).
  void _onOverheard(Channel channel, ChannelRequest request) {
    final asked = DtpRequest.decode(request.body);
    if (asked == null) return;
    final key = DtpKey(
      kind: layout.kind,
      senderPrefix: request.asked,
      id: asked.id,
      channelIndex: channel.index,
    );
    final transfer = _receiving(key);
    if (transfer == null || transfer.total != asked.total) return;
    final now = DateTime.now();
    (_othersAsks[key] ??= [])
      ..removeWhere((a) => !rules.resting(a.at, now))
      ..add((at: now, packets: asked.missing));
    log(
      '${_hex4(request.asker)} asked ${_hex4(request.asked)} for packets '
      '${_packetList(asked.missing)} of ${_idText(asked.id)}',
    );
  }

  /// A receiver on [channel] asks for packets of a transfer of mine: they go
  /// again once [DtpRules.askGather] has passed, gathered with any other
  /// asks for it, each at most once per [DtpRules.askRest] and in at most
  /// [DtpRules.askRounds] rounds, while the receivers still keep the rest
  /// ([DtpRules.keepFor]).
  void _onAsked(Channel channel, ChannelRequest request) {
    final asked = DtpRequest.decode(request.body);
    final transfer = asked == null ? null : sent[asked.id];
    if (asked == null || transfer == null || transfer.idKey != channel.idKey) {
      return;
    }
    final wanted = transfer.ask(
      asked,
      DateTime.now(),
      rules,
      requestId: request.id,
      asker: request.asker,
    );
    if (wanted == 0) return;
    log(
      '${_hex4(request.asker)} asked for packets ${_packetList(wanted)} of '
      '${_idText(transfer.id)}',
    );
    transfer.gather ??= Timer(
      rules.askGather,
      () => _answer(transfer, channel),
    );
  }

  /// Sends again the packets of [transfer] its receivers asked for, in their
  /// turn after any group still going, each with its retry byte counting the
  /// copies before it ([DtpSent.copy]). Each follows a channel text's rules,
  /// as the transfer's own packets do: no repeat heard, it goes again, while
  /// the receivers still keep the transfer.
  void _answer(DtpMeshSent transfer, Channel channel) {
    transfer.gather = null;
    final now = DateTime.now();
    final indexes = transfer.takeAsked(now, rules);
    if (indexes.isEmpty || _disposed) return;
    if (!transfer.answer(indexes, now, rules)) {
      log('${_idText(transfer.id)} was asked for too often: not sent again');
      return;
    }
    _changed = true;
    log(
      'sending packets ${indexes.map((i) => i + 1).join(', ')} of '
      '${_idText(transfer.id)} again, as asked',
    );
    final onCopy = transfer.onCopy;
    unawaited(
      connector
          .sendChannelPackets(
            channel: channel,
            groupId: '${transfer.messageId}-asked${transfer.rounds}',
            dataType: meshTraxDataType,
            packets: [for (final i in indexes) transfer.blobs[i]],
            again: (packet, _) => transfer.copy(packet),
            same: layout.same,
            gap: transfer.gap,
            zeroHop: transfer.zeroHop,
            // As long as a transfer's own packets may go again, from now,
            // however long the answer waits its turn behind other groups
            // (1.13.0 review), and never past its receivers' keeping it.
            againUntil: transfer.againUntil(now, rules),
            onPacket: (n, step) {
              if (step == ChannelPacketStep.sending ||
                  step == ChannelPacketStep.again) {
                transfer.sends[indexes[n]]++;
              }
            },
            onCopy: onCopy == null || _disposed
                ? null
                : (n, path, width) => onCopy(indexes[n], path, width),
          )
          .catchError(
            (Object e) =>
                log('could not send ${_idText(transfer.id)} again: $e'),
          ),
    );
  }

  /// Hands [packets], transfer [id] of mine filed as chat row [messageId]
  /// on [channel], to the chat, which sends them one at a time on a channel
  /// message's terms; a packet sent again has its retry byte bumped
  /// ([DtpLayout.again]), so every repeater passes it on, and goes only
  /// while the receivers keep the rest ([DtpRules.againWithin]). The
  /// transfer is kept, to answer asks for its packets ([sent]). [onPacket]
  /// and [onCopy] are the chat's, and it throws as the chat does.
  Future<void> send({
    required Channel channel,
    required String messageId,
    required int id,
    required List<Uint8List> packets,
    required bool hasRepair,
    required Duration gap,
    required bool zeroHop,
    void Function(int index, ChannelPacketStep step)? onPacket,
    void Function(int index, Uint8List path, int pathHashSize)? onCopy,
  }) {
    final transfer = sent[id] = DtpMeshSent(
      layout: layout,
      id: id,
      blobs: packets,
      hasRepair: hasRepair,
      startedAt: DateTime.now(),
      messageId: messageId,
      idKey: channel.idKey,
      gap: gap,
      zeroHop: zeroHop,
      onCopy: onCopy,
    );
    _changed = true;
    return _go(channel, transfer, onPacket);
  }

  /// My transfers going now, by chat row.
  final Set<String> _going = {};

  /// Whether my transfer filed as [messageId], which failed, can go again:
  /// its packets are still kept, and it is not going now.
  bool canSendAgain(String messageId) =>
      !_going.contains(messageId) &&
      sent.values.any((s) => s.messageId == messageId);

  /// Sends my transfer filed as [messageId] again after it failed, whole:
  /// every packet goes as a new copy, so a repeater that had it the first
  /// time passes it on again. With nothing to send again ([canSendAgain]),
  /// or its channel gone, it does nothing. It throws as [send] does.
  Future<void> sendAgain(
    String messageId, {
    void Function(int index, ChannelPacketStep step)? onPacket,
  }) {
    if (!canSendAgain(messageId)) return Future<void>.value();
    final transfer = sent.values.firstWhere((s) => s.messageId == messageId);
    final channel = connector.channels
        .where((c) => c.idKey == transfer.idKey)
        .firstOrNull;
    if (channel == null) return Future<void>.value();
    return _go(channel, transfer, onPacket);
  }

  Future<void> _go(
    Channel channel,
    DtpMeshSent transfer,
    void Function(int index, ChannelPacketStep step)? onPacket,
  ) {
    _going.add(transfer.messageId);
    return connector
        .sendChannelPackets(
          channel: channel,
          groupId: transfer.messageId,
          dataType: meshTraxDataType,
          packets: transfer.blobs,
          // By the transfer's own count of each packet's copies, so a
          // packet of a second go is a new one on the air too.
          again: (packet, _) => transfer.copy(packet),
          same: layout.same,
          gap: transfer.gap,
          zeroHop: transfer.zeroHop,
          againWithin: rules.againWithin,
          onPacket: (index, step) {
            if (step == ChannelPacketStep.sending ||
                step == ChannelPacketStep.again) {
              transfer.sends[index]++;
            }
            if (!_disposed &&
                index == 0 &&
                step == ChannelPacketStep.sending) {
              transfer.startedAt = DateTime.now();
            }
            onPacket?.call(index, step);
          },
          onCopy: transfer.onCopy,
        )
        .whenComplete(() => _going.remove(transfer.messageId));
  }

  /// My transfer filed as [messageId] answers no more asks: its answers
  /// going stop, and later asks for it are left alone.
  void forgetSent(String messageId) {
    for (final transfer in [...sent.values]) {
      if (transfer.messageId != messageId) continue;
      sent.remove(transfer.id);
      _changed = true;
      transfer.gather?.cancel();
      for (var round = 1; round <= transfer.rounds; round++) {
        connector.stopChannelPackets('$messageId-asked$round');
      }
    }
  }

  /// Another radio now, with its own transfers and ids: mine so far are
  /// forgotten.
  void forgetRadio() {
    for (final transfer in sent.values) {
      transfer.gather?.cancel();
    }
    sent.clear();
    nextId = null;
  }

  void dispose() {
    _disposed = true;
    _datagrams.cancel();
    connector.rawChannelDataListeners.remove(_onRaw);
    for (final transfer in sent.values) {
      transfer.gather?.cancel();
    }
  }
}
