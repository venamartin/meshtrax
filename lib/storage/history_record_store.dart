import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart' as crypto;
import 'package:drift/drift.dart';

import '../models/channel_message.dart';
import '../utils/app_logger.dart';
import 'app_database.dart';
import 'arrival_clock.dart';
import 'message_match.dart';
import 'prefs_manager.dart';

/// Records that only the moment can give: the companions this phone has
/// used, and what users cleared and deleted (v12). Nothing reads them yet;
/// they are kept so several companions' history can later be shown as one
/// without bringing back what a user removed.
class HistoryRecordStore {
  HistoryRecordStore._();

  static final HistoryRecordStore instance = HistoryRecordStore._();

  AppDatabase get _db => AppDatabase.instance;

  static const _secretKey = 'history_record_secret';

  /// A deleted message's text fingerprint, keyed with a secret kept only
  /// in this install's preferences: a plain hash of a short text ("ok")
  /// could be guessed from a copy of the database. Matching only ever
  /// happens on this phone, against [textKeyOf] of the rows it holds.
  static String deletedTextKey(String textKey) {
    final prefs = PrefsManager.instance;
    var secret = prefs.getString(_secretKey);
    if (secret == null) {
      final random = Random.secure();
      secret = base64Encode([for (var i = 0; i < 32; i++) random.nextInt(256)]);
      unawaited(prefs.setString(_secretKey, secret));
    }
    return crypto.Hmac(crypto.sha256, base64Decode(secret))
        .convert(utf8.encode(textKey))
        .toString()
        .substring(0, 16);
  }

  /// [write] without its failure escaping: every record is fired and
  /// forgotten, and a write that fails (the app closing, a restore) only
  /// costs that record.
  Future<void> _quietly(String what, Future<void> Function() write) async {
    try {
      await write();
    } catch (e) {
      appLogger.warn('Could not record $what: $e');
    }
  }

  /// The full key of the companion connected last, or null when none was.
  Future<String?> lastCompanionKey() async {
    try {
      final row = await (_db.select(_db.companionRows)
            ..orderBy([(r) => OrderingTerm.desc(r.lastConnectedUs)])
            ..limit(1))
          .getSingleOrNull();
      return row?.publicKeyHex;
    } catch (e) {
      appLogger.warn('Could not read the last companion: $e');
      return null;
    }
  }

  /// Every companion's node name, by scope, as each last connected.
  Future<Map<String, String>> companionNames() async {
    final rows = await _db.select(_db.companionRows).get();
    return {for (final r in rows) r.scope: r.nodeName};
  }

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
    await _quietly('the companion', () => _db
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
        ));
  }

  /// A user cleared [convKey]'s history on [scope]: everything that arrived
  /// before [beforeUs] (now, when null).
  Future<void> noteClear({
    required String kind,
    required String convKey,
    required String scope,
    required String action,
    int? beforeUs,
    bool allCompanions = false,
  }) async {
    if (scope.isEmpty) return;
    final now = ArrivalClock.next();
    await _quietly('a clear', () => _db
        .into(_db.conversationClearRows)
        .insert(
          ConversationClearRowsCompanion.insert(
            kind: kind,
            convKey: convKey,
            nodeScope: scope,
            action: action,
            beforeUs: beforeUs ?? now,
            atUs: now,
            allCompanions: Value(allCompanions),
          ),
        ));
  }

  /// A user deleted channel message [message] of [idKey] on [scope].
  Future<void> noteChannelDelete({
    required String idKey,
    required String scope,
    required ChannelMessage message,
    bool allCompanions = false,
  }) {
    final match = messageMatch(message, scope);
    return _noteDelete(
      allCompanions: allCompanions,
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
    bool allCompanions = false,
  }) async {
    if (scope.isEmpty) return;
    await _quietly('a delete', () => _db
        .into(_db.messageDeleteRows)
        .insert(
          MessageDeleteRowsCompanion.insert(
            kind: kind,
            convKey: convKey,
            nodeScope: scope,
            messageId: messageId,
            wireSecs: Value(wireSecs),
            senderName: Value(senderName),
            textKey: Value(textKey == null ? null : deletedTextKey(textKey)),
            photoKey: Value(photoKey),
            atUs: ArrivalClock.next(),
            allCompanions: Value(allCompanions),
          ),
        ));
  }
}
