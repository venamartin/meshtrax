import 'dart:typed_data';

import 'package:traxproto/traxproto.dart';

/// What a request asks for ([ChannelRequest.kind]): 1 to 15, 0 reserved.
abstract final class ChannelRequestKind {
  /// The packets of a photo the asker is missing: answered with the packets
  /// again (traxdtp's `DtpRequest`).
  static const int photoPackets = 1;

  /// The parts of a Trex the asker is missing: answered with those parts
  /// again (traxdtp's `DtpRequest`, as a photo's).
  static const int trexParts = 2;

  /// The packets of a voice note the asker is missing: answered with those
  /// packets again (traxdtp's `DtpRequest`, as a photo's).
  static const int voicePackets = 3;
}

/// A request one node makes of another, or of anyone, on a channel: kind 4
/// of MeshTrax's data type (traxproto's [meshTraxDataType]). Generic: what
/// is asked is its [kind], and each kind sets its own body and how it is
/// answered.
///
/// ```
///   off  size  field
///   0    1     version << 4 | 4: version 0, kind 4 (request), as every
///              MeshTrax packet starts
///   1    2     asker: the first 2 bytes of the asker's public key
///   3    1     kind: what is asked (high 4 bits; 0 reserved); the low 4
///              bits are 0, as in every MeshTrax packet
///   4    2     build: the asker's MeshTrax build, the number after the +
///              in its version (252 in 1.12.1+252), low byte first; 0
///              unknown
///   6    1     id: the asker's own number for this request, so an answer
///              can name it
///   7    2     asked: the first 2 bytes of the public key of the node
///              asked; 0000 is anyone who can answer
///   9    ..    the kind's own bytes; a receiver ignores bytes past the
///              ones its kind knows
/// ```
///
/// A node takes a request only when it is the one asked, or anyone is, and
/// it knows the kind; anything else, an unknown version too, it ignores.
class ChannelRequest {
  ChannelRequest({
    required this.kind,
    required this.id,
    required this.asker,
    this.asked = anyone,
    this.build = 0,
    Uint8List? body,
  }) : body = body ?? Uint8List(0);

  /// [asked] when any node that can answer may.
  static const int anyone = 0x0000;

  /// The version this build writes and reads.
  static const int version = 0;

  static const int _firstByte = version << 4 | MeshTraxKind.request;

  static const int _headerBytes = 9;

  final int kind;
  final int build;
  final int id;
  final int asker;
  final int asked;
  final Uint8List body;

  /// Whether the node whose public key starts with [prefix] is asked.
  bool isFor(int prefix) => asked == anyone || asked == prefix;

  Uint8List encode() => Uint8List.fromList([
    _firstByte,
    (asker >> 8) & 0xFF,
    asker & 0xFF,
    (kind & 0x0F) << 4,
    build & 0xFF,
    (build >> 8) & 0xFF,
    id & 0xFF,
    (asked >> 8) & 0xFF,
    asked & 0xFF,
    ...body,
  ]);

  /// The request [bytes] are, or null when they are too short to be one,
  /// not a request, or of a version this build doesn't know.
  static ChannelRequest? decode(Uint8List bytes) {
    if (bytes.length < _headerBytes ||
        bytes[0] != _firstByte ||
        MeshTraxKind.of(bytes) == 0 ||
        bytes[3] >> 4 == 0) {
      return null;
    }
    return ChannelRequest(
      kind: bytes[3] >> 4,
      build: bytes[4] | (bytes[5] << 8),
      id: bytes[6],
      asker: (bytes[1] << 8) | bytes[2],
      asked: (bytes[7] << 8) | bytes[8],
      body: Uint8List.fromList(bytes.sublist(_headerBytes)),
    );
  }

  @override
  String toString() =>
      'ChannelRequest(kind $kind, id $id, '
      '${asker.toRadixString(16).padLeft(4, '0')} asks '
      '${asked == anyone ? 'anyone' : asked.toRadixString(16).padLeft(4, '0')}, '
      'build $build, ${body.length} bytes)';
}
