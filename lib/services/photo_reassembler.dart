import 'dart:typed_data';

import 'package:traxdtp/traxdtp.dart';
import 'package:traxpix/traxpix.dart';
import 'package:traxproto/traxproto.dart';

/// How long a photo counts as coming in, from its first packet: then the
/// chat says it is incomplete. A sender sends a photo's packets one at a
/// time, each under a channel message's rules, so a photo with lost packets
/// can take minutes. MeshTrax 1.12.0 gave it 60 s. Up to 1.13.0 the packets
/// were dropped at its end, so a sender still gets a photo there within it.
const Duration photoReceiveWindow = Duration(minutes: 20);

/// How long after a photo's first packet its lost packets can be asked for
/// (owner, 2026-12-05: 15 minutes was far too short for a photo seen later).
const Duration photoAskWindow = Duration(hours: 24);

/// How long a receiver keeps an incomplete photo's packets, and a sender its
/// own photo's, from the first: [photoAskWindow], and [photoReceiveWindow]
/// more for the answer to the last ask to come.
const Duration photoKeepFor = Duration(hours: 24, minutes: 20);

/// How many photos received whole a receiver remembers for [photoKeepFor],
/// on every channel together, so that a late copy of one of their packets
/// starts nothing: answers to other phones' asks come up to a day later.
/// Through repeaters a sender's photos of 4 packets or more go 20 minutes
/// apart at least, so one sender alone can send over 70 in that time, and
/// zero hop or off the MeshCore frequencies there is no wait at all; 32 was
/// too few for a busy day. Each costs its packets' bodies, 2.4 KB at most.
const int photoKeepCount = 128;

/// Identity of one photo being received: a transfer of kind photo.
class ImageStreamKey extends DtpKey {
  const ImageStreamKey({
    required super.senderPrefix,
    required int imgId,
    required super.channelIndex,
  }) : super(kind: MeshTraxKind.photo, id: imgId);

  /// A photo's [key], under its own name.
  ImageStreamKey.of(DtpKey key)
    : this(
        senderPrefix: key.senderPrefix,
        imgId: key.id,
        channelIndex: key.channelIndex,
      );

  int get imgId => id;

  @override
  String toString() =>
      'ImageStreamKey(0x'
      '${senderPrefix.toRadixString(16).padLeft(4, '0')}/$imgId@$channelIndex)';
}

/// What happened to a single received packet.
enum ImageChunkStatus {
  /// Not a well-formed photo packet; ignored.
  malformed,

  /// It bears this radio's own sender prefix: one of its own photos.
  fromSelf,

  /// Stored; the photo is still incomplete.
  accepted,

  /// Already had this packet; ignored.
  duplicate,

  /// Conflicted with what was held for this photo (a different `total`, or a
  /// different body for the same index). The photo was started again from
  /// this packet.
  conflicting,

  /// Every packet came, but packet 0's metadata byte names a format this
  /// build cannot read ([ImageStreamMetadata.decode]).
  unsupportedFormat,

  /// This packet completed the photo; [ImageChunkOutcome.result] is set.
  completed,
}

/// Why a photo was given up on.
enum ImageReassemblyFailureReason {
  /// The window elapsed with packets still missing.
  expired,

  /// Dropped to keep the photos being received within their cap.
  overflow,

  /// Every packet came, but the metadata byte was unreadable
  /// ([ImageChunkStatus.unsupportedFormat]).
  unsupportedFormat,

  /// Dropped by [ImageReassembler.clear] (disconnect / new session).
  disconnected,

  /// Dropped by [ImageReassembler.clearChannel] because the radio slot it
  /// arrived on now holds a different channel.
  channelChanged,
}

/// A photo received whole.
class ImageReassemblyResult {
  final ImageStreamKey key;

  /// Its metadata byte, as decoded.
  final ImageStreamMetadata? metadata;

  /// The encoded image bitstream, exactly as the sender produced it.
  final Uint8List data;

  /// True when one packet was rebuilt from the repair packet.
  final bool recoveredWithParity;

  /// Number of data packets in the photo.
  final int chunkCount;

  /// The fewest repeaters any copy of its packets came through: 0 when this
  /// radio heard the sender's own. Null when no copy said.
  final int? fewestHops;

  /// When the photo was reported incomplete ([ImageReassemblyFailure] with
  /// this as its `expiredAt`), if its rest came after that; else null.
  final DateTime? incompleteSince;

  const ImageReassemblyResult({
    required this.key,
    required this.metadata,
    required this.data,
    required this.recoveredWithParity,
    required this.chunkCount,
    this.fewestHops,
    this.incompleteSince,
  });
}

/// A photo that didn't come whole: still incomplete at the end of its
/// window (its packets are kept on, for the rest to be asked for), dropped,
/// or unreadable.
class ImageReassemblyFailure {
  final ImageStreamKey key;
  final int total;
  final int receivedDataChunks;
  final bool hadParity;
  final DateTime firstSeen;
  final DateTime expiredAt;

  /// As [ImageReassemblyResult.fewestHops], of the packets that came.
  final int? fewestHops;

  final ImageReassemblyFailureReason reason;

  const ImageReassemblyFailure({
    required this.key,
    required this.total,
    required this.receivedDataChunks,
    required this.hadParity,
    required this.firstSeen,
    required this.expiredAt,
    this.fewestHops,
    this.reason = ImageReassemblyFailureReason.expired,
  });

  int get missingChunks => total - receivedDataChunks;

  /// True when every packet arrived but the bytes were unusable: the chat
  /// says "needs a newer MeshTrax", not "incomplete".
  bool get isCorrupt =>
      reason == ImageReassemblyFailureReason.unsupportedFormat;

  @override
  String toString() =>
      'ImageReassemblyFailure($key, '
      '$receivedDataChunks/$total, parity: $hadParity, ${reason.name})';
}

/// Result of feeding one packet to [ImageReassembler.addChunk].
class ImageChunkOutcome {
  final ImageChunkStatus status;
  final DtpHeader? header;
  final ImageReassemblyResult? result;

  const ImageChunkOutcome(this.status, {this.header, this.result});

  bool get isComplete => status == ImageChunkStatus.completed;
}

/// Collects received photo packets into whole photos, by sender, photo and
/// channel: traxdtp's [DtpReassembler] for a photo's packets, with traxpix's
/// [ImagePackets] making the photo. Pure Dart, injectable clock.
///
/// A photo still incomplete [ttl] after its first packet is reported
/// through [onFailed], and its packets are kept on until [keepFor] after
/// the first, so the rest can still come ([DtpReceiving.incompleteSince]).
class ImageReassembler extends DtpReassembler {
  ImageReassembler({
    super.selfPrefix,
    super.ttl = photoReceiveWindow,
    Duration? keepFor,
    super.maxConcurrentStreams,
    super.maxCompletedStreams = photoKeepCount,
    void Function(ImageReassemblyResult result)? onImage,
    void Function(ImageReassemblyFailure failure)? onFailed,
    super.clock,
  }) : super(
         layout: photoLayout,
         keepFor: keepFor ?? (ttl > photoKeepFor ? ttl : photoKeepFor),
         onDone: (received) {
           final result = _photo(received);
           if (result == null) {
             onFailed?.call(_unsupported(received));
           } else {
             onImage?.call(result);
           }
         },
         onFailed: onFailed == null ? null : (f) => onFailed(_failure(f)),
       );

  @override
  ImagePackets newPackets(int total) => ImagePackets(total: total);

  @override
  Iterable<ImageStreamKey> get pendingKeys =>
      super.pendingKeys.map(ImageStreamKey.of);

  @override
  Iterable<ImageStreamKey> get completedKeys =>
      super.completedKeys.map(ImageStreamKey.of);

  /// Feeds one received photo packet ([add]), and says what became of it as
  /// a photo.
  ImageChunkOutcome addChunk(
    Uint8List blob, {
    int channelIndex = 0,
    int? hops,
    DateTime? now,
  }) {
    final outcome = add(blob, channelIndex: channelIndex, hops: hops, now: now);
    final received = outcome.result;
    final result = received == null ? null : _photo(received);
    return ImageChunkOutcome(
      switch (outcome.status) {
        DtpStatus.malformed => ImageChunkStatus.malformed,
        DtpStatus.fromSelf => ImageChunkStatus.fromSelf,
        DtpStatus.accepted => ImageChunkStatus.accepted,
        DtpStatus.duplicate => ImageChunkStatus.duplicate,
        DtpStatus.conflicting => ImageChunkStatus.conflicting,
        DtpStatus.completed =>
          result == null
              ? ImageChunkStatus.unsupportedFormat
              : ImageChunkStatus.completed,
      },
      header: outcome.header,
      result: result,
    );
  }

  /// The photo [received] is, or null when packet 0's metadata byte names a
  /// format this build cannot read. [newPackets] makes [ImagePackets], so
  /// what they rebuild is an [ImageRebuilt].
  static ImageReassemblyResult? _photo(DtpReceived received) {
    final photo = received.rebuilt as ImageRebuilt;
    if (photo.metadata == null) return null;
    return ImageReassemblyResult(
      key: ImageStreamKey.of(received.key),
      metadata: photo.metadata,
      data: photo.data,
      recoveredWithParity: photo.recoveredWithParity,
      chunkCount: photo.chunkCount,
      fewestHops: received.fewestHops,
      incompleteSince: received.incompleteSince,
    );
  }

  /// Every packet of [received] came, but it is no photo this build reads.
  static ImageReassemblyFailure _unsupported(DtpReceived received) =>
      ImageReassemblyFailure(
        key: ImageStreamKey.of(received.key),
        total: received.rebuilt.bodies.length,
        receivedDataChunks: received.rebuilt.bodies.length,
        hadParity: received.hadParity,
        firstSeen: received.firstSeen,
        fewestHops: received.fewestHops,
        expiredAt: received.completedAt,
        reason: ImageReassemblyFailureReason.unsupportedFormat,
      );

  static ImageReassemblyFailure _failure(DtpFailure f) =>
      ImageReassemblyFailure(
        key: ImageStreamKey.of(f.key),
        total: f.total,
        receivedDataChunks: f.receivedDataChunks,
        hadParity: f.hadParity,
        firstSeen: f.firstSeen,
        fewestHops: f.fewestHops,
        expiredAt: f.expiredAt,
        reason: switch (f.reason) {
          DtpFailureReason.expired => ImageReassemblyFailureReason.expired,
          DtpFailureReason.overflow => ImageReassemblyFailureReason.overflow,
          DtpFailureReason.disconnected =>
            ImageReassemblyFailureReason.disconnected,
          DtpFailureReason.channelChanged =>
            ImageReassemblyFailureReason.channelChanged,
        },
      );
}
