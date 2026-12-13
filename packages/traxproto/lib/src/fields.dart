import 'package:protobuf/protobuf.dart';

/// A field's tag: its number, then its wire type in the low 3 bits.
int fieldTag(int number, int wireType) => (number << 3) | wireType;

/// Steps over a field this code does not know. False when its wire type is
/// none of the four a message is made of: the bytes are not a message.
///
/// Not CodedBufferReader.skipField: it takes a negative length (a 5-byte
/// varint such as FA FF FF FF 0F) as a step back, reads the same tag again
/// and never ends. readBytesAsView throws a RangeError on one instead.
bool skipField(CodedBufferReader r, int tag) {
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
