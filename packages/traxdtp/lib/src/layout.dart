// Adapted from meshcore-open lib/services/image_chunk_transport.dart (MIT,
// see the repository's LICENSE), commit 3944c4f. The framing is theirs;
// MeshTrax uses its own data type, chunk size and retry byte.

import 'dart:typed_data';

import 'package:traxproto/traxproto.dart';

/// A packet's header, as [DtpLayout.read] reads it.
class DtpHeader {
  /// First [DtpLayout.senderPrefixBytes] bytes of the sender's public key.
  final int senderPrefix;

  /// The sender's own number for the transfer.
  final int id;

  /// 0-based packet index. Equals [total] for the repair packet.
  final int index;

  /// Number of DATA packets in this transfer (the repair packet not
  /// counted). 1..15.
  final int total;

  /// How many times the packet went before this copy: 0 the first time.
  /// 8 to 15 is an answer to an ask, by its number
  /// ([DtpLayout.firstAnswerNumber]).
  final int retry;

  const DtpHeader({
    required this.senderPrefix,
    required this.id,
    required this.index,
    required this.total,
    this.retry = 0,
  });

  bool get isParity => index == total;

  /// Whether this copy answers an ask ([DtpLayout.isAnswerNumber]), by the
  /// sender or by another phone that holds the packet.
  bool get isAnswer => DtpLayout.isAnswerNumber(retry);

  /// Where the packet's body starts.
  int get bodyOffset => DtpLayout.headerBytes;

  @override
  String toString() =>
      'DtpHeader(sender: 0x'
      '${senderPrefix.toRadixString(16).padLeft(4, '0')}, id: $id, '
      'idx: $index/$total${isParity ? ' parity' : ''}, retry: $retry)';
}

/// Reads the first two bytes of a public key as the sender prefix integer.
///
/// Returns null when [publicKey] is too short to identify a sender.
int? senderPrefixFromKey(List<int>? publicKey) {
  if (publicKey == null || publicKey.length < DtpLayout.senderPrefixBytes) {
    return null;
  }
  return ((publicKey[0] & 0xFF) << 8) | (publicKey[1] & 0xFF);
}

/// The packets a transfer of one [kind] goes out as: MeshCore channel
/// datagrams (`PAYLOAD_TYPE_GRP_DATA`) of MeshTrax's data type (traxproto's
/// [meshTraxDataType], 0x0170), one blob of at most [blobBytes] bytes each.
/// The single source of truth for the packet format: the blob size, the
/// header, the body's capacity and the XOR repair packet.
///
/// ```
///   off  size  field
///   0    1     version<<4 | kind  [firstByte]: version 0 of the kind, as
///                             every MeshTrax packet starts
///   1    2     sender_prefix  selfPublicKey[0..1]: the firmware gives no
///                             sender identity with channel data, so it is
///                             in EVERY packet (packet 0 may be lost).
///   3    1     retry<<4       how many times the packet went before this
///                             copy, 0 the first time, up to 7; 8 to 15 an
///                             answer to an ask, by the number the ask
///                             names. The low 4 bits are 0, as in every
///                             MeshTrax packet.
///   4    1     id             uint8, per transfer
///   5    1     idx<<4 | total idx 0..15, total 1..15.
///                             idx == total  =>  the repair packet.
///   6    ..    body           see below
/// ```
///
/// The retry count makes a packet sent again a new packet on the air: the
/// ciphertext differs, so every repeater passes it on, as it does a channel
/// text sent again with a new timestamp. A receiver takes it as the packet it
/// repeats: copies match without it ([same]), and only the body goes into
/// the transfer.
///
/// Data packet body: the kind's own bytes, at most [bodyBytes] of them.
///
/// Repair packet body:
///   * `[len_xor]` + XOR of every data packet's body, each zero-padded to
///     [bodyBytes].
///   * `len_xor` is the XOR of the data bodies' LENGTHS, so a lost packet's
///     length is `len_xor ^ XOR(lengths of the bodies that came)`, and a
///     short packet can be rebuilt without sending a total length.
///
/// Body capacity is the blob (157) less the header less the repair packet's
/// length byte, so that the repair packet still fits in one blob.
///
/// ## Integrity
///
/// There is deliberately NO app-level checksum. The LoRa PHY CRCs every
/// packet (`setCRC(1)` in each radio driver; a failing packet is dropped by
/// the modem), and MeshCore checks a 2-byte HMAC-SHA256 per packet
/// (`Utils::MACThenDecrypt` returns 0 for a bad tag). What no lower layer can
/// see is a MERGE of two transfers: two senders of one kind on the same
/// sender prefix, id and channel at once, about 1 in 65536 per pair, which
/// makes a corrupt transfer rather than a clean failure. That risk is
/// accepted: 2 more bytes in every packet would cost a packet on many
/// transfers.
class DtpLayout {
  const DtpLayout(this.kind, {this.version = 0});

  /// What the transfer is: one of traxproto's [MeshTraxKind].
  final int kind;

  /// The version of its kind, in the high 4 bits of a packet's first byte:
  /// 0 until what the kind's bodies hold changes in a way a reader must
  /// know. A reader takes only its own version ([read]).
  final int version;

  /// Maximum blob we will ever put in one GRP_DATA packet.
  ///
  /// Binding limits, smallest first:
  ///   * raw log: the radio copies a heard packet to the app
  ///     (`PUSH_CODE_LOG_RX_DATA`) only up to 173 bytes (`MyMesh::logRxRaw`,
  ///     `MAX_FRAME_SIZE` 176 - 3), which is how a sender hears its packets
  ///     repeated. A packet is 2 (header, path length) + its path + 3 (channel
  ///     hash, MAC) + the ciphertext: whole 16-byte blocks of data type (2) +
  ///     length (1) + blob. 157 makes 160 bytes of ciphertext, so a 165-byte
  ///     packet heard with up to 8 bytes of path (4 repeaters with 2-byte IDs)
  ///     = **157** <- used. A flood in a region carries 4 bytes of transport
  ///     codes too, leaving up to 4 bytes of path; the first repeater's copy
  ///     still fits at any hash width (172 bytes at 3-byte IDs)
  ///   * app  `maxFrameSize` 172 - 9 byte RESP header = 163
  ///   * BLE  ATT_MTU 176 - 3 notify - 9 resp header  = 164
  ///   * radio `MAX_GROUP_DATA_LENGTH` 184 - 16 - 3   = 165
  ///   * serial `MAX_CHANNEL_DATA_LENGTH` 176 - 9     = 167
  static const int blobBytes = 157;

  /// A packet's header: the first byte(1) + sender_prefix(2) + retry(1) +
  /// id(1) + idx/total(1).
  static const int headerBytes = 6;

  /// Where the retry count is in a packet, in the high 4 bits.
  static const int retryByteOffset = 3;

  /// The repair packet spends one body byte on the XOR of the data body
  /// lengths.
  static const int parityLengthBytes = 1;

  /// Maximum body bytes in any packet, data or repair.
  static const int bodyBytes = blobBytes - headerBytes - parityLengthBytes;

  /// `total` is 4 bits and must be >= 1, so at most 15 data packets.
  static const int maxDataPackets = 15;

  /// Bytes of the sender public key repeated in every packet.
  static const int senderPrefixBytes = 2;

  /// The highest retry count a sender's own copies of a packet use: 0 to 7.
  static const int lastOwnCopy = 7;

  /// The retry counts 8 to 15 are answers to asks: the asker names one
  /// ([DtpRequest.answerNumber]), and every phone that answers it sends the
  /// packets with it, so their copies are one packet to the repeaters.
  static const int firstAnswerNumber = 8;
  static const int lastAnswerNumber = 15;

  /// Whether [retry] is an answer's number rather than a copy of the
  /// sender's own.
  static bool isAnswerNumber(int retry) =>
      retry >= firstAnswerNumber && retry <= lastAnswerNumber;

  /// A packet's first byte: [version] of [kind].
  int get firstByte => version << 4 | kind;

  /// The packets of transfer [id] with [bodies] as its data packets' bodies,
  /// in send order, each with its retry byte at 0.
  ///
  /// [senderPrefix] must come from the local node's public key (see
  /// [senderPrefixFromKey]); receivers key a transfer on it and drop packets
  /// whose prefix equals their own.
  ///
  /// [parity] appends the XOR repair packet, which rebuilds any one lost data
  /// packet.
  ///
  /// Throws [ArgumentError] for no bodies, more than [maxDataPackets] of
  /// them, or one longer than [bodyBytes].
  List<Uint8List> build({
    required List<Uint8List> bodies,
    required int senderPrefix,
    required int id,
    bool parity = true,
  }) {
    final total = bodies.length;
    if (total < 1 || total > maxDataPackets) {
      throw ArgumentError.value(
        total,
        'bodies',
        'must be 1 to $maxDataPackets bodies',
      );
    }
    for (final body in bodies) {
      if (body.length > bodyBytes) {
        throw ArgumentError.value(
          body.length,
          'bodies',
          'a body exceeds bodyBytes ($bodyBytes)',
        );
      }
    }

    Uint8List one(int index, Uint8List body) => packet(
      senderPrefix: senderPrefix,
      id: id,
      index: index,
      total: total,
      body: body,
    );

    return <Uint8List>[
      for (var i = 0; i < total; i++) one(i, bodies[i]),
      if (parity) one(total, parityBody(bodies)),
    ];
  }

  /// Packet [index] of transfer [id] of [total] data packets, with [body]
  /// after its header and its retry count at [retry]: byte for byte as
  /// [build] makes it, so a phone that holds the packet's body can send
  /// the sender's packet ([index] == [total] for the repair packet).
  Uint8List packet({
    required int senderPrefix,
    required int id,
    required int index,
    required int total,
    required Uint8List body,
    int retry = 0,
  }) => Uint8List.fromList(<int>[
    firstByte,
    (senderPrefix >> 8) & 0xFF,
    senderPrefix & 0xFF,
    retry.clamp(0, 15) << 4,
    id & 0xFF,
    ((index & 0x0F) << 4) | (total & 0x0F),
    ...body,
  ]);

  /// `[len_xor] + XOR(bodies zero-padded to [bodyBytes])`.
  static Uint8List parityBody(Iterable<Uint8List> bodies) {
    final xor = Uint8List(bodyBytes);
    var lenXor = 0;
    for (final body in bodies) {
      lenXor ^= body.length;
      for (var j = 0; j < body.length; j++) {
        xor[j] ^= body[j];
      }
    }
    return Uint8List.fromList(<int>[lenXor & 0xFF, ...xor]);
  }

  /// Reads the header of [blob], a packet of [meshTraxDataType], or null if
  /// it cannot be a packet of this [kind] and [version].
  DtpHeader? read(Uint8List blob) {
    if (blob.length < headerBytes) return null;
    if (blob.length > blobBytes) return null;
    if (blob[0] != firstByte || MeshTraxKind.of(blob) == 0) return null;
    final total = blob[5] & 0x0F;
    if (total == 0) return null;
    final index = (blob[5] >> 4) & 0x0F;
    if (index > total) return null; // index == total is the repair packet
    return DtpHeader(
      senderPrefix: ((blob[1] & 0xFF) << 8) | (blob[2] & 0xFF),
      id: blob[4] & 0xFF,
      index: index,
      total: total,
      retry: blob[retryByteOffset] >> 4,
    );
  }

  /// Packet [blob] as it goes the [retry]th time after its first (1 the first
  /// time again, up to 15): its retry count set. A new packet to every
  /// repeater, the same packet to a receiver ([same]).
  Uint8List again(Uint8List blob, int retry) {
    final again = Uint8List.fromList(blob);
    again[retryByteOffset] = retry.clamp(0, 15) << 4;
    return again;
  }

  /// Whether [a] and [b] are copies of one packet: the same bytes but for
  /// how many times it went before.
  bool same(Uint8List a, Uint8List b) {
    if (a.length != b.length || a.length <= retryByteOffset) return false;
    for (var i = 0; i < a.length; i++) {
      if (i != retryByteOffset && a[i] != b[i]) return false;
    }
    return true;
  }
}
