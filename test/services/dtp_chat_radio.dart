import 'dart:async';
import 'dart:typed_data';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_datagram.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:traxdtp/traxdtp.dart';

/// The channel a [ChatRadio] has.
final chatChannel = Channel(index: 2, name: 'Trip', psk: Uint8List(16));

/// A chat row a [ChatRadio] filed; [readable]: what its card read the
/// moment it was filed.
typedef Filed = ({
  String id,
  String sender,
  String text,
  bool outgoing,
  String hash,
  int channel,
  Object? readable,
});

/// A radio for the kinds of transfer filed in chats (Trex, voice notes):
/// it files rows, sends packets as the chat would and says what happened,
/// and hands out what tests make it hear.
class ChatRadio extends MeshCoreConnector {
  final filed = <Filed>[];

  /// What the row's card would read the moment the row is filed.
  late Future<Object?> Function(String id) cardReads;
  final sent = <List<Uint8List>>[];
  final groups = <String>[];

  /// The retry count of every copy handed over.
  final retries = <int>[];

  /// Every copy the radio took, as it went, by group: a packet whose
  /// [again] gave nothing didn't go.
  final went = <List<Uint8List>>[];

  /// When each group was handed over.
  final wentAt = <DateTime>[];

  /// Whether each group went once ([sendChannelPackets]'s once).
  final once = <bool>[];
  bool? delivered;

  /// Each packet sent is heard back through one repeater.
  var repeated = false;

  /// How long each packet takes, sent to done with.
  Duration packetTime = Duration.zero;

  /// The next sending stops with the radio gone, after its first packet.
  var failNext = false;

  /// While set, the radio's OK for each packet handed over waits for it.
  Completer<void>? holdOk;

  /// The radio hears others until then: the air is quiet from it on.
  DateTime? quietAt;
  @override
  Duration get channelQuietIn {
    final left = quietAt?.difference(DateTime.now()) ?? Duration.zero;
    return left.isNegative ? Duration.zero : left;
  }

  final markedSent = <String>[];

  /// Rows filed without a notification.
  final quiet = <String>[];
  final blocked = <String>{};
  var saved = <Contact>[];
  var radioName = 'Me';
  var firmware = 11;
  Uint8List? Function(Uint8List, int)? again;
  bool Function(Uint8List, Uint8List)? same;
  final datagrams = StreamController<ChannelDatagram>.broadcast();

  @override
  Stream<ChannelDatagram> get channelDatagrams => datagrams.stream;

  /// Its channels: [chatChannel] unless a test edits the slot.
  var radioChannels = [chatChannel];
  @override
  List<Channel> get channels => radioChannels;

  /// Times a repeater was known to hear this radio.
  var repeaterHeard = 0;
  @override
  void noteRepeaterHeardThisRadio() => repeaterHeard++;
  @override
  Uint8List? get selfPublicKey => Uint8List.fromList([0xAA, 0xBB, 1, 2]);
  @override
  String get selfPublicKeyHex => 'aabb0102';
  @override
  int? get firmwareVerCode => firmware;
  @override
  bool isSenderBlocked(String senderName) => blocked.contains(senderName);
  @override
  List<Contact> get contacts => saved;
  @override
  String? get selfName => radioName;
  @override
  bool get isConnected => true;

  /// The channel is Nearby only: its packets go zero hop.
  var nearbyOnly = false;
  @override
  bool isNearbyOnlyChannel(int channelIndex) => nearbyOnly;

  /// A full packet's airtime.
  var airtimeMs = 400;
  @override
  int estimatePacketAirtimeMs(int bytes) => airtimeMs;
  @override
  void waitForRepeats(String messageId, {required bool waiting}) {}

  @override
  Future<String?> ingestPhotoMessage({
    required int channelIndex,
    required String senderName,
    required String text,
    required bool isOutgoing,
    required String packetHash,
    int? hops,
    bool notify = true,
    String? messageId,
  }) async {
    final id = messageId ?? 'row${filed.length + 1}';
    if (!notify) quiet.add(id);
    filed.add((
      id: id,
      sender: senderName,
      text: text,
      outgoing: isOutgoing,
      hash: packetHash,
      channel: channelIndex,
      readable: await cardReads(id),
    ));
    return id;
  }

  /// The rows filed so far stand for the chat's: a transfer's sender prefix
  /// follows its kind in its packet hash, after "incomplete" on one filed
  /// incomplete.
  @override
  Future<int> renameUnknownSenders(
    Iterable<String> likes,
    String? Function(int prefix, String filedAs) rename,
  ) async {
    var renamed = 0;
    for (var i = 0; i < filed.length; i++) {
      final row = filed[i];
      final prefix = int.tryParse(
        row.hash
            .split(':')
            .skip(1)
            .firstWhere((f) => f != 'incomplete', orElse: () => ''),
      );
      final name = prefix == null ? null : rename(prefix, row.sender);
      if (name == null) continue;
      filed[i] = (
        id: row.id,
        sender: name,
        text: row.text,
        outgoing: row.outgoing,
        hash: row.hash,
        channel: row.channel,
        readable: row.readable,
      );
      renamed++;
    }
    return renamed;
  }

  @override
  Future<void> sendChannelPackets({
    required Channel channel,
    required String groupId,
    required int dataType,
    required List<Uint8List> packets,
    Uint8List? Function(Uint8List packet, int sendsBefore)? again,
    bool Function(Uint8List copy, Uint8List sent)? same,
    Duration gap = Duration.zero,
    bool zeroHop = false,
    bool once = false,
    bool ahead = false,
    Duration? againWithin,
    DateTime? againUntil,
    void Function(int index, ChannelPacketStep step)? onPacket,
    void Function(int index, Uint8List path, int pathHashSize)? onCopy,
  }) async {
    if (failNext) {
      failNext = false;
      onPacket?.call(0, ChannelPacketStep.sending);
      throw const ChannelPacketsFailed(connected: false);
    }
    sent.add(packets);
    groups.add(groupId);
    this.once.add(once);
    final copies = <Uint8List>[];
    went.add(copies);
    wentAt.add(DateTime.now());
    this.again ??= again;
    this.same ??= same;
    for (var i = 0; i < packets.length; i++) {
      final copy = again == null ? packets[i] : again(packets[i], 0);
      if (copy == null) {
        onPacket?.call(i, ChannelPacketStep.done);
        continue;
      }
      if (again != null) retries.add(copy[DtpLayout.retryByteOffset] >> 4);
      copies.add(copy);
      onPacket?.call(i, ChannelPacketStep.sending);
      if (repeated) onCopy?.call(i, Uint8List.fromList([0x42]), 1);
      if (packetTime > Duration.zero) await Future<void>.delayed(packetTime);
      await holdOk?.future;
      onPacket?.call(i, ChannelPacketStep.done);
    }
  }

  @override
  Future<void> failOwnSend(String messageId) async {}

  /// The rows taken away by their packet hash ([removePhotoLine]).
  final removed = <String>[];

  @override
  Future<void> removePhotoLine({
    required int channelIndex,
    required String packetHash,
  }) async {
    removed.add(packetHash);
    filed.removeWhere((f) => f.hash == packetHash);
  }

  @override
  Future<void> markOwnSent(String messageId) async => markedSent.add(messageId);

  @override
  Future<void> recordOwnRepeats(
    String messageId, {
    required int copies,
    required List<Uint8List> paths,
    required int pathHashSize,
    required bool delivered,
  }) async => this.delivered = delivered;
}
