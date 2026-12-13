import 'dart:typed_data';

import 'package:protobuf/protobuf.dart';

import 'fields.dart';

/// meshtrax.proto, TrexExtras: what a Trex carries besides its parts, after
/// the known content of one of them. A field left empty is not sent.
/// traxtrex puts it in a part and reads it back.
class TrexExtrasMessage {
  TrexExtrasMessage({this.senderName = ''});

  String senderName;

  Uint8List encode() {
    final w = CodedBufferWriter();
    if (senderName.isNotEmpty) w.writeField(1, PbFieldType.OS, senderName);
    return w.toBuffer();
  }

  /// Null when [bytes] are not a protobuf message, whatever they hold: they
  /// come off the air. Fields this code does not know are skipped.
  static TrexExtrasMessage? decode(List<int> bytes) {
    final m = TrexExtrasMessage();
    try {
      final r = CodedBufferReader(bytes);
      while (true) {
        final tag = r.readTag();
        if (tag == 0) return m;
        if (tag == fieldTag(1, WIRETYPE_LENGTH_DELIMITED)) {
          m.senderName = r.readString();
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
