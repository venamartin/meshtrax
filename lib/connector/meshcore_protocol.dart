import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:traxproto/traxproto.dart' show cutUtf8;

import '../helpers/path_helper.dart';

// Buffer Reader - sequential binary data reader with pointer tracking
class BufferReader {
  int _pointer = 0;
  int _lastPointer = 0;
  final Uint8List _buffer;

  BufferReader(Uint8List data) : _buffer = Uint8List.fromList(data);

  int get remaining => _buffer.length - _pointer;

  int readByte() => readBytes(1)[0];

  Uint8List readBytes(int count) {
    _lastPointer = _pointer;
    if (_pointer + count > _buffer.length) {
      throw RangeError(
        'Attempted to read $count bytes at offset $_pointer, but only $remaining bytes remaining in buffer of length ${_buffer.length}',
      );
    }
    final data = _buffer.sublist(_pointer, _pointer + count);
    _pointer += count;
    return data;
  }

  void skipBytes(int count) {
    _lastPointer = _pointer;
    if (_pointer + count > _buffer.length) {
      throw RangeError(
        'Attempted to skip $count bytes at offset $_pointer, but only $remaining bytes remaining in buffer of length ${_buffer.length}',
      );
    }
    _pointer += count;
  }

  Uint8List readRemainingBytes() => readBytes(remaining);

  String readCStringGreedy(int maxLength) {
    _lastPointer = _pointer;
    final value = <int>[];
    final bytes = readBytes(maxLength);
    for (final byte in bytes) {
      if (byte == 0) break;
      value.add(byte);
    }
    try {
      return utf8.decode(Uint8List.fromList(value), allowMalformed: true);
    } catch (e) {
      return String.fromCharCodes(value); // Latin-1 fallback
    }
  }

  String readCString({int maxLength = -1}) {
    final backupPointer = _pointer;
    final value = <int>[];
    int counter = 0;
    final maxLen = maxLength >= 0 ? maxLength : remaining;
    while (counter < maxLen) {
      final byte = readByte();
      if (byte == 0) break;
      value.add(byte);
      counter++;
    }
    _lastPointer = backupPointer;
    try {
      return utf8.decode(Uint8List.fromList(value), allowMalformed: true);
    } catch (e) {
      return String.fromCharCodes(value); // Latin-1 fallback
    }
  }

  int readUInt8() => readBytes(1).buffer.asByteData().getUint8(0);
  int readInt8() => readBytes(1).buffer.asByteData().getInt8(0);
  int readUInt16LE() =>
      readBytes(2).buffer.asByteData().getUint16(0, Endian.little);
  int readUInt16BE() =>
      readBytes(2).buffer.asByteData().getUint16(0, Endian.big);
  int readUInt32LE() =>
      readBytes(4).buffer.asByteData().getUint32(0, Endian.little);
  int readUInt32BE() =>
      readBytes(4).buffer.asByteData().getUint32(0, Endian.big);
  int readInt16LE() =>
      readBytes(2).buffer.asByteData().getInt16(0, Endian.little);
  int readInt16BE() => readBytes(2).buffer.asByteData().getInt16(0, Endian.big);
  int readInt32LE() =>
      readBytes(4).buffer.asByteData().getInt32(0, Endian.little);

  int readInt24BE() {
    var value = (readByte() << 16) | (readByte() << 8) | readByte();
    if ((value & 0x800000) != 0) value -= 0x1000000;
    return value;
  }

  void resetPointer() => _pointer = 0;
  void rewind() => _pointer = _lastPointer;
}

// Buffer Writer - accumulating binary data builder
class BufferWriter {
  final BytesBuilder _builder = BytesBuilder();

  Uint8List toBytes() => _builder.toBytes();

  void writeByte(int byte) => _builder.addByte(byte);
  void writeBytes(Uint8List bytes) => _builder.add(bytes);

  void writeUInt16LE(int num) {
    final bytes = Uint8List(2)
      ..buffer.asByteData().setUint16(0, num, Endian.little);
    writeBytes(bytes);
  }

  void writeUInt32LE(int num) {
    final bytes = Uint8List(4)
      ..buffer.asByteData().setUint32(0, num, Endian.little);
    writeBytes(bytes);
  }

  void writeInt32LE(int num) {
    final bytes = Uint8List(4)
      ..buffer.asByteData().setInt32(0, num, Endian.little);
    writeBytes(bytes);
  }

  void writeString(String string) =>
      writeBytes(Uint8List.fromList(utf8.encode(string)));

  void writeCString(String string, int maxLength) {
    final bytes = Uint8List(maxLength);
    final encoded = utf8.encode(string);
    for (var i = 0; i < maxLength - 1 && i < encoded.length; i++) {
      bytes[i] = encoded[i];
    }
    writeBytes(bytes);
  }

  void writeHex(String hex) {
    writeBytes(hex2Uint8List(hex));
  }

  void writeBytesPadded(Uint8List bytes, int totalLength) {
    // Path data (64 bytes, zero-padded)
    final bytesPadded = Uint8List(totalLength);
    final len = bytes.length < totalLength ? bytes.length : totalLength;
    if (bytes.isNotEmpty && len > 0) {
      final copyLen = bytes.length < totalLength ? bytes.length : totalLength;
      for (int i = 0; i < copyLen; i++) {
        bytesPadded[i] = bytes[i];
      }
    }
    writeBytes(bytesPadded);
  }
}

Uint8List hex2Uint8List(String hex) {
  // Validate hex string length is even and not empty
  if (hex.isEmpty || hex.length % 2 != 0) {
    throw FormatException('Invalid hex string length: ${hex.length}');
  }
  List<int> result = [];
  for (int i = 0; i < hex.length ~/ 2; i++) {
    final hexByte = hex.substring(i * 2, i * 2 + 2);
    final byte = int.tryParse(hexByte, radix: 16);
    if (byte == null) {
      throw FormatException('Invalid hex characters at position $i: $hexByte');
    }
    result.add(byte);
  }
  return Uint8List.fromList(result);
}

// Command codes (to device)
const int cmdAppStart = 1;
const int cmdSendTxtMsg = 2;
const int cmdSendChannelTxtMsg = 3;
const int cmdGetContacts = 4;
const int cmdGetDeviceTime = 5;
const int cmdSetDeviceTime = 6;
const int cmdSendSelfAdvert = 7;
const int cmdSetAdvertName = 8;
const int cmdAddUpdateContact = 9;
const int cmdSyncNextMessage = 10;
const int cmdSetRadioParams = 11;
const int cmdSetRadioTxPower = 12;
const int cmdResetPath = 13;
const int cmdSetAdvertLatLon = 14;
const int cmdRemoveContact = 15;
const int cmdShareContact = 16;
const int cmdExportContact = 17;
const int cmdImportContact = 18;
const int cmdReboot = 19;
const int cmdGetBattAndStorage = 20;
const int cmdSetTuningParams = 21;
const int cmdDeviceQuery = 22;
const int cmdExportPrivateKey = 23;
const int cmdImportPrivateKey = 24;
const int cmdSendRawData = 25;
const int cmdSendLogin = 26;
const int cmdSendStatusReq = 27;
const int cmdHasConnection = 28;
const int cmdLogout = 29;
const int cmdGetContactByKey = 30;
const int cmdGetChannel = 31;
const int cmdSetChannel = 32;
const int cmdSendTracePath = 36;
const int cmdSetDevicePin = 37;
const int cmdSetOtherParams = 38;
const int cmdSendTelemetryReq = 39;
const int cmdGetCustomVar = 40;
const int cmdSetCustomVar = 41;
const int cmdGetTuningParams = 43;
const int cmdSendBinaryReq = 50;
// [52][0][pubkey x32]: a flooded telemetry request whose reply carries both
// routes (companion_radio MyMesh.cpp).
const int cmdSendPathDiscoveryReq = 52;
const int cmdSetFloodScopeKey = 54;
const int cmdSendControlData = 55;
const int cmdGetStats = 56;
const int cmdSendAnonReq = 57;
const int cmdSetAutoAddConfig = 58;
const int cmdGetAutoAddConfig = 59;
const int cmdGetAllowedRepeatFreq = 60;
const int cmdSetPathHashMode = 61;
const int cmdSendChannelData = 62;
const int cmdSetDefaultFloodScope = 63;
const int cmdGetDefaultFloodScope = 64;
const int cmdSendRawPacket = 65;
const int cmdRunCliCommand = 66; // firmware ver 14+

// Text message types
const int txtTypePlain = 0;
const int txtTypeCliData = 1; // command to a repeater/room/sensor, or any CLI reply
const int txtTypeSigned = 2;
const int txtTypeCliCommand = 3; // command to a companion, firmware ver 14+

// Repeater request types (for server requests)
const int reqTypeGetStatus = 0x01;
const int reqTypeKeepAlive = 0x02;
const int reqTypeGetTelemetry = 0x03;
const int reqTypeGetMinMaxAvg = 0x04; // sensors, since firmware 1.7.3
const int reqTypeGetAccessList = 0x05;
const int reqTypeGetNeighbors = 0x06;
const int reqTypeSubscribe = 0x08; // sensors, firmware 1.18+
const int reqTypeUnsubscribe = 0x09; // sensors, firmware 1.18+

/// The entries of a [reqTypeGetAccessList] answer: a 6-byte key prefix and
/// a permissions byte each. The answer comes decrypted in whole 16-byte
/// blocks, so it can end in zero padding, which is no one.
List<({Uint8List prefix, int permissions})> parseAccessList(
  Uint8List payload,
) => [
  for (var i = 0; i + 7 <= payload.length; i += 7)
    if (payload.sublist(i, i + 7).any((b) => b != 0))
      (prefix: payload.sublist(i, i + 6), permissions: payload[i + 6]),
];

// Repeater response codes
const int respServerLoginOk = 0;

// Response codes (from device)
const int respCodeOk = 0;
const int respCodeErr = 1;
const int respCodeContactsStart = 2;
const int respCodeContact = 3;
const int respCodeEndOfContacts = 4;
const int respCodeSelfInfo = 5;
const int respCodeSent = 6;
const int respCodeContactMsgRecv = 7;
const int respCodeChannelMsgRecv = 8;
const int respCodeCurrTime = 9;
const int respCodeNoMoreMessages = 10;
const int respCodeExportContact = 11;
const int respCodeBattAndStorage = 12;
const int respCodeDeviceInfo = 13;
const int respCodePrivateKey = 14;
const int respCodeDisabled = 15;
const int respCodeContactMsgRecvV3 = 16;
const int respCodeChannelMsgRecvV3 = 17;
const int respCodeChannelInfo = 18;
const int respCodeCustomVars = 21;
const int respCodeTuningParams = 23;
const int respCodeStats = 24;
const int respCodeAutoAddConfig = 25;
const int respCodeAllowedRepeatFreq = 26;
const int respCodeChannelDataRecv = 27;
const int respCodeDefaultFloodScope = 28;
const int respCodeCliReply = 29;

const int errCodeTableFull = 3;

const int statsTypeCore = 0;
const int statsTypeRadio = 1;
const int statsTypePackets = 2;

// Push codes (async from device)
const int pushCodeAdvert = 0x80;
const int pushCodePathUpdated = 0x81;
const int pushCodeSendConfirmed = 0x82;
const int pushCodeMsgWaiting = 0x83;
const int pushCodeRawData = 0x84;
const int pushCodeLoginSuccess = 0x85;
const int pushCodeLoginFail = 0x86;
const int pushCodeStatusResponse = 0x87;
const int pushCodeLogRxData = 0x88;
const int pushCodeTraceData = 0x89;
const int pushCodeNewAdvert = 0x8A;
const int pushCodeTelemetryResponse = 0x8B;
const int pushCodeBinaryResponse = 0x8C;
const int pushCodePathDiscoveryResponse = 0x8D;
const int pushCodeControlData = 0x8E;
const int pushCodeContactDeleted = 0x8F;
const int pushCodeContactsFull = 0x90;

// Control payload types
const int ctlTypeNodeDiscoverReq = 0x80;
const int ctlTypeNodeDiscoverResp = 0x90;

// Contact/advertisement types
const int advTypeChat = 1;
const int advTypeRepeater = 2;
const int advTypeRoom = 3;
const int advTypeSensor = 4;

const int teleModeDeny = 0;
const int teleModeAllowFlags = 1; // use contact.flags
const int teleModeAllowAll = 2;

// Payload Types
const int payloadTypeREQ =
    0x00; // request (prefixed with dest/src hashes, MAC) (enc data: timestamp, blob)
const int payloadTypeRESPONSE =
    0x01; // response to REQ or ANON_REQ (prefixed with dest/src hashes, MAC) (enc data: timestamp, blob)
const int payloadTypeTXTMSG =
    0x02; // a plain text message (prefixed with dest/src hashes, MAC) (enc data: timestamp, text)
const int payloadTypeACK = 0x03; // a simple ack
const int payloadTypeADVERT = 0x04; // a node advertising its Identity
const int payloadTypeGRPTXT =
    0x05; // an (unverified) group text message (prefixed with channel hash, MAC) (enc data: timestamp, "name: msg")
const int payloadTypeGRPDATA =
    0x06; // an (unverified) group datagram (prefixed with channel hash, MAC) (enc data: timestamp, blob)
const int payloadTypeANONREQ =
    0x07; // generic request (prefixed with dest_hash, ephemeral pub_key, MAC) (enc data: ...)
const int payloadTypePATH =
    0x08; // returned path (prefixed with dest/src hashes, MAC) (enc data: path, extra)
const int payloadTypeTRACE = 0x09; // trace a path, collecting SNI for each hop
const int payloadTypeMULTIPART = 0x0A; // packet is one of a set of packets
const int payloadTypeCONTROL = 0x0B; // a control/discovery packet
//...
const int payloadTypeRawCustom =
    0x0F; // custom packet as raw bytes, for applications with custom encryption, payloads, etc

//auto-add flags
const int autoAddOverwriteOldestFlag =
    1 << 0; // 0x01 - overwrite oldest non-favourite when full
const int autoAddChatFlag =
    1 << 1; // 0x02 - auto-add Chat (Companion) (ADV_TYPE_CHAT)
const int autoAddRepeaterFlag =
    1 << 2; // 0x04 - auto-add Repeater (ADV_TYPE_REPEATER)
const int autoAddRoomServerFlag =
    1 << 3; // 0x08 - auto-add Room Server (ADV_TYPE_ROOM)
const int autoAddSensorFlag =
    1 << 4; // 0x10 - auto-add Sensor (ADV_TYPE_SENSOR)

// Sizes
const int pubKeySize = 32;
const int signatureSize = 64;
const int maxPathSize = 64;
const int maxNameSize = 32;
const int maxFrameSize = 176;

const int appProtocolVersion = 3;
// Matches firmware MAX_TEXT_LEN (10 * CIPHER_BLOCK_SIZE).
const int maxTextPayloadBytes = 160;

/// From the fifth attempt on (attempt index > 3) the firmware hides the
/// attempt number in two extra bytes after the text, and refuses a text
/// longer than this outright (BaseChatMesh::composeMsgPacket: `attempt > 3
/// && text_len > MAX_TEXT_LEN-2` → MSG_SEND_FAILED).
const int maxTextBytesForLateAttempt = maxTextPayloadBytes - 2;

/// Attempts a DM longer than [maxTextBytesForLateAttempt] can get.
const int maxAttemptsForNearMaxText = 4;
const int _sendTextMsgOverheadBytes =
    1 + 1 + 1 + 4 + 6 + 1 + 2; // +2 safety margin
const int _sendChannelTextMsgOverheadBytes =
    1 + 1 + 1 + 4 + 2; // +2 safety margin

int maxContactMessageBytes() {
  final byFrame = maxFrameSize - _sendTextMsgOverheadBytes;
  return _minPositive(byFrame, maxTextPayloadBytes);
}

// One less than room server firmware MAX_POST_TEXT_LEN (151), which it passes
// to StrHelper::strncpy as a buffer size, so 150 bytes get stored. A longer
// post is accepted but silently truncated before it is stored and pushed to
// other members.
const int maxRoomPostTextBytes = 150;

int maxRoomMessageBytes() =>
    _minPositive(maxContactMessageBytes(), maxRoomPostTextBytes);

/// An announcement goes out as the CLI command `XX|room.post <text>` (the
/// 3-byte reply prefix RepeaterCommandService adds), and the firmware
/// refuses a command longer than MAX_TEXT_LEN = 160
/// (MeshCore/src/helpers/BaseChatMesh.cpp sendCommandData).
const String roomPostCommand = 'room.post ';

int maxRoomAnnouncementBytes() => _minPositive(
      maxTextPayloadBytes - 3 - roomPostCommand.length,
      maxRoomPostTextBytes,
    );

/// A Nearby only channel text goes as a packet the app builds
/// (ChannelPacket.zeroHopText) in CMD_SEND_RAW_PACKET: command and
/// priority, then header, path length, channel hash and 2 MAC bytes.
const int _nearbyFrameOverheadBytes = 1 + 1 + 1 + 1 + 1 + 2;

/// Sealed with the text: timestamp (4) and type (1).
const int _nearbySealedOverheadBytes = 4 + 1;

/// The most text bytes a channel message takes. [nearbyOnly]: it goes as
/// the app's own zero-hop packet, sealed in 16-byte blocks, and the radio
/// drops a frame over [maxFrameSize] without an answer
/// (SerialBLEInterface::onWrite), so it takes 5 bytes less.
int maxChannelMessageBytes(String? senderName, {bool nearbyOnly = false}) {
  final nameLength = _senderNameBytes(senderName);
  final prefixBytes = nameLength + 2; // "<name>: "
  final byPayload = maxTextPayloadBytes - prefixBytes;
  final byFrame = maxFrameSize - _sendChannelTextMsgOverheadBytes;
  final limit = _minPositive(byPayload, byFrame);
  if (!nearbyOnly) return limit;
  final sealed = (maxFrameSize - _nearbyFrameOverheadBytes) ~/ 16 * 16;
  final byNearby = sealed - _nearbySealedOverheadBytes - prefixBytes;
  return _minPositive(limit, byNearby);
}

/// Whether a repeated copy of an outgoing channel message can EVER be
/// observed by the app. Echoes and repeats reach the app only through the
/// firmware's raw RX-log push (the sender's own floods are marked seen at
/// TX, so the normal channel-message frame never carries them back), and
/// that push silently drops any packet that doesn't fit the serial frame
/// (`logRxRaw`: raw + 3 <= [maxFrameSize]). A 1-hop repeated scoped flood
/// is header(1) + transport codes(4) + path_len(1) + [pathHashByteWidth]
/// path bytes + payload, where payload = channelHash(1) + MAC(2) +
/// zero-padded AES blocks of timestamp(4) + txtType(1) + `<name>: <text>`.
///
/// Verified on the air 2026-09-22: with a 10-byte sender name and 2-byte
/// path hashes, 140-char sends echo (repeated raw 171) and 144-char sends
/// never do (repeated raw 187).
bool isChannelEchoObservable(
  String? senderName,
  String outboundText,
  int pathHashByteWidth,
) {
  final prefixBytes = _senderNameBytes(senderName) + 2; // "<name>: "
  final plaintext = 5 + prefixBytes + utf8.encode(outboundText).length;
  final ciphertext = ((plaintext + 15) ~/ 16) * 16;
  final payload = 1 + 2 + ciphertext;
  final repeatedRaw = 1 + 4 + 1 + pathHashByteWidth + payload;
  return repeatedRaw + 3 <= maxFrameSize;
}

/// Whether a repeater's copy of an outgoing contact message (a flooded DM)
/// can EVER reach the app through the raw RX-log push, which drops any
/// packet that does not fit the serial frame (`logRxRaw`: raw + 3 <=
/// [maxFrameSize]). A 1-hop repeated scoped flood is header(1) + transport
/// codes(4) + path_len(1) + [pathHashByteWidth] path bytes + payload, where
/// payload = dest(1) + src(1) + MAC(2) + zero-padded AES blocks of
/// timestamp(4) + flags(1) + text, and from [attempt] 4 on the two bytes
/// the firmware hides the attempt number in (BaseChatMesh::composeMsgPacket).
/// At 2-byte hashes a 155-byte text is the longest whose echo can be seen;
/// 156 and up never echo visibly, so a silence on them means nothing.
bool isContactEchoObservable(String outboundText, int pathHashByteWidth,
    {int attempt = 0}) {
  final plaintext =
      5 + utf8.encode(outboundText).length + (attempt > 3 ? 2 : 0);
  final ciphertext = ((plaintext + 15) ~/ 16) * 16;
  final payload = 1 + 1 + 2 + ciphertext;
  final repeatedRaw = 1 + 4 + 1 + pathHashByteWidth + payload;
  return repeatedRaw + 3 <= maxFrameSize;
}

/// Whether a repeater's copy of a routed DM of mine, sent on with
/// [hopsLeftBytes] path bytes still to go, can EVER reach the app through
/// the raw RX-log push (`logRxRaw`: raw + 3 <= [maxFrameSize]). A routed
/// packet carries no transport codes: header(1) + path_len(1) + the path
/// still to go + dest(1) + src(1) + MAC(2) + zero-padded AES blocks of
/// timestamp(4) + flags(1) + text, and from [attempt] 4 on the two bytes
/// the firmware hides the attempt number in. A 150-byte text on five
/// 2-byte repeaters makes a 174-byte first copy, never seen, so its silence
/// means nothing.
bool isRoutedCopyObservable(String outboundText, int hopsLeftBytes,
    {int attempt = 0}) {
  final plaintext =
      5 + utf8.encode(outboundText).length + (attempt > 3 ? 2 : 0);
  final ciphertext = ((plaintext + 15) ~/ 16) * 16;
  final payload = 1 + 1 + 2 + ciphertext;
  final repeatedRaw = 1 + 1 + hopsLeftBytes + payload;
  return repeatedRaw + 3 <= maxFrameSize;
}

int _senderNameBytes(String? senderName) {
  if (senderName == null || senderName.isEmpty) return maxNameSize - 1;
  final bytes = utf8.encode(senderName);
  final maxBytes = maxNameSize - 1;
  return bytes.length > maxBytes ? maxBytes : bytes.length;
}

int _minPositive(int a, int b) {
  final minValue = a < b ? a : b;
  return minValue < 0 ? 0 : minValue;
}

// Contact frame offsets
const int contactPubKeyOffset = 1;
const int contactTypeOffset = 33;
const int contactFlagsOffset = 34;
const int contactFlagFavorite = 0x01;
const int contactFlagTeleBase = 0x02; // 'base' permission includes battery
const int contactFlagTeleLoc = 0x04;
const int contactFlagTeleEnv = 0x08; //access environment sensors
const int contactFlagRemoteCli = 0x10; // may run CLI commands on our radio, ver 14+
const int contactPathLenOffset = 35;
const int contactPathOffset = 36;
const int contactNameOffset = 100;
const int contactTimestampOffset = 132;
const int contactLatOffset = 136;
const int contactLonOffset = 140;
const int contactLastModOffset = 144;
const int contactFrameSize = 148;

class ParsedContactText {
  final Uint8List senderPrefix;
  final String text;
  final int txtType;
  const ParsedContactText({
    required this.senderPrefix,
    required this.text,
    required this.txtType,
  });
}

ParsedContactText? parseContactMessageText(Uint8List frame) {
  if (frame.isEmpty) return null;

  final message = BufferReader(frame);
  try {
    final code = message.readByte();
    if (code != respCodeContactMsgRecv && code != respCodeContactMsgRecvV3) {
      return null;
    }

    // Companion radio layout:
    // [code][snr][reserved][reserved][prefix x6][path_len][txt_type][timestamp x4][extra?][text...]
    if (code == respCodeContactMsgRecvV3) {
      // Skip SNR and reserved bytes in v3 layout
      message.skipBytes(3);
    }
    final senderPrefix = message.readBytes(6); // public key
    message.skipBytes(1); // path length
    final textType = message.readByte();
    message.skipBytes(4); // timestamp (4 bytes)

    final isSigned = textType == txtTypeSigned;
    if (isSigned) {
      // Signed messages carry a 4-byte sender pubkey prefix between timestamp and text
      message.skipBytes(4);
    }
    final text = message.readCString();
    if (text.isEmpty) return null;

    return ParsedContactText(
      senderPrefix: senderPrefix,
      text: text,
      txtType: textType,
    );
  } catch (e) {
    debugPrint('Error parsing contact message text: $e');
    return null;
  }
}

// Helper to read uint32 little-endian
int readUint32LE(Uint8List data, int offset) {
  return ByteData.sublistView(data, offset, offset + 4).getUint32(0, Endian.little);
}

// Helper to read uint16 little-endian
int readUint16LE(Uint8List data, int offset) {
  return ByteData.sublistView(data, offset, offset + 2).getUint16(0, Endian.little);
}

// Helper to read int32 little-endian
int readInt32LE(Uint8List data, int offset) {
  return ByteData.sublistView(data, offset, offset + 4).getInt32(0, Endian.little);
}

// Helper to convert uint32 to hex string
String ackHashToHex(int ackHash) {
  return ackHash.toRadixString(16).padLeft(8, '0');
}

// Helper to convert public key to hex string
String pubKeyToHex(Uint8List pubKey) {
  return pubKey.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

// Helper to convert hex string to public key
Uint8List hexToPubKey(String hex) {
  final result = Uint8List(pubKeySize);
  for (int i = 0; i < pubKeySize && i * 2 + 1 < hex.length; i++) {
    result[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return result;
}

// Build CMD_GET_CONTACTS frame
Uint8List buildGetContactsFrame({int? since}) {
  final writer = BufferWriter();
  writer.writeByte(cmdGetContacts);
  if (since != null) {
    writer.writeUInt32LE(since);
  }
  return writer.toBytes();
}

// Build CMD_SEND_LOGIN frame
// Format: [cmd][pub_key x32][password...]\0
Uint8List buildSendLoginFrame(Uint8List recipientPubKey, String password) {
  final writer = BufferWriter();
  writer.writeByte(cmdSendLogin);
  writer.writeBytes(recipientPubKey);
  writer.writeString(password);
  writer.writeByte(0);
  return writer.toBytes();
}

// Build CMD_SEND_STATUS_REQ frame
// Format: [cmd][pub_key x32]
Uint8List buildSendStatusRequestFrame(Uint8List recipientPubKey) {
  final writer = BufferWriter();
  writer.writeByte(cmdSendStatusReq);
  writer.writeBytes(recipientPubKey);
  return writer.toBytes();
}

// On-air size of a TXT_MSG packet: header + path length byte + one hash per
// hop + dest/src hashes + MAC + the AES-padded (timestamp, flags, text).
int txtMsgPacketBytes(int textBytes, {int hops = 0}) {
  final cipherBytes = ((5 + textBytes + 15) ~/ 16) * 16;
  return 2 + hops + 2 + 2 + cipherBytes;
}

/// A standard DM's size on the air as the radio builds it, for try number
/// [attempt] on a route of [routeBytes]: a number above 3 hides in two more
/// bytes after the text (BaseChatMesh::composeMsgPacket), and a packet under
/// a flood scope carries four bytes of transport codes.
int standardDmPacketBytes(int textBytes,
        {required int attempt,
        int routeBytes = 0,
        bool transportCodes = false}) =>
    txtMsgPacketBytes(textBytes + (attempt > 3 ? 2 : 0), hops: routeBytes) +
    (transportCodes ? 4 : 0);

// Build CMD_SEND_TXT_MSG frame (companion_radio format)
// Format: [cmd][txt_type][attempt][timestamp x4][pub_key_prefix x6][text...]\0
Uint8List buildSendTextMsgFrame(
  Uint8List recipientPubKey,
  String text, {
  int attempt = 0,
  int? timestampSeconds,
}) {
  final timestamp =
      timestampSeconds ?? (DateTime.now().millisecondsSinceEpoch ~/ 1000);
  final writer = BufferWriter();
  writer.writeByte(cmdSendTxtMsg);
  writer.writeByte(txtTypePlain);
  writer.writeByte(attempt.clamp(0, 255));
  writer.writeUInt32LE(timestamp);
  writer.writeBytes(recipientPubKey.sublist(0, 6));
  writer.writeString(text);
  writer.writeByte(0);
  return writer.toBytes();
}

// Build CMD_SEND_CHANNEL_TXT_MSG frame
// Format: [cmd][txt_type][channel_idx][timestamp x4][text...]
//
// [timestampSecs] lets the caller observe the wire timestamp (MeshCore One
// reaction hashes are computed over it); when omitted the frame is stamped
// here exactly as before. Callers pass the same now() instant either way —
// the transmitted bytes never change, only who gets to remember them.
Uint8List buildSendChannelTextMsgFrame(
  int channelIndex,
  String text, {
  int? timestampSecs,
}) {
  final timestamp =
      timestampSecs ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final writer = BufferWriter();
  writer.writeByte(cmdSendChannelTxtMsg);
  writer.writeByte(txtTypePlain);
  writer.writeByte(channelIndex);
  writer.writeUInt32LE(timestamp);
  // No null terminator: firmware counts every byte after the header as text,
  // so a terminator would be encrypted and sent over the air.
  writer.writeString(text);
  return writer.toBytes();
}

// Build CMD_REMOVE_CONTACT frame
Uint8List buildRemoveContactFrame(Uint8List pubKey) {
  final writer = BufferWriter();
  writer.writeByte(cmdRemoveContact);
  writer.writeBytes(pubKey);
  return writer.toBytes();
}

// Build CMD_APP_START frame
// Format: [cmd][app_ver][reserved x6][app_name...]
Uint8List buildAppStartFrame({
  String appName = 'MeshTrax',
  int appVersion = 1,
}) {
  final writer = BufferWriter();
  writer.writeByte(cmdAppStart);
  writer.writeByte(appVersion);
  writer.writeBytes(Uint8List(6)); // reserved bytes
  writer.writeString(appName);
  writer.writeByte(0);
  return writer.toBytes();
}

// Build CMD_DEVICE_QUERY frame
Uint8List buildDeviceQueryFrame({int appVersion = appProtocolVersion}) {
  return Uint8List.fromList([cmdDeviceQuery, appVersion]);
}

// Build CMD_GET_DEVICE_TIME frame
Uint8List buildGetDeviceTimeFrame() {
  return Uint8List.fromList([cmdGetDeviceTime]);
}

// Build CMD_GET_BATT_AND_STORAGE frame
Uint8List buildGetBattAndStorageFrame() {
  return Uint8List.fromList([cmdGetBattAndStorage]);
}

/// Companion radio stats: [56][statsType] where statsType is statsTypeCore/Radio/Packets.
Uint8List buildGetStatsFrame(int statsType) {
  return Uint8List.fromList([cmdGetStats, statsType & 0xFF]);
}

/// Path hash width on air: [61][0][mode], mode 0..2 → (mode+1) bytes per hop hash.
Uint8List buildSetPathHashModeFrame(int mode) {
  final m = mode.clamp(0, 2);
  return Uint8List.fromList([cmdSetPathHashMode, 0, m]);
}

// Build CMD_SET_DEVICE_TIME frame
Uint8List buildSetDeviceTimeFrame(int timestamp) {
  final writer = BufferWriter();
  writer.writeByte(cmdSetDeviceTime);
  writer.writeUInt32LE(timestamp);
  return writer.toBytes();
}

// Build CMD_SET_DEVICE_PIN frame
// Format: [cmd][pin u32 LE]; 0 = the radio's default
Uint8List buildSetDevicePinFrame(int pin) {
  final writer = BufferWriter();
  writer.writeByte(cmdSetDevicePin);
  writer.writeUInt32LE(pin);
  return writer.toBytes();
}

// Build CMD_SEND_SELF_ADVERT frame
// Format: [cmd][flood_flag]
Uint8List buildSendSelfAdvertFrame({bool flood = false}) {
  return Uint8List.fromList([cmdSendSelfAdvert, flood ? 1 : 0]);
}

// Build CMD_SET_ADVERT_NAME frame
// Format: [cmd][name...]
// The radio keeps 31 bytes of its name: a longer one is cut between
// characters, or the radio would keep, and give back, half of one.
Uint8List buildSetAdvertNameFrame(String name) {
  final writer = BufferWriter();
  writer.writeByte(cmdSetAdvertName);
  writer.writeBytes(utf8.encode(cutUtf8(name, maxNameSize - 1)));
  return writer.toBytes();
}

// Build CMD_SET_ADVERT_LATLON frame
// Format: [cmd][lat x4][lon x4]
Uint8List buildSetAdvertLatLonFrame(double lat, double lon) {
  final writer = BufferWriter();
  writer.writeByte(cmdSetAdvertLatLon);
  writer.writeInt32LE((lat * 1000000).round());
  writer.writeInt32LE((lon * 1000000).round());
  return writer.toBytes();
}

Uint8List buildSetCustomVarFrame(String value) {
  final writer = BufferWriter();
  writer.writeByte(cmdSetCustomVar);
  writer.writeString(value);
  writer.writeByte(0);
  return writer.toBytes();
}

// Build CMD_REBOOT frame
// Format: [cmd]["reboot"]
Uint8List buildRebootFrame() {
  return Uint8List.fromList([cmdReboot, ...utf8.encode('reboot')]);
}

// Build CMD_SYNC_NEXT_MESSAGE frame
Uint8List buildSyncNextMessageFrame() {
  return Uint8List.fromList([cmdSyncNextMessage]);
}

// Build CMD_GET_CHANNEL frame
Uint8List buildGetChannelFrame(int channelIndex) {
  return Uint8List.fromList([cmdGetChannel, channelIndex]);
}

// Build CMD_SEND_CHANNEL_DATA frame (companion v1.15+, firmware ver 11+),
// sent by flood. Format: [cmd][channel_idx][path_len 0xFF][data_type u16 LE]
// [payload]. With [zeroHop], path_len 0: the radio sends it DIRECT with no
// hops, to the radios in range only (Mesh::sendZeroHop); no repeater passes
// it on. The radio answers OK, or ERR when it can't send.
Uint8List buildSendChannelDataFrame(
  int channelIndex,
  int dataType,
  Uint8List payload, {
  bool zeroHop = false,
}) {
  return Uint8List.fromList([
    cmdSendChannelData,
    channelIndex,
    zeroHop ? 0 : 0xFF,
    dataType & 0xFF,
    dataType >> 8 & 0xFF,
    ...payload,
  ]);
}

// Build CMD_RUN_CLI_COMMAND frame (firmware ver 14+)
// Format: [cmd][command] — no terminator, the frame length delimits it.
Uint8List buildRunCliCommandFrame(String command) {
  final bytes = utf8.encode(command);
  if (bytes.length + 1 > maxFrameSize) {
    throw ArgumentError.value(
        command, 'command', 'longer than ${maxFrameSize - 1} bytes');
  }
  return Uint8List.fromList([cmdRunCliCommand, ...bytes]);
}

// Build CMD_SET_CHANNEL frame
// Format: [cmd][idx][name x32][psk x16]
// Firmware 1.18+ treats a nameless slot as empty and drops its incoming
// traffic, so a slot that holds a key is never written without a name.
Uint8List buildSetChannelFrame(int channelIndex, String name, Uint8List psk) {
  final hasKey = psk.any((b) => b != 0);
  final writer = BufferWriter();
  writer.writeByte(cmdSetChannel);
  writer.writeByte(channelIndex);
  writer.writeCString(
      name.isEmpty && hasKey ? 'Channel $channelIndex' : name, 32);
  // Write PSK (16 bytes, zero-padded)
  final pskPadded = Uint8List(16);
  for (int i = 0; i < 16 && i < psk.length; i++) {
    pskPadded[i] = psk[i];
  }
  writer.writeBytes(pskPadded);
  return writer.toBytes();
}

// Build CMD_SET_RADIO_PARAMS frame
// Format: [cmd][freq x4][bw x4][sf][cr] (pre-v9)
//         [cmd][freq x4][bw x4][sf][cr][repeat] (firmware v9+)
// freq: frequency in Hz (300000-2500000)
// bw: bandwidth in Hz (7000-500000)
// sf: spreading factor (5-12)
// cr: coding rate (5-8)
// clientRepeat: enable off-grid packet repeat (firmware v9+, omit for older)
Uint8List buildSetRadioParamsFrame(
  int freqHz,
  int bwHz,
  int sf,
  int cr, {
  bool? clientRepeat,
}) {
  final writer = BufferWriter();
  writer.writeByte(cmdSetRadioParams);
  writer.writeUInt32LE(freqHz);
  writer.writeUInt32LE(bwHz);
  writer.writeByte(sf);
  writer.writeByte(cr);
  if (clientRepeat != null) {
    writer.writeByte(clientRepeat ? 1 : 0);
  }
  return writer.toBytes();
}

// Build CMD_SET_RADIO_TX_POWER frame
// Format: [cmd][power_dbm]
Uint8List buildSetRadioTxPowerFrame(int powerDbm) {
  return Uint8List.fromList([cmdSetRadioTxPower, powerDbm]);
}

// Build CMD_RESET_PATH frame
// Format: [cmd][pub_key x32]
Uint8List buildResetPathFrame(Uint8List pubKey) {
  final writer = BufferWriter();
  writer.writeByte(cmdResetPath);
  writer.writeBytes(pubKey);
  return writer.toBytes();
}

// Build CMD_ADD_UPDATE_CONTACT frame to set custom path
// Format: [cmd][pub_key x32][type][flags][path_len][path x64][name x32][timestamp x4][lat x4][lon x4][last_mod? x4]
Uint8List buildUpdateContactPathFrame(
  Uint8List pubKey,
  Uint8List path,
  int hopCount,
  int hashSize, {
  int type = 1, // ADV_TYPE_CHAT
  int flags = 0,
  String name = '',
  double? lat,
  double? lon,
  DateTime? lastModified,
  int? lastAdvertEpochSeconds,
}) {
  final writer = BufferWriter();
  writer.writeByte(cmdAddUpdateContact);
  writer.writeBytes(pubKey);
  writer.writeByte(type);
  writer.writeByte(flags);
  writer.writeByte(PathHelper.encodePathLen(hopCount, hashSize));

  writer.writeBytesPadded(path, maxPathSize);

  // Name (32 bytes, null-padded)
  writer.writeCString(name, maxNameSize);

  // Last advert timestamp
  final timestamp =
      lastAdvertEpochSeconds ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
  writer.writeUInt32LE(timestamp);

  // Latitude and Longitude are expected in degrees, convert to int by multiplying by 1e6
  // Latitude
  final latitude = lat ?? 0.0;
  writer.writeInt32LE((latitude * 1e6).round());

  // Longitude
  final longitude = lon ?? 0.0;
  writer.writeInt32LE((longitude * 1e6).round());

  if (lastModified != null) {
    // Last modified
    final lastModifiedTimestamp = lastModified.millisecondsSinceEpoch ~/ 1000;
    writer.writeUInt32LE(lastModifiedTimestamp);
  }

  return writer.toBytes();
}

// Build CMD_GET_CONTACT_BY_KEY frame
// Format: [cmd][pub_key x32]
Uint8List buildGetContactByKeyFrame(Uint8List pubKey) {
  final writer = BufferWriter();
  writer.writeByte(cmdGetContactByKey);
  writer.writeBytes(pubKey);
  return writer.toBytes();
}

//Build CMD_GET_CUSTOM_VARS frame
Uint8List buildGetCustomVarsFrame() {
  return Uint8List.fromList([cmdGetCustomVar]);
}

Uint8List buildGetAutoAddFlagsFrame() {
  return Uint8List.fromList([cmdGetAutoAddConfig]);
}

// Build CMD_SEND_CONTROL_DATA frame for repeater discovery query
// Format: [cmd][ctl_type][node_type_flags][tag x4]
Uint8List buildRepeaterDiscoveryFrame(int tag) {
  final frame = Uint8List(11);
  frame[0] = cmdSendControlData;
  frame[1] = ctlTypeNodeDiscoverReq; // 0x80
  frame[2] = 0x04; // 1 << ADV_TYPE_REPEATER
  final tagBytes = ByteData(4)..setUint32(0, tag, Endian.little);
  frame.setRange(3, 7, tagBytes.buffer.asUint8List());
  return frame;
}

/// The preamble a MeshCore radio sends: 32 symbols at SF8 and below, 16
/// above (RadioLibWrappers.h preambleLengthForSF, from companion firmware
/// 1.16). Counted as 8, every packet came out 24 symbols short: 49 ms at
/// SF7, 62.5 kHz, a third of a standard DM's time on air.
int radioPreambleSymbols(int spreadingFactor) =>
    spreadingFactor <= 8 ? 32 : 16;

/// Whether the radio sends with low data rate optimisation: RadioLib turns
/// it on when a symbol lasts 16 ms or more (as the firmware's
/// CustomLR2021Wrapper.h spells it out), not from a spreading factor.
bool radioLowDataRate(int spreadingFactor, int bandwidthHz) =>
    (1 << spreadingFactor) / (bandwidthHz / 1000.0) >= 16;

/// A packet's time on air in whole milliseconds, by Semtech's formula, as
/// a MeshCore radio sends it: its preamble ([radioPreambleSymbols]) and low
/// data rate optimisation ([radioLowDataRate]) unless given.
int calculateLoRaAirtime({
  required int payloadBytes,
  required int spreadingFactor,
  required int bandwidthHz,
  required int codingRate,
  int? preambleSymbols,
  bool? lowDataRateOptimize,
  bool explicitHeader = true,
}) {
  // Symbol duration (Ts) in milliseconds
  final symbolDuration = (1 << spreadingFactor) / (bandwidthHz / 1000.0);

  // Preamble time
  final preambleTime =
      ((preambleSymbols ?? radioPreambleSymbols(spreadingFactor)) + 4.25) *
          symbolDuration;

  // Payload symbol count
  final headerBytes = explicitHeader ? 0 : 20;
  final crc = 1; // CRC enabled
  final de = (lowDataRateOptimize ??
          radioLowDataRate(spreadingFactor, bandwidthHz))
      ? 1
      : 0;

  final numerator =
      8 * payloadBytes - 4 * spreadingFactor + 28 + 16 * crc - headerBytes;
  final denominator = 4 * (spreadingFactor - 2 * de);
  var innerTerm = ((numerator / denominator).ceil()) * (codingRate + 4);

  if (innerTerm < 0) {
    innerTerm = 0;
  }
  
  final payloadSymbols = 8 + innerTerm;

  final payloadTime = payloadSymbols * symbolDuration;

  return (preambleTime + payloadTime).ceil();
}

// Calculate timeout for a message based on radio settings
// Returns timeout in milliseconds
int calculateMessageTimeout({
  required int freqHz,
  required int bwHz,
  required int sf,
  required int cr,
  required int pathLength,
  int messageBytes = 100, // Average message size
}) {
  // Calculate airtime for one packet
  final airtime = calculateLoRaAirtime(
    payloadBytes: messageBytes,
    spreadingFactor: sf,
    bandwidthHz: bwHz,
    codingRate: cr,
  );

  if (pathLength < 0) {
    // Flood mode: Base delay + 16× airtime
    return 500 + (16 * airtime);
  } else {
    // Direct path: Base delay + ((airtime×6 + 250ms)×(hops+1))
    return 500 + ((airtime * 6 + 250) * (pathLength + 1));
  }
}

final Map<String, int> _lastCliTimestamps = {};

/// A timestamp for a CLI command to [nodePubKey], newer than the last one
/// sent there. A node takes a command stamped with the same second as the
/// one before for a retry of it, and runs nothing and sends no reply
/// (simple_repeater MyMesh.cpp, onPeerDataRecv); two commands a second
/// apart on a short path can share a second.
int nextCliTimestamp(Uint8List nodePubKey, {int? nowSeconds}) {
  final key = String.fromCharCodes(nodePubKey.sublist(0, 6));
  final now = nowSeconds ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final last = _lastCliTimestamps[key];
  final next = last != null && last >= now ? last + 1 : now;
  _lastCliTimestamps[key] = next;
  return next;
}

// Build CLI command text message frame (companion_radio format)
// Format: [cmd][txt_type][attempt][timestamp x4][pub_key_prefix x6][text...]\0
// [txtType] is txtTypeCliData for repeaters, rooms and sensors, and
// txtTypeCliCommand for another companion (firmware 1.18+ on both ends).
Uint8List buildSendCliCommandFrame(
  Uint8List repeaterPubKey,
  String command, {
  int attempt = 0,
  int? timestampSeconds,
  int txtType = txtTypeCliData,
}) {
  final timestamp = timestampSeconds ?? nextCliTimestamp(repeaterPubKey);
  final writer = BufferWriter();
  writer.writeByte(cmdSendTxtMsg);
  writer.writeByte(txtType);
  writer.writeByte(attempt.clamp(0, 255));
  writer.writeUInt32LE(timestamp);
  writer.writeBytes(repeaterPubKey.sublist(0, 6));
  writer.writeString(command);
  writer.writeByte(0);
  return writer.toBytes();
}

// Build a telemetry request frame
// Format: [cmd][pub_key x32][payload]
Uint8List buildSendBinaryReq(Uint8List repeaterPubKey, {Uint8List? payload}) {
  final writer = BufferWriter();
  writer.writeByte(cmdSendBinaryReq);
  writer.writeBytes(repeaterPubKey);
  if (payload != null && payload.isNotEmpty) {
    writer.writeBytes(payload);
  }
  return writer.toBytes();
}

// Anonymous request sub-type a repeater answers with the regions it
// repeats (simple_repeater/MyMesh.cpp, ANON_REQ_TYPE_REGIONS; repeater
// 1.12+). It must arrive DIRECT.
const int anonReqTypeRegions = 0x01;

// Build CMD_SEND_ANON_REQ asking [repeaterPubKey] for its regions, its
// answer coming back zero-hop (reply path length 0).
// Format: [cmd][pub_key x32][req type][reply path len][reply path]
// The radio answers RESP_CODE_SENT with a tag; the repeater's answer comes
// as PUSH_CODE_BINARY_RESPONSE with that tag: [repeater clock x4][names].
Uint8List buildRegionsRequestFrame(Uint8List repeaterPubKey) =>
    Uint8List.fromList([
      cmdSendAnonReq,
      ...repeaterPubKey,
      anonReqTypeRegions,
      0,
    ]);

// Sensor telemetry push (firmware 1.18, SensorMesh.cpp). These are
// CMD_SEND_BINARY_REQ payloads; the radio prepends the request timestamp,
// which comes back as the tag in RESP_CODE_SENT and the reply.

/// `[0x08][push_tag x4][timeout_secs u16 LE][0][deltas_len][deltas]`.
/// The sensor wants 3–14 bytes of deltas (CayenneLpp.encodeDelta) and
/// treats a timeout of 0 as "never push", so 1–65535 seconds.
Uint8List buildSubscribePayload(
  Uint8List pushTag,
  int timeoutSecs,
  Uint8List minDeltas,
) {
  if (pushTag.length != 4) {
    throw ArgumentError.value(pushTag, 'pushTag', 'must be 4 bytes');
  }
  if (timeoutSecs < 1 || timeoutSecs > 0xFFFF) {
    throw RangeError.range(timeoutSecs, 1, 0xFFFF, 'timeoutSecs');
  }
  if (minDeltas.length < 3 || minDeltas.length > 14) {
    throw RangeError.range(minDeltas.length, 3, 14, 'minDeltas.length');
  }
  final writer = BufferWriter();
  writer.writeByte(reqTypeSubscribe);
  writer.writeBytes(pushTag);
  writer.writeUInt16LE(timeoutSecs);
  writer.writeByte(0);
  writer.writeByte(minDeltas.length);
  writer.writeBytes(minDeltas);
  return writer.toBytes();
}

Uint8List buildUnsubscribePayload() => Uint8List.fromList([reqTypeUnsubscribe]);

/// `[0x04][start secs ago u32 LE][end secs ago u32 LE][0][0]`: the sensor
/// summarises the readings it stored with `end <= age < start`.
Uint8List buildMinMaxAvgPayload({
  required int startSecsAgo,
  required int endSecsAgo,
}) {
  final writer = BufferWriter();
  writer.writeByte(reqTypeGetMinMaxAvg);
  writer.writeUInt32LE(startSecsAgo);
  writer.writeUInt32LE(endSecsAgo);
  writer.writeBytes(Uint8List(2));
  return writer.toBytes();
}

/// What a sensor granted for a subscription.
class SubscribeGrant {
  final int grantedSecs;
  final String region;

  const SubscribeGrant({required this.grantedSecs, required this.region});
}

/// The SUBSCRIBE reply after its tag: `[granted secs u16 LE][0][0][region
/// name, unterminated]` then AES padding. A sensor that found no region
/// replies `[0][0][0][0]`; null then.
SubscribeGrant? parseSubscribeReply(Uint8List data) {
  if (data.length < 4) return null;
  final name = data.sublist(4);
  final end = name.indexOf(0);
  final region = utf8.decode(
    end < 0 ? name : name.sublist(0, end),
    allowMalformed: true,
  );
  if (region.isEmpty) return null;
  return SubscribeGrant(grantedSecs: data[0] | (data[1] << 8), region: region);
}

/// A push tag for a sensor subscription: random, with the top bit of the
/// little-endian u32 set. The companion's own request tags are its RTC
/// seconds, below 2^31 until 2038, so a push is never taken for a reply.
Uint8List newSensorPushTag([Random? random]) {
  final value = (random ?? Random.secure()).nextInt(1 << 31) | 0x80000000;
  final tag = Uint8List(4);
  ByteData.sublistView(tag).setUint32(0, value, Endian.little);
  return tag;
}

bool isSensorPushTag(Uint8List tag) => tag.length == 4 && tag[3] & 0x80 != 0;

/// A telemetry push as the companion forwards it:
/// `[0x8C][0][push_tag x4][sensor time u32 LE][LPP…]`. It names no sender:
/// the push tag is the only link to the sensor.
class SensorPush {
  final Uint8List pushTag;
  final DateTime sensorTime;
  final Uint8List lpp;

  const SensorPush({
    required this.pushTag,
    required this.sensorTime,
    required this.lpp,
  });
}

SensorPush? parseSensorPush(Uint8List frame) {
  if (frame.length < 10 || frame[0] != pushCodeBinaryResponse) return null;
  return SensorPush(
    pushTag: Uint8List.fromList(frame.sublist(2, 6)),
    sensorTime: DateTime.fromMillisecondsSinceEpoch(
      readUint32LE(frame, 6) * 1000,
    ),
    lpp: Uint8List.fromList(frame.sublist(10)),
  );
}

//Build a trace request frame
//[cmd][tag x4][auth x4][flag][payload]
Uint8List buildTraceReq(int tag, int auth, int flag, {Uint8List? payload}) {
  final writer = BufferWriter();
  writer.writeByte(cmdSendTracePath);
  writer.writeUInt32LE(tag);
  writer.writeUInt32LE(auth);
  writer.writeByte(flag);
  if (payload != null && payload.isNotEmpty) {
    writer.writeBytes(payload);
  }
  return writer.toBytes();
}

// Build a export contact frame
// [cmd][pub_key x32 / if empty exports your contact info]
Uint8List buildExportContactFrame(Uint8List pubKey) {
  final writer = BufferWriter();
  writer.writeByte(cmdExportContact);
  writer.writeBytes(pubKey);
  return writer.toBytes();
}

// Build a import contact frame
// [cmd][contact_frame x98+]
Uint8List buildImportContactFrame(Uint8List contactFrame) {
  final writer = BufferWriter();
  writer.writeByte(cmdImportContact);
  writer.writeBytes(contactFrame);
  return writer.toBytes();
}

// Build a export contact frame
// [cmd][pub_key x32]
Uint8List buildZeroHopContact(Uint8List pubKey) {
  final writer = BufferWriter();
  writer.writeByte(cmdShareContact);
  writer.writeBytes(pubKey);
  return writer.toBytes();
}

// Build CMD_SET_OTHER_PARAMS frame
// Format: [cmd][allowTelemetryFlags][advertLocationPolicy][multiAcks]
Uint8List buildSetOtherParamsFrame(
  int allowTelemetryFlags,
  int advertLocationPolicy,
  int multiAcks, {
  int manualAdd = 0x01,
}) {
  final writer = BufferWriter();
  writer.writeByte(cmdSetOtherParams);
  //Going forward the app will just set Auto Add Contacts to disabled, and use the filter flags
  //Allow Auto Add Contacts use inverted logic (0x01 = disabled, 0x00 = enabled).
  writer.writeByte(manualAdd);
  writer.writeByte(allowTelemetryFlags); // Allow Telemetry Flags
  writer.writeByte(advertLocationPolicy); // Advertisement Location Policy
  writer.writeByte(multiAcks); // Multi Acknowledgements
  return writer.toBytes();
}

// Build CMD_SET_AUTO_ADD_CONFIG frame
// Format: [cmd][flags][max_hops?]
Uint8List buildSetAutoAddConfigFrame({
  required bool autoAddChat,
  required bool autoAddRepeater,
  required bool autoAddRoomServer,
  required bool autoAddSensor,
  required bool overwriteOldest,
  int? maxHops,
}) {
  final writer = BufferWriter();
  writer.writeByte(cmdSetAutoAddConfig);
  int flags = 0;
  if (autoAddChat) flags |= autoAddChatFlag;
  if (autoAddRepeater) flags |= autoAddRepeaterFlag;
  if (autoAddRoomServer) flags |= autoAddRoomServerFlag;
  if (autoAddSensor) flags |= autoAddSensorFlag;
  if (overwriteOldest) flags |= autoAddOverwriteOldestFlag;
  writer.writeByte(flags);
  if (maxHops != null) {
    writer.writeByte(maxHops);
  }
  return writer.toBytes();
}

// Build CMD_GET_DEFAULT_FLOOD_SCOPE frame (v11+)
// Format: [cmd]
// Reply: [RESP_CODE_DEFAULT_FLOOD_SCOPE] alone when none is set, else
// [resp][name x31][key x16]
Uint8List buildGetDefaultFloodScopeFrame() {
  return Uint8List.fromList([cmdGetDefaultFloodScope]);
}

// Build CMD_SET_DEFAULT_FLOOD_SCOPE frame (v11+)
// Format: [cmd][name x31][key x16]; a bare [cmd] clears the default scope.
Uint8List buildSetDefaultFloodScopeFrame(String? name, Uint8List? key) {
  final writer = BufferWriter();
  writer.writeByte(cmdSetDefaultFloodScope);
  if (name != null && name.isNotEmpty && key != null) {
    writer.writeCString(name, 31);
    writer.writeBytesPadded(key, 16);
  }
  return writer.toBytes();
}

// Build CMD_SET_FLOOD_SCOPE_KEY frames (v8+): the region the radio's next
// floods carry, held until cleared or the radio reboots. It applies to every
// flood the radio sends, its own ACKs too, so set it just around one send.
// Format: [cmd][0][key x16] sets it, [cmd][0] clears it, and [cmd][1] sends
// with no region even when a default is set (v12+).
Uint8List buildSetFloodScopeKeyFrame(Uint8List key) =>
    Uint8List.fromList([cmdSetFloodScopeKey, 0, ...key]);

Uint8List buildClearFloodScopeFrame() =>
    Uint8List.fromList([cmdSetFloodScopeKey, 0]);

Uint8List buildFloodUnscopedFrame() =>
    Uint8List.fromList([cmdSetFloodScopeKey, 1]);

// Build CMD_GET_ALLOWED_REPEAT_FREQ frame (v9+)
// Format: [cmd]
// Reply: [RESP_ALLOWED_REPEAT_FREQ] then (lower u32 LE, upper u32 LE) pairs,
// in kHz; stock firmware lists exact frequencies (lower == upper).
Uint8List buildGetAllowedRepeatFreqFrame() {
  return Uint8List.fromList([cmdGetAllowedRepeatFreq]);
}

/// Parses RESP_ALLOWED_REPEAT_FREQ into the frequency ranges, in kHz, that the
/// radio accepts with client repeat on.
List<({int lowerKhz, int upperKhz})> parseAllowedRepeatFreqFrame(
  Uint8List frame,
) {
  final reader = BufferReader(frame)..skipBytes(1);
  final ranges = <({int lowerKhz, int upperKhz})>[];
  while (reader.remaining >= 8) {
    final lower = reader.readUInt32LE();
    ranges.add((lowerKhz: lower, upperKhz: reader.readUInt32LE()));
  }
  return ranges;
}

/// Parses RESP_CODE_DEFAULT_FLOOD_SCOPE. Null when the radio has no default
/// scope set.
({String name, Uint8List key})? parseDefaultFloodScopeFrame(Uint8List frame) {
  if (frame.length < 1 + 31 + 16) return null;
  final reader = BufferReader(frame)..skipBytes(1);
  final name = reader.readCStringGreedy(31);
  final key = reader.readBytes(16);
  return name.isEmpty ? null : (name: name, key: key);
}

// Build CMD_EXPORT_PRIVATE_KEY frame
// Format: [cmd]
// Reply: [RESP_CODE_PRIVATE_KEY][key x64] or [RESP_CODE_DISABLED]
Uint8List buildExportPrivateKeyFrame() {
  return Uint8List.fromList([cmdExportPrivateKey]);
}

// Build CMD_IMPORT_PRIVATE_KEY frame
// Format: [cmd][key x64]
// Device saves the new identity, then reloads contacts (shared secrets reset).
Uint8List buildImportPrivateKeyFrame(Uint8List key) {
  assert(key.length == 64);
  final writer = BufferWriter();
  writer.writeByte(cmdImportPrivateKey);
  writer.writeBytes(key);
  return writer.toBytes();
}

// Build CMD_GET_TUNING_PARAMS frame
// Format: [cmd]
// Reply: [RESP_CODE_TUNING_PARAMS][rx_delay_base*1000 x4][airtime_factor*1000 x4]
Uint8List buildGetTuningParamsFrame() {
  return Uint8List.fromList([cmdGetTuningParams]);
}

// Build CMD_SET_TUNING_PARAMS frame
// Format: [cmd][rx_delay_base*1000 x4][airtime_factor*1000 x4]
Uint8List buildSetTuningParamsFrame(int rxDelayBase1000, int airtimeFactor1000) {
  final writer = BufferWriter();
  writer.writeByte(cmdSetTuningParams);
  writer.writeUInt32LE(rxDelayBase1000);
  writer.writeUInt32LE(airtimeFactor1000);
  return writer.toBytes();
}

//Build CMD_SEND_TELEMETRY_REQ
// Format: [cmd][reserved x3][pub_key? x32]
// Without pub_key the frame must be exactly 4 bytes (self telemetry).
Uint8List buildSendTelemetryReq(Uint8List? pubKey) {
  final writer = BufferWriter();
  writer.writeByte(cmdSendTelemetryReq);
  writer.writeBytes(Uint8List(3)); // reserved bytes

  if (pubKey != null && pubKey.length == pubKeySize) {
    writer.writeBytes(pubKey);
  }
  return writer.toBytes();
}
