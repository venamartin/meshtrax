import 'dart:typed_data';

import 'layout.dart';

/// What [DtpPackets.add] made of a packet.
enum DtpPacketAdded {
  /// A packet it didn't have yet.
  accepted,

  /// A copy of a packet it has.
  duplicate,

  /// A different packet under a number it has: not added.
  conflicting,
}

/// A transfer rebuilt from its packets.
class DtpRebuilt {
  /// Its data packets' bodies, in order, exactly as the sender made them.
  final List<Uint8List> bodies;

  /// True when one data packet was rebuilt from the repair packet.
  final bool recoveredWithParity;

  const DtpRebuilt({required this.bodies, required this.recoveredWithParity});
}

/// The packets of one transfer collected so far, and the bodies they make
/// once every data packet is in, or all but one and the repair packet.
///
/// Out-of-order and duplicate tolerant. Every packet must say the same
/// [total].
class DtpPackets {
  /// Number of data packets the transfer has.
  final int total;

  /// Data packet bodies by index.
  final Map<int, Uint8List> bodies = <int, Uint8List>{};

  /// The repair packet's body, once it came.
  Uint8List? parityBody;

  DtpPackets({required this.total});

  bool get hasParity => parityBody != null;

  /// Data packets in.
  int get received => bodies.length;

  /// Whether [header], with [body] after it, is a packet this set can hold:
  /// a repair packet with its length byte, and no data body longer than the
  /// repair packet could cover.
  bool fits(DtpHeader header, Uint8List body) => header.isParity
      ? body.isNotEmpty &&
            body.length <= DtpLayout.bodyBytes + DtpLayout.parityLengthBytes
      : body.length <= DtpLayout.bodyBytes;

  /// Adds packet [header] with [body].
  DtpPacketAdded add(DtpHeader header, Uint8List body) {
    if (header.isParity) {
      if (parityBody != null) return DtpPacketAdded.duplicate;
      parityBody = Uint8List.fromList(body);
      return DtpPacketAdded.accepted;
    }
    final known = bodies[header.index];
    if (known != null) {
      return _sameBytes(known, body)
          ? DtpPacketAdded.duplicate
          : DtpPacketAdded.conflicting;
    }
    bodies[header.index] = Uint8List.fromList(body);
    return DtpPacketAdded.accepted;
  }

  /// Whether [header] with [body] repeats a packet of this set as it was
  /// held: a late copy of a transfer already rebuilt.
  ///
  /// Conservative by design: anything that does not byte-match is treated as
  /// new, because dropping a real transfer is far worse than starting again
  /// for a straggler. In the loss-free case the transfer completes on its
  /// last data packet, so the repair packet comes afterwards and was never
  /// held: it is recomputed from the bodies rather than guessed at.
  bool repeats(DtpHeader header, Uint8List body) {
    if (header.total != total) return false;
    final known = header.isParity
        ? (parityBody ?? _expectedParityBody())
        : bodies[header.index];
    return known != null && _sameBytes(known, body);
  }

  Uint8List? _expectedParityBody() {
    if (bodies.length != total) return null;
    return DtpLayout.parityBody([for (var i = 0; i < total; i++) bodies[i]!]);
  }

  /// Whether [length] bytes can be the body of data packet [index], rebuilt
  /// from the repair packet. Any length a body can have is; a kind whose
  /// bodies have set lengths says which ([rebuild] refuses the others).
  bool rebuiltFits(int index, int length) => true;

  /// The bodies the packets make, or null while they don't make them yet (or
  /// the repair packet doesn't add up).
  DtpRebuilt? rebuild() {
    if (bodies.length == total) return _assemble(recovered: false);
    if (bodies.length != total - 1 || parityBody == null) return null;

    // Exactly one data packet missing and the repair packet in: rebuild it.
    final missing = List<int>.generate(
      total,
      (i) => i,
    ).firstWhere((i) => !bodies.containsKey(i));
    final parity = parityBody!;
    var lengthXor = parity[0] & 0xFF;
    final xor = Uint8List(DtpLayout.bodyBytes);
    final parityData = parity.length - DtpLayout.parityLengthBytes;
    for (var i = 0; i < parityData && i < xor.length; i++) {
      xor[i] = parity[DtpLayout.parityLengthBytes + i];
    }
    for (final body in bodies.values) {
      lengthXor ^= body.length;
      for (var i = 0; i < body.length; i++) {
        xor[i] ^= body[i];
      }
    }
    if (lengthXor > DtpLayout.bodyBytes) return null; // corrupt repair packet
    if (!rebuiltFits(missing, lengthXor)) return null;
    bodies[missing] = Uint8List.sublistView(xor, 0, lengthXor);
    return _assemble(recovered: true);
  }

  DtpRebuilt _assemble({required bool recovered}) => DtpRebuilt(
    bodies: [for (var i = 0; i < total; i++) bodies[i]!],
    recoveredWithParity: recovered,
  );
}

bool _sameBytes(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// The data packets [packets] still lacks, one bit each: packet i at bit i.
int missingPacketBits(DtpPackets packets) {
  var bits = 0;
  for (var i = 0; i < packets.total; i++) {
    if (!packets.bodies.containsKey(i)) bits |= 1 << i;
  }
  return bits;
}

/// How many packets [bits] names, one bit each.
int packetCount(int bits) {
  var count = 0;
  for (var b = bits; b != 0; b &= b - 1) {
    count++;
  }
  return count;
}

/// The indexes of the packets [bits] names, one bit each, lowest first.
List<int> packetIndexes(int bits) => [
  for (var i = 0; i < 16; i++)
    if (bits & (1 << i) != 0) i,
];
