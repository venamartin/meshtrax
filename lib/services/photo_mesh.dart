import 'dart:async';
import 'dart:io' show File, Platform;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show ValueNotifier, kIsWeb, visibleForTesting;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:traxpix/traxpix.dart';
import 'package:traxproto/traxproto.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/path_helper.dart';
import '../helpers/reaction_helper.dart';
import '../l10n/app_localizations.dart';
import '../models/channel.dart';
import '../models/channel_datagram.dart';
import '../models/channel_message.dart';
import '../models/channel_request.dart';
import '../models/contact.dart';
import '../utils/app_logger.dart';
import 'channel_requests.dart';
import 'heard_service.dart';
import 'notification_service.dart';
import 'photo_kept.dart';
import 'photo_reassembler.dart';
import 'photo_repeats.dart';
import 'photo_rules.dart';
import 'photo_store.dart';

/// Why a photo couldn't be sent.
enum PhotoSendFailure { notConnected, noAnswer, refused, unheard }

class PhotoSendException implements Exception {
  final PhotoSendFailure failure;

  /// The radio's error code, for [PhotoSendFailure.refused].
  final int? code;

  const PhotoSendException(this.failure, [this.code]);

  /// Why the chat couldn't send a packet of the photo.
  factory PhotoSendException.from(ChannelPacketsFailed why) =>
      why.errorCode != null
      ? PhotoSendException(PhotoSendFailure.refused, why.errorCode)
      : PhotoSendException(
          why.unheard
              ? PhotoSendFailure.unheard
              : why.connected
              ? PhotoSendFailure.noAnswer
              : PhotoSendFailure.notConnected,
        );

  String text(AppLocalizations l10n) => switch (failure) {
    PhotoSendFailure.notConnected => l10n.photo_errorNotConnected,
    PhotoSendFailure.noAnswer => l10n.photo_errorNoAnswer,
    PhotoSendFailure.refused => l10n.photo_errorRefused(code ?? -1),
    PhotoSendFailure.unheard => l10n.photo_errorUnheard,
  };

  @override
  String toString() => 'PhotoSendException(${failure.name}, $code)';
}

/// What a photo of mine is doing while its packets go, for its chat row.
enum PhotoSendStep {
  /// It waits for the photo of mine before it to be done.
  waiting,

  /// Its packet goes, and is listened for.
  sending,

  /// Its packet goes again.
  again,

  /// One repeater passed its packet on: the observers are asked whether they
  /// heard it.
  observers,

  /// No repeater passed its packet on and no observer heard it, every time
  /// it went: it waits for a repeater that hears this radio.
  waitingForHearer,

  /// It couldn't be sent.
  failed,

  /// The user stopped it ([PhotoMesh.stopSending]).
  stopped,
}

/// [step] on [packet] of [packets] (from 1; the repair packet if [repair]),
/// and for a photo that failed, why. Of that packet: the [copies] heard so
/// far, and [passedOn] once a repeater was heard passing it on; its row shows
/// them while the photo goes (Martin, 2026-12-03).
typedef PhotoSendState = ({
  PhotoSendStep step,
  int packet,
  int packets,
  bool repair,
  Object? error,
  int copies,
  bool passedOn,
});

/// A photo being received, for the chat: [senderName]'s photo [key], with
/// [received] of its [total] data packets in. [lost] packets are known lost:
/// a later one came, or nothing came for [PhotoMesh.askSilence]. [canAsk]:
/// the rest can be asked for now. [asking]: a tap's ask waits its turn
/// ([PhotoMesh.askForRest]). [othersAsked]: others had asked for every
/// packet lost, so this phone waits for that answer. [asked]: how many this
/// phone asked for last. [incompleteSince]: when the chat said it was
/// incomplete, at the end of its window; its packets are kept, and the rest
/// can still be asked for from that line ([PhotoMesh.incompleteOf]).
typedef PhotoReceiving = ({
  ImageStreamKey key,
  String senderName,
  int received,
  int total,
  int lost,
  bool canAsk,
  bool asking,
  bool othersAsked,
  int asked,
  DateTime? incompleteSince,
});

/// A photo of mine, kept for [photoKeepFor] so the packets a receiver asks
/// for can go again.
class _SentPhoto {
  _SentPhoto({
    required this.messageId,
    required this.imgId,
    required this.idKey,
    required this.blobs,
    required this.hasRepair,
    required this.gap,
    required this.zeroHop,
    this.repeats,
  }) : sends = List.filled(blobs.length, 0);

  final String messageId;
  final int imgId;
  final String idKey;
  final List<Uint8List> blobs;
  final bool hasRepair;
  final Duration gap;
  final bool zeroHop;

  /// What repeaters passed on; null zero hop.
  final PhotoRepeats? repeats;

  /// When its first packet went.
  DateTime startedAt = DateTime.now();

  /// How many copies of each packet went: its own sends and the ones asked
  /// for alike.
  final List<int> sends;

  /// [packet] of this photo as it goes now: its retry byte counts every copy
  /// of it that went before, so no two copies are one packet on the air,
  /// which repeaters would pass on only once. Null once the byte's 16 counts
  /// were all used: a copy now would be one the repeaters already had.
  Uint8List? copy(Uint8List packet) {
    final index = parseImageChunkHeader(packet)?.index;
    if (index == null || index >= sends.length) return packet;
    if (sends[index] > 15) return null;
    return photoPacketAgain(packet, sends[index]);
  }

  /// When each packet last went again because it was asked for.
  final Map<int, DateTime> answered = {};

  /// Packets asked for, waiting for [PhotoMesh.askGather] to pass.
  int asked = 0;
  Timer? gather;

  /// Times packets went again because they were asked for.
  int rounds = 0;

  int get dataPackets => hasRepair ? blobs.length - 1 : blobs.length;

  /// As it is kept across a restart ([PhotoKept]): what the repeaters passed
  /// on is not, which only its first sending shows.
  Map<String, Object?> toJson() => {
    'm': messageId,
    'i': imgId,
    'c': idKey,
    'b': [for (final blob in blobs) PhotoKept.bytes(blob)],
    'r': hasRepair,
    'g': gap.inMilliseconds,
    'z': zeroHop,
    't': startedAt.millisecondsSinceEpoch,
    'n': rounds,
    's': sends,
  };

  static _SentPhoto? fromJson(Map<String, Object?> json) {
    if (json case {
      'm': final String messageId,
      'i': final int imgId,
      'c': final String idKey,
      'b': final List<Object?> blobs,
      'r': final bool hasRepair,
      'g': final int gap,
      'z': final bool zeroHop,
      't': final int startedAt,
      'n': final int rounds,
      's': final List<Object?> sends,
    }) {
      final packets = [for (final blob in blobs) PhotoKept.bytesOf(blob)];
      if (packets.contains(null) || sends.length != packets.length) return null;
      final photo =
          _SentPhoto(
              messageId: messageId,
              imgId: imgId,
              idKey: idKey,
              blobs: packets.cast<Uint8List>(),
              hasRepair: hasRepair,
              gap: Duration(milliseconds: gap),
              zeroHop: zeroHop,
            )
            ..startedAt = DateTime.fromMillisecondsSinceEpoch(startedAt)
            ..rounds = rounds;
      for (var i = 0; i < sends.length; i++) {
        photo.sends[i] = sends[i] is int ? sends[i]! as int : 0;
      }
      return photo;
    }
    return null;
  }
}

/// Photos run the model with LiteRT, which MeshTrax takes for iOS, macOS and
/// 64-bit Arm Android only (packages/traxpix_litert). iPhones with less than
/// 4 GB of memory can't rebuild a photo, so they get none
/// ([checkPhotoMemory]).
bool get photosSupported => _platformRunsPhotos && _enoughMemory;

final bool _platformRunsPhotos =
    !kIsWeb &&
    (Platform.isIOS ||
        Platform.isMacOS ||
        (Platform.isAndroid && Platform.version.contains('android_arm64')));

bool _enoughMemory = true;

/// A 4 GB iPhone reports a little under 4 GB, a 3 GB one about 2.9.
const int _minPhoneMemoryBytes = 3500 * 1000 * 1000;

/// The phone's memory as it reports it, from [checkPhotoMemory]; null on a
/// Mac, or when it didn't say.
int? photoPhoneMemoryBytes;

/// A phone sold with 8 GB reports about 7.5 GB or more, a 6 GB one about 5.9.
const int _autoEnlargeMemoryBytes = 7000 * 1000 * 1000;

/// Whether this phone may enlarge a photo 4x by itself as it opens full
/// screen: only with 8 GB of memory or more. Others enlarge on a tap.
bool get photoAutoEnlargeAllowed =>
    (photoPhoneMemoryBytes ?? 0) >= _autoEnlargeMemoryBytes;

/// Asks the phone how much memory it has. Call once at launch, before
/// anything asks [photosSupported].
Future<void> checkPhotoMemory() async {
  if (!_platformRunsPhotos) return;
  try {
    if (Platform.isIOS) {
      photoPhoneMemoryBytes = await const MethodChannel('meshtrax/storage')
          .invokeMethod<int>('physicalMemory');
    } else if (Platform.isAndroid) {
      for (final line in File('/proc/meminfo').readAsLinesSync()) {
        if (line.startsWith('MemTotal:')) {
          photoPhoneMemoryBytes =
              int.parse(line.split(RegExp(r'\s+'))[1]) * 1024;
          break;
        }
      }
    }
  } on Object catch (_) {}
  final total = photoPhoneMemoryBytes;
  if (Platform.isIOS && total != null && total < _minPhoneMemoryBytes) {
    _enoughMemory = false;
  }
}

String _hex4(int prefix) => prefix.toRadixString(16).padLeft(4, '0');

/// Files received photos in their channel's chat, and hands the chat the
/// photos of mine to send: traxpix makes the packets and rebuilds photos
/// from them, the chat sends them ([MeshCoreConnector.sendChannelPackets]).
/// One per app run, made at launch.
class PhotoMesh {
  static PhotoMesh? _instance;

  static PhotoMesh of(MeshCoreConnector connector) =>
      _instance ??= PhotoMesh._(connector);

  /// A fresh one for the next [of], for tests with a connector of their own.
  @visibleForTesting
  static void resetForTest() {
    _instance?.dispose();
    _instance = null;
    receiveWindow = photoReceiveWindow;
    PhotoKept.forgetForTest();
    sending.value = const {};
    receiving.value = const [];
  }

  /// Makes photo [imgId] of mine as if its first packet went [by] earlier.
  @visibleForTesting
  void ageSentPhotoForTest(int imgId, Duration by) {
    final photo = _sentPhotos[imgId]!;
    photo.startedAt = photo.startedAt.subtract(by);
    _changed = true;
  }

  /// How long a photo counts as coming in ([photoReceiveWindow]); tests
  /// shorten it.
  @visibleForTesting
  static Duration receiveWindow = photoReceiveWindow;

  /// The photos of mine whose packets are still going, by chat row, with
  /// what each is doing. One that failed stays, to say why.
  static final ValueNotifier<Map<String, PhotoSendState>> sending =
      ValueNotifier(const {});

  /// The photos being received, on every channel.
  static final ValueNotifier<List<PhotoReceiving>> receiving = ValueNotifier(
    const [],
  );

  /// How long without a packet before a photo's missing packets count as
  /// lost: longer than a sender spends on one packet under a message's rules.
  static Duration askSilence = const Duration(minutes: 3);

  /// How long after a photo's first packet its rest can be asked for
  /// ([photoAskWindow]): the receiver keeps what came, and the sender the
  /// photo, a little longer ([photoKeepFor]).
  static Duration askWithin = photoAskWindow;

  /// After asking, how long before the rest can be asked for again; and the
  /// least time between two answers of the same packet.
  static Duration askRest = const Duration(minutes: 2);

  /// After a tap on Ask for the rest, the ask waits between these two, at
  /// random, so that of the receivers missing the same packets one asks
  /// and the others hear it; tests shorten them.
  static Duration askWaitLeast = const Duration(seconds: 5);
  static Duration askWaitMost = const Duration(seconds: 30);
  static final math.Random _random = math.Random();

  /// How long the sender gathers what a photo's receivers ask for before
  /// the packets go again; tests shorten it.
  static Duration askGather = const Duration(seconds: 10);

  /// At most so many times a photo's packets go again because they were
  /// asked for: with a day to ask in, its receivers ask hours apart.
  static const int askRounds = 6;

  final MeshCoreConnector connector;
  ImageReassembler? _reassembler;
  int? _reassemblerPrefix;
  late final StreamSubscription<ChannelDatagram> _datagrams;
  final ImageIdAllocator _ids = ImageIdAllocator();

  /// The id my next photo gets once one is known, kept across restarts: a
  /// fresh start at random could land on one a receiver still holds.
  int? _nextId;

  int _takeImageId() {
    final id = _nextId ?? _ids.next();
    _nextId = (id + 1) & 0xFF;
    _changed = true;
    return id;
  }

  /// What this phone keeps across a restart ([PhotoKept]); null until read.
  PhotoKept? _kept;

  /// The radio whose kept photos are in hand, and its received ones still
  /// waiting for their channel to be known.
  String? _keptFor;
  List<Map<String, Object?>> _toRestore = const [];

  /// Something kept changed since it was last written.
  bool _changed = false;

  /// The reassembler only gives up on a photo when the next packet arrives,
  /// so this asks it every few seconds: an incomplete photo then shows
  /// [photoReceiveWindow] after its first packet, even when nothing else
  /// comes in.
  late final Timer _sweep;

  /// How long after its last packet went a photo through repeaters that no
  /// repeater carried waits for the observers' last answer before its time
  /// is given back; tests shorten it.
  @visibleForTesting
  static Duration? observerWaitOverride;

  /// Photos of mine handed to the chat and not done with yet.
  int _going = 0;

  bool _disposed = false;

  /// Whether a photo of mine still goes or is listened for; tests wait it
  /// out.
  @visibleForTesting
  bool get busy => _going > 0;

  /// Writes of what was heard to chat rows and records, one at a time.
  Future<void> _writes = Future<void>.value();
  final Set<PhotoRepeats> _toWrite = {};

  /// My photos whose packets can still be asked for, by image id.
  final Map<int, _SentPhoto> _sentPhotos = {};

  /// The photos being received whose rest I asked for: when, and how many
  /// packets; none when others had asked for them all.
  final Map<ImageStreamKey, ({DateTime at, int packets})> _asked = {};

  /// The photos being received whose asks wait their turn.
  final Set<ImageStreamKey> _asking = {};

  /// What others asked the senders of photos being received here for:
  /// when, and the packets, one bit each.
  final Map<ImageStreamKey, List<({DateTime at, int packets})>> _othersAsks =
      {};

  /// Whether channel data of [dataType] is a photo packet: TRAX and requests
  /// share the data type.
  static bool _isPhoto(int dataType, List<int> blob) =>
      dataType == meshTraxDataType &&
      MeshTraxKind.of(blob) == MeshTraxKind.photo;

  PhotoMesh._(this.connector) {
    _datagrams = connector.channelDatagrams.listen((d) {
      if (!_isPhoto(d.dataType, d.payload)) return;
      // Path length 0xFF: it came direct, which a photo does only zero hop.
      final hops = PathHelper.pathLenHops(d.pathLen);
      _ensureReassembler()?.addChunk(
        d.payload,
        channelIndex: d.channel.index,
        hops: hops < 0 ? 0 : hops,
      );
      _changed = true;
      _showReceiving();
    });
    // The radio's raw log too: there a photo sent through repeaters reaches
    // every radio along the way, not only the last. Packets heard both ways
    // arrive twice, which the reassembler ignores. The chat takes copies of
    // packets of mine it's still listening for before they get here.
    connector.onRawChannelData = (channelIndex, dataType, blob, path, width) {
      if (!_isPhoto(dataType, blob)) return;
      _ensureReassembler()?.addChunk(
        blob,
        channelIndex: channelIndex,
        hops: PathHelper.getHopCount(path, stride: width),
      );
      _changed = true;
      _showReceiving();
    };
    // A deleted photo message stops going, and takes its picture and bytes
    // with it.
    connector.onChannelMessageDeleted = (id) {
      unawaited(stopSending(id));
      // Its packets all gone, it isn't going: still, asks for it get no
      // answer (1.13.0 review: they went on being answered).
      _forgetSent(id);
      sending.value = Map.of(sending.value)..remove(id);
      unawaited(PhotoStore.instance.forget(id));
    };
    ChannelRequests.of(connector)
      ..register(ChannelRequestKind.photoPackets, _onPacketsAsked)
      ..overhear(ChannelRequestKind.photoPackets, _onPacketsOverheard);
    _sweep = Timer.periodic(
      const Duration(seconds: 5),
      (_) => unawaited(_tick()),
    );
    _loaded = PhotoKept.load().then((kept) {
      _kept = kept;
      _takeKept();
    });
  }

  /// What was kept across the last restart has been read.
  late final Future<void> _loaded;

  /// Every few seconds: photos past their window are said incomplete, mine
  /// past [photoKeepFor] are forgotten, and what changed is written.
  Future<void> _tick() {
    if (_reassembler?.evictExpired().isNotEmpty ?? false) _changed = true;
    _showReceiving();
    unawaited(nameUnknownSenders());
    final before = _sentPhotos.length;
    _sentPhotos.removeWhere(
      (_, p) => DateTime.now().difference(p.startedAt) >= photoKeepFor,
    );
    if (_sentPhotos.length != before) _changed = true;
    _takeKept();
    return _keep();
  }

  /// The sweep, now, once what was kept has been read.
  @visibleForTesting
  Future<void> sweepForTest() async {
    await _loaded;
    await _tick();
  }

  /// Closes the app as far as photos go: what is kept is written, and the
  /// next [of] reads it back.
  @visibleForTesting
  static Future<void> restartForTest() async {
    await _instance?.sweepForTest();
    _instance?.dispose();
    _instance = null;
    sending.value = const {};
    receiving.value = const [];
  }

  /// Takes back what this radio kept before the app was last closed: its
  /// next photo's id and the photos it sent at once, the photos it was
  /// receiving as their channels become known.
  void _takeKept() {
    final kept = _kept;
    final radio = connector.selfPublicKeyHex;
    if (kept == null || radio.isEmpty || _disposed) return;
    final now = DateTime.now();
    if (_keptFor != radio) {
      // Another radio now: its own photos and ids.
      if (_keptFor != null) {
        for (final photo in _sentPhotos.values) {
          photo.gather?.cancel();
        }
        _sentPhotos.clear();
        _nextId = null;
      }
      _keptFor = radio;
      _nextId ??= kept.nextId(radio);
      for (final json in kept.sent(radio)) {
        final photo = _SentPhoto.fromJson(json);
        if (photo != null && now.difference(photo.startedAt) < photoKeepFor) {
          _sentPhotos.putIfAbsent(photo.imgId, () => photo);
        }
      }
      _toRestore = kept.received(radio);
    }
    final reassembler = _ensureReassembler();
    if (_toRestore.isEmpty || reassembler == null) return;
    final waiting = <Map<String, Object?>>[];
    final held = <ImageHeld>[];
    for (final json in _toRestore) {
      final index = connector.channels
          .where((c) => c.idKey == json['c'])
          .firstOrNull
          ?.index;
      final photo = index == null ? null : _heldFromJson(json, index);
      if (index == null) {
        waiting.add(json);
      } else if (photo != null &&
          now.difference(photo.firstSeen) < photoKeepFor) {
        held.add(photo);
      }
    }
    _toRestore = waiting;
    if (held.isEmpty) return;
    reassembler.restore(held);
    _showReceiving();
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
        for (final photo in _reassembler?.held ?? const <ImageHeld>[])
          if (_channelOf(photo.key) case final channel?)
            _heldToJson(photo, channel.idKey),
      ],
      sent: [for (final photo in _sentPhotos.values) photo.toJson()],
      nextId: _nextId,
    );
  }

  static Map<String, Object?> _heldToJson(ImageHeld photo, String idKey) => {
    'p': photo.key.senderPrefix,
    'i': photo.key.imgId,
    'c': idKey,
    'n': photo.total,
    'b': {
      for (final MapEntry(:key, :value) in photo.bodies.entries)
        '$key': PhotoKept.bytes(value),
    },
    if (photo.parityBody case final parity?) 'r': PhotoKept.bytes(parity),
    'f': photo.firstSeen.millisecondsSinceEpoch,
    'l': photo.lastSeen.millisecondsSinceEpoch,
    'x': photo.highest,
    'h': ?photo.fewestHops,
    's': ?photo.incompleteSince?.millisecondsSinceEpoch,
    'd': ?photo.completedAt?.millisecondsSinceEpoch,
  };

  static ImageHeld? _heldFromJson(Map<String, Object?> json, int channelIndex) {
    DateTime? at(Object? ms) =>
        ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
    if (json case {
      'p': final int prefix,
      'i': final int imgId,
      'n': final int total,
      'b': final Map<String, Object?> bodies,
      'f': final int first,
      'l': final int last,
      'x': final int highest,
    }) {
      if (total < 1 || total > 15) return null;
      final data = <int, Uint8List>{};
      for (final MapEntry(:key, :value) in bodies.entries) {
        final index = int.tryParse(key);
        final body = PhotoKept.bytesOf(value);
        if (index == null || index < 0 || index >= total || body == null) {
          return null;
        }
        data[index] = body;
      }
      return ImageHeld(
        key: ImageStreamKey(
          senderPrefix: prefix,
          imgId: imgId,
          channelIndex: channelIndex,
        ),
        total: total,
        bodies: data,
        parityBody: PhotoKept.bytesOf(json['r']),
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

  /// The photos being received, for the chat ([receiving]).
  void _showReceiving() {
    final now = DateTime.now();
    final pending = _reassembler?.receiving ?? const <ImageReceiving>[];
    _asked.removeWhere((key, _) => !pending.any((r) => r.key == key));
    _othersAsks.removeWhere((key, _) => !pending.any((r) => r.key == key));
    receiving.value = [
      for (final r in pending)
        if (!connector.isSenderBlocked(_senderName(r.key.senderPrefix)))
          () {
            final lost = _lostBits(r, now);
            final asked = _asked[r.key];
            final resting = asked != null && now.difference(asked.at) < askRest;
            final asking = _asking.contains(r.key);
            return (
              key: r.key,
              senderName: _senderName(r.key.senderPrefix),
              received: r.received,
              total: r.total,
              lost: _bitCount(lost),
              canAsk:
                  lost != 0 &&
                  now.difference(r.firstSeen) < askWithin &&
                  !asking &&
                  !resting,
              asking: asking,
              othersAsked: resting && asked.packets == 0,
              asked: asked?.packets ?? 0,
              incompleteSince: r.incompleteSince,
            );
          }(),
    ];
  }

  /// The packets of photo [r] known lost by [now], one bit each: a missing
  /// one below the highest that came, as a sender finishes with a packet
  /// before the next; all that are missing once nothing came for
  /// [askSilence]. None while the repair packet may still come and rebuild
  /// the one lost.
  static int _lostBits(ImageReceiving r, DateTime now) {
    final silent = now.difference(r.lastSeen) >= askSilence;
    final lost = silent
        ? r.missing
        : r.missing & ((1 << r.highest.clamp(0, 16)) - 1);
    final repairMayCome = !r.hasParity && !silent;
    return repairMayCome && _bitCount(lost) <= 1 ? 0 : lost;
  }

  static DateTime _earlier(DateTime a, DateTime b) => a.isBefore(b) ? a : b;

  static int _bitCount(int bits) {
    var count = 0;
    for (var b = bits; b != 0; b &= b - 1) {
      count++;
    }
    return count;
  }

  static List<int> _bitIndexes(int bits) => [
    for (var i = 0; i < 16; i++)
      if (bits & (1 << i) != 0) i,
  ];

  /// The packets of [bits] as the log names them, from 1: "2, 3".
  static String _packetList(int bits) =>
      _bitIndexes(bits).map((i) => i + 1).join(', ');

  ImageReceiving? _receivingPhoto(ImageStreamKey key) =>
      _reassembler?.receiving.where((r) => r.key == key).firstOrNull;

  Channel? _channelOf(ImageStreamKey key) =>
      connector.channels.where((c) => c.index == key.channelIndex).firstOrNull;

  /// Asks the sender of photo [key], being received, for the packets known
  /// lost ([PhotoReceiving.lost]), with one request through the chat. The
  /// ask first waits [askWaitLeast] to [askWaitMost], at random, and then
  /// leaves out the packets others asked for within [askRest]
  /// ([_onPacketsOverheard]): their answer brings those. So of the
  /// receivers missing the same packets, about one asks. With every packet
  /// lost asked for already, nothing goes, and the rest can be asked for
  /// again after [askRest], as after an ask. False when nothing can be
  /// asked for, or the radio didn't take the ask.
  Future<bool> askForRest(ImageStreamKey key) async {
    if (_asking.contains(key)) return true;
    final r = _receivingPhoto(key);
    if (r == null ||
        _channelOf(key) == null ||
        _lostBits(r, DateTime.now()) == 0) {
      return false;
    }
    final spread = askWaitMost - askWaitLeast;
    final wait = spread > Duration.zero
        ? askWaitLeast + spread * _random.nextDouble()
        : askWaitLeast;
    _asking.add(key);
    _showReceiving();
    _log(
      'asking ${_hex4(key.senderPrefix)} for the rest of '
      '${idText(key.imgId)} in ${wait.inSeconds} s, unless someone else '
      'does first',
    );
    await Future<void>.delayed(wait);
    _asking.remove(key);
    if (_disposed) return true;
    final now = DateTime.now();
    final photo = _receivingPhoto(key);
    final channel = _channelOf(key);
    final lost = photo == null ? 0 : _lostBits(photo, now);
    // In whole by now, or given up on: nothing to ask.
    if (photo == null || lost == 0 || channel == null) {
      _showReceiving();
      return channel != null;
    }
    var others = 0;
    for (final a
        in _othersAsks[key] ?? const <({DateTime at, int packets})>[]) {
      if (now.difference(a.at) < askRest) others |= a.packets;
    }
    final mine = lost & ~others;
    _asked[key] = (at: now, packets: _bitCount(mine));
    _showReceiving();
    if (mine == 0) {
      _log(
        'someone asked ${_hex4(key.senderPrefix)} for packets '
        '${_packetList(lost)} of ${idText(key.imgId)}: waiting for that '
        'answer',
      );
      return true;
    }
    _log(
      'asking ${_hex4(key.senderPrefix)} for packets ${_packetList(mine)} of '
      '${idText(key.imgId)}'
      '${lost & others != 0 ? '; someone asked for ${_packetList(lost & others)}' : ''}',
    );
    try {
      final sent = await ChannelRequests.of(connector).send(
        channel,
        kind: ChannelRequestKind.photoPackets,
        asked: key.senderPrefix,
        body: photoPacketsRequest(
          imgId: key.imgId,
          total: photo.total,
          missing: mine,
        ),
      );
      if (sent != null) return true;
    } on ChannelPacketsFailed catch (why) {
      _log('could not ask for the rest of ${idText(key.imgId)}: $why');
    }
    // Nothing went, so the rest can be asked for again at once.
    _asked.remove(key);
    _showReceiving();
    return false;
  }

  /// Another receiver on [channel] asked the sender of a photo coming in
  /// here too for some of its packets: an ask of mine leaves those to that
  /// answer ([askForRest]).
  void _onPacketsOverheard(Channel channel, ChannelRequest request) {
    final asked = readPhotoPacketsRequest(request.body);
    if (asked == null) return;
    final key = ImageStreamKey(
      senderPrefix: request.asked,
      imgId: asked.imgId,
      channelIndex: channel.index,
    );
    final photo = _receivingPhoto(key);
    if (photo == null || photo.total != asked.total) return;
    final now = DateTime.now();
    (_othersAsks[key] ??= [])
      ..removeWhere((a) => now.difference(a.at) >= askRest)
      ..add((at: now, packets: asked.missing));
    _log(
      '${_hex4(request.asker)} asked ${_hex4(request.asked)} for packets '
      '${_packetList(asked.missing)} of ${idText(asked.imgId)}',
    );
  }

  /// A receiver on [channel] asks for packets of a photo of mine: they go
  /// again once [askGather] has passed, gathered with any other asks for
  /// it, each at most once per [askRest] and in at most [askRounds] rounds,
  /// while the receivers still keep the rest ([photoKeepFor]).
  void _onPacketsAsked(Channel channel, ChannelRequest request) {
    final asked = readPhotoPacketsRequest(request.body);
    final photo = asked == null ? null : _sentPhotos[asked.imgId];
    if (asked == null ||
        photo == null ||
        photo.idKey != channel.idKey ||
        photo.dataPackets != asked.total ||
        DateTime.now().difference(photo.startedAt) >= photoKeepFor) {
      return;
    }
    final wanted = asked.missing & ((1 << photo.blobs.length) - 1);
    if (wanted == 0) return;
    _log(
      '${_hex4(request.asker)} asked for packets ${_packetList(wanted)} of '
      '${idText(photo.imgId)}',
    );
    photo.asked |= wanted;
    photo.gather ??= Timer(askGather, () => _answer(photo, channel));
  }

  /// Sends again the packets of [photo] its receivers asked for, in their
  /// turn after any photo still going, each with its retry byte counting the
  /// copies before it ([_SentPhoto.copy]). Each follows a channel text's
  /// rules, as the photo's own packets do: no repeat heard, it goes again,
  /// while the receivers still keep the photo.
  void _answer(_SentPhoto photo, Channel channel) {
    photo.gather = null;
    final now = DateTime.now();
    final indexes = [
      for (final i in _bitIndexes(photo.asked))
        if (photo.answered[i] == null ||
            now.difference(photo.answered[i]!) >= askRest)
          i,
    ];
    photo.asked = 0;
    if (indexes.isEmpty ||
        _disposed ||
        now.difference(photo.startedAt) >= photoKeepFor) {
      return;
    }
    if (photo.rounds >= askRounds) {
      _log('${idText(photo.imgId)} was asked for too often: not sent again');
      return;
    }
    photo.rounds++;
    _changed = true;
    for (final i in indexes) {
      photo.answered[i] = now;
    }
    _log(
      'sending packets ${indexes.map((i) => i + 1).join(', ')} of '
      '${idText(photo.imgId)} again, as asked',
    );
    unawaited(
      connector
          .sendChannelPackets(
            channel: channel,
            groupId: '${photo.messageId}-asked${photo.rounds}',
            dataType: meshTraxDataType,
            packets: [for (final i in indexes) photo.blobs[i]],
            again: (packet, _) => photo.copy(packet),
            same: samePhotoPacket,
            gap: photo.gap,
            zeroHop: photo.zeroHop,
            // As long as a photo's own packets may go again, from now,
            // however long the answer waits its turn behind other groups
            // (1.13.0 review), and never past its receivers' keeping it.
            againUntil: _earlier(
              now.add(photoReceiveWindow * 0.75),
              photo.startedAt.add(photoKeepFor),
            ),
            onPacket: (n, step) {
              if (step == ChannelPacketStep.sending ||
                  step == ChannelPacketStep.again) {
                photo.sends[indexes[n]]++;
              }
            },
            onCopy: photo.repeats == null || _disposed
                ? null
                : (n, path, width) =>
                      _heardOwnPacket(photo.repeats!, indexes[n], path, width),
          )
          .catchError(
            (Object e) => _log('could not send ${idText(photo.imgId)} again: $e'),
          ),
    );
  }

  /// A repeater passed on packet [index] of photo [sent] of mine, heard
  /// through [path]. Its first repeater heard this radio directly, which
  /// Pathfinder hears of as of a channel text's echo, once per photo per
  /// first repeater: never that a packet was not passed on.
  void _heardOwnPacket(
    PhotoRepeats sent,
    int index,
    Uint8List path,
    int width,
  ) {
    // Repeaters count by their codes, over every repeater in the path, as
    // for a channel text's copies; one that moves with the user doesn't.
    final repeaters = {
      for (final hop in PathHelper.getHops(path, stride: width))
        if (connector.isCarRepeater?.call(hop, width) != true)
          PathHelper.hopHex(hop),
    };
    sent.note(index, path, width, repeaters: repeaters);
    if (sent.firstThrough(path, width)) {
      connector.onOwnEchoHeard?.call(path, width);
    }
    _showRepeats(sent);
    // The row shows the packet going; a late copy of an earlier one counts
    // for the photo only.
    final going = sending.value[sent.messageId];
    if (going != null &&
        going.packet == index + 1 &&
        isSending(sent.messageId)) {
      _say(
        sent.messageId,
        going.step,
        packet: going.packet,
        packets: going.packets,
        repair: going.repair,
        sent: sent,
      );
    }
  }

  /// Puts what was heard of [sent] on its chat row and record. Writes go one
  /// at a time, each with the latest.
  void _showRepeats(PhotoRepeats sent) {
    if (!_toWrite.add(sent)) return;
    _writes = _writes.then((_) async {
      _toWrite.remove(sent);
      final id = sent.messageId;
      await PhotoStore.instance.notePassedOn(id, sent.passedOnCount);
      await connector.recordOwnRepeats(
        id,
        copies: sent.copies,
        paths: sent.paths,
        pathHashSize: sent.pathHashSize,
        delivered: sent.complete,
      );
    }).catchError((Object e) => _log('could not note the repeats: $e'));
  }

  /// Where the photo rules apply, a photo through repeaters that no repeater
  /// was heard carrying at all, not even a car repeater or a packet sent
  /// again, gives back its time ([photoGapRepeaters]) when a repeater was
  /// heard in the last minute: this radio hears repeaters, so none carried
  /// it. Where observers are asked about it, only once their last answer is
  /// in, and only if none heard it.
  void _giveBackIfNotCarried(PhotoRepeats sent, int imgId) {
    final counted = sent.counted;
    if (counted == null ||
        sent.copies > 0 ||
        !connector.repeaterHeardWithin(photoUncarriedRepeaterWindow)) {
      return;
    }
    void giveBack() {
      if (HeardService.instance.heardBy(sent.messageId)?.isNotEmpty ?? false) {
        _log('an observer heard ${idText(imgId)}: its time through repeaters stays');
        return;
      }
      _log(
        'no repeater carried ${idText(imgId)}, and one was heard in the last '
        'minute: its time through repeaters is given back',
      );
      unawaited(notePhotoNotCarried(counted.radio, counted.at));
    }

    final last = sent.lastSentAt;
    if (last == null || !HeardService.instance.asksAboutPhoto(sent.messageId)) {
      giveBack();
      return;
    }
    final wait = last
        .add(
          observerWaitOverride ??
              HeardService.instance.lastAsk + const Duration(seconds: 5),
        )
        .difference(DateTime.now());
    Timer(wait.isNegative ? Duration.zero : wait, giveBack);
  }

  /// The app's language, for the chat lines photos are filed as.
  static AppLocalizations get _l10n =>
      lookupAppLocalizations(NotificationService().locale);

  /// "3a": how the chat names photo [imgId]. Up to 1.13.0 it was "#3a",
  /// which the chat drew as a hashtag channel (owner, 2026-12-05).
  static String idText(int imgId) => imgId.toRadixString(16).padLeft(2, '0');

  /// The packet hash the chat line of a photo reported incomplete at [at] is
  /// filed under ([_fileIncomplete]).
  static String _incompleteHash(ImageStreamKey key, DateTime at) =>
      'photo-incomplete:${key.senderPrefix.toRadixString(16)}:${key.imgId}:'
      '${at.millisecondsSinceEpoch}';

  /// Whether [message] is the chat line of a photo that came incomplete.
  static bool isIncompleteLine(ChannelMessage message) =>
      message.packetHash?.startsWith('photo-incomplete:') ?? false;

  /// The photo whose "incomplete" line [message] is, while its packets are
  /// still kept, of [receiving]: its rest can be asked for from the line.
  static PhotoReceiving? incompleteOf(
    ChannelMessage message,
    List<PhotoReceiving> receiving,
  ) {
    final hash = message.packetHash;
    if (!isIncompleteLine(message)) return null;
    for (final r in receiving) {
      final since = r.incompleteSince;
      if (since != null &&
          r.key.channelIndex == message.channelIndex &&
          _incompleteHash(r.key, since) == hash) {
        return r;
      }
    }
    return null;
  }

  /// What the chat shows for a photo that didn't arrive whole: quietly, with
  /// no retry and nothing partial. Counts the repair packet, which MeshTrax
  /// always sends, as the senders' screen does. The photo's id keeps two such
  /// lines from one sender apart (see [_text]).
  static String incompleteText(
    AppLocalizations l10n,
    ImageReassemblyFailure f,
  ) {
    if (f.isCorrupt) return l10n.photo_needsNewer(idText(f.key.imgId));
    // The repair packet is the sender's choice, so it counts once it came.
    final repair = f.hadParity ? 1 : 0;
    return l10n.photo_incomplete(
      idText(f.key.imgId),
      f.receivedDataChunks + repair,
      f.total + repair,
    );
  }

  /// Companion firmware 1.15 (version code 11) added channel datagrams.
  bool get radioSupportsPhotos => (connector.firmwareVerCode ?? 0) >= 11;

  /// The reassembler for this radio's own sender prefix, made again when the
  /// radio changes; null while the radio's key is unknown.
  ImageReassembler? _ensureReassembler() {
    final prefix = senderPrefixFromKey(connector.selfPublicKey);
    if (prefix == null) return null;
    if (_reassembler == null || _reassemblerPrefix != prefix) {
      _reassemblerPrefix = prefix;
      _reassembler = ImageReassembler(
        selfPrefix: prefix,
        ttl: receiveWindow,
        onImage: (r) {
          unawaited(_fileReceived(r));
          // The rest came after the chat said it was incomplete: that line
          // goes, the photo takes its place.
          if (r.incompleteSince case final since?) {
            unawaited(
              connector.removePhotoLine(
                channelIndex: r.key.channelIndex,
                packetHash: _incompleteHash(r.key, since),
              ),
            );
          }
          _log(
            'received from ${_hex4(r.key.senderPrefix)} on channel '
            '${r.key.channelIndex}: ${r.data.length} bytes, '
            '${r.chunkCount} packets'
            '${r.recoveredWithParity ? ', one lost packet rebuilt from the repair packet' : ''}',
          );
        },
        onFailed: (f) {
          unawaited(_fileIncomplete(f));
          _log(
            'incomplete photo from ${_hex4(f.key.senderPrefix)}: '
            '${f.receivedDataChunks} of ${f.total} data packets'
            '${f.hadParity ? ' plus the repair packet' : ''} (${f.reason.name})',
          );
        },
      );
    }
    return _reassembler;
  }

  /// Contacts saved and heard at the last look for photos' senders
  /// ([nameUnknownSenders]).
  int _contactsSeen = -1;

  /// Photos filed under "Node xxxx" take their sender's name once a node
  /// with that key prefix is known, at launch and when one is added: the
  /// sender's advert can come after their photo (field, 2026-12-04).
  @visibleForTesting
  Future<void> nameUnknownSenders() async {
    final saved = connector.contacts;
    final heard = connector.discoveredContacts;
    if (saved.length + heard.length == _contactsSeen) return;
    _contactsSeen = saved.length + heard.length;
    await connector.renamePhotoSenders(
      _l10n.photo_unknownSender('%'),
      (prefix, filedAs) => filedAs == _l10n.photo_unknownSender(_hex4(prefix))
          ? nodeNameFor(prefix, saved: saved, heard: heard)
          : null,
    );
  }

  /// The node whose public key starts with [prefix], else "Node xxxx".
  String _senderName(int prefix) =>
      nodeNameFor(
        prefix,
        saved: connector.contacts,
        heard: connector.discoveredContacts,
      ) ??
      _l10n.photo_unknownSender(_hex4(prefix));

  /// The name of the node whose key starts with [prefix]: a saved contact
  /// first, else one heard advertising but never saved (a photo carries no
  /// name, only the prefix). Null when neither has it.
  @visibleForTesting
  static String? nodeNameFor(
    int prefix, {
    required Iterable<Contact> saved,
    required Iterable<Contact> heard,
  }) {
    for (final c in [...saved, ...heard]) {
      if (senderPrefixFromKey(c.publicKey) == prefix) return c.name;
    }
    return null;
  }

  /// Whether a chat message is a photo's entry: its packet hash says so, in
  /// any language (see [_fileReceived] and [sendPhoto]).
  static bool isPhotoMessage(ChannelMessage message) =>
      message.packetHash?.startsWith('photo:') ?? false;

  /// "📷 Photo #3a": the photo's own id keeps two photos from one sender
  /// within five minutes from being merged as one message heard twice.
  static String _text(int imgId, String? tag) => tag == null
      ? _l10n.photo_message(idText(imgId))
      : _l10n.photo_messageWithTag(idText(imgId), tag);

  /// Files a received photo in its channel's chat.
  Future<void> _fileReceived(ImageReassemblyResult r) async {
    final prefix = r.key.senderPrefix;
    final sender = _senderName(prefix);
    // A blocked sender's photos are not kept at all, not just hidden.
    if (connector.isSenderBlocked(sender)) {
      _log('dropped a photo from blocked $sender');
      return;
    }
    final parts = photoPayloadParts(
      r.data,
      hasExtras: r.metadata?.hasExtras ?? false,
    );
    // A photo of a later version than this build reads never gets here: the
    // reassembler gives it up, and it says the photo needs a newer MeshTrax.
    if (parts == null) {
      await connector.ingestPhotoMessage(
        channelIndex: r.key.channelIndex,
        senderName: sender,
        text: _l10n.photo_unreadable(idText(r.key.imgId)),
        isOutgoing: false,
        hops: r.fewestHops,
        packetHash:
            'photo-unreadable:${prefix.toRadixString(16)}:${r.key.imgId}:'
            '${DateTime.now().millisecondsSinceEpoch}',
        notify: false,
      );
      return;
    }
    final messageId = await connector.ingestPhotoMessage(
      channelIndex: r.key.channelIndex,
      senderName: sender,
      text: _text(r.key.imgId, parts.extras.tag),
      isOutgoing: false,
      hops: r.fewestHops,
      packetHash:
          'photo:${prefix.toRadixString(16)}:${r.key.imgId}:'
          '${DateTime.now().millisecondsSinceEpoch}:'
          '${ReactionHelper.computePhotoHash(r.data)}',
    );
    if (messageId == null) return;
    await PhotoStore.instance.save(
      PhotoRecord(
        messageId: messageId,
        bytes: parts.bitstream.length,
        packets: r.chunkCount + (r.recoveredWithParity ? 1 : 0),
        outgoing: false,
        recoveredWithParity: r.recoveredWithParity,
        tag: parts.extras.tag,
        position: parts.extras.position,
        subjectOnly: parts.extras.subjectOnly,
      ),
      parts.bitstream,
    );
    if (PhotoStore.instance.rebuildAutomatically) {
      PhotoStore.instance.rebuildAutomaticallyWhenInFront(messageId);
    }
  }

  /// Files a photo that didn't arrive whole in its channel's chat, quietly.
  Future<void> _fileIncomplete(ImageReassemblyFailure f) async {
    final prefix = f.key.senderPrefix;
    final sender = _senderName(prefix);
    if (connector.isSenderBlocked(sender)) return;
    await connector.ingestPhotoMessage(
      channelIndex: f.key.channelIndex,
      senderName: sender,
      text: incompleteText(_l10n, f),
      isOutgoing: false,
      hops: f.fewestHops,
      packetHash: _incompleteHash(f.key, f.expiredAt),
      notify: false,
    );
  }

  /// Files a coded photo in the chat as mine, with the sender's preview as
  /// its picture (what the receivers will see), and hands its packets to the
  /// chat to send ([MeshCoreConnector.sendChannelPackets]): as the channel
  /// sends its messages, or zero hop (always on a Nearby only channel), with
  /// the sender's [tag] and [position] if any and a repair packet if
  /// [repairPacket]. Returns once the photo is in the chat; [sending] says
  /// how its packets go. Sent through repeaters, its row shows Delivered
  /// once a repeater was heard passing on every packet the receivers need.
  Future<void> sendPhoto(
    Uint8List bitstream,
    int channelIndex, {
    String? tag,
    PhotoPosition? position,
    bool subjectOnly = false,
    List<double>? subjectBox,
    bool zeroHop = false,
    bool repairPacket = true,
    Uint8List? previewPng,
  }) async {
    final prefix = senderPrefixFromKey(connector.selfPublicKey);
    final channel = connector.channels
        .where((c) => c.index == channelIndex)
        .firstOrNull;
    if (prefix == null || channel == null || !connector.isConnected) {
      throw const PhotoSendException(PhotoSendFailure.notConnected);
    }
    final extras = PhotoExtras(
      tag: tag,
      position: position,
      subjectOnly: subjectOnly,
    );
    final goesZeroHop = zeroHop || connector.isNearbyOnlyChannel(channelIndex);
    final payload = photoPayload(bitstream, extras);
    final chunks = buildImageChunks(
      payload: payload,
      metadata: ImageStreamMetadata(
        rate: ImageCodecRatePoint.ft8,
        hasExtras: !extras.isEmpty,
      ),
      senderPrefix: prefix,
      imgId: _takeImageId(),
      parity: repairPacket,
    );
    final senderName = connector.selfName ?? 'Me';
    final messageId = await connector.ingestPhotoMessage(
      channelIndex: channelIndex,
      senderName: senderName,
      text: _text(chunks.imgId, extras.sentTag),
      isOutgoing: true,
      packetHash: 'photo:own:${chunks.imgId}:'
          '${DateTime.now().millisecondsSinceEpoch}:'
          '${ReactionHelper.computePhotoHash(payload)}',
      messageId: _ownRowId(DateTime.now(), senderName, chunks.imgId),
    );
    if (messageId == null) return;
    // Before the record, so the row never shows unheard while it goes.
    connector.waitForRepeats(messageId, waiting: true);
    _say(messageId, PhotoSendStep.waiting);
    await PhotoStore.instance.save(
      PhotoRecord(
        messageId: messageId,
        bytes: bitstream.length,
        packets: chunks.blobs.length,
        outgoing: true,
        tag: extras.sentTag,
        position: position,
        packetsPassedOn: goesZeroHop ? null : 0,
        subjectOnly: subjectOnly,
        subjectBox: subjectBox,
      ),
      bitstream,
      png: previewPng,
    );
    final gap = photoGapFor(
      payload.length,
      zeroHop: goesZeroHop,
      repairPacket: repairPacket,
      airtimeMs: connector.estimatePacketAirtimeMs,
      shared: photoRulesApply(connector.currentFreqHz),
    );
    _going++;
    unawaited(
      _send(channel, chunks, messageId, gap, zeroHop: goesZeroHop).whenComplete(
        () => _going--,
      ),
    );
  }

  /// Whether photo [messageId] of mine has packets still to go, or waits its
  /// turn.
  static bool isSending(String messageId) => switch (sending.value[messageId]
      ?.step) {
    null || PhotoSendStep.failed || PhotoSendStep.stopped => false,
    _ => true,
  };

  /// Stops photo [messageId] of mine while it goes or waits its turn: no
  /// more of its packets go, none its receivers ask for either, and its row
  /// says it was stopped and is marked not sent.
  Future<void> stopSending(String messageId) async {
    if (!isSending(messageId)) return;
    _forgetSent(messageId);
    connector.stopChannelPackets(messageId);
    _say(messageId, PhotoSendStep.stopped);
    connector.waitForRepeats(messageId, waiting: false);
    await connector.failOwnSend(messageId);
  }

  /// Photo [messageId] of mine answers no more asks: its answers going stop,
  /// and later asks for it are left alone.
  void _forgetSent(String messageId) {
    for (final photo in [..._sentPhotos.values]) {
      if (photo.messageId != messageId) continue;
      _sentPhotos.remove(photo.imgId);
      _changed = true;
      photo.gather?.cancel();
      for (var round = 1; round <= photo.rounds; round++) {
        connector.stopChannelPackets('$messageId-asked$round');
      }
    }
  }

  /// The id the chat row of photo [imgId] of mine gets: unique as any row's
  /// id is ([ChannelMessage.messageId]), from the time, the sender and the
  /// photo. The chat sends its packets under it, and the observer server is
  /// asked about them by it.
  static String _ownRowId(DateTime at, String sender, int imgId) =>
      '${at.millisecondsSinceEpoch}_${sender.hashCode}_photo'
      '${imgId.toRadixString(16)}';

  /// What photo [messageId] of mine is doing, for its chat row, with what
  /// [sent] heard of its [packet].
  static void _say(
    String messageId,
    PhotoSendStep step, {
    int packet = 0,
    int packets = 0,
    bool repair = false,
    Object? error,
    PhotoRepeats? sent,
  }) {
    sending.value = {
      ...sending.value,
      messageId: (
        step: step,
        packet: packet,
        packets: packets,
        repair: repair,
        error: error,
        copies: packet == 0 ? 0 : sent?.copiesOf(packet - 1) ?? 0,
        passedOn: packet > 0 && (sent?.passedOn(packet - 1) ?? false),
      ),
    };
  }

  /// Hands photo [chunks], filed as [messageId] on [channel], to the chat,
  /// which sends its packets one at a time on a channel message's terms; a
  /// packet sent again has its retry byte bumped ([photoPacketAgain]), so
  /// every repeater passes it on, and goes only while the receivers keep the
  /// rest ([photoReceiveWindow]). Says on the row what each packet does,
  /// notes the copies repeaters passed on, and once the chat stops listening
  /// for them, leaves the row as it is.
  Future<void> _send(
    Channel channel,
    ImageChunkSet chunks,
    String messageId,
    Duration gap, {
    required bool zeroHop,
  }) async {
    final packets = chunks.blobs.length;
    final sent = zeroHop
        ? null
        : PhotoRepeats(
            packets: packets,
            hasRepair: chunks.hasParity,
            messageId: messageId,
          );
    final photo = _sentPhotos[chunks.imgId] = _SentPhoto(
      messageId: messageId,
      imgId: chunks.imgId,
      idKey: channel.idKey,
      blobs: chunks.blobs,
      hasRepair: chunks.hasParity,
      gap: gap,
      zeroHop: zeroHop,
      repeats: sent,
    );
    _changed = true;
    final sw = Stopwatch();
    try {
      await connector.sendChannelPackets(
        channel: channel,
        groupId: messageId,
        dataType: meshTraxDataType,
        packets: chunks.blobs,
        again: (packet, _) => photo.copy(packet),
        same: samePhotoPacket,
        gap: gap,
        zeroHop: zeroHop,
        againWithin: photoReceiveWindow * 0.75,
        onPacket: (index, step) {
          if (step == ChannelPacketStep.sending ||
              step == ChannelPacketStep.again) {
            photo.sends[index]++;
          }
          if (_disposed) return;
          final repair = chunks.hasParity && index == packets - 1;
          switch (step) {
            case ChannelPacketStep.sending || ChannelPacketStep.again:
              if (index == 0 && step == ChannelPacketStep.sending) {
                photo.startedAt = DateTime.now();
                sw.start();
                if (sent != null) unawaited(_count(sent));
              }
              sent?.lastSentAt = DateTime.now();
              _say(
                messageId,
                step == ChannelPacketStep.sending
                    ? PhotoSendStep.sending
                    : PhotoSendStep.again,
                packet: index + 1,
                packets: packets,
                repair: repair,
                sent: sent,
              );
            case ChannelPacketStep.waiting:
              _say(
                messageId,
                PhotoSendStep.observers,
                packet: index + 1,
                packets: packets,
                repair: repair,
                sent: sent,
              );
            case ChannelPacketStep.waitingForHearer:
              _log(
                '${idText(chunks.imgId)}: packet ${index + 1} of $packets '
                'waits for a repeater that hears this radio',
              );
              _say(
                messageId,
                PhotoSendStep.waitingForHearer,
                packet: index + 1,
                packets: packets,
                repair: repair,
                sent: sent,
              );
            case ChannelPacketStep.done:
              if (index == packets - 1) {
                sending.value = Map.of(sending.value)..remove(messageId);
                _log(
                  'sent ${idText(chunks.imgId)} on channel ${channel.index} as '
                  '$packets packets ${zeroHop ? 'zero hop' : 'as a flood'}, '
                  '${gap.inMilliseconds} ms apart or more, in '
                  '${sw.elapsedMilliseconds} ms',
                );
              }
          }
        },
        onCopy: sent == null
            ? null
            : (index, path, width) => _heardOwnPacket(sent, index, path, width),
      );
    } on ChannelPacketsStopped {
      _log('stopped sending ${idText(chunks.imgId)}');
      return;
    } on ChannelPacketsFailed catch (why) {
      _log('could not send ${idText(chunks.imgId)}: $why');
      _say(messageId, PhotoSendStep.failed, error: PhotoSendException.from(why));
      await connector.failOwnSend(messageId);
      connector.waitForRepeats(messageId, waiting: false);
      // No repeater heard this radio: nothing carried it, and its time
      // through repeaters is given back as any such photo's is (1.13.0
      // review: since #491 it stayed, and held the next photo 20 minutes).
      if (why.unheard && sent != null) {
        _giveBackIfNotCarried(sent, chunks.imgId);
      }
      return;
    }
    if (_disposed) return;
    if (sent == null) {
      connector.waitForRepeats(messageId, waiting: false);
      return;
    }
    _log(
      'repeaters passed on ${sent.passedOnCount} of $packets packets of '
      '${idText(chunks.imgId)}; copies heard: ${sent.copies}',
    );
    _giveBackIfNotCarried(sent, chunks.imgId);
    _showRepeats(sent);
    _writes = _writes.then(
      (_) => connector.waitForRepeats(messageId, waiting: false),
    );
  }

  /// Where the photo rules apply ([photoRulesApply]), a photo through
  /// repeaters of more than one packet counts against them from its first
  /// packet ([notePhotoSent]).
  Future<void> _count(PhotoRepeats sent) async {
    if (!photoRulesApply(connector.currentFreqHz) ||
        photoGapRepeaters(sent.packets) <= Duration.zero) {
      return;
    }
    final counted = (radio: connector.selfPublicKeyHex, at: DateTime.now());
    sent.counted = counted;
    await notePhotoSent(counted.radio, counted.at, packets: sent.packets);
  }

  void _log(String line) => appLogger.info(line, tag: 'Photos');

  void dispose() {
    _disposed = true;
    _datagrams.cancel();
    _sweep.cancel();
    for (final photo in _sentPhotos.values) {
      photo.gather?.cancel();
    }
  }
}
