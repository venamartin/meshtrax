import 'package:drift/drift.dart';

import '../models/channel_message.dart';
import 'app_database.dart';
import 'arrival_clock.dart';
import 'message_match.dart';

/// Records that only the moment can give: the companions this phone has
/// used, and what users cleared and deleted (v12). Nothing reads them yet;
/// they are kept so several companions' history can later be shown as one
/// without bringing back what a user removed.
class HistoryRecordStore {
  HistoryRecordStore._();

  static final HistoryRecordStore instance = HistoryRecordStore._();

  AppDatabase get _db => AppDatabase.instance;

  static String scopeOf(String publicKeyHex) => publicKeyHex.length > 10
      ? publicKeyHex.substring(0, 10)
      : publicKeyHex;

  /// The companion [publicKeyHex] answered on [transport] ('ble', 'usb' or
  /// 'tcp'), with its node name as it is now.
  Future<void> noteCompanion({
    required String publicKeyHex,
    required String nodeName,
    required String transport,
    String? deviceRef,
  }) async {
    if (publicKeyHex.length < 10) return;
    final now = ArrivalClock.next();
    await _db
        .into(_db.companionRows)
        .insert(
          CompanionRowsCompanion.insert(
            scope: scopeOf(publicKeyHex),
            publicKeyHex: publicKeyHex,
            nodeName: Value(nodeName),
            transport: transport,
            deviceRef: Value(deviceRef),
            firstConnectedUs: now,
            lastConnectedUs: now,
          ),
          onConflict: DoUpdate(
            (_) => CompanionRowsCompanion(
              publicKeyHex: Value(publicKeyHex),
              nodeName: Value(nodeName),
              transport: Value(transport),
              deviceRef: Value(deviceRef),
              lastConnectedUs: Value(now),
            ),
          ),
        );
  }

  /// A user cleared [convKey]'s history on [scope]: everything that arrived
  /// before [beforeUs] (now, when null).
  Future<void> noteClear({
    required String kind,
    required String convKey,
    required String scope,
    required String action,
    int? beforeUs,
  }) async {
    if (scope.isEmpty) return;
    final now = ArrivalClock.next();
    await _db
        .into(_db.conversationClearRows)
        .insert(
          ConversationClearRowsCompanion.insert(
            kind: kind,
            convKey: convKey,
            nodeScope: scope,
            action: action,
            beforeUs: beforeUs ?? now,
            atUs: now,
          ),
        );
  }

  /// A user deleted channel message [message] of [idKey] on [scope].
  Future<void> noteChannelDelete({
    required String idKey,
    required String scope,
    required ChannelMessage message,
  }) {
    final match = messageMatch(message, scope);
    return _noteDelete(
      kind: 'channel',
      convKey: idKey,
      scope: scope,
      messageId: message.messageId,
      wireSecs: match.wireSecs,
      senderName: match.senderName,
      textKey: match.textKey,
      photoKey: match.photoKey,
    );
  }

  /// A user deleted direct message [messageId] of [contactKey] on [scope].
  Future<void> noteContactDelete({
    required String contactKey,
    required String scope,
    required String messageId,
    required String text,
  }) => _noteDelete(
    kind: 'contact',
    convKey: contactKey,
    scope: scope,
    messageId: messageId,
    textKey: textKeyOf(text),
  );

  Future<void> _noteDelete({
    required String kind,
    required String convKey,
    required String scope,
    required String messageId,
    int? wireSecs,
    String? senderName,
    String? textKey,
    String? photoKey,
  }) async {
    if (scope.isEmpty) return;
    await _db
        .into(_db.messageDeleteRows)
        .insert(
          MessageDeleteRowsCompanion.insert(
            kind: kind,
            convKey: convKey,
            nodeScope: scope,
            messageId: messageId,
            wireSecs: Value(wireSecs),
            senderName: Value(senderName),
            textKey: Value(textKey),
            photoKey: Value(photoKey),
            atUs: ArrivalClock.next(),
          ),
        );
  }
}
