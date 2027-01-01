import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:traxdtp/traxdtp.dart';
import 'package:traxpix/traxpix.dart' show kPhotoPacketAirBytes;
import 'package:traxproto/traxproto.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/path_helper.dart';
import '../models/channel.dart';
import '../models/channel_datagram.dart';
import '../models/channel_request.dart';
import '../utils/app_logger.dart';
import 'channel_requests.dart';
import 'dtp_kept.dart';
import 'photo_rules.dart' show photoGapForPackets;
import 'repair_settings.dart';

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
///
/// With "Help others get the rest" on ([RepairSettings]), it answers other
/// phones' asks for transfers it holds in their senders' place, by
/// traxdtp's rules ([DtpRepairer]; docs/technical/local-repair.md). What it
/// decides goes in the log under the Repair tag.
class DtpMesh {
  DtpMesh(
    this.connector, {
    required this.layout,
    required this.requestKind,
    required this.name,
    required this._rules,
    required this.newReassembler,
    required this.onReceiving,
    required this.log,
    this.ignoring,
    this._gapFor,
    String? keptFile,
  }) {
    _datagrams = connector.channelDatagrams.listen((d) {
      if (!_isMine(d.dataType, d.payload)) return;
      // Path length 0xFF: it came direct, which a transfer does only zero
      // hop.
      final hops = PathHelper.pathLenHops(d.pathLen);
      _heard(
        d.payload,
        channelIndex: d.channel.index,
        hops: hops < 0 ? 0 : hops,
        at: d.receivedAt,
        fromBacklog: d.fromBacklog,
      );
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
    RepairSettings.instance.addListener(_onRepairSetting);
    loaded = keptFile == null
        ? Future<void>.value()
        : DtpKept.load(keptFile).then((kept) {
            _kept = kept;
            _takeKept();
          });
  }

  void _onRaw(RawChannelDatagram d) {
    if (!_isMine(d.dataType, d.blob)) return;
    final header = layout.read(d.blob);
    if (header != null && d.path.isNotEmpty) _ownAnswerCopy(header, d);
    _heard(
      d.blob,
      channelIndex: d.channelIndex,
      hops: d.hops,
      at: d.heardAt,
    );
  }

  /// A repeater passed on [header], [d]: when it is a packet of mine with
  /// the number one of my answers went with ([DtpSent.answeredWith]), the
  /// transfer hears of it as of any copy of its own ([DtpMeshSent.onCopy]),
  /// and a repeater heard this radio. An answer goes once, so the chat no
  /// longer listens for it once the radio has it.
  void _ownAnswerCopy(DtpHeader header, RawChannelDatagram d) {
    if (header.senderPrefix != senderPrefixFromKey(connector.selfPublicKey)) {
      return;
    }
    final transfer = sent[header.id];
    final channel = connector.channels
        .where((c) => c.index == d.channelIndex)
        .firstOrNull;
    if (transfer == null ||
        transfer.idKey != channel?.idKey ||
        !transfer.ownAnswer(header.index, header.retry)) {
      return;
    }
    transfer.onCopy?.call(header.index, d.path, d.pathHashSize);
    connector.noteRepeaterHeardThisRadio();
  }

  /// A copy of a packet of its kind heard on channel [channelIndex], at
  /// [at], through [hops] repeaters: one of mine is noted as another
  /// phone's answer if it is one ([DtpSent.copyHeard]), any other goes into
  /// the reassembler, and the repairer hears of every one, with its hops
  /// ([DtpRepairer.copyHeard]); but one read from the radio's backlog,
  /// heard some time before [at], which says nothing of now.
  void _heard(
    Uint8List blob, {
    required int channelIndex,
    required int hops,
    required DateTime at,
    bool fromBacklog = false,
  }) {
    if (ignoring?.call() ?? false) return;
    _takeKept();
    final header = layout.read(blob);
    if (header != null && !fromBacklog) {
      _copyHeard(header, channelIndex, at, hops: hops);
    }
    reassembler?.add(blob, channelIndex: channelIndex, hops: hops);
    _changed = true;
    onReceiving();
  }

  final MeshCoreConnector connector;

  /// While true, packets of its kind heard are dropped unread: the user
  /// wants none of them.
  final bool Function()? ignoring;

  /// The packets of its kind.
  final DtpLayout layout;

  /// The channel request that asks for a transfer's lost packets
  /// ([ChannelRequestKind]).
  final int requestKind;

  /// The kind's name in the log's Repair lines ("photo").
  final String name;

  /// The least time between two packets of a transfer of [packets] packets,
  /// the repair packet counted, zero hop or as a flood: a photo's
  /// ([photoGapForPackets]) unless said.
  Duration gap(int packets, {required bool zeroHop}) =>
      _gapFor?.call(packets, zeroHop: zeroHop) ??
      photoGapForPackets(packets, zeroHop: zeroHop, airtime: airtime);
  final Duration Function(int packets, {required bool zeroHop})? _gapFor;

  /// How long a full packet takes on the air at the radio's settings
  /// ([DtpRepairTiming]).
  Duration get airtime => Duration(
    milliseconds: connector.estimatePacketAirtimeMs(kPhotoPacketAirBytes),
  );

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
    _takeKept();
    final id = nextId ?? _ids.next();
    nextId = (id + 1) & 0xFF;
    _changed = true;
    return id;
  }

  /// My transfers whose packets can still be asked for, by id.
  final Map<int, DtpMeshSent> sent = {};

  /// The transfers being received whose rest I asked for: when, how many
  /// packets (none when others had asked for them all), and how long the
  /// ask rests ([DtpRules.restAfterAsk]).
  final Map<DtpKey, ({DateTime at, int packets, Duration rest})> _asked = {};

  /// The transfers being received whose asks wait their turn.
  final Set<DtpKey> _asking = {};

  /// What others asked the senders of transfers being received here for.
  final Map<DtpKey, List<DtpAsked>> _othersAsks = {};

  /// The answer numbers my asks for each transfer being received named,
  /// and the asks of others I overheard for it, oldest first: my next ask
  /// names another ([DtpRules.askFor]). Kept with the transfer across a
  /// restart.
  final Map<DtpKey, List<int>> _numbers = {};

  /// Answers others' asks in their senders' place, with the budget every
  /// kind shares ([RepairSettings.budget]).
  DtpRepairer get repairer => _repairer ??= DtpRepairer(
    layout: layout,
    budget: RepairSettings.instance.budget,
  );
  DtpRepairer? _repairer;

  /// Wakes each repair under way when it may send next.
  final Map<DtpRepair, Timer> _repairTimers = {};

  /// The channel each repair under way answers on, by its identity: a slot
  /// can be edited or moved meanwhile.
  final Map<DtpRepair, String> _repairChannels = {};

  /// Repairs sent so far, for their groups' ids.
  int _repairGroups = 0;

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
      if (_reassembler != null) _stopRepairs();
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
  /// receiving as their channels become known; one whose channel is no
  /// longer on the radio is forgotten at the end of its keeping, as the
  /// reassembler forgets one. Done before each packet or ask heard is
  /// taken in, besides every sweep: the radio hands over what it heard
  /// while the app was closed the moment the channels are known, and a late
  /// copy of a transfer received whole would otherwise start it again
  /// ([DtpReassembler.restore]).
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
    final channels = connector.channels;
    for (final json in _toRestore) {
      // Its keeping ends counted from when it came whole, or else from its
      // first packet; read from the entry itself, since this runs for every
      // packet heard and most entries wait for their channel.
      final since = json['d'] ?? json['f'];
      if (since is! int ||
          now.millisecondsSinceEpoch - since >= rules.keepFor.inMilliseconds) {
        _changed = true;
        continue;
      }
      final index = channels
          .where((c) => c.idKey == json['c'])
          .firstOrNull
          ?.index;
      if (index == null) {
        waiting.add(json);
        continue;
      }
      final transfer = _heldFromJson(json, index);
      if (transfer == null) {
        _changed = true;
        continue;
      }
      held.add(transfer);
      if (json['an'] case final List<Object?> numbers) {
        _numbers[transfer.key] = [...numbers.whereType<int>()];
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
            _heldToJson(transfer, channel.idKey, _numbers[transfer.key]),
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
    'q': [
      for (final (asker, requestId) in transfer.took) [asker, requestId],
    ],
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
      if (json['q'] case final List<Object?> took) {
        for (final ask in took) {
          if (ask case [final int asker, final int requestId]) {
            transfer.took.add((asker, requestId));
          }
        }
      }
      return transfer;
    }
    return null;
  }

  static Map<String, Object?> _heldToJson(
    DtpHeld transfer,
    String idKey,
    List<int>? numbers,
  ) => {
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
    'k': ?transfer.cancelledAt?.millisecondsSinceEpoch,
    // What local repair needs to know ([DtpRepairer]); a transfer kept
    // without them is never sent on to a phone that asks.
    'fr': ?transfer.firstRetry,
    if (transfer.conflicted) 'cf': true,
    'rt': {
      for (final MapEntry(:key, :value) in transfer.retries.entries)
        '$key': value,
    },
    // The answer numbers asks for it named: the next names another.
    'an': ?numbers,
  };

  DtpHeld? _heldFromJson(Map<String, Object?> json, int channelIndex) {
    // A time out of DateTime's range (a damaged file) makes the entry unread,
    // rather than an error for every packet heard.
    DateTime? at(Object? ms) => ms is int && ms.abs() <= 8640000000000000
        ? DateTime.fromMillisecondsSinceEpoch(ms)
        : null;
    if (json case {
      'p': final int prefix,
      'i': final int id,
      'n': final int total,
      'b': final Map<String, Object?> bodies,
      'f': final int first,
      'l': final int last,
      'x': final int highest,
    }) {
      final firstSeen = at(first);
      final lastSeen = at(last);
      if (firstSeen == null || lastSeen == null) return null;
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
        firstSeen: firstSeen,
        lastSeen: lastSeen,
        highest: highest,
        fewestHops: json['h'] is int ? json['h']! as int : null,
        incompleteSince: at(json['s']),
        completedAt: at(json['d']),
        cancelledAt: at(json['k']),
        firstRetry: json['fr'] is int ? json['fr']! as int : null,
        conflicted: json['cf'] == true,
        retries: _retriesFromJson(json['rt']),
      );
    }
    return null;
  }

  static Map<int, int> _retriesFromJson(Object? json) => {
    if (json is Map<String, Object?>)
      for (final MapEntry(:key, :value) in json.entries)
        if ((int.tryParse(key), value) case (final int i, final int bits))
          i: bits,
  };

  /// The transfers being received, for their strips.
  List<DtpIncoming> get receiving {
    final now = DateTime.now();
    final pending = _reassembler?.receiving ?? const <DtpReceiving>[];
    _asked.removeWhere((key, _) => !pending.any((r) => r.key == key));
    _othersAsks.removeWhere((key, _) => !pending.any((r) => r.key == key));
    _numbers.removeWhere((key, _) => !pending.any((r) => r.key == key));
    return [
      for (final r in pending)
        () {
          final asked = _asked[r.key];
          final rest = asked?.rest;
          final resting = rules.resting(asked?.at, now, rest: rest);
          final asking = _asking.contains(r.key);
          return (
            key: r.key,
            received: r.received,
            total: r.total,
            lost: packetCount(rules.lost(r, now)),
            canAsk: rules.canAsk(
              r,
              now,
              asking: asking,
              askedAt: asked?.at,
              rest: rest,
            ),
            askableAt: rules.askableAt(
              r,
              now,
              asking: asking,
              askedAt: asked?.at,
              rest: rest,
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

  /// Transfer [key] as the Repair lines name it: its sender and id,
  /// "beef/3a".
  static String _keyText(DtpKey key) =>
      '${_hex4(key.senderPrefix)}/${_idText(key.id)}';

  /// Packets [indexes] as the Repair lines name them, by index from 0:
  /// "1,2".
  static String _indexList(Iterable<int> indexes) => indexes.join(',');

  void _repairLog(String line) => appLogger.info(line, tag: 'Repair');

  /// Whether transfers on channel [channelIndex] go zero hop: it is Nearby
  /// only.
  bool _zeroHop(int channelIndex) =>
      connector.isNearbyOnlyChannel(channelIndex);

  /// How long an ask for [packets] packets (one bit each) of a transfer of
  /// [total] data packets on channel [channelIndex] rests: until the
  /// farthest phones that may answer it in the sender's place have
  /// ([DtpRules.restAfterAsk]).
  Duration _restAfter(int packets, int total, int channelIndex) =>
      rules.restAfterAsk(
        packetCount(packets),
        airtime: airtime,
        gap: gap(total + 1, zeroHop: _zeroHop(channelIndex)),
      );

  /// How long the asks of others for transfer [key] rest: as long as the
  /// longest of them.
  Duration _othersRest(DtpKey key, int total) => _restAfter(
    (_othersAsks[key] ?? const <DtpAsked>[]).fold(
      0,
      (most, a) =>
          packetCount(a.packets) > packetCount(most) ? a.packets : most,
    ),
    total,
    key.channelIndex,
  );

  /// Asks the sender of transfer [key], being received, for the packets
  /// known lost ([DtpIncoming.lost]), with one request through the chat. The
  /// ask first waits [DtpRules.askWaitLeast] to [DtpRules.askWaitMost], at
  /// random, and then leaves out the packets others asked for within their
  /// rest ([DtpRules.restAfterAsk], [_onOverheard]): their answer brings
  /// those. So of the receivers missing the same packets, about one asks.
  /// With every packet lost asked for already, nothing goes, and the rest
  /// can be asked for again after that rest, as after an ask. The ask names
  /// an answer number not used for the transfer yet, and a fingerprint
  /// ([DtpRules.askFor]). False when nothing can be asked for, or the radio
  /// didn't take the ask.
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
    final othersRest = _othersRest(key, transfer.total);
    final mine = rules.toAsk(
      lost,
      _othersAsks[key] ?? const [],
      now,
      rest: othersRest,
    );
    final others = lost & ~mine;
    _asked[key] = (
      at: now,
      packets: packetCount(mine),
      rest: mine == 0
          ? othersRest
          : _restAfter(mine, transfer.total, key.channelIndex),
    );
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
    final held = _reassembler?.lookup(key);
    final request = held == null
        ? DtpRequest(id: key.id, total: transfer.total, missing: mine)
        : rules.askFor(held, mine, earlier: _numbers[key] ?? const []);
    try {
      final sent = await ChannelRequests.of(connector).send(
        channel,
        kind: requestKind,
        asked: key.senderPrefix,
        body: request.encode(),
      );
      if (sent != null) {
        if (request.answerNumber case final number?) _noteNumber(key, number);
        _repairLog(
          'asker ask kind=$name key=${_keyText(key)} '
          'packets=${_indexList(packetIndexes(mine))} '
          'number=${request.answerNumber} '
          'fingerprint=${request.fingerprintIndex}',
        );
        return true;
      }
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
  void _onOverheard(
    Channel channel,
    ChannelRequest request,
    ChannelRequestHeard heard,
  ) {
    _takeKept();
    final asked = DtpRequest.decode(request.body);
    if (asked == null || _disposed) return;
    final key = DtpKey(
      kind: layout.kind,
      senderPrefix: request.asked,
      id: asked.id,
      channelIndex: channel.index,
    );
    final transfer = _receiving(key);
    if (transfer != null && transfer.total == asked.total) {
      final now = DateTime.now();
      (_othersAsks[key] ??= [])
        ..removeWhere(
          (a) => !rules.resting(
            a.at,
            now,
            rest: _restAfter(a.packets, transfer.total, channel.index),
          ),
        )
        ..add((at: now, packets: asked.missing));
      _noteNumber(
        key,
        asked.answerNumberFor(requestId: request.id, asker: request.asker),
      );
      log(
        '${_hex4(request.asker)} asked ${_hex4(request.asked)} for packets '
        '${_packetList(asked.missing)} of ${_idText(asked.id)}',
      );
    }
    _overheardForRepair(channel, request, asked, heard);
  }

  /// Answer number [number] was named in an ask for transfer [key]: the
  /// latest of those my next ask avoids.
  void _noteNumber(DtpKey key, int number) {
    (_numbers[key] ??= [])
      ..remove(number)
      ..add(number);
    _changed = true;
  }

  /// The facts of [ask] traxdtp's repairer can't know ([DtpRepairFacts]).
  DtpRepairFacts _facts(
    DtpAsk ask, {
    required bool on,
    required bool live,
    required bool sendModeMatches,
  }) => DtpRepairFacts(
    on: on,
    live: live,
    selfPrefix: senderPrefixFromKey(connector.selfPublicKey) ?? -1,
    sendModeMatches: sendModeMatches,
    zeroHop: _zeroHop(ask.channelIndex),
    loadHigh: _loadHigh,
    airtime: airtime,
    gap: gap(ask.request.total + 1, zeroHop: _zeroHop(ask.channelIndex)),
    keepFor: rules.keepFor,
    askRest: rules.askRest,
  );

  /// The channel is busy: the Nearby channel load over the last 5 minutes
  /// is above 30%.
  bool get _loadHigh =>
      (connector.channelLoad.over(const Duration(minutes: 5))?.busy ?? 0) > 0.3;

  /// Another phone's [request], [asked], for packets of a transfer was
  /// heard as [heard] says: this phone answers it in the sender's place if
  /// traxdtp's repairer says so ([DtpRepairer.overheard]). Heard live, its
  /// answer counts in the area's budget, setting on or off. With the
  /// setting off, the first ask it could have answered offers the setting
  /// to its owner ([RepairSettings.offerFor]).
  void _overheardForRepair(
    Channel channel,
    ChannelRequest request,
    DtpRequest asked,
    ChannelRequestHeard heard,
  ) {
    final reassembler = this.reassembler;
    if (reassembler == null) return;
    final ask = DtpAsk(
      request: asked,
      requestId: request.id,
      asker: request.asker,
      sender: request.asked,
      channelIndex: channel.index,
      hops: heard.hops,
      at: heard.at,
    );
    final key = ask.key(layout.kind);
    _repairLog(
      'ask kind=$name key=${_keyText(key)} asker=${_hex4(ask.asker)} '
      'req=${ask.requestId} '
      'packets=${_indexList(packetIndexes(asked.missing))} '
      'number=${ask.answerNumber} hops=${ask.hops} live=${heard.live} '
      'mode=${heard.sendModeMatches ? 'match' : 'differs'}',
    );
    final settings = RepairSettings.instance;
    if (settings.enabled) {
      _repair(
        ask,
        channel: channel.idKey,
        live: heard.live,
        sendModeMatches: heard.sendModeMatches,
      );
      return;
    }
    final facts = _facts(
      ask,
      on: false,
      live: heard.live,
      sendModeMatches: heard.sendModeMatches,
    );
    repairer.overheard(ask, facts: facts, lookup: reassembler.lookup);
    if (heard.live) RepairSettings.instance.budgetChanged();
    final why = repairer.wouldRepair(
      ask,
      facts: facts,
      lookup: reassembler.lookup,
    );
    _repairLog(
      'no repair kind=$name key=${_keyText(key)} asker=${_hex4(ask.asker)} '
      'why=off would=${why?.name ?? 'repair'}',
    );
    if (why != null || settings.asked) return;
    _repairLog('offer kind=$name key=${_keyText(key)}');
    settings.offerFor((
      channel: channel.displayName,
      until: ask.at.add(DtpRepairTiming.close(ask.hops, airtime)),
      answer: () => _repair(
        ask,
        channel: channel.idKey,
        live: heard.live,
        sendModeMatches: heard.sendModeMatches,
      ),
    ));
  }

  /// Answers [ask], heard on the channel whose identity is [channel], in
  /// its sender's place if the repairer says so, at its turn ([_step]); a
  /// repair of an older ask for the transfer stops.
  void _repair(
    DtpAsk ask, {
    required String channel,
    required bool live,
    required bool sendModeMatches,
  }) {
    final reassembler = this.reassembler;
    if (reassembler == null || _disposed) return;
    final key = ask.key(layout.kind);
    final decision = repairer.overheard(
      ask,
      facts: _facts(
        ask,
        on: RepairSettings.instance.enabled,
        live: live,
        sendModeMatches: sendModeMatches,
      ),
      lookup: reassembler.lookup,
      // Now, not when it was heard: Turn on in the question answers an ask
      // heard a while ago.
      now: DateTime.now(),
    );
    if (live) RepairSettings.instance.budgetChanged();
    if (decision.replaced case final old?) {
      _repairTimers.remove(old)?.cancel();
      _repairChannels.remove(old);
      _repairLog('replaced kind=$name key=${_keyText(key)}');
    }
    final repair = decision.repair;
    if (decision.why != null || repair == null) {
      _repairLog(
        'no repair kind=$name key=${_keyText(key)} asker=${_hex4(ask.asker)} '
        'why=${decision.why?.name}',
      );
      return;
    }
    _repairLog(
      'repair kind=$name key=${_keyText(key)} asker=${_hex4(ask.asker)} '
      'packets=${_indexList(repair.packets.keys.toList()..sort())} '
      'number=${repair.answerNumber} '
      'start_ms=${repair.startAt.difference(ask.at).inMilliseconds} '
      'close_ms=${repair.closeAt.difference(ask.at).inMilliseconds} '
      'end_ms=${repair.endAt.difference(ask.at).inMilliseconds}',
    );
    _repairChannels[repair] = channel;
    _step(repair);
  }

  /// Asks [repair] what to do now and does it: waits, hands a packet to the
  /// radio, or ends. A packet due while the radio hears others waits for
  /// quiet air here, then a fresh random wait ([DtpRepair.afterQuiet]), and
  /// the repair is asked again: left to the radio's own wait for quiet air,
  /// it would go the moment the air went quiet, with every phone that heard
  /// the same packet.
  void _step(DtpRepair repair) {
    _repairTimers.remove(repair)?.cancel();
    if (_disposed) return;
    if (!RepairSettings.instance.enabled) repair.stop();
    final key = _keyText(repair.key);
    final now = DateTime.now();
    final step = repair.next(
      now,
      queueEmpty: connector.channelPacketsIdle,
      loadHigh: _loadHigh,
    );
    switch (step) {
      case DtpRepairWait(:final until):
        final wait = until.difference(now);
        _repairLog(
          'wait kind=$name key=$key ms=${wait.inMilliseconds} '
          'left=${_indexList(repair.left)}',
        );
        _repairTimers[repair] = Timer(wait, () => _step(repair));
      case DtpRepairSend(:final index, :final packet, :final resend):
        final quietIn = connector.channelQuietIn;
        if (quietIn > Duration.zero) {
          final wait = quietIn + repair.afterQuiet();
          _repairLog(
            'quiet wait kind=$name key=$key index=$index '
            'ms=${wait.inMilliseconds}',
          );
          _repairTimers[repair] = Timer(wait, () => _step(repair));
          return;
        }
        unawaited(
          _sendRepair(
            repair,
            index,
            packet,
            resend: resend,
          ).whenComplete(() => _step(repair)),
        );
      case DtpRepairDone():
        _repairChannels.remove(repair);
        _repairLog(
          'done kind=$name key=$key sent=${_indexList(repair.sent)} '
          'skipped=${_indexList(repair.skipped)}',
        );
      case DtpRepairStopped(:final why):
        _repairChannels.remove(repair);
        _repairLog(
          'stop kind=$name key=$key why=${why.name} '
          'sent=${_indexList(repair.sent)}',
        );
    }
  }

  /// Hands packet [index] of [repair], [packet], to the radio, on the
  /// channel the ask came on (gone, the repair stops): once, with no
  /// retries, no wait for a repeater and no observer, behind any group
  /// going, as the transfer went (zero hop on a Nearby only channel); the
  /// first time, or its [resend]th time again, no repeater heard passing
  /// it on. Just before the radio takes it, after the wait for a quiet
  /// channel, the repair says whether it still goes ([DtpRepair.mayGo]).
  /// It went once the radio said it has it ([DtpRepair.went],
  /// [DtpRepair.resent]); the budget is written then.
  Future<void> _sendRepair(
    DtpRepair repair,
    int index,
    Uint8List packet, {
    required int resend,
  }) {
    final idKey = _repairChannels[repair];
    final channel = connector.channels
        .where((c) => c.idKey == idKey)
        .firstOrNull;
    final key = _keyText(repair.key);
    if (channel == null) {
      repair.stop();
      _repairLog('failed kind=$name key=$key index=$index: channel gone');
      return Future<void>.value();
    }
    var handed = false;
    return connector
        .sendChannelPackets(
          channel: channel,
          groupId: 'repair-$name-${_repairGroups++}',
          dataType: meshTraxDataType,
          packets: [packet],
          same: layout.same,
          zeroHop: _zeroHop(channel.index),
          once: true,
          again: (blob, _) {
            final goes =
                RepairSettings.instance.enabled &&
                repair.mayGo(index, DateTime.now());
            return goes ? blob : null;
          },
          onPacket: (_, step) {
            if (step == ChannelPacketStep.sending) handed = true;
            if (step != ChannelPacketStep.done || !handed) return;
            final now = DateTime.now();
            if (resend == 0) {
              repair.went(index, now);
            } else {
              repair.resent(index, now);
            }
            RepairSettings.instance.budgetChanged(now: true);
            _repairLog(
              '${resend == 0 ? 'send' : 'resend'} kind=$name key=$key '
              'index=$index number=${repair.answerNumber} '
              '${resend == 0 ? '' : 'try=$resend '}'
              'budget=${repairer.budget.used(now)}',
            );
          },
        )
        .catchError((Object e) {
          repair.stop();
          _repairLog('failed kind=$name key=$key index=$index: $e');
        });
  }

  /// A copy of a packet of this kind, [header], was heard on channel
  /// [channelIndex] at [at], through [hops] repeaters. One of my own
  /// transfer's, with an answer number my answers didn't go with, is
  /// another phone's answer: that packet counts as answered
  /// ([DtpSent.copyHeard]). Every copy goes to the repairer, for the area's
  /// budget, its repairs' standing down, and whether a repeater passed on
  /// a packet a repair sent (it goes no more).
  void _copyHeard(
    DtpHeader header,
    int channelIndex,
    DateTime at, {
    required int hops,
  }) {
    final key = DtpKey(
      kind: layout.kind,
      senderPrefix: header.senderPrefix,
      id: header.id,
      channelIndex: channelIndex,
    );
    if (header.senderPrefix == senderPrefixFromKey(connector.selfPublicKey)) {
      final transfer = sent[header.id];
      if (transfer != null &&
          transfer.idKey == channelOf(key)?.idKey &&
          transfer.copyHeard(header.index, header.retry, at)) {
        _repairLog(
          'sender heard kind=$name key=${_keyText(key)} '
          'index=${header.index} number=${header.retry}',
        );
      }
    }
    final repair = repairer.repairOf(key);
    final skipped = repair?.skipped.length ?? 0;
    final echoed = repair?.echoed.length ?? 0;
    final budget = repairer.budget;
    final used = header.isAnswer ? budget.used(at) : 0;
    repairer.copyHeard(header, channelIndex: channelIndex, at: at, hops: hops);
    if (header.isAnswer && budget.used(at) != used) {
      RepairSettings.instance.budgetChanged();
      _repairLog(
        'budget used=${budget.used(at)}/${DtpRepairBudget.packets} '
        'kind=$name key=${_keyText(key)} index=${header.index} '
        'number=${header.retry}',
      );
    }
    if (repair != null && repair.skipped.length > skipped) {
      _repairLog(
        'skip kind=$name key=${_keyText(key)} index=${header.index} '
        'heard=${header.retry} left=${_indexList(repair.left)}',
      );
    }
    if (repair != null && repair.echoed.length > echoed) {
      _repairLog('echo kind=$name key=${_keyText(key)} index=${header.index}');
    }
  }

  /// "Help others get the rest" changed: off, the repairs under way stop
  /// (what the budget counted stays).
  void _onRepairSetting() {
    if (!RepairSettings.instance.enabled) _stopRepairsUnderWay();
  }

  /// Stops every repair under way: none of their packets goes from now.
  void _stopRepairsUnderWay() {
    for (final timer in _repairTimers.values) {
      timer.cancel();
    }
    _repairTimers.clear();
    _repairChannels.clear();
    for (final repair in [...?_repairer?.repairs]) {
      repair.stop();
      _repairLog(
        'stop kind=$name key=${_keyText(repair.key)} '
        'why=${DtpNoRepair.stopped.name} sent=${_indexList(repair.sent)}',
      );
    }
  }

  /// Stops every repair under way: the radio changed, or went.
  void _stopRepairs() {
    _stopRepairsUnderWay();
    _repairer?.clear();
    _numbers.clear();
  }

  /// A receiver on [channel] asks for packets of a transfer of mine: they go
  /// again once [DtpRules.askGather] has passed, gathered with any other
  /// asks for it, each at most once per [DtpRules.askRest] and in at most
  /// [DtpRules.askRounds] rounds, while the receivers still keep the rest
  /// ([DtpRules.keepFor]).
  void _onAsked(
    Channel channel,
    ChannelRequest request,
    ChannelRequestHeard heard,
  ) {
    _takeKept();
    final asked = DtpRequest.decode(request.body);
    if (asked != null && heard.live) {
      // Its answer counts in the area's budget, as on every phone that
      // heard it live ([DtpRepairer.reserve]).
      final ask = DtpAsk(
        request: asked,
        requestId: request.id,
        asker: request.asker,
        sender: request.asked,
        channelIndex: channel.index,
        hops: heard.hops,
        at: heard.at,
      );
      repairer.reserve(
        ask,
        facts: _facts(
          ask,
          on: RepairSettings.instance.enabled,
          live: true,
          sendModeMatches: heard.sendModeMatches,
        ),
      );
      RepairSettings.instance.budgetChanged();
    }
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
    _changed = true;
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
  /// turn after any group still going, but the ones heard going in another
  /// phone's answer since they were asked for ([DtpSent.takeAsked]). Each
  /// goes once, with the answer number its ask named ([DtpSent.answerCopy]):
  /// with no retry and no wait for a repeat, as this phone can't tell a
  /// packet lost from one the repeaters dropped as already passed on, and a
  /// copy counted on would be a second flood through the whole mesh.
  void _answer(DtpMeshSent transfer, Channel channel) {
    transfer.gather = null;
    final now = DateTime.now();
    final asked = transfer.asked;
    final indexes = transfer.takeAsked(now, rules);
    final key = DtpKey(
      kind: layout.kind,
      senderPrefix: senderPrefixFromKey(connector.selfPublicKey) ?? 0,
      id: transfer.id,
      channelIndex: channel.index,
    );
    final skipped = packetIndexes(asked).where((i) => !indexes.contains(i));
    if (indexes.isEmpty || _disposed) {
      if (asked != 0) {
        _repairLog(
          'sender answer kind=$name key=${_keyText(key)} packets= '
          'skipped=${_indexList(skipped)}',
        );
      }
      return;
    }
    if (!transfer.answer(indexes, now, rules)) {
      log('${_idText(transfer.id)} was asked for too often: not sent again');
      return;
    }
    _changed = true;
    log(
      'sending packets ${indexes.map((i) => i + 1).join(', ')} of '
      '${_idText(transfer.id)} again, as asked',
    );
    final packets = [for (final i in indexes) transfer.answerCopy(i)];
    final handed = <int>{};
    _repairLog(
      'sender answer kind=$name key=${_keyText(key)} '
      'packets=${_indexList(indexes)} '
      'numbers=${_indexList(packets.map((p) => layout.read(p)!.retry))} '
      'skipped=${_indexList(skipped)}',
    );
    final onCopy = transfer.onCopy;
    unawaited(
      connector
          .sendChannelPackets(
            channel: channel,
            groupId: '${transfer.messageId}-asked${transfer.rounds}',
            dataType: meshTraxDataType,
            packets: packets,
            same: layout.same,
            gap: transfer.gap,
            zeroHop: transfer.zeroHop,
            once: true,
            // Just before the radio takes it: not if another phone's
            // answer of it was heard meanwhile, as a helper checks.
            again: (blob, _) {
              final header = layout.read(blob);
              if (header == null || !transfer.answeredSinceAsk(header.index)) {
                return blob;
              }
              _repairLog(
                'sender skip kind=$name key=${_keyText(key)} '
                'index=${header.index} number=${header.retry}',
              );
              return null;
            },
            onPacket: (n, step) {
              if (_disposed) return;
              if (step == ChannelPacketStep.sending) handed.add(n);
              if (step != ChannelPacketStep.done || !handed.contains(n)) {
                return;
              }
              // Once the radio has it, it counts in the area's budget as
              // any answer does.
              final header = layout.read(packets[n])!;
              transfer.answerWent(header.index);
              _copyHeard(header, channel.index, DateTime.now(), hops: 0);
              RepairSettings.instance.budgetChanged(now: true);
              _repairLog(
                'sender send kind=$name key=${_keyText(key)} '
                'index=${header.index} number=${header.retry}',
              );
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
  /// its packets are still kept, every one with a copy of its own left
  /// ([DtpSent.hasCopiesLeft]), and it is not going now.
  bool canSendAgain(String messageId) =>
      !_going.contains(messageId) &&
      sent.values.any((s) => s.messageId == messageId && s.hasCopiesLeft);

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

  /// The user cancelled [key], coming in or incomplete: what came of it is
  /// dropped, and later copies of it are ignored ([DtpReassembler.cancel]).
  void cancel(DtpKey key) {
    if (reassembler?.cancel(key) != true) return;
    _changed = true;
    unawaited(_keep());
    onReceiving();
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
    RepairSettings.instance.removeListener(_onRepairSetting);
    for (final transfer in sent.values) {
      transfer.gather?.cancel();
    }
    _stopRepairs();
  }
}
