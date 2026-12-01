import 'dart:typed_data';

import 'package:traxproto/traxproto.dart';

/// The first 10 bytes of every TRAX packet, the same in every version: the
/// version and kind, who sent it and when, and the kind's flags. A reader
/// reads only these from a version it doesn't know, to say whose location it
/// can't show. MeshTrax 1.12.0's TRAX went as another data type and isn't
/// read.
///
/// Byte 0 is version << 4 | kind and byte 3 the flags << 4, as every MeshTrax
/// packet starts (traxproto's meshTraxDataType); TRAX's kinds are 1 and 2.
/// Bytes 1, 2, 4 and 5 are the first 4 bytes of the sender's key. Bytes 6–9
/// are when it was sent, in seconds since 1970 (UTC), little-endian.
class TraxHeader {
  const TraxHeader({
    required this.version,
    required this.kind,
    required this.senderPrefix,
    required this.sentAt,
    this.flags = 0,
  });

  static const size = 10;

  /// 0 to 15.
  final int version;

  /// 1 to 15. Kind 0 is never sent.
  final int kind;

  final Uint8List senderPrefix;

  /// By the sender's clock.
  final DateTime sentAt;

  /// The kind's own 4 bits.
  final int flags;

  Uint8List encode() {
    final out = Uint8List(size);
    out[0] = version << 4 | kind;
    out[1] = senderPrefix[0];
    out[2] = senderPrefix[1];
    out[3] = (flags & 0x0F) << 4;
    out[4] = senderPrefix[2];
    out[5] = senderPrefix[3];
    ByteData.sublistView(
      out,
    ).setUint32(6, sentAt.millisecondsSinceEpoch ~/ 1000, Endian.little);
    return out;
  }

  /// The header of a TRAX packet, or null for fewer than [size] bytes or what
  /// isn't a MeshTrax packet ([MeshTraxKind.of] 0). What follows it is not
  /// read.
  static TraxHeader? decode(Uint8List data) {
    if (data.length < size) return null;
    final kind = MeshTraxKind.of(data);
    if (kind == 0) return null;
    return TraxHeader(
      version: data[0] >> 4,
      kind: kind,
      senderPrefix: Uint8List.fromList([data[1], data[2], data[4], data[5]]),
      sentAt: DateTime.fromMillisecondsSinceEpoch(
        ByteData.sublistView(data).getUint32(6, Endian.little) * 1000,
        isUtc: true,
      ),
      flags: data[3] >> 4,
    );
  }
}
