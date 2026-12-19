import 'dart:typed_data';

import 'package:protobuf/protobuf.dart';

import 'fields.dart';

/// The versions of the fixed byte and the messages behind it that this code
/// writes and reads (docs/technical/dm-rules.md, "Two versions"). 0 is the
/// only one 1.12.1 reads: it skips any other unread. 1 (1.12.2) carries the
/// same messages with less of the way in them.
///
/// VERSION 0: goes, with [directReadsVersion1], once every phone reads 1.
const int directVersion0 = 0;
const int directVersion1 = 1;

/// The spare bit a phone that reads version 1 sets on each version-0 packet
/// it sends: 1.12.1 ignores the spare bits, and a 1.12.2 phone that sees it
/// sends version 1 from then on.
///
/// VERSION 0: goes with version 0.
const int directReadsVersion1 = 0x01;

/// How [DirectMessage.text] is packed (meshtrax.proto, TextPacking).
const int textPlain = 0;
const int textSmaz = 1;

/// The fixed byte in front of a DM or its ACK, then the message: the
/// version in the top 3 bits, the side bit ([senderSortsAbove]: the sender's
/// key sorts above the receiver's, which tells a packet from its own echo),
/// 4 spare bits, the lowest of them [directReadsVersion1] on a version-0
/// packet of a phone that reads version 1.
Uint8List frameDirect(
  Uint8List message, {
  required bool senderSortsAbove,
  int version = directVersion0,
  bool readsVersion1 = false,
}) =>
    Uint8List.fromList([
      (version << 5) |
          (senderSortsAbove ? 0x10 : 0) |
          (readsVersion1 ? directReadsVersion1 : 0),
      ...message,
    ]);

/// What the fixed byte of a blob [frameDirect] made says, and the message
/// bytes. [readsVersion1]: the sender reads version 1, as a version-1
/// packet says by itself. Null for an empty blob or a version this code
/// does not know, whose body is never read.
({
  int version,
  bool readsVersion1,
  bool senderSortsAbove,
  Uint8List message,
})? unframeDirect(List<int> blob) {
  if (blob.isEmpty) return null;
  final version = blob[0] >> 5;
  if (version != directVersion0 && version != directVersion1) return null;
  return (
    version: version,
    readsVersion1:
        version == directVersion1 || blob[0] & directReadsVersion1 != 0,
    senderSortsAbove: blob[0] & 0x10 != 0,
    message: Uint8List.fromList(blob.sublist(1)),
  );
}

/// meshtrax.proto, DirectMessage. A field left at 0 or empty is not sent.
class DirectMessage {
  DirectMessage({
    this.number = 0,
    this.tryNumber = 0,
    this.time = 0,
    List<int>? route,
    List<int>? hears,
    List<int>? heardBy,
    this.codeBytes = 0,
    this.packing = textPlain,
    List<int>? text,
    this.ackHeard = 0,
    this.routeHops = 0,
    this.got = 0,
    this.gotTries = 0,
  })  : route = Uint8List.fromList(route ?? const []),
        hears = Uint8List.fromList(hears ?? const []),
        heardBy = Uint8List.fromList(heardBy ?? const []),
        text = Uint8List.fromList(text ?? const []);

  int number;
  int tryNumber;
  int time;
  Uint8List route;
  Uint8List hears;
  Uint8List heardBy;
  int codeBytes;
  int packing;
  Uint8List text;
  int ackHeard;
  int routeHops;
  int got;
  int gotTries;

  /// [ackHeard] for the answer to try [tryNumber] of the message numbered
  /// [answered], in a message numbered [number]. 0 when it cannot be said:
  /// the answered message is not an earlier one, or the try is above 31.
  static int ackHeardFor(int number, int answered, int tryNumber) {
    final back = number - answered;
    if (back <= 0 || back > 0x3FFFFFF || tryNumber < 0 || tryNumber > 31) {
      return 0;
    }
    return back * 32 + tryNumber;
  }

  /// The message number and try [ackHeard] names, null when it names none.
  ({int number, int tryNumber})? get ackHeardOf => ackHeard < 32
      ? null
      : (number: number - ackHeard ~/ 32, tryNumber: ackHeard % 32);

  Uint8List encode() {
    final w = CodedBufferWriter();
    if (number != 0) w.writeField(1, PbFieldType.OU3, number.toUnsigned(32));
    if (tryNumber != 0) w.writeField(2, PbFieldType.OU3, tryNumber.toUnsigned(32));
    if (time != 0) w.writeField(3, PbFieldType.OF3, time.toUnsigned(32));
    if (route.isNotEmpty) w.writeField(4, PbFieldType.OY, route);
    if (hears.isNotEmpty) w.writeField(5, PbFieldType.OY, hears);
    if (heardBy.isNotEmpty) w.writeField(6, PbFieldType.OY, heardBy);
    if (codeBytes != 0) w.writeField(7, PbFieldType.OU3, codeBytes);
    if (packing != 0) w.writeField(8, PbFieldType.OU3, packing);
    if (text.isNotEmpty) w.writeField(9, PbFieldType.OY, text);
    if (ackHeard != 0) w.writeField(10, PbFieldType.OU3, ackHeard.toUnsigned(32));
    if (routeHops != 0) w.writeField(11, PbFieldType.OU3, routeHops);
    if (got != 0) w.writeField(12, PbFieldType.OU3, got.toUnsigned(32));
    if (gotTries != 0) w.writeField(13, PbFieldType.OU3, gotTries.toUnsigned(32));
    return w.toBuffer();
  }

  /// Null when [bytes] are not a protobuf message, whatever they hold: they
  /// come off the air. Fields this code does not know are skipped.
  static DirectMessage? decode(List<int> bytes) {
    final m = DirectMessage();
    try {
      final r = CodedBufferReader(bytes);
      while (true) {
        final tag = r.readTag();
        if (tag == 0) return m;
        if (tag == fieldTag(1, WIRETYPE_VARINT)) {
          m.number = r.readUint32();
        } else if (tag == fieldTag(2, WIRETYPE_VARINT)) {
          m.tryNumber = r.readUint32();
        } else if (tag == fieldTag(3, WIRETYPE_FIXED32)) {
          m.time = r.readFixed32();
        } else if (tag == fieldTag(4, WIRETYPE_LENGTH_DELIMITED)) {
          m.route = r.readBytes();
        } else if (tag == fieldTag(5, WIRETYPE_LENGTH_DELIMITED)) {
          m.hears = r.readBytes();
        } else if (tag == fieldTag(6, WIRETYPE_LENGTH_DELIMITED)) {
          m.heardBy = r.readBytes();
        } else if (tag == fieldTag(7, WIRETYPE_VARINT)) {
          m.codeBytes = r.readUint32();
        } else if (tag == fieldTag(8, WIRETYPE_VARINT)) {
          m.packing = r.readUint32();
        } else if (tag == fieldTag(9, WIRETYPE_LENGTH_DELIMITED)) {
          m.text = r.readBytes();
        } else if (tag == fieldTag(10, WIRETYPE_VARINT)) {
          m.ackHeard = r.readUint32();
        } else if (tag == fieldTag(11, WIRETYPE_VARINT)) {
          m.routeHops = r.readUint32();
        } else if (tag == fieldTag(12, WIRETYPE_VARINT)) {
          m.got = r.readUint32();
        } else if (tag == fieldTag(13, WIRETYPE_VARINT)) {
          m.gotTries = r.readUint32();
        } else if (!skipField(r, tag)) {
          return null;
        }
      }
    } on InvalidProtocolBufferException {
      return null;
    } on RangeError {
      // A length that runs past the end, or a negative one.
      return null;
    }
  }
}

/// meshtrax.proto, DirectAck. A field left at 0 or empty is not sent.
class DirectAck {
  DirectAck({
    this.number = 0,
    this.tryNumber = 0,
    this.triesArrived = 0,
    List<int>? cameBy,
    this.level = 0,
    List<int>? route,
    List<int>? hears,
    List<int>? heardBy,
    this.codeBytes = 0,
    this.cameByHops = 0,
    this.routeHops = 0,
    this.dmTime = 0,
    this.copy = 0,
  })  : cameBy = Uint8List.fromList(cameBy ?? const []),
        route = Uint8List.fromList(route ?? const []),
        hears = Uint8List.fromList(hears ?? const []),
        heardBy = Uint8List.fromList(heardBy ?? const []);

  int number;
  int tryNumber;
  int triesArrived;
  Uint8List cameBy;
  int level;
  Uint8List route;
  Uint8List hears;
  Uint8List heardBy;
  int codeBytes;
  int cameByHops;
  int routeHops;

  /// On the answer to a standard DM (number 0): the time that DM carries,
  /// which names it to its sender. 0: none.
  int dmTime;

  /// 1: this ACK sent again, a new packet; 0: the first.
  int copy;

  Uint8List encode() {
    final w = CodedBufferWriter();
    if (number != 0) w.writeField(1, PbFieldType.OU3, number.toUnsigned(32));
    if (tryNumber != 0) w.writeField(2, PbFieldType.OU3, tryNumber.toUnsigned(32));
    if (triesArrived != 0) w.writeField(3, PbFieldType.OU3, triesArrived.toUnsigned(32));
    if (cameBy.isNotEmpty) w.writeField(4, PbFieldType.OY, cameBy);
    if (level != 0) w.writeField(5, PbFieldType.OS3, level);
    if (route.isNotEmpty) w.writeField(6, PbFieldType.OY, route);
    if (hears.isNotEmpty) w.writeField(7, PbFieldType.OY, hears);
    if (heardBy.isNotEmpty) w.writeField(8, PbFieldType.OY, heardBy);
    if (codeBytes != 0) w.writeField(9, PbFieldType.OU3, codeBytes);
    if (cameByHops != 0) w.writeField(11, PbFieldType.OU3, cameByHops);
    if (routeHops != 0) w.writeField(12, PbFieldType.OU3, routeHops);
    if (dmTime != 0) w.writeField(13, PbFieldType.OF3, dmTime.toUnsigned(32));
    if (copy != 0) w.writeField(14, PbFieldType.OU3, copy.toUnsigned(32));
    return w.toBuffer();
  }

  /// Null when [bytes] are not a protobuf message, whatever they hold: they
  /// come off the air. Fields this code does not know are skipped.
  static DirectAck? decode(List<int> bytes) {
    final m = DirectAck();
    try {
      final r = CodedBufferReader(bytes);
      while (true) {
        final tag = r.readTag();
        if (tag == 0) return m;
        if (tag == fieldTag(1, WIRETYPE_VARINT)) {
          m.number = r.readUint32();
        } else if (tag == fieldTag(2, WIRETYPE_VARINT)) {
          m.tryNumber = r.readUint32();
        } else if (tag == fieldTag(3, WIRETYPE_VARINT)) {
          m.triesArrived = r.readUint32();
        } else if (tag == fieldTag(4, WIRETYPE_LENGTH_DELIMITED)) {
          m.cameBy = r.readBytes();
        } else if (tag == fieldTag(5, WIRETYPE_VARINT)) {
          m.level = r.readSint32();
        } else if (tag == fieldTag(6, WIRETYPE_LENGTH_DELIMITED)) {
          m.route = r.readBytes();
        } else if (tag == fieldTag(7, WIRETYPE_LENGTH_DELIMITED)) {
          m.hears = r.readBytes();
        } else if (tag == fieldTag(8, WIRETYPE_LENGTH_DELIMITED)) {
          m.heardBy = r.readBytes();
        } else if (tag == fieldTag(9, WIRETYPE_VARINT)) {
          m.codeBytes = r.readUint32();
        } else if (tag == fieldTag(11, WIRETYPE_VARINT)) {
          m.cameByHops = r.readUint32();
        } else if (tag == fieldTag(12, WIRETYPE_VARINT)) {
          m.routeHops = r.readUint32();
        } else if (tag == fieldTag(13, WIRETYPE_FIXED32)) {
          m.dmTime = r.readFixed32();
        } else if (tag == fieldTag(14, WIRETYPE_VARINT)) {
          m.copy = r.readUint32();
        } else if (!skipField(r, tag)) {
          return null;
        }
      }
    } on InvalidProtocolBufferException {
      return null;
    } on RangeError {
      // A length that runs past the end, or a negative one.
      return null;
    }
  }
}

/// The repeaters a `hears` or `heard_by` field names, the best first: each
/// its code ([codeBytes] bytes, 0 meaning 2) and its level in whole dB, null
/// when not known (a level byte of 0).
List<({Uint8List code, int? level})> repeaterLevels(
    List<int> bytes, int codeBytes) {
  final width = codeBytes == 0 ? 2 : codeBytes;
  return [
    for (var i = 0; i + width < bytes.length; i += width + 1)
      (
        code: Uint8List.fromList(bytes.sublist(i, i + width)),
        level: bytes[i + width] == 0 ? null : bytes[i + width] - 128,
      ),
  ];
}
