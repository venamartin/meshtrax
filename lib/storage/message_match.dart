import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;

import '../helpers/structured_message.dart';
import '../models/channel_message.dart';

/// What makes copies of one channel message stored by different companions
/// the same message: when it went on the air, who sent it, a hash of its
/// text, its kind and, for a photo, which photo. None of it depends on the
/// channel's slot or on `String.hashCode`.
typedef MessageMatch = ({
  int? wireSecs,
  String senderName,
  String textKey,
  int kind,
  String? photoKey,
});

abstract final class MessageKind {
  static const text = 0;
  static const sos = 1;
  static const photo = 2;
}

/// [message]'s match columns, as stored under [scope] (the companion's
/// node_scope, which names its own photos).
MessageMatch messageMatch(ChannelMessage message, String scope) {
  final photoKey = photoKeyOf(message.packetHash, scope);
  return (
    wireSecs: wireSecsOf(message),
    senderName: message.senderName,
    textKey: textKeyOf(message.wireText ?? message.text),
    kind: photoKey != null
        ? MessageKind.photo
        : _isSos(message.text)
        ? MessageKind.sos
        : MessageKind.text,
    photoKey: photoKey,
  );
}

/// When [message] went on the air: its first send for one of mine, else
/// the sender's time that starts its id.
int? wireSecsOf(ChannelMessage message) {
  if (message.isOutgoing && message.sentWireSecs.isNotEmpty) {
    return message.sentWireSecs.first;
  }
  final id = message.messageId;
  final cut = id.indexOf('_');
  final ms = cut > 0 ? int.tryParse(id.substring(0, cut)) : null;
  if (ms != null && ms > 0) return ms ~/ 1000;
  return null;
}

/// The first 8 bytes of SHA-256 of [text], in hex.
String textKeyOf(String text) =>
    crypto.sha256.convert(utf8.encode(text)).toString().substring(0, 16);

/// `<sender prefix>:<photo id>` for a photo's [packetHash], or null for any
/// other message. A photo of mine is `photo:own:<id>:<ms>`, so its prefix
/// comes from [scope], written as a receiver writes it (photo_mesh.dart).
String? photoKeyOf(String? packetHash, String scope) {
  if (packetHash == null) return null;
  final parts = packetHash.split(':');
  if (parts.length < 3) return null;
  if (!const {'photo', 'photo-unreadable', 'photo-incomplete'}
      .contains(parts[0])) {
    return null;
  }
  var prefix = parts[1];
  if (prefix == 'own') {
    if (scope.length < 4) return null;
    final own = int.tryParse(scope.substring(0, 4), radix: 16);
    if (own == null) return null;
    prefix = own.toRadixString(16);
  }
  return '$prefix:${parts[2]}';
}

bool _isSos(String text) =>
    StructuredMessage.hasPrefix(text) &&
    StructuredMessage.parse(text) is SosMessage;
