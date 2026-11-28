import 'dart:typed_data';

import 'package:protobuf/protobuf.dart';

int _tag(int number, int wireType) => (number << 3) | wireType;

/// meshtrax.proto, PhotoExtras: what a photo carries besides its picture.
/// A field left empty or false is not sent. traxpix frames it in a photo's
/// first packet and gives the app its own PhotoExtras.
class PhotoExtrasMessage {
  PhotoExtrasMessage({
    this.tag = '',
    List<int>? position,
    this.subjectOnly = false,
  }) : position = Uint8List.fromList(position ?? const []);

  String tag;
  Uint8List position;
  bool subjectOnly;

  Uint8List encode() {
    final w = CodedBufferWriter();
    if (tag.isNotEmpty) w.writeField(1, PbFieldType.OS, tag);
    if (position.isNotEmpty) w.writeField(2, PbFieldType.OY, position);
    if (subjectOnly) w.writeField(3, PbFieldType.OB, true);
    return w.toBuffer();
  }

  /// Null when [bytes] are not a protobuf message. Fields this code does
  /// not know are skipped.
  static PhotoExtrasMessage? decode(List<int> bytes) {
    final m = PhotoExtrasMessage();
    try {
      final r = CodedBufferReader(bytes);
      while (true) {
        final tag = r.readTag();
        if (tag == 0) return m;
        if (tag == _tag(1, WIRETYPE_LENGTH_DELIMITED)) {
          m.tag = r.readString();
        } else if (tag == _tag(2, WIRETYPE_LENGTH_DELIMITED)) {
          m.position = r.readBytes();
        } else if (tag == _tag(3, WIRETYPE_VARINT)) {
          m.subjectOnly = r.readBool();
        } else if (!r.skipField(tag)) {
          return m;
        }
      }
    } on InvalidProtocolBufferException {
      return null;
    }
  }
}
