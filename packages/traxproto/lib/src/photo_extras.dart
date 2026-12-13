import 'dart:typed_data';

import 'package:protobuf/protobuf.dart';

import 'fields.dart';

/// meshtrax.proto, PhotoExtras: what a photo carries besides its picture.
/// A field left empty or false is not sent. traxpix frames it in a photo's
/// first packet and gives the app its own PhotoExtras.
class PhotoExtrasMessage {
  PhotoExtrasMessage({
    this.tag = '',
    List<int>? position,
    this.subjectOnly = false,
    this.senderName = '',
  }) : position = Uint8List.fromList(position ?? const []);

  String tag;
  Uint8List position;
  bool subjectOnly;
  String senderName;

  Uint8List encode() {
    final w = CodedBufferWriter();
    if (tag.isNotEmpty) w.writeField(1, PbFieldType.OS, tag);
    if (position.isNotEmpty) w.writeField(2, PbFieldType.OY, position);
    if (subjectOnly) w.writeField(3, PbFieldType.OB, true);
    if (senderName.isNotEmpty) w.writeField(4, PbFieldType.OS, senderName);
    return w.toBuffer();
  }

  /// Null when [bytes] are not a protobuf message, whatever they hold: they
  /// come off the air. Fields this code does not know are skipped.
  static PhotoExtrasMessage? decode(List<int> bytes) {
    final m = PhotoExtrasMessage();
    try {
      final r = CodedBufferReader(bytes);
      while (true) {
        final tag = r.readTag();
        if (tag == 0) return m;
        if (tag == fieldTag(1, WIRETYPE_LENGTH_DELIMITED)) {
          m.tag = r.readString();
        } else if (tag == fieldTag(2, WIRETYPE_LENGTH_DELIMITED)) {
          m.position = r.readBytes();
        } else if (tag == fieldTag(3, WIRETYPE_VARINT)) {
          m.subjectOnly = r.readBool();
        } else if (tag == fieldTag(4, WIRETYPE_LENGTH_DELIMITED)) {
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
