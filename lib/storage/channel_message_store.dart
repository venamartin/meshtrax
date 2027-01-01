import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:meshtrax/utils/app_logger.dart';

import '../models/channel_message.dart';

import '../helpers/smaz.dart';
import '../helpers/path_helper.dart';
import '../helpers/reaction_helper.dart';
import 'app_database.dart';
import 'arrival_clock.dart';
import 'message_match.dart';
import 'message_store.dart' show MessageStore;
import 'prefs_manager.dart';

/// Channel message persistence: one database row per message, keyed by
/// (node scope, channel identity, messageId) with a UNIQUE constraint — the
/// store, not the caller, enforces that a message exists exactly once.
/// Legacy SharedPreferences JSON blobs are imported on first touch.
class ChannelMessageStore {
  static const String _keyPrefix = 'channel_messages_';

  String publicKeyHex = '';
  set setPublicKeyHex(String value) =>
      publicKeyHex = value.length > 10 ? value.substring(0, 10) : '';

  String get keyFor => '$_keyPrefix$publicKeyHex';

  AppDatabase get _db => AppDatabase.instance;

  String? _senderHex(ChannelMessage msg) {
    final key = msg.senderKey;
    if (key == null || key.isEmpty) return null;
    return key.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// True when the message was authored by this node (sender pubkey starts
  /// with our scope prefix). Own messages never count toward unread.
  bool _isFromSelf(ChannelMessage msg) {
    final sender = _senderHex(msg);
    if (sender == null || publicKeyHex.isEmpty) return false;
    return sender.startsWith(publicKeyHex);
  }

  ChannelMessageRowsCompanion _toRow(
    String idKey,
    ChannelMessage msg, {
    bool? unreadEligible,
    required int receivedAtUs,
  }) {
    final match = messageMatch(msg, publicKeyHex);
    return ChannelMessageRowsCompanion.insert(
      wireSecs: Value(match.wireSecs),
      senderName: Value(match.senderName),
      textKey: Value(match.textKey),
      msgKind: Value(match.kind),
      photoKey: Value(match.photoKey),
      nodeScope: publicKeyHex,
      channelIdKey: idKey,
      messageId: msg.messageId,
      timestampMs: msg.timestamp.millisecondsSinceEpoch,
      receivedAtUs: Value(receivedAtUs),
      packetHash: Value(msg.packetHash),
      isOutgoing: Value(msg.isOutgoing),
      unreadEligible: Value(
        unreadEligible ?? (!msg.isOutgoing && !_isFromSelf(msg)),
      ),
      payload: jsonEncode(_messageToJson(msg)),
    );
  }

  /// What a rewrite keeps of the row: its arrival stamp (a fresh one if
  /// this is the first time we have seen the message), and whether it
  /// counts toward unread, as decided when it came (a blocked sender's
  /// doesn't).
  ///
  /// Preserving them is the whole point. `upsertMessage` writes with
  /// InsertMode.insertOrReplace, which SQLite implements as delete-then-insert
  /// — so anything derived from the row id would change on every status
  /// update, and a message would jump to the bottom of the chat each time it
  /// went pending -> sent -> delivered.
  Future<({int receivedAtUs, bool? unreadEligible})> _keptFor(
    String idKey,
    String messageId,
  ) async {
    if (publicKeyHex.isEmpty) {
      return (receivedAtUs: ArrivalClock.next(), unreadEligible: null);
    }
    final rows = _db.channelMessageRows;
    final existing =
        await (_db.selectOnly(rows)
              ..addColumns([rows.receivedAtUs, rows.unreadEligible])
              ..where(
                rows.nodeScope.equals(publicKeyHex) &
                    rows.channelIdKey.equals(idKey) &
                    rows.messageId.equals(messageId),
              )
              ..limit(1))
            .getSingleOrNull();
    final at = existing?.read(rows.receivedAtUs);
    return (
      receivedAtUs: at != null && at > 0 ? at : ArrivalClock.next(),
      unreadEligible: existing?.read(rows.unreadEligible),
    );
  }

  // --- Phase 3d: the database is the only message state ------------------

  /// Watched, ordered view of a channel's newest [limit] messages, emitted
  /// oldest-first for display. The UI's ONLY read path; re-emits on every
  /// row change (Drift's Room-style notification hook).
  Stream<List<ChannelMessage>> watchChannelMessages(
    String idKey, {
    int limit = 200,
  }) {
    if (publicKeyHex.isEmpty) return Stream.value(const []);
    unawaited(_importLegacyIdentityBlob(idKey));
    final query = (_db.select(_db.channelMessageRows)
      ..where(
        (r) =>
            r.nodeScope.equals(publicKeyHex) & r.channelIdKey.equals(idKey),
      )
      // The order the chat shows: the time on each bubble (the sender's
      // clock as the ingest clamp passed it), arrival breaking ties. The
      // phone can write a message down long after the radio heard it (a
      // late queue drain, a slot buffer flushed a day on), and ordering by
      // that write put yesterday's messages under today's. Unread and the
      // read mark still go by arrival. idx_channel_shown_order serves this
      // order; without it every open and every write sorted the channel's
      // whole history.
      ..orderBy([
        (r) => OrderingTerm.desc(r.timestampMs),
        (r) => OrderingTerm.desc(r.receivedAtUs),
        (r) => OrderingTerm.desc(r.id),
      ])
      ..limit(limit));
    return query.watch().map((rows) {
      final messages = <ChannelMessage>[];
      for (final row in rows.reversed) {
        final message = _watchedRow(row);
        if (message != null) messages.add(message);
      }
      return messages;
    }).distinct(MessageStore.sameMessages);
  }

  // Decoded rows by row id, with the payload each came from: the watched
  // query re-runs on every write to the table, any channel's included, and
  // only rows whose payload changed are decoded again (see MessageStore).
  final Map<int, ({String payload, ChannelMessage message})> _decoded = {};
  static const _decodedCap = 4000;

  ChannelMessage? _watchedRow(ChannelMessageRow row) {
    final hit = _decoded[row.id];
    if (hit != null && hit.payload == row.payload) return hit.message;
    try {
      final message =
          _messageFromJson(jsonDecode(row.payload) as Map<String, dynamic>);
      _decoded.remove(row.id);
      _decoded[row.id] = (payload: row.payload, message: message);
      if (_decoded.length > _decodedCap) _decoded.remove(_decoded.keys.first);
      return message;
    } catch (e) {
      appLogger.warn('Skipping unreadable channel message row: $e');
      return null;
    }
  }

  /// Full-history search, SQL-side: ranks every row of the channel in the
  /// order the chat shows (newest first), keeps rows whose JSON payload contains the
  /// query's core, and returns each match with its distance from the
  /// newest row — the full history is never loaded into Dart. The payload
  /// prefilter sees sender names too and folds ASCII case; the precise
  /// match runs in Dart on the prefiltered rows.
  ///
  /// A space at either edge of [query] means "word boundary": `'yo '`
  /// matches "Yo Gus!", "hey yo" and "yo, dude" but never "you"; `' yo'`
  /// requires the match to start a word. Interior spaces stay literal.
  /// Queries the prefilter cannot serve (cased non-ASCII letters,
  /// characters JSON escapes) fall back to a full scan.
  Future<List<({ChannelMessage message, int fromNewest})>>
      searchChannelMessages(String idKey, String query) async {
    final core = query.trim();
    if (publicKeyHex.isEmpty || core.isEmpty) return const [];
    await _importLegacyIdentityBlob(idKey);
    final q = core.toLowerCase();

    final boundStart = query.startsWith(' ');
    final boundEnd = query.endsWith(' ');
    final pattern = RegExp(
      '${boundStart ? r'(?<![\p{L}\p{N}])' : ''}'
      '${RegExp.escape(core)}'
      '${boundEnd ? r'(?![\p{L}\p{N}])' : ''}',
      caseSensitive: false,
      unicode: true,
    );
    bool matches(ChannelMessage m) =>
        pattern.hasMatch(m.text) || pattern.hasMatch(m.senderName);

    if (!_sqlSearchable(core)) {
      final all = await loadChannelMessages(idKey);
      return [
        for (var i = all.length - 1; i >= 0; i--)
          if (matches(all[i]))
            (message: all[i], fromNewest: all.length - 1 - i),
      ];
    }

    final rows = await _db
        .customSelect(
          'SELECT payload, from_newest FROM ('
          ' SELECT payload, ROW_NUMBER() OVER ('
          '   ORDER BY timestamp_ms DESC, received_at_us DESC, id DESC) - 1 '
          '   AS from_newest'
          ' FROM channel_message_rows'
          ' WHERE node_scope = ? AND channel_id_key = ?'
          ') WHERE instr(lower(payload), ?) > 0 '
          'ORDER BY from_newest ASC',
          variables: [
            Variable.withString(publicKeyHex),
            Variable.withString(idKey),
            Variable.withString(q),
          ],
          readsFrom: {_db.channelMessageRows},
        )
        .get();

    final results = <({ChannelMessage message, int fromNewest})>[];
    for (final row in rows) {
      try {
        final m = _messageFromJson(
          jsonDecode(row.read<String>('payload')) as Map<String, dynamic>,
        );
        // The prefilter sees the whole JSON blob (ids, status names…);
        // confirm against the real fields.
        if (matches(m)) {
          results.add(
            (message: m, fromNewest: row.read<int>('from_newest')),
          );
        }
      } catch (e) {
        appLogger.warn('Skipping unreadable channel message row: $e');
      }
    }
    return results;
  }

  /// The row [reply] quotes, with its distance from the newest row. A reply
  /// that never linked (its original arrived late, or fell outside the ingest
  /// window) is matched here by sender and snippet, over the full history:
  /// the nearest row before it, else the nearest after it.
  Future<({ChannelMessage message, int fromNewest})?> findReplyTarget(
    String idKey,
    ChannelMessage reply,
  ) async {
    if (publicKeyHex.isEmpty) return null;
    final linked = reply.replyToMessageId;
    if (linked != null) {
      final rows = await _rowsWithPosition(idKey, linked);
      if (rows.isEmpty) return null;
      final message = _messageFromJson(
        jsonDecode(rows.first.read<String>('payload')) as Map<String, dynamic>,
      );
      return (message: message, fromNewest: rows.first.read<int>('from_newest'));
    }

    final name = reply.replyToSenderName;
    final snippet = reply.replyToText;
    if (name == null || snippet == null || snippet.trim().isEmpty) return null;
    final own = await _rowsWithPosition(idKey, reply.messageId);
    final replyAt = own.isEmpty ? -1 : own.first.read<int>('from_newest');
    ({ChannelMessage message, int fromNewest})? nearestAfter;
    for (final found in await searchChannelMessages(idKey, name)) {
      if (found.message.senderName != name ||
          found.message.messageId == reply.messageId ||
          !ChannelMessage.snippetMatches(
            found.message.text,
            snippet,
            wireText: found.message.wireText,
          )) {
        continue;
      }
      if (found.fromNewest > replyAt) return found;
      nearestAfter = found;
    }
    return nearestAfter;
  }

  Future<List<QueryRow>> _rowsWithPosition(String idKey, String messageId) =>
      _db
          .customSelect(
            'SELECT payload, from_newest FROM ('
            ' SELECT payload, message_id, ROW_NUMBER() OVER ('
            '   ORDER BY timestamp_ms DESC, received_at_us DESC, id DESC) - 1 '
            '   AS from_newest'
            ' FROM channel_message_rows'
            ' WHERE node_scope = ? AND channel_id_key = ?'
            ') WHERE message_id = ?',
            variables: [
              Variable.withString(publicKeyHex),
              Variable.withString(idKey),
              Variable.withString(messageId),
            ],
            readsFrom: {_db.channelMessageRows},
          )
          .get();

  /// Whether the SQL payload prefilter can serve [query] without missing
  /// rows: SQLite's lower() folds ASCII only, and the payload stores JSON,
  /// which escapes quotes and backslashes.
  bool _sqlSearchable(String query) {
    for (final rune in query.runes) {
      if (rune == 0x22 || rune == 0x5C) return false; // " and \
      if (rune > 127) {
        final ch = String.fromCharCode(rune);
        if (ch.toLowerCase() != ch.toUpperCase()) return false;
      }
    }
    return true;
  }

  /// Atomic ingest: inserts and returns true ONLY if no row with this
  /// (scope, idKey, messageId) exists. The unique constraint is the dedup
  /// authority — replaces every in-memory "have I seen this?" scan.
  Future<bool> insertIfNew(
    String idKey,
    ChannelMessage msg, {
    bool? unreadEligible,
  }) async {
    if (publicKeyHex.isEmpty) return false;
    // insertOrIgnore: a losing insert changes nothing, so a fresh stamp here
    // can never overwrite the arrival time of a message we already hold.
    final inserted = await _db
        .into(_db.channelMessageRows)
        .insertReturningOrNull(
          _toRow(
            idKey,
            msg,
            unreadEligible: unreadEligible,
            receivedAtUs: ArrivalClock.next(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return inserted != null;
  }

  /// Lookup by messageId — status updates and same-id echo merges.
  Future<ChannelMessage?> findByMessageId(
    String idKey,
    String messageId,
  ) async {
    if (publicKeyHex.isEmpty) return null;
    final row =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.equals(idKey) &
                    r.messageId.equals(messageId),
              )
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    try {
      return _messageFromJson(jsonDecode(row.payload) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Scope-wide variant for callers that only hold a messageId (send-ack
  /// bookkeeping): returns (updated, idKey).
  Future<(bool, String?)> updateAnyByMessageId(
    String messageId,
    ChannelMessage Function(ChannelMessage) transform,
  ) async {
    if (publicKeyHex.isEmpty) return (false, null);
    return _db.transaction(() async {
      final row =
          await (_db.select(_db.channelMessageRows)
                ..where(
                  (r) =>
                      r.nodeScope.equals(publicKeyHex) &
                      r.messageId.equals(messageId),
                )
                ..limit(1))
              .getSingleOrNull();
      if (row == null) return (false, null);
      try {
        final msg = _messageFromJson(
          jsonDecode(row.payload) as Map<String, dynamic>,
        );
        await upsertMessage(row.channelIdKey, transform(msg));
        return (true, row.channelIdKey);
      } catch (_) {
        return (false, null);
      }
    });
  }

  /// Renames received photos, Trex and voice notes, every channel's: one
  /// that carried no name, from a node not known yet, was filed under a
  /// stand-in. [rename] gets, with its sender's prefix, each photo or voice
  /// note row whose sender name is any of [likes] (SQL LIKE patterns, one
  /// per language), and each Trex row whose name is any of them or 4
  /// characters long, as 1.14 filed a Trex under its sender's prefix
  /// ("BEEF"). It returns the new name, or null to leave it. Returns how
  /// many rows changed.
  Future<int> renameUnknownSenders(
    Iterable<String> likes,
    String? Function(int prefix, String filedAs) rename,
  ) async {
    if (publicKeyHex.isEmpty) return 0;
    final rows =
        await (_db.select(_db.channelMessageRows)..where((r) {
              final standIn = Expression.or([
                for (final like in likes) r.senderName.like(like),
              ]);
              return r.nodeScope.equals(publicKeyHex) &
                  ((r.msgKind.equals(2) & standIn) |
                      (r.packetHash.like('voice:%') & standIn) |
                      (r.packetHash.like('trex:%') &
                          (standIn | r.senderName.length.equals(4))));
            }))
            .get();
    var renamed = 0;
    for (final row in rows) {
      // A photo's prefix is in its photo key, in hex; a Trex's or a voice
      // note's follows its kind in its packet hash, after "incomplete" on
      // one filed incomplete, in decimal (dtp_chat.dart).
      final hash = row.packetHash ?? '';
      final prefix = hash.startsWith('trex:') || hash.startsWith('voice:')
          ? int.tryParse(
              hash.split(':').skip(1).firstWhere(
                    (f) => f != 'incomplete',
                    orElse: () => '',
                  ),
            )
          : int.tryParse(row.photoKey?.split(':').first ?? '', radix: 16);
      final name = prefix == null || row.senderName == null
          ? null
          : rename(prefix, row.senderName!);
      if (name == null) continue;
      if (await updatePayload(
        row.channelIdKey,
        row.messageId,
        (m) => m.copyWith(senderName: name),
      )) {
        renamed++;
      }
    }
    return renamed;
  }

  /// Fails own sends still `pending` from before [cutoff]: their attempt
  /// timers died with the process that started them, so nothing else will
  /// ever settle them. Returns how many rows changed.
  Future<int> failPendingSendsBefore(DateTime cutoff) async {
    if (publicKeyHex.isEmpty) return 0;
    // The payload, not the isOutgoing column: pre-v3 rows default that
    // column to false. The two keys are encoded side by side.
    final rows =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.timestampMs.isSmallerThanValue(
                      cutoff.millisecondsSinceEpoch,
                    ) &
                    r.payload.like('%"isOutgoing":true,"status":0,%'),
              ))
            .get();
    var failed = 0;
    for (final row in rows) {
      try {
        final msg = _messageFromJson(
          jsonDecode(row.payload) as Map<String, dynamic>,
        );
        if (!msg.isOutgoing || msg.status != ChannelMessageStatus.pending) {
          continue;
        }
        await upsertMessage(
          row.channelIdKey,
          msg.copyWith(status: ChannelMessageStatus.failed),
        );
        failed++;
      } catch (e) {
        appLogger.warn('Skipping unreadable channel message row: $e');
      }
    }
    return failed;
  }

  /// Load-transform-upsert of a single row; returns false when the row
  /// does not exist. The only mutation primitive live paths may use. One
  /// transaction, so an update racing it (the radio's OK against the send
  /// path's wire stamp) is kept rather than overwritten.
  Future<bool> updateMessage(
    String idKey,
    String messageId,
    ChannelMessage Function(ChannelMessage) transform,
  ) {
    return _db.transaction(() async {
      final existing = await findByMessageId(idKey, messageId);
      if (existing == null) return false;
      await upsertMessage(idKey, transform(existing));
      return true;
    });
  }

  /// Rewrites one row's payload in place, so its id, arrival stamp and
  /// unread eligibility stay as ingest set them (unlike [updateMessage]).
  /// For payload-only fields such as reactions. [transform] sees the row as
  /// stored, inside one transaction, so a write that landed meanwhile is
  /// kept; returning null writes nothing. False when nothing was written.
  Future<bool> updatePayload(
    String idKey,
    String messageId,
    ChannelMessage? Function(ChannelMessage) transform,
  ) async {
    if (publicKeyHex.isEmpty) return false;
    return _db.transaction(() async {
      final existing = await findByMessageId(idKey, messageId);
      final updated = existing == null ? null : transform(existing);
      if (updated == null) return false;
      await (_db.update(_db.channelMessageRows)..where(
            (r) =>
                r.nodeScope.equals(publicKeyHex) &
                r.channelIdKey.equals(idKey) &
                r.messageId.equals(messageId),
          ))
          .write(
            _matchColumns(updated, publicKeyHex).copyWith(
              payload: Value(jsonEncode(_messageToJson(updated))),
            ),
          );
      return true;
    });
  }

  /// [message]'s match columns, written with a payload-only change too (an
  /// SOS's new text, a repeat's new send time) so they stay true.
  ChannelMessageRowsCompanion _matchColumns(
    ChannelMessage message,
    String scope,
  ) {
    final match = messageMatch(message, scope);
    return ChannelMessageRowsCompanion(
      wireSecs: Value(match.wireSecs),
      senderName: Value(match.senderName),
      textKey: Value(match.textKey),
      msgKind: Value(match.kind),
      photoKey: Value(match.photoKey),
    );
  }

  /// Fills the match columns of rows written before v12, every companion's,
  /// a batch at a time with a pause between so the app stays smooth. Rows
  /// still to do have no text_key; a row that can't be read gets '' and is
  /// not tried again. Safe to stop at any point: the next launch goes on,
  /// and once a pass finds nothing left, launches skip it.
  Future<int> backfillMatchColumns({
    int batch = 200,
    Duration pause = const Duration(milliseconds: 50),
  }) async {
    final prefs = PrefsManager.instance;
    if (prefs.getBool(AppDatabase.matchBackfillDoneKey) ?? false) return 0;
    var done = 0;
    var after = 0;
    while (true) {
      final rows =
          await (_db.select(_db.channelMessageRows)
                ..where((r) => r.textKey.isNull() & r.id.isBiggerThanValue(after))
                ..orderBy([(r) => OrderingTerm.asc(r.id)])
                ..limit(batch))
              .get();
      if (rows.isEmpty) {
        // Every write since v12 sets text_key, so one finished pass is all.
        await prefs.setBool(AppDatabase.matchBackfillDoneKey, true);
        return done;
      }
      await _db.batch((b) {
        for (final row in rows) {
          ChannelMessageRowsCompanion values;
          try {
            final message = _messageFromJson(
              jsonDecode(row.payload) as Map<String, dynamic>,
            );
            values = _matchColumns(message, row.nodeScope);
          } catch (_) {
            values = const ChannelMessageRowsCompanion(textKey: Value(''));
          }
          b.update(
            _db.channelMessageRows,
            values,
            where: (r) => r.id.equals(row.id),
          );
        }
      });
      done += rows.length;
      after = rows.last.id;
      // The decoding and hashing run on the UI isolate: a real pause lets
      // frames through on a long history.
      await Future<void>.delayed(pause);
    }
  }

  /// [watchLatestPerChannel]'s query. It re-runs on every write, a chat's
  /// read mark included, so it must not touch every row: the newest row is
  /// one seek per channel down idx_channel_shown_order, and the newest
  /// unread looks only at the rows that arrived after the read mark
  /// (idx_channel_arrival).
  @visibleForTesting
  static const latestPerChannelSql =
      'SELECT c.k AS k, l.payload AS p, l.timestamp_ms AS t, ('
      ' SELECT u.payload FROM channel_message_rows u'
      ' WHERE u.node_scope = ?1 AND u.channel_id_key = c.k'
      ' AND u.received_at_us > COALESCE((SELECT last_read_seq'
      '  FROM channel_read_marks WHERE node_scope = ?1 AND id_key = c.k), 0)'
      ' AND u.unread_eligible = 1'
      ' ORDER BY u.timestamp_ms DESC, u.received_at_us DESC, u.id DESC'
      ' LIMIT 1'
      ') AS up '
      'FROM (SELECT DISTINCT channel_id_key AS k FROM channel_message_rows'
      ' WHERE node_scope = ?1) c '
      'JOIN channel_message_rows l ON l.id = ('
      ' SELECT id FROM channel_message_rows'
      ' WHERE node_scope = ?1 AND channel_id_key = c.k'
      ' ORDER BY timestamp_ms DESC, received_at_us DESC, id DESC LIMIT 1)';

  /// Watched newest message per channel identity — one query feeds the
  /// chats screen's subtitles and ordering (SQL decides "latest"). Newest
  /// in the order the chat shows, with [sortUs], that message's shown time
  /// in microseconds: the chats screen sorts conversations by it, so the
  /// tiles and the chats agree. [unread] is the newest unread message, the
  /// one the badge counts, or null when nothing is unread.
  Stream<
    Map<String, ({ChannelMessage message, int sortUs, ChannelMessage? unread})>
  >
  watchLatestPerChannel() {
    if (publicKeyHex.isEmpty) return Stream.value(const {});
    return _db
        .customSelect(
          latestPerChannelSql,
          variables: [Variable.withString(publicKeyHex)],
          readsFrom: {_db.channelMessageRows, _db.channelReadMarks},
        )
        .watch()
        .map((rows) {
          final latest = <String,
              ({ChannelMessage message, int sortUs, ChannelMessage? unread})>{};
          ChannelMessage decode(String payload) => _messageFromJson(
                jsonDecode(payload) as Map<String, dynamic>,
              );
          for (final row in rows) {
            try {
              final unread = row.readNullable<String>('up');
              latest[row.read<String>('k')] = (
                message: decode(row.read<String>('p')),
                sortUs: row.read<int>('t') * 1000,
                unread: unread == null ? null : decode(unread),
              );
            } catch (_) {}
          }
          return latest;
        });
  }

  /// The latest shown time among [idKey]'s rows that arrived before
  /// [arrivalUs], or null when none did: the newest message the chat held
  /// at that moment.
  Future<DateTime?> newestShownTimeArrivedBefore(
    String idKey,
    int arrivalUs,
  ) async {
    if (publicKeyHex.isEmpty) return null;
    final rows = _db.channelMessageRows;
    final ms =
        await (_db.selectOnly(rows)
              ..addColumns([rows.timestampMs])
              ..where(
                rows.nodeScope.equals(publicKeyHex) &
                    rows.channelIdKey.equals(idKey) &
                    rows.receivedAtUs.isSmallerThanValue(arrivalUs),
              )
              ..orderBy([OrderingTerm.desc(rows.timestampMs)])
              ..limit(1))
            .map((r) => r.read(rows.timestampMs))
            .getSingleOrNull();
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Repeat/echo lookup by firmware packet hash (indexed).
  Future<ChannelMessage?> findByPacketHash(
    String idKey,
    String packetHash,
  ) async {
    if (publicKeyHex.isEmpty) return null;
    final row =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.equals(idKey) &
                    r.packetHash.equals(packetHash),
              )
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    try {
      return _messageFromJson(jsonDecode(row.payload) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// The row of the photo [packetHash] names, whenever it was filed: the
  /// same sender, id and content (`photo:<prefix>:<id>:<ms>:<hash>`, the
  /// hash of what it holds, [ReactionHelper.photoHashOf]). Null when there
  /// is none, and for any other row.
  Future<ChannelMessage?> findSamePhoto(String idKey, String packetHash) async {
    final hash = ReactionHelper.photoHashOf(packetHash);
    if (hash == null || publicKeyHex.isEmpty) return null;
    final [_, prefix, id, _, _] = packetHash.split(':');
    final row =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.equals(idKey) &
                    r.packetHash.like('photo:$prefix:$id:%:$hash'),
              )
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    try {
      return _messageFromJson(jsonDecode(row.payload) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // --- Read marks: unread is a watched COUNT, never a mutable counter ----

  /// Sets the last-read watermark to the newest message actually held.
  ///
  /// The watermark has to be in the same units the rows are ordered by, so it
  /// tracks arrival, not wall-clock. Stamping it with "now" would also mark
  /// as read any message that arrives moments later with a slightly lower
  /// stamp. (The old upToMs parameter is gone: nothing ever passed it, and
  /// the ms watermark it fed is no longer read by any query.)
  Future<void> markRead(String idKey) async {
    if (publicKeyHex.isEmpty) return;
    final newest = await _newestArrival(idKey);
    await _db
        .into(_db.channelReadMarks)
        .insertOnConflictUpdate(
          ChannelReadMarksCompanion.insert(
            nodeScope: publicKeyHex,
            idKey: idKey,
            lastReadMs: Value(DateTime.now().millisecondsSinceEpoch),
            lastReadSeq: Value(newest),
          ),
        );
  }

  /// First-use initialization: pre-existing history never floods unread.
  Future<void> initializeReadMarkIfAbsent(String idKey) async {
    if (publicKeyHex.isEmpty) return;
    final newest =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.equals(idKey),
              )
              ..orderBy([(r) => OrderingTerm.desc(r.receivedAtUs)])
              ..limit(1))
            .getSingleOrNull();
    await _db
        .into(_db.channelReadMarks)
        .insert(
          ChannelReadMarksCompanion.insert(
            nodeScope: publicKeyHex,
            idKey: idKey,
            lastReadMs: Value(newest?.timestampMs ?? 0),
            lastReadSeq: Value(newest?.receivedAtUs ?? 0),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Arrival stamp of the newest message held for a channel, or 0.
  Future<int> _newestArrival(String idKey) async {
    final newest =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.equals(idKey),
              )
              ..orderBy([(r) => OrderingTerm.desc(r.receivedAtUs)])
              ..limit(1))
            .getSingleOrNull();
    return newest?.receivedAtUs ?? 0;
  }

  /// Watched unread count for one channel identity.
  Stream<int> watchUnreadCount(String idKey) {
    if (publicKeyHex.isEmpty) return Stream.value(0);
    return _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM channel_message_rows m '
          'WHERE m.node_scope = ?1 AND m.channel_id_key = ?2 '
          'AND m.unread_eligible = 1 '
          'AND m.received_at_us > COALESCE((SELECT last_read_seq '
          'FROM channel_read_marks WHERE node_scope = ?1 AND id_key = ?2), 0)',
          variables: [
            Variable.withString(publicKeyHex),
            Variable.withString(idKey),
          ],
          readsFrom: {_db.channelMessageRows, _db.channelReadMarks},
        )
        .watchSingle()
        .map((row) => row.read<int>('c'));
  }

  /// The unread message that stands highest in the chat: the one the
  /// New-messages line sits above. The [count] unread messages are the
  /// newest to arrive; its place is the order the chat shows. The count is
  /// the one the chat opened with, not the read mark: the Chats row marks
  /// the chat read before it opens.
  Future<ChannelMessage?> oldestUnread(String idKey, int count) async {
    if (publicKeyHex.isEmpty || count <= 0) return null;
    final row = await _db
        .customSelect(
          'SELECT p FROM ('
          ' SELECT payload AS p, timestamp_ms AS t, received_at_us AS r, id '
          ' FROM channel_message_rows '
          ' WHERE node_scope = ?1 AND channel_id_key = ?2 '
          ' AND unread_eligible = 1 '
          ' ORDER BY received_at_us DESC, id DESC LIMIT ?3'
          ') ORDER BY t ASC, r ASC, id ASC LIMIT 1',
          variables: [
            Variable.withString(publicKeyHex),
            Variable.withString(idKey),
            Variable.withInt(count),
          ],
          readsFrom: {_db.channelMessageRows},
        )
        .getSingleOrNull();
    if (row == null) return null;
    try {
      return _messageFromJson(
        jsonDecode(row.read<String>('p')) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  /// How many rows stand below [messageId] in the order the chat shows;
  /// null when it is not stored. A count on idx_channel_shown_order: no
  /// payload is read, however far up the row stands.
  Future<int?> fromNewest(String idKey, String messageId) async {
    if (publicKeyHex.isEmpty) return null;
    final row = await _db
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM channel_message_rows r'
          ' WHERE r.node_scope = ?1 AND r.channel_id_key = ?2'
          ' AND (r.timestamp_ms, r.received_at_us, r.id) >'
          ' (m.timestamp_ms, m.received_at_us, m.id)) AS n'
          ' FROM channel_message_rows m'
          ' WHERE m.node_scope = ?1 AND m.channel_id_key = ?2'
          ' AND m.message_id = ?3',
          variables: [
            Variable.withString(publicKeyHex),
            Variable.withString(idKey),
            Variable.withString(messageId),
          ],
          readsFrom: {_db.channelMessageRows},
        )
        .getSingleOrNull();
    return row?.read<int>('n');
  }

  /// Watched unread counts for every channel identity under this node —
  /// one query feeds the whole chats screen.
  Stream<Map<String, int>> watchUnreadCounts() {
    if (publicKeyHex.isEmpty) return Stream.value(const {});
    return _db
        .customSelect(
          'SELECT m.channel_id_key AS k, COUNT(*) AS c '
          'FROM channel_message_rows m '
          'WHERE m.node_scope = ?1 AND m.unread_eligible = 1 '
          'AND m.received_at_us > COALESCE((SELECT last_read_seq '
          'FROM channel_read_marks '
          'WHERE node_scope = ?1 AND id_key = m.channel_id_key), 0) '
          'GROUP BY m.channel_id_key',
          variables: [Variable.withString(publicKeyHex)],
          readsFrom: {_db.channelMessageRows, _db.channelReadMarks},
        )
        .watch()
        .map((rows) => {
              for (final row in rows)
                row.read<String>('k'): row.read<int>('c'),
            });
  }

  /// Replace a channel's stored messages atomically.
  ///
  /// TEST-ONLY. This deletes the conversation and re-stamps every row from
  /// the sender's timestamp — on a live conversation that would rewrite the
  /// arrival order this store exists to preserve. No production caller;
  /// live paths use [insertIfNew]/[upsertMessage]/[upsertMessages].
  @visibleForTesting
  Future<void> saveChannelMessages(
    String idKey,
    List<ChannelMessage> messages,
  ) async {
    if (publicKeyHex.isEmpty) {
      appLogger.warn(
        'Public key hex is not set. Cannot save channel messages.',
      );
      return;
    }
    await _db.transaction(() async {
      await (_db.delete(_db.channelMessageRows)..where(
            (r) =>
                r.nodeScope.equals(publicKeyHex) & r.channelIdKey.equals(idKey),
          ))
          .go();
      await _db.batch((b) {
        b.insertAll(
          _db.channelMessageRows,
          [
            for (final msg in messages)
              // This path deletes the channel first, so nothing survives to
              // preserve. Seed from the sender's timestamp, matching how the
              // v6 migration seeded existing history.
              _toRow(
                idKey,
                msg,
                receivedAtUs: ArrivalClock.fromSenderTimestamp(msg.timestamp),
              ),
          ],
          mode: InsertMode.insertOrReplace,
        );
      });
    });
  }

  /// Insert or update a single message — the preferred write path going
  /// forward; no read-modify-write of a whole conversation.
  Future<void> upsertMessage(String idKey, ChannelMessage msg) async {
    if (publicKeyHex.isEmpty) return;
    final kept = await _keptFor(idKey, msg.messageId);
    await _db.into(_db.channelMessageRows).insert(
          _toRow(
            idKey,
            msg,
            receivedAtUs: kept.receivedAtUs,
            unreadEligible: kept.unreadEligible,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  /// Insert-or-update a batch WITHOUT touching any other rows — the only
  /// write live message paths may use. Unlike [saveChannelMessages] this can
  /// NEVER shrink a channel's stored history: persisting a windowed or
  /// stale in-memory list only refreshes the rows it actually contains.
  Future<void> upsertMessages(
    String idKey,
    List<ChannelMessage> messages,
  ) async {
    if (publicKeyHex.isEmpty || messages.isEmpty) return;
    // One query for the whole batch rather than one per message: these are
    // rewrites of rows we already hold (reaction updates, repeat merges), and
    // every one of them must keep the arrival time it was first given.
    final known = await _keptForAll(idKey);
    await _db.batch((b) {
      b.insertAll(
        _db.channelMessageRows,
        [
          for (final msg in messages)
            _toRow(
              idKey,
              msg,
              receivedAtUs:
                  known[msg.messageId]?.receivedAtUs ?? ArrivalClock.next(),
              unreadEligible: known[msg.messageId]?.unreadEligible,
            ),
        ],
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  /// Arrival stamps already on record for a channel, by messageId.
  /// [_keptFor] for every row of the channel, by message id.
  Future<Map<String, ({int? receivedAtUs, bool? unreadEligible})>> _keptForAll(
    String idKey,
  ) async {
    if (publicKeyHex.isEmpty) return const {};
    final table = _db.channelMessageRows;
    final rows =
        await (_db.selectOnly(table)
              ..addColumns([
                table.messageId,
                table.receivedAtUs,
                table.unreadEligible,
              ])
              ..where(
                table.nodeScope.equals(publicKeyHex) &
                    table.channelIdKey.equals(idKey),
              ))
            .get();
    return {
      for (final r in rows)
        r.read(table.messageId)!: (
          receivedAtUs: switch (r.read(table.receivedAtUs)) {
            final at? when at > 0 => at,
            _ => null,
          },
          unreadEligible: r.read(table.unreadEligible),
        ),
    };
  }

  /// Remove exactly one message — explicit user deletion only.
  Future<void> deleteMessage(String idKey, String messageId) async {
    if (publicKeyHex.isEmpty) return;
    await (_db.delete(_db.channelMessageRows)..where(
          (r) =>
              r.nodeScope.equals(publicKeyHex) &
              r.channelIdKey.equals(idKey) &
              r.messageId.equals(messageId),
        ))
        .go();
  }

  /// Removes the row filed under [packetHash], if any: a photo's
  /// "incomplete" line, once its rest came.
  Future<void> deleteByPacketHash(String idKey, String packetHash) async {
    if (publicKeyHex.isEmpty) return;
    await (_db.delete(_db.channelMessageRows)..where(
          (r) =>
              r.nodeScope.equals(publicKeyHex) &
              r.channelIdKey.equals(idKey) &
              r.packetHash.equals(packetHash),
        ))
        .go();
  }

  Future<List<ChannelMessage>> loadChannelMessages(String idKey) async {
    if (publicKeyHex.isEmpty) {
      appLogger.warn(
        'Public key hex is not set. Cannot load channel messages.',
      );
      return [];
    }
    await _importLegacyIdentityBlob(idKey);
    final rows =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.equals(idKey),
              )
              ..orderBy([
                (r) => OrderingTerm.asc(r.timestampMs),
                (r) => OrderingTerm.asc(r.receivedAtUs),
                (r) => OrderingTerm.asc(r.id),
              ]))
            .get();
    return _decodeRows(rows);
  }

  /// [senderName]'s rows in [idKey], newest first: where a reaction that
  /// names its target's sender looks past the recent window, over the
  /// whole channel (a busy sender's 500 newest can be under four days).
  Future<List<ChannelMessage>> loadChannelMessagesFrom(
    String idKey,
    String senderName,
  ) async {
    if (publicKeyHex.isEmpty) return [];
    await _importLegacyIdentityBlob(idKey);
    final rows =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.equals(idKey) &
                    r.senderName.equals(senderName),
              )
              ..orderBy([
                (r) => OrderingTerm.desc(r.timestampMs),
                (r) => OrderingTerm.desc(r.receivedAtUs),
              ]))
            .get();
    return _decodeRows(rows);
  }

  /// The rows that arrived at or after [since], in arrival order
  /// (idx_channel_arrival): a window by arrival, for the reaction replay.
  Future<List<ChannelMessage>> loadChannelMessagesArrivedSince(
    String idKey,
    DateTime since,
  ) async {
    if (publicKeyHex.isEmpty) return [];
    await _importLegacyIdentityBlob(idKey);
    final rows =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.equals(idKey) &
                    r.receivedAtUs.isBiggerOrEqualValue(
                      since.microsecondsSinceEpoch,
                    ),
              )
              ..orderBy([
                (r) => OrderingTerm.asc(r.receivedAtUs),
                (r) => OrderingTerm.asc(r.id),
              ]))
            .get();
    return _decodeRows(rows);
  }

  /// Rows that can POSSIBLY be parked MeshCore One reactions: the wire
  /// shape ends in a newline plus an 8-char hash, which the JSON payload
  /// stores as the literal two-character sequence `\n`, eight characters,
  /// then the string's closing quote. The LIKE runs entirely in SQL, so a
  /// huge channel's plain messages are never decoded in Dart. Callers
  /// re-parse to confirm (a multi-line message whose last line happens to
  /// be 8 chars matches too — rare and harmless).
  Future<List<ChannelMessage>> loadPossibleReactionRows(String idKey) async {
    if (publicKeyHex.isEmpty) return [];
    await _importLegacyIdentityBlob(idKey);
    final rows =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.equals(idKey) &
                    r.payload.like(r'%\n________"%'),
              )
              ..orderBy([
                (r) => OrderingTerm.asc(r.receivedAtUs),
                (r) => OrderingTerm.asc(r.id),
              ]))
            .get();
    return _decodeRows(rows);
  }

  /// The map's pin candidates for [idKeys]: each channel's messages that
  /// could carry a Location or SOS pin ([possiblePinRowSql]), in
  /// [loadChannelMessages] order. One query for every channel; the rest of
  /// the history is never decoded.
  Future<Map<String, List<ChannelMessage>>> loadPossiblePinMessages(
    Iterable<String> idKeys,
  ) async {
    final keys = idKeys.toSet();
    if (publicKeyHex.isEmpty || keys.isEmpty) return {};
    for (final key in keys) {
      await _importLegacyIdentityBlob(key);
    }
    final rows =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.isIn(keys) &
                    const CustomExpression<bool>(possiblePinRowSql),
              )
              ..orderBy([
                (r) => OrderingTerm.asc(r.timestampMs),
                (r) => OrderingTerm.asc(r.receivedAtUs),
                (r) => OrderingTerm.asc(r.id),
              ]))
            .get();
    final byChannel = <String, List<ChannelMessageRow>>{};
    for (final row in rows) {
      (byChannel[row.channelIdKey] ??= []).add(row);
    }
    return {
      for (final MapEntry(:key, :value) in byChannel.entries)
        key: _decodeRows(value),
    };
  }

  /// Rows whose ORIGINAL wire timestamp (the messageId's leading field,
  /// the same rule as the connector's wireTimestampMs) falls inside
  /// [fromMs, toMs]. The candidate fetch for the retroactive orphan pass —
  /// SQL casts the prefix so out-of-window JSON payloads are never decoded.
  Future<List<ChannelMessage>> loadChannelMessagesByWireWindow(
    String idKey, {
    required int fromMs,
    required int toMs,
  }) async {
    if (publicKeyHex.isEmpty) return [];
    await _importLegacyIdentityBlob(idKey);
    const wireMs = CustomExpression<int>(
      "CAST(substr(message_id, 1, instr(message_id, '_') - 1) AS INTEGER)",
    );
    final rows =
        await (_db.select(_db.channelMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.channelIdKey.equals(idKey) &
                    wireMs.isBetweenValues(fromMs, toMs),
              )
              ..orderBy([
                (r) => OrderingTerm.asc(r.receivedAtUs),
                (r) => OrderingTerm.asc(r.id),
              ]))
            .get();
    return _decodeRows(rows);
  }

  List<ChannelMessage> _decodeRows(List<ChannelMessageRow> rows) {
    final messages = <ChannelMessage>[];
    for (final row in rows) {
      try {
        messages.add(
          _messageFromJson(jsonDecode(row.payload) as Map<String, dynamic>),
        );
      } catch (e) {
        appLogger.warn('Skipping unreadable channel message row: $e');
      }
    }
    return messages;
  }

  /// One-time import of the identity-keyed JSON blob written by the
  /// previous store generation.
  Future<void> _importLegacyIdentityBlob(String idKey) async {
    final prefs = PrefsManager.instance;
    final key = '${keyFor}id_$idKey';
    final jsonString = prefs.getString(key);
    // Long imported: nothing to remove. A remove is a platform call (on
    // Windows a rewrite of the whole prefs file), once per load.
    if (jsonString == null) return;
    if (jsonString.isEmpty) {
      await prefs.remove(key);
      return;
    }
    await _importJsonList(idKey, jsonString, source: key);
    await prefs.remove(key);
  }

  /// One-time import of a pre-identity slot-index blob into the identity's
  /// rows. Existing rows win (insertOrIgnore) — legacy indexes can't be
  /// trusted after slot reshuffles.
  Future<void> migrateLegacyIndexKey(int channelIndex, String idKey) async {
    if (publicKeyHex.isEmpty) return;
    final prefs = PrefsManager.instance;
    for (final oldKey in ['$keyFor$channelIndex', '$_keyPrefix$channelIndex']) {
      final legacy = prefs.getString(oldKey);
      if (legacy != null && legacy.isNotEmpty) {
        appLogger.info(
          'Migrating channel messages from legacy key $oldKey into database',
        );
        await _importJsonList(idKey, legacy, source: oldKey);
      }
      await prefs.remove(oldKey);
    }
  }

  Future<void> _importJsonList(
    String idKey,
    String jsonString, {
    required String source,
  }) async {
    try {
      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      final messages = [
        for (final json in jsonList)
          _messageFromJson(json as Map<String, dynamic>),
      ];
      await _db.batch((b) {
        b.insertAll(
          _db.channelMessageRows,
          [
            for (final msg in messages)
              // Imported history was never witnessed arriving, so seed from
              // the sender's timestamp — same rule as the v6 migration.
              _toRow(
                idKey,
                msg,
                receivedAtUs: ArrivalClock.fromSenderTimestamp(msg.timestamp),
              ),
          ],
          mode: InsertMode.insertOrIgnore,
        );
      });
      appLogger.info('Imported ${messages.length} messages from $source');
    } catch (e) {
      appLogger.warn('Failed to import legacy messages from $source: $e');
    }
  }

  /// Clear messages for a channel identity.
  Future<void> clearChannelMessages(String idKey) async {
    final prefs = PrefsManager.instance;
    await prefs.remove('${keyFor}id_$idKey');
    await (_db.delete(_db.channelMessageRows)..where(
          (r) =>
              r.nodeScope.equals(publicKeyHex) & r.channelIdKey.equals(idKey),
        ))
        .go();
  }

  /// Deletes the channel's messages that arrived before [cutoff].
  Future<void> clearChannelMessagesOlderThan(
    String idKey,
    DateTime cutoff,
  ) async {
    if (publicKeyHex.isEmpty) return;
    // History still in an old blob would be imported later, past the cut.
    await _importLegacyIdentityBlob(idKey);
    await (_db.delete(_db.channelMessageRows)..where(
          (r) =>
              r.nodeScope.equals(publicKeyHex) &
              r.channelIdKey.equals(idKey) &
              r.receivedAtUs.isSmallerThanValue(cutoff.microsecondsSinceEpoch),
        ))
        .go();
  }

  /// Clear all channel messages for the current node.
  Future<void> clearAllChannelMessages() async {
    final prefs = PrefsManager.instance;
    final keys = prefs.getKeys().where((k) => k.startsWith(keyFor));
    for (var key in keys) {
      await prefs.remove(key);
    }
    if (publicKeyHex.isEmpty) return;
    await (_db.delete(
      _db.channelMessageRows,
    )..where((r) => r.nodeScope.equals(publicKeyHex))).go();
  }

  /// Convert ChannelMessage to JSON map
  Map<String, dynamic> _messageToJson(ChannelMessage msg) {
    return {
      'senderKey': msg.senderKey != null ? base64Encode(msg.senderKey!) : null,
      'senderName': msg.senderName,
      'text': msg.text,

      'timestamp': msg.timestamp.millisecondsSinceEpoch,
      'isOutgoing': msg.isOutgoing,
      'status': msg.status.index,
      'channelIndex': msg.channelIndex,
      'repeatCount': msg.repeatCount,
      'sendRetryCount': msg.sendRetryCount,
      'sentWireSecs': msg.sentWireSecs,
      'pathLength': msg.pathLength,
      'pathBytes': base64Encode(msg.pathBytes),
      'pathHashSize': msg.pathHashSize,
      'pathVariants': msg.pathVariants.map(base64Encode).toList(),
      'heardDirect': msg.heardDirect,
      'repeats': msg.repeats.map(_repeatToJson).toList(),
      'messageId': msg.messageId,
      'packetHash': msg.packetHash,
      'replyToMessageId': msg.replyToMessageId,
      'replyToSenderName': msg.replyToSenderName,
      'replyToText': msg.replyToText,
      'wireText': msg.wireText,
      'reactions': msg.reactions,
      'reactionSenders': msg.reactionSenders,
      if (msg.sosUpdatedAt case final at?)
        'sosUpdatedAt': at.millisecondsSinceEpoch,
      if (msg.sosCancelledAt case final at?)
        'sosCancelledAt': at.millisecondsSinceEpoch,
      if (msg.claimedAt != null)
        'claimedAt': msg.claimedAt!.millisecondsSinceEpoch,
      'regionCode': ?msg.regionCode,
      'region': ?msg.region,
    };
  }

  /// Convert JSON map to ChannelMessage
  ChannelMessage _messageFromJson(Map<String, dynamic> json) {
    final rawText = json['text'] as String;
    final decodedText = Smaz.tryDecodePrefixed(rawText) ?? rawText;
    final pathBytes = json['pathBytes'] != null
        ? Uint8List.fromList(base64Decode(json['pathBytes'] as String))
        : Uint8List(0);
    final pathHashSize = (json['pathHashSize'] as int?) ?? 1;

    return ChannelMessage(
      senderKey: json['senderKey'] != null
          ? Uint8List.fromList(base64Decode(json['senderKey'] as String))
          : null,
      senderName: json['senderName'] as String,
      text: decodedText,

      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      isOutgoing: json['isOutgoing'] as bool,
      status: ChannelMessageStatus.values[json['status'] as int],
      repeatCount: (json['repeatCount'] as int?) ?? 0,
      sendRetryCount: (json['sendRetryCount'] as int?) ?? 0,
      sentWireSecs: (json['sentWireSecs'] as List<dynamic>?)
          ?.map((e) => e as int)
          .toList(),
      pathLength: () {
        if (pathBytes.isNotEmpty) {
          return PathHelper.getHopCount(pathBytes, stride: pathHashSize);
        }
        final pLen = json['pathLength'] as int?;
        return pLen == null ? null : PathHelper.pathLenHops(pLen);
      }(),
      pathBytes: pathBytes,
      pathHashSize: pathHashSize,
      pathVariants: (json['pathVariants'] as List<dynamic>?)
          ?.map((entry) => Uint8List.fromList(base64Decode(entry as String)))
          .toList(),
      heardDirect: json['heardDirect'] as bool? ?? false,
      repeats:
          (json['repeats'] as List<dynamic>?)
              ?.map((entry) => _repeatFromJson(entry as Map<String, dynamic>))
              .toList() ??
          const [],
      channelIndex: json['channelIndex'] as int?,
      messageId: json['messageId'] as String?,
      packetHash: json['packetHash'] as String?,
      replyToMessageId: json['replyToMessageId'] as String?,
      replyToSenderName: json['replyToSenderName'] as String?,
      replyToText: json['replyToText'] as String?,
      wireText: json['wireText'] as String?,
      reactions:
          (json['reactions'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, value as int),
          ) ??
          {},
      reactionSenders: ReactionHelper.decodeSenders(json['reactionSenders']),
      sosUpdatedAt: _time(json['sosUpdatedAt']),
      sosCancelledAt: _time(json['sosCancelledAt']),
      claimedAt: json['claimedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['claimedAt'] as int)
          : null,
      regionCode: json['regionCode'] as int?,
      region: json['region'] as String?,
    );
  }

  static DateTime? _time(Object? ms) =>
      ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;

  Map<String, dynamic> _repeatToJson(Repeat repeat) {
    return {
      'repeaterKey': repeat.repeaterKey != null
          ? base64Encode(repeat.repeaterKey!)
          : null,
      'repeaterName': repeat.repeaterName,
      'tripTimeMs': repeat.tripTimeMs,
      'path': repeat.path?.map((bytes) => base64Encode(bytes)).toList() ?? [],
    };
  }

  Repeat _repeatFromJson(Map<String, dynamic> json) {
    return Repeat(
      repeaterKey: json['repeaterKey'] != null
          ? Uint8List.fromList(base64Decode(json['repeaterKey']))
          : null,
      repeaterName: json['repeaterName'] as String? ?? 'Unknown',
      tripTimeMs: json['tripTimeMs'] as int? ?? 0,
      path: (json['path'] as List<dynamic>?)
          ?.map((entry) => Uint8List.fromList(base64Decode(entry as String)))
          .toList(),
    );
  }
}
