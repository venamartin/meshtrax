import 'dart:typed_data';

import 'package:protobuf/protobuf.dart';

int _tag(int number, int wireType) => (number << 3) | wireType;

/// Steps over a field this code does not know, as DirectMessage does. False
/// when its wire type is none of the four a message is made of.
///
/// Not CodedBufferReader.skipField: it takes a negative length (a 5-byte
/// varint such as FA FF FF FF 0F) as a step back, reads the same tag again
/// and never ends. readBytesAsView throws a RangeError on one instead.
bool _skip(CodedBufferReader r, int tag) {
  switch (tag & 7) {
    case WIRETYPE_VARINT:
      r.readUint64();
    case WIRETYPE_FIXED64:
      r.readFixed64();
    case WIRETYPE_LENGTH_DELIMITED:
      r.readBytesAsView();
    case WIRETYPE_FIXED32:
      r.readFixed32();
    default:
      return false;
  }
  return true;
}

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

  /// Null when [bytes] are not a protobuf message, whatever they hold: they
  /// come off the air. Fields this code does not know are skipped.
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
        } else if (!_skip(r, tag)) {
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
