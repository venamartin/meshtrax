import 'dart:typed_data';

import 'layout.dart';

/// The body of a request for the packets of a transfer that the asker is
/// missing.
///
/// ```
///   off  size  field
///   0    1     the transfer's id
///   1    1     data packets
///   2    2     missing, low byte first
/// ```
///
/// The app sends it as a channel request of the kind's own request kind; the
/// transfer's sender answers with the packets again ([DtpLayout.again]). A
/// longer body is read as far as this.
class DtpRequest {
  final int id;

  /// The transfer's data packets.
  final int total;

  /// The packets asked for, one bit each: packet i at bit i and the repair
  /// packet at bit [total].
  final int missing;

  const DtpRequest({
    required this.id,
    required this.total,
    required this.missing,
  });

  Uint8List encode() => Uint8List.fromList([
    id & 0xFF,
    total & 0xFF,
    missing & 0xFF,
    (missing >> 8) & 0xFF,
  ]);

  /// What [body] asks for, or null when it can't be a request.
  static DtpRequest? decode(Uint8List body) {
    if (body.length < 4) return null;
    final total = body[1];
    if (total == 0 || total > DtpLayout.maxDataPackets) return null;
    final missing = (body[2] | (body[3] << 8)) & ((1 << (total + 1)) - 1);
    return DtpRequest(id: body[0], total: total, missing: missing);
  }
}
