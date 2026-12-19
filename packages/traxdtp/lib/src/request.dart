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
///   4    1     answer number, 8 to 15        (not from 1.15.0)
///   5    1     fingerprint index             (not from 1.15.0)
///   6    3     fingerprint, low byte first   (not from 1.15.0)
/// ```
///
/// The app sends it as a channel request of the kind's own request kind; the
/// transfer's sender answers with the packets again ([DtpLayout.again]), and
/// so may another phone that holds them ([DtpRepairer]). A longer body is
/// read as far as this, and an older reader reads the first 4 bytes and
/// ignores the rest. MeshTrax 1.15.0 sent the first 4 only ([answerNumber]
/// null).
class DtpRequest {
  final int id;

  /// The transfer's data packets.
  final int total;

  /// The packets asked for, one bit each: packet i at bit i and the repair
  /// packet at bit [total].
  final int missing;

  /// The retry count every answer's packets go with, 8 to 15
  /// ([DtpLayout.isAnswerNumber]); null in an ask from 1.15.0, which named
  /// none ([answerNumberFor]).
  final int? answerNumber;

  /// A packet the asker holds (the repair packet at [total]) and the
  /// [dtpChecksum] of its body, so a phone that holds the transfer can tell
  /// it is the same one. Null with [answerNumber].
  final int? fingerprintIndex;
  final int? fingerprint;

  const DtpRequest({
    required this.id,
    required this.total,
    required this.missing,
    this.answerNumber,
    this.fingerprintIndex,
    this.fingerprint,
  }) : assert(
         (answerNumber == null) == (fingerprintIndex == null) &&
             (answerNumber == null) == (fingerprint == null),
         'an answer number goes with a fingerprint',
       );

  /// The bytes of an ask from 1.15.0, and of today's.
  static const int legacyBytes = 4;
  static const int bytes = 9;

  /// Whether it came from 1.15.0, which named no answer number and no
  /// fingerprint.
  bool get legacy => answerNumber == null;

  /// The answer number of the ask with this body, request [requestId] of
  /// the phone whose public key starts with [asker]: the one it names, or
  /// for an ask from 1.15.0 one of 12 to 15 every phone works out alike
  /// ([legacyAnswerNumber]).
  int answerNumberFor({required int requestId, required int asker}) =>
      answerNumber ?? legacyAnswerNumber(requestId: requestId, asker: asker);

  /// The answer number for an ask from 1.15.0, which named none: 12 to 15
  /// by its request id and the asker's prefix, so its sender and every
  /// phone that repairs it send the same packets.
  static int legacyAnswerNumber({required int requestId, required int asker}) =>
      12 + ((requestId + ((asker >> 8) & 0xFF) + (asker & 0xFF)) & 3);

  /// The body: 9 bytes with an [answerNumber], else the 4 of 1.15.0.
  Uint8List encode() {
    final number = answerNumber;
    final index = fingerprintIndex;
    final check = fingerprint;
    return Uint8List.fromList([
      id & 0xFF,
      total & 0xFF,
      missing & 0xFF,
      (missing >> 8) & 0xFF,
      if (number != null && index != null && check != null) ...[
        number & 0x0F,
        index & 0xFF,
        check & 0xFF,
        (check >> 8) & 0xFF,
        (check >> 16) & 0xFF,
      ],
    ]);
  }

  /// What [body] asks for, or null when it can't be a request. Its answer
  /// number and fingerprint are read when there and possible (a number of
  /// 8 to 15, a packet of the transfer); else it reads as an ask from
  /// 1.15.0.
  static DtpRequest? decode(Uint8List body) {
    if (body.length < legacyBytes) return null;
    final total = body[1];
    if (total == 0 || total > DtpLayout.maxDataPackets) return null;
    final missing = (body[2] | (body[3] << 8)) & ((1 << (total + 1)) - 1);
    final named =
        body.length >= bytes &&
        DtpLayout.isAnswerNumber(body[4]) &&
        body[5] <= total;
    return DtpRequest(
      id: body[0],
      total: total,
      missing: missing,
      answerNumber: named ? body[4] : null,
      fingerprintIndex: named ? body[5] : null,
      fingerprint: named ? body[6] | (body[7] << 8) | (body[8] << 16) : null,
    );
  }
}

/// The 24-bit FNV-1a hash of [bytes] (32-bit FNV-1a, xor-folded to 24
/// bits): an ask names a packet's body by it ([DtpRequest.fingerprint]).
int dtpChecksum(List<int> bytes) {
  var hash = 0x811C9DC5;
  for (final byte in bytes) {
    hash ^= byte & 0xFF;
    // hash * 16777619 (2^24 + 403) mod 2^32, never past 2^53.
    hash = (((hash & 0xFF) << 24) + hash * 403) & 0xFFFFFFFF;
  }
  return (hash >> 24) ^ (hash & 0xFFFFFF);
}
