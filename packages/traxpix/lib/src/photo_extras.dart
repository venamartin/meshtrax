import 'dart:convert';
import 'dart:typed_data';

import 'package:traxproto/traxproto.dart';

// A photo's extras: what it carries besides its picture, ahead of the
// bitstream when the photo byte's extras bit is set ([ImageStreamMetadata]):
// their length as a varint, then the protobuf message PhotoExtras
// (packages/traxproto, meshtrax.proto), then the picture. A receiver skips
// any field it doesn't know, so a later release can add fields and every
// earlier one still shows the photo. A change an earlier release must not
// misread takes a new photo version instead, and that release says the photo
// needs a newer MeshTrax.

/// The most characters a tag may have.
const int kPhotoTagMaxCharacters = 24;

/// The most UTF-8 bytes a sender's tag may take, so emoji can't stretch it
/// past a fraction of a packet.
const int kPhotoTagMaxBytes = 64;

/// The sizes a position may take, in bytes: about 10 km, 600 m, 40 m and 2 m.
const List<int> kPhotoPositionSizes = [3, 4, 5, 6];

/// Where a photo was sent from, as the bits of a geohash packed in [bytes]
/// bytes, so its length is its accuracy. Of the 8 bits in each byte, 4 halve
/// the longitude and 4 the latitude: 3 bytes is a cell of about 10 x 5 km at
/// the equator, 4 about 600 x 300 m, 5 (an 8-character geohash) about
/// 40 x 20 m, 6 about 2 x 1 m. [lat] and [lon] are the middle of the cell.
class PhotoPosition {
  final double lat;
  final double lon;
  final int bytes;

  const PhotoPosition._(this.lat, this.lon, this.bytes);

  /// The cell [lat], [lon] falls in, [bytes] long. Throws [ArgumentError] for
  /// a size not in [kPhotoPositionSizes] or a position off the globe.
  factory PhotoPosition.at(double lat, double lon, {required int bytes}) {
    if (!kPhotoPositionSizes.contains(bytes)) {
      throw ArgumentError.value(bytes, 'bytes', 'not $kPhotoPositionSizes');
    }
    if (!(lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180)) {
      throw ArgumentError('not a position: $lat, $lon');
    }
    return decode(_pack(lat, lon, bytes))!;
  }

  /// The position in [data], or null when its length isn't one of
  /// [kPhotoPositionSizes].
  static PhotoPosition? decode(List<int> data) {
    final bytes = data.length;
    if (!kPhotoPositionSizes.contains(bytes)) return null;
    final steps = bytes * 4;
    var x = 0;
    var y = 0;
    for (var i = 0; i < steps; i++) {
      x = (x << 1) | _bit(data, 2 * i);
      y = (y << 1) | _bit(data, 2 * i + 1);
    }
    final cells = 1 << steps;
    return PhotoPosition._(
      -90 + (y + 0.5) * 180 / cells,
      -180 + (x + 0.5) * 360 / cells,
      bytes,
    );
  }

  /// The cell's height, north to south, in degrees.
  double get latSpan => 180 / (1 << (bytes * 4));

  /// The cell's width, west to east, in degrees.
  double get lonSpan => 360 / (1 << (bytes * 4));

  Uint8List encode() => _pack(lat, lon, bytes);

  static int _bit(List<int> data, int i) => (data[i >> 3] >> (7 - (i & 7))) & 1;

  /// Geohash order: a longitude bit, then a latitude bit, each saying which
  /// half of the range the point is in, the upper half from its middle up.
  static Uint8List _pack(double lat, double lon, int bytes) {
    final steps = bytes * 4;
    final cells = 1 << steps;
    int cell(double v, double min, double span) =>
        ((v - min) / span * cells).floor().clamp(0, cells - 1);
    final x = cell(lon, -180, 360);
    final y = cell(lat, -90, 180);
    final out = Uint8List(bytes);
    for (var i = 0; i < steps; i++) {
      final shift = steps - 1 - i;
      for (final (j, v) in [(2 * i, x), (2 * i + 1, y)]) {
        out[j >> 3] |= ((v >> shift) & 1) << (7 - (j & 7));
      }
    }
    return out;
  }
}

/// What a photo carries besides its picture.
class PhotoExtras {
  /// The sender's tag: a few words typed with the photo, sent as exact text
  /// so the AI that rebuilds the photo can never invent it. Out in the desert
  /// the decision is "is the spring flowing", "is the road washed out":
  /// details a generative rebuild might get wrong.
  final String? tag;
  final PhotoPosition? position;

  /// Only the subject was kept, on black.
  final bool subjectOnly;

  /// The sender's radio name, so a receiver that never heard their advert
  /// can name them: at most [senderNameMaxBytes] of UTF-8, and only where it
  /// costs no packet ([extrasThatFit]).
  final String? senderName;

  const PhotoExtras({
    this.tag,
    this.position,
    this.subjectOnly = false,
    this.senderName,
  });

  /// The tag as it's sent: trimmed, and null when blank.
  String? get sentTag {
    final text = tag?.trim() ?? '';
    return text.isEmpty ? null : text;
  }

  /// Whether nothing would be sent, so the photo byte's extras bit stays off.
  bool get isEmpty =>
      sentTag == null &&
      position == null &&
      !subjectOnly &&
      (senderName ?? '').isEmpty;
}

/// [bitstream] with [extras] ahead of it, or [bitstream] itself when there
/// are none. Throws [ArgumentError] for a tag over [kPhotoTagMaxBytes], or a
/// sender name over [senderNameMaxBytes].
Uint8List photoPayload(Uint8List bitstream, PhotoExtras extras) {
  if (extras.isEmpty) return bitstream;
  final tag = extras.sentTag ?? '';
  if (utf8.encode(tag).length > kPhotoTagMaxBytes) {
    throw ArgumentError.value(tag, 'tag', 'over $kPhotoTagMaxBytes bytes');
  }
  final senderName = extras.senderName ?? '';
  if (utf8.encode(senderName).length > senderNameMaxBytes) {
    throw ArgumentError.value(
      senderName,
      'senderName',
      'over $senderNameMaxBytes bytes',
    );
  }
  final message = PhotoExtrasMessage(
    tag: tag,
    position: extras.position?.encode(),
    subjectOnly: extras.subjectOnly,
    senderName: senderName,
  ).encode();
  final out = BytesBuilder(copy: false);
  for (var n = message.length; ; n >>= 7) {
    if (n < 0x80) {
      out.addByte(n);
      break;
    }
    out.addByte((n & 0x7F) | 0x80);
  }
  out
    ..add(message)
    ..add(bitstream);
  return out.toBytes();
}

/// A received payload split into its extras and the picture's bitstream.
class PhotoPayloadParts {
  final PhotoExtras extras;
  final Uint8List bitstream;

  const PhotoPayloadParts({required this.extras, required this.bitstream});
}

/// Whether a received [tag] is one a MeshTrax could have sent: no longer
/// than [kPhotoTagMaxBytes], on one line, with no control or direction
/// character. Any other is dropped; the photo still shows.
bool _sendable(String tag) =>
    utf8.encode(tag).length <= kPhotoTagMaxBytes &&
    !tag.runes.any(
      (r) =>
          r < 0x20 ||
          (r >= 0x7F && r <= 0x9F) ||
          r == 0x2028 ||
          r == 0x2029 ||
          (r >= 0x202A && r <= 0x202E) ||
          (r >= 0x2066 && r <= 0x2069),
    );

/// Splits [payload]; [hasExtras] is the photo byte's extras bit. Null when the
/// extras run past the end or aren't a protobuf message. Fields this build
/// doesn't know are skipped, and so is a position of a size it doesn't know.
PhotoPayloadParts? photoPayloadParts(
  Uint8List payload, {
  required bool hasExtras,
}) {
  if (!hasExtras) {
    return PhotoPayloadParts(extras: const PhotoExtras(), bitstream: payload);
  }
  var length = 0;
  var at = 0;
  for (var shift = 0; ; shift += 7) {
    if (at == payload.length || shift > 28) return null;
    final b = payload[at++];
    length |= (b & 0x7F) << shift;
    if (b < 0x80) break;
  }
  final end = at + length;
  if (end > payload.length) return null;
  final message = PhotoExtrasMessage.decode(
    Uint8List.sublistView(payload, at, end),
  );
  if (message == null) return null;
  final tag = message.tag.trim();
  return PhotoPayloadParts(
    extras: PhotoExtras(
      tag: tag.isEmpty || !_sendable(tag) ? null : tag,
      position: PhotoPosition.decode(message.position),
      subjectOnly: message.subjectOnly,
      senderName: message.senderName.isEmpty ? null : message.senderName,
    ),
    bitstream: Uint8List.sublistView(payload, end),
  );
}
