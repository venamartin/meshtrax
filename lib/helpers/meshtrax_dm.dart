import 'dart:convert';
import 'dart:typed_data';

import 'package:traxproto/traxproto.dart';

import 'smaz.dart';

/// A MeshTrax DM's text on the air. It is always packed, with nothing for
/// the user to set (owner, 2026-11-27): Smaz when that is smaller, as its
/// own bytes and not as text, else the UTF-8 as typed.
class MeshTraxDmText {
  const MeshTraxDmText._();

  static ({int packing, Uint8List bytes}) pack(String text) {
    final plain = Uint8List.fromList(utf8.encode(text));
    final smaz = Smaz.compressBytes(plain);
    return smaz.length < plain.length
        ? (packing: textSmaz, bytes: smaz)
        : (packing: textPlain, bytes: plain);
  }

  /// Null for a packing this MeshTrax does not know, and for bytes that
  /// are not that packing (off the air, from a peer at fault).
  static String? unpack(int packing, Uint8List bytes) {
    try {
      return switch (packing) {
        textPlain => utf8.decode(bytes, allowMalformed: true),
        textSmaz =>
          utf8.decode(Smaz.decompressBytes(bytes), allowMalformed: true),
        _ => null,
      };
    } on FormatException {
      return null;
    } on RangeError {
      return null;
    }
  }
}

/// A long route as MeshTrax's DM and ACK carry it inside (owner,
/// 2026-11-28: "A277,AA77,...FE53,AF27. Basically leaving the middle to
/// pathfinder"): its first two and last two repeaters. The radios need the
/// whole route on the outside of a routed packet; a second copy inside cost
/// two bytes a repeater, which over thirty repeaters left a DM sixteen bytes
/// of text. Each phone knows its own end for certain, and its own graph
/// knows the middle.
class MeshTraxRouteEnds {
  const MeshTraxRouteEnds._();

  /// Repeaters kept at each end.
  static const int kept = 2;

  /// [route], [width] bytes a code, as it is carried: whole up to four
  /// repeaters ([hops] 0, nothing to say), else its ends and the number of
  /// repeaters on the whole of it.
  static ({Uint8List bytes, int hops}) of(List<int> route, int width) {
    final hops = route.length ~/ width;
    if (hops <= 2 * kept) return (bytes: Uint8List.fromList(route), hops: 0);
    return (
      bytes: Uint8List.fromList([
        ...route.sublist(0, kept * width),
        ...route.sublist(route.length - kept * width),
      ]),
      hops: hops,
    );
  }

  /// Whether [carried] with its count [hops] is the ends of a longer route.
  static bool isEnds(List<int> carried, int hops, int width) =>
      hops > carried.length ~/ width && carried.length == 2 * kept * width;
}
