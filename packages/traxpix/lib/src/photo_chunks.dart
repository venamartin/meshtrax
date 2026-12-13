// Adapted from meshcore-open lib/services/image_chunk_transport.dart (MIT,
// see the repository's LICENSE), commit 3944c4f. The framing is theirs;
// MeshTrax uses its own data type, quality, chunk size and retry byte.

/// A photo as packets of traxdtp's layout ([photoLayout]): the group of
/// packets a photo goes out as, and the photo a group of packets makes.
///
/// Nothing here sends, receives or keeps time. The app hands the packets to
/// the radio, collects the ones it receives, and asks [ImagePackets] for the
/// photo (lib/services/photo_mesh.dart, photo_reassembler.dart).
///
/// The packet format (the blob size, the header, the retry byte and the XOR
/// repair packet) is traxdtp's [DtpLayout], the same for every kind of
/// transfer. This file is the photo's use of it: kind 3 of MeshTrax's data
/// type (traxproto's [meshTraxDataType], 0x0170), and what a photo's bodies
/// hold.
///
/// MeshTrax 1.12.0 sent photos as 0x0170 in an older layout, with the packet
/// count where byte 3 is now. Neither reads the other's photos: see
/// traxproto's [meshTraxDataType].
///
/// Data packet body:
///   * packet 0: `[meta]` + payload. `meta` is [ImageStreamMetadata] packed as
///     `extras(1) | version(3) | resolution(2) | rate(2)`. A change a receiver
///     must understand bumps its version; with the extras bit set, the
///     payload opens with the photo's extras ([photoPayload]), then the image
///     bytes.
///   * others: image bytes
///   * at most [kImageChunkBodyBytes] bytes, and every one before the last
///     is full.
///
/// ## Capacity against measured `ft8` output
///   packet 0: 149 image bytes (150 body - 1 meta), later packets: 150.
///   Real photos are 208-796 bytes, mean about 410: 2 to 6 data packets, so 3
///   to 7 with the repair packet.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:traxdtp/traxdtp.dart';
import 'package:traxproto/traxproto.dart';

import 'photo_extras.dart';
import 'rate_point.dart';

// ---------------------------------------------------------------------------
// Data types and geometry
// ---------------------------------------------------------------------------

/// A photo's packets: kind 3 (traxproto's [MeshTraxKind.photo]) of traxdtp's
/// layout.
const DtpLayout photoLayout = DtpLayout(MeshTraxKind.photo);

/// A photo packet's first byte: version 0 of kind 3 ([photoLayout]'s
/// `firstByte`).
const int kImageFirstByte = MeshTraxKind.photo;

/// Maximum blob in one photo packet ([DtpLayout.blobBytes]).
const int kImageChunkBlobBytes = DtpLayout.blobBytes;

/// A photo packet's header ([DtpLayout.headerBytes]).
const int kImageChunkHeaderBytes = DtpLayout.headerBytes;

/// Where the retry count is in a packet, in the high 4 bits.
const int kImageRetryByteOffset = DtpLayout.retryByteOffset;

/// Maximum body bytes in any packet, data or repair.
const int kImageChunkBodyBytes = DtpLayout.bodyBytes;

/// The single [ImageStreamMetadata] byte carried by packet 0.
const int kImageChunkMetadataBytes = 1;

/// Body bytes of packet 0 that are NOT image data: just the metadata byte.
const int kImageChunkZeroMetadataBytes = kImageChunkMetadataBytes;

/// Image bytes carried by packet 0.
const int kImageChunkFirstCapacity =
    kImageChunkBodyBytes - kImageChunkZeroMetadataBytes;

/// Image bytes carried by every packet after packet 0.
const int kImageChunkCapacity = kImageChunkBodyBytes;

/// At most so many data packets ([DtpLayout.maxDataPackets]).
const int kImageMaxDataChunks = DtpLayout.maxDataPackets;

/// Largest image bitstream this framing can carry.
const int kImageMaxPayloadBytes =
    kImageChunkFirstCapacity + (kImageMaxDataChunks - 1) * kImageChunkCapacity;

/// Bytes a full photo packet puts on the air with no path: header and path
/// length (2), channel hash and MAC (3), then the encrypted data type, length
/// and blob (2 + 1 + 157) padded to whole AES blocks (160).
const int kPhotoPacketAirBytes =
    2 + 3 + (3 + kImageChunkBlobBytes + 15) ~/ 16 * 16;

// ---------------------------------------------------------------------------
// Rate point <-> wire code
// ---------------------------------------------------------------------------

/// Wire code for `ft8` in the low bits of the packet-0 metadata byte.
///
/// Codes 0, 1 and 3 aren't used: a photo carrying one is refused, never
/// guessed at. The switch is exhaustive on purpose: adding a quality is a
/// compile error here, not a silent shift.
const int kImageRateWireFt8 = 2;

/// Maps a quality to the wire code written into the metadata byte.
int imageRateWireCode(ImageCodecRatePoint rate) {
  switch (rate) {
    case ImageCodecRatePoint.ft8:
      return kImageRateWireFt8;
  }
}

/// Inverse of [imageRateWireCode]; null for a code this build cannot decode.
ImageCodecRatePoint? imageRatePointFromWireCode(int code) {
  switch (code) {
    case kImageRateWireFt8:
      return ImageCodecRatePoint.ft8;
    default:
      return null;
  }
}

// ---------------------------------------------------------------------------
// Stream metadata (the single byte carried by packet 0)
// ---------------------------------------------------------------------------

/// Square sizes addressable by the 2-bit resolution code in the metadata byte.
///
/// Index == wire code. 512 is code 0 because it is the only size the current
/// decoder supports; the rest exist so a future model can be signalled without
/// a format change.
const List<int> kImageResolutionCodes = <int>[512, 256, 768, 1024];

/// Contents of the packet-0 metadata byte:
/// `extras(1) | version(3) | resolution(2) | rate(2)`. The format version is
/// 0. A receiver refuses any other, which leaves it to signal a change no
/// earlier release could skip; anything that can be skipped is an extra.
class ImageStreamMetadata {
  /// Codec rate point. Reuses the UI enum — there is deliberately no second
  /// rate-point enum in this codebase.
  final ImageCodecRatePoint rate;

  /// Square edge length in pixels the sender encoded at.
  final int squareSize;

  /// Whether the payload starts with the photo's extras (see
  /// [photoPayload]).
  final bool hasExtras;

  const ImageStreamMetadata({
    required this.rate,
    this.squareSize = 512,
    this.hasExtras = false,
  });

  /// Encodes to the single wire byte.
  ///
  /// Throws [ArgumentError] if [squareSize] is not one of
  /// [kImageResolutionCodes].
  int encode() {
    final code = kImageResolutionCodes.indexOf(squareSize);
    if (code < 0) {
      throw ArgumentError.value(
        squareSize,
        'squareSize',
        'not representable; must be one of $kImageResolutionCodes',
      );
    }
    // extras(1) | version(3) | resolution(2) | rate(2), version 0.
    return (hasExtras ? 0x80 : 0) |
        ((code & 0x03) << 2) |
        (imageRateWireCode(rate) & 0x03);
  }

  /// Decodes the wire byte, or returns null if it names a format version,
  /// rate point or resolution this build does not know.
  ///
  /// Deliberately never falls back to a default rate: an unknown code means the
  /// sender is running a format we cannot decode, and guessing would hand the
  /// wrong model a bitstream it will happily turn into garbage.
  static ImageStreamMetadata? decode(int byte) {
    final rate = imageRatePointFromWireCode(byte & 0x03);
    final code = (byte >> 2) & 0x03;
    if (byte & 0x70 != 0) return null;
    if (rate == null) return null;
    if (code >= kImageResolutionCodes.length) return null;
    return ImageStreamMetadata(
      rate: rate,
      squareSize: kImageResolutionCodes[code],
      hasExtras: byte & 0x80 != 0,
    );
  }

  @override
  String toString() =>
      'ImageStreamMetadata(${rate.name}, ${squareSize}px'
      '${hasExtras ? ', with extras' : ''})';

  @override
  bool operator ==(Object other) =>
      other is ImageStreamMetadata &&
      other.rate == rate &&
      other.squareSize == squareSize &&
      other.hasExtras == hasExtras;

  @override
  int get hashCode => Object.hash(rate, squareSize, hasExtras);
}

// ---------------------------------------------------------------------------
// Packet header
// ---------------------------------------------------------------------------

/// Reads the header of [blob], a packet of [meshTraxDataType], or null if
/// it cannot be a photo packet.
DtpHeader? parseImageChunkHeader(Uint8List blob) => photoLayout.read(blob);

// ---------------------------------------------------------------------------
// A photo into packets
// ---------------------------------------------------------------------------

/// Number of DATA packets needed for a [payloadBytes]-long bitstream.
///
/// A zero-length payload still needs one packet: packet 0 carries the
/// metadata byte, and a receiver must be able to observe an empty image rather
/// than nothing at all.
int imageDataChunkCount(int payloadBytes) {
  final n = math.max(payloadBytes, 0);
  if (n <= kImageChunkFirstCapacity) return 1;
  final remaining = n - kImageChunkFirstCapacity;
  return 1 + (remaining / kImageChunkCapacity).ceil();
}

/// [extras] when the sender's name in them costs [bitstream] no packet: its
/// payload takes as many data packets with the name as without it, so it
/// stays within [kImageMaxPayloadBytes] whenever it does without. Otherwise
/// the same extras without the name.
PhotoExtras extrasThatFit(Uint8List bitstream, PhotoExtras extras) {
  final without = PhotoExtras(
    tag: extras.tag,
    position: extras.position,
    subjectOnly: extras.subjectOnly,
  );
  int packets(PhotoExtras e) =>
      imageDataChunkCount(photoPayload(bitstream, e).length);
  return packets(extras) == packets(without) ? extras : without;
}

/// The packets of one photo, each first time it goes.
class ImageChunkSet {
  /// Every blob in send order; the repair blob, if any, is last.
  final List<Uint8List> blobs;

  /// Number of data packets (excludes the repair packet).
  final int dataChunkCount;

  final bool hasParity;

  final int imgId;

  final int senderPrefix;

  const ImageChunkSet({
    required this.blobs,
    required this.dataChunkCount,
    required this.hasParity,
    required this.imgId,
    required this.senderPrefix,
  });

  int get totalBytes => blobs.fold<int>(0, (a, b) => a + b.length);
}

/// Splits an encoded image bitstream into photo packets, each with its retry
/// byte at 0.
///
/// Packet 0's body opens with the metadata byte; the rest is image bytes.
///
/// [senderPrefix] must come from the local node's public key (see
/// [senderPrefixFromKey]); receivers key a photo on it and drop packets whose
/// prefix equals their own.
///
/// [parity] appends the XOR repair packet, which rebuilds any one lost data
/// packet.
///
/// Throws [ArgumentError] when [payload] exceeds [kImageMaxPayloadBytes].
ImageChunkSet buildImageChunks({
  required Uint8List payload,
  required ImageStreamMetadata metadata,
  required int senderPrefix,
  required int imgId,
  bool parity = true,
}) {
  if (payload.length > kImageMaxPayloadBytes) {
    throw ArgumentError.value(
      payload.length,
      'payload',
      'exceeds kImageMaxPayloadBytes ($kImageMaxPayloadBytes)',
    );
  }
  final total = imageDataChunkCount(payload.length);

  // Build the bodies first; the repair packet is a pure function of them.
  final bodies = <Uint8List>[];
  var offset = 0;
  for (var i = 0; i < total; i++) {
    final capacity = i == 0 ? kImageChunkFirstCapacity : kImageChunkCapacity;
    final take = math.min(capacity, payload.length - offset);
    final body = BytesBuilder();
    if (i == 0) body.addByte(metadata.encode());
    if (take > 0) body.add(payload.sublist(offset, offset + take));
    offset += take;
    bodies.add(body.toBytes());
  }

  final blobs = photoLayout.build(
    bodies: bodies,
    senderPrefix: senderPrefix,
    id: imgId,
    parity: parity,
  );

  return ImageChunkSet(
    blobs: blobs,
    dataChunkCount: total,
    hasParity: parity,
    imgId: imgId,
    senderPrefix: senderPrefix,
  );
}

/// Packet [blob] as it goes the [retry]th time after its first (1 the first
/// time again, up to 15): its retry count set. A new packet to every
/// repeater, the same packet to a receiver ([samePhotoPacket]).
Uint8List photoPacketAgain(Uint8List blob, int retry) =>
    photoLayout.again(blob, retry);

/// Whether [a] and [b], photo packets, are copies of one packet: the same
/// bytes but for how many times it went before.
bool samePhotoPacket(Uint8List a, Uint8List b) => photoLayout.same(a, b);

/// Hands out per-photo ids ([DtpIdAllocator]).
typedef ImageIdAllocator = DtpIdAllocator;

// ---------------------------------------------------------------------------
// Packets into a photo
// ---------------------------------------------------------------------------

/// What [ImagePackets.add] made of a packet.
typedef ImagePacketAdded = DtpPacketAdded;

/// A photo rebuilt from its packets.
class ImageRebuilt extends DtpRebuilt {
  /// Null when packet 0's metadata byte names a format version, rate point or
  /// resolution this build cannot read.
  final ImageStreamMetadata? metadata;

  /// The encoded image bitstream, exactly as the sender produced it; empty
  /// when [metadata] is null.
  final Uint8List data;

  /// The photo [rebuilt]'s bodies make: packet 0's opens with the metadata
  /// byte, and the rest of them all is the bitstream.
  factory ImageRebuilt(DtpRebuilt rebuilt) {
    final first = rebuilt.bodies[0];
    final metadata = first.length < kImageChunkZeroMetadataBytes
        ? null
        : ImageStreamMetadata.decode(first[0]);
    final out = BytesBuilder();
    if (metadata != null) {
      out.add(Uint8List.sublistView(first, kImageChunkZeroMetadataBytes));
      rebuilt.bodies.skip(1).forEach(out.add);
    }
    return ImageRebuilt._(rebuilt, metadata, out.toBytes());
  }

  ImageRebuilt._(DtpRebuilt rebuilt, this.metadata, this.data)
    : super(
        bodies: rebuilt.bodies,
        recoveredWithParity: rebuilt.recoveredWithParity,
      );

  /// Number of data packets in the photo.
  int get chunkCount => bodies.length;
}

/// The packets of one photo collected so far ([DtpPackets]), and the photo
/// they make once every data packet is in, or all but one and the repair
/// packet.
class ImagePackets extends DtpPackets {
  ImagePackets({required super.total});

  /// A rebuilt packet 0 has its metadata byte. And only the LAST data packet
  /// may be short; every earlier one is full by construction. Without this, a
  /// single flipped bit in the length byte silently yields a truncated photo
  /// reported as complete, which is worse than failing: the caller has no way
  /// to know the bytes are wrong.
  @override
  bool rebuiltFits(int index, int length) =>
      (index > 0 || length >= kImageChunkZeroMetadataBytes) &&
      (index == total - 1 || length == kImageChunkBodyBytes);

  /// The photo the packets make, or null while they don't make one yet (or
  /// the repair packet doesn't add up).
  @override
  ImageRebuilt? rebuild() {
    final rebuilt = super.rebuild();
    return rebuilt == null ? null : ImageRebuilt(rebuilt);
  }
}

// ---------------------------------------------------------------------------
// Asking for lost packets
// ---------------------------------------------------------------------------

/// The body of a request for the packets of photo [imgId], of [total] data
/// packets, that the asker is missing: [missing], one bit each, packet i at
/// bit i and the repair packet at bit [total] ([DtpRequest]).
Uint8List photoPacketsRequest({
  required int imgId,
  required int total,
  required int missing,
}) => DtpRequest(id: imgId, total: total, missing: missing).encode();

/// What a [photoPacketsRequest] body asks for, or null when it can't be one.
({int imgId, int total, int missing})? readPhotoPacketsRequest(
  Uint8List body,
) {
  final request = DtpRequest.decode(body);
  return request == null
      ? null
      : (imgId: request.id, total: request.total, missing: request.missing);
}
