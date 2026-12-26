import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../helpers/reaction_helper.dart';
import '../helpers/smaz.dart';
import '../models/message.dart';
import '../models/path_selection.dart';
import '../utils/app_logger.dart';
import '../helpers/path_helper.dart';
import 'app_database.dart';
import 'arrival_clock.dart';
import 'prefs_manager.dart';

/// Contact (DM) messages are stored one row per message, keyed by the
/// contact's pubkey with a UNIQUE(nodeScope, contactKey, messageId)
/// constraint — same contract as the channel store. Legacy SharedPreferences
/// JSON blobs import once and are removed; JSON remains only as the payload
/// encoding inside a row and for user-facing export/import.
class MessageStore {
  static const String _keyPrefix = 'messages_';

  String publicKeyHex = '';
  set setPublicKeyHex(String value) =>
      publicKeyHex = value.length > 10 ? value.substring(0, 10) : '';

  String get keyFor => '$_keyPrefix$publicKeyHex';

  AppDatabase get _db => AppDatabase.instance;

  ContactMessageRowsCompanion _toRow(
    String contactKeyHex,
    Message msg, {
    bool? unreadEligible,
    required int receivedAtUs,
  }) {
    return ContactMessageRowsCompanion.insert(
      nodeScope: publicKeyHex,
      contactKey: contactKeyHex,
      messageId: msg.messageId,
      timestampMs: msg.timestamp.millisecondsSinceEpoch,
      receivedAtUs: Value(receivedAtUs),
      isOutgoing: Value(msg.isOutgoing),
      unreadEligible: Value(
        unreadEligible ?? (!msg.isOutgoing && !msg.isCli),
      ),
      payload: jsonEncode(_messageToJson(msg)),
    );
  }

  /// The arrival stamp a write should carry — see the channel store's
  /// equivalent. insertOrReplace is delete-then-insert, so without this a
  /// delivery receipt would move a DM to the bottom of the conversation.
  Future<int> _arrivalStampFor(String contactKeyHex, String messageId) async {
    if (publicKeyHex.isEmpty) return ArrivalClock.next();
    final existing =
        await (_db.selectOnly(_db.contactMessageRows)
              ..addColumns([_db.contactMessageRows.receivedAtUs])
              ..where(
                _db.contactMessageRows.nodeScope.equals(publicKeyHex) &
                    _db.contactMessageRows.contactKey.equals(contactKeyHex) &
                    _db.contactMessageRows.messageId.equals(messageId),
              )
              ..limit(1))
            .map((r) => r.read(_db.contactMessageRows.receivedAtUs))
            .getSingleOrNull();
    if (existing != null && existing > 0) return existing;
    return ArrivalClock.next();
  }

  /// Arrival stamps already on record for a conversation, by messageId.
  Future<Map<String, int>> _arrivalStampsFor(String contactKeyHex) async {
    if (publicKeyHex.isEmpty) return const {};
    final rows =
        await (_db.selectOnly(_db.contactMessageRows)
              ..addColumns([
                _db.contactMessageRows.messageId,
                _db.contactMessageRows.receivedAtUs,
              ])
              ..where(
                _db.contactMessageRows.nodeScope.equals(publicKeyHex) &
                    _db.contactMessageRows.contactKey.equals(contactKeyHex),
              ))
            .get();
    return {
      for (final r in rows)
        if ((r.read(_db.contactMessageRows.receivedAtUs) ?? 0) > 0)
          r.read(_db.contactMessageRows.messageId)!:
              r.read(_db.contactMessageRows.receivedAtUs)!,
    };
  }

  // --- Phase 3d: the database is the only message state ------------------

  /// Watched, ordered view of a conversation's newest [limit] messages,
  /// emitted oldest-first. The UI's ONLY read path. It emits on every write
  /// to the table, any chat's, with the same objects for unchanged rows:
  /// the connector drops a window that [sameMessages] says is unchanged,
  /// after a room's re-order, which can change with no row.
  Stream<List<Message>> watchConversation(
    String contactKeyHex, {
    int limit = 200,
  }) {
    if (publicKeyHex.isEmpty) return Stream.value(const []);
    unawaited(_importLegacyBlobs(contactKeyHex));
    final query = (_db.select(_db.contactMessageRows)
      ..where(
        (r) =>
            r.nodeScope.equals(publicKeyHex) &
            r.contactKey.equals(contactKeyHex),
      )
      // Arrival order — see the channel store. DMs drain from the same
      // receive-ordered offline queue, so they have the same problem.
      ..orderBy([
        (r) => OrderingTerm.desc(r.receivedAtUs),
        (r) => OrderingTerm.desc(r.id),
      ])
      ..limit(limit));
    return query.watch().map((rows) {
      final messages = <Message>[];
      for (final row in rows.reversed) {
        final message = _watchedRow(row);
        if (message != null) messages.add(message);
      }
      return messages;
    });
  }

  // Rows the watched conversations decoded, by row id, with the payload
  // each came from. A watched query re-runs on every write to the table,
  // and decoding the whole window again on the UI isolate is what a scroll
  // stuttered on (owner, 2026-10-26). Kept across subscriptions, so the
  // bigger window a scroll into history asks for decodes only its new rows.
  final Map<int, ({String payload, Message message})> _decoded = {};
  static const _decodedCap = 4000;

  Message? _watchedRow(ContactMessageRow row) {
    final hit = _decoded[row.id];
    if (hit != null && hit.payload == row.payload) return hit.message;
    final message = _decodeRow(row);
    if (message == null) return null;
    _decoded.remove(row.id);
    _decoded[row.id] = (payload: row.payload, message: message);
    if (_decoded.length > _decodedCap) _decoded.remove(_decoded.keys.first);
    return message;
  }

  /// The same messages in the same order: the write changed nothing this
  /// conversation shows (another chat's message, a read mark), so a screen
  /// need not hear about it.
  static bool sameMessages(List<Object> a, List<Object> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) return false;
    }
    return true;
  }

  /// Atomic ingest: true ONLY when no row with this id exists — the unique
  /// constraint is the dedup authority.
  Future<bool> insertIfNew(
    String contactKeyHex,
    Message msg, {
    bool? unreadEligible,
  }) async {
    if (publicKeyHex.isEmpty) return false;
    final inserted = await _db
        .into(_db.contactMessageRows)
        .insertReturningOrNull(
          // insertOrIgnore: a losing insert changes nothing, so a fresh stamp
          // can never overwrite one we already hold.
          _toRow(
            contactKeyHex,
            msg,
            unreadEligible: unreadEligible,
            receivedAtUs: ArrivalClock.next(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return inserted != null;
  }

  Future<Message?> findByMessageId(
    String contactKeyHex,
    String messageId,
  ) async {
    if (publicKeyHex.isEmpty) return null;
    final row =
        await (_db.select(_db.contactMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.contactKey.equals(contactKeyHex) &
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

  /// Load-transform-upsert of a single row, in one transaction so an update
  /// racing it (an ACK against a retry) is kept rather than overwritten.
  Future<bool> updateMessage(
    String contactKeyHex,
    String messageId,
    Message Function(Message) transform,
  ) {
    return _db.transaction(() async {
      final existing = await findByMessageId(contactKeyHex, messageId);
      if (existing == null) return false;
      await upsertMessage(contactKeyHex, transform(existing));
      return true;
    });
  }

  /// Rewrites one row's payload in place, so its id, arrival stamp and
  /// unread eligibility stay as ingest set them (unlike [updateMessage]).
  /// For payload-only fields such as reactions. [transform] sees the row as
  /// stored, inside one transaction, so a write that landed meanwhile is
  /// kept; returning null writes nothing. False when nothing was written.
  Future<bool> updatePayload(
    String contactKeyHex,
    String messageId,
    Message? Function(Message) transform,
  ) async {
    if (publicKeyHex.isEmpty) return false;
    return _db.transaction(() async {
      final existing = await findByMessageId(contactKeyHex, messageId);
      final updated = existing == null ? null : transform(existing);
      if (updated == null) return false;
      await (_db.update(_db.contactMessageRows)..where(
            (r) =>
                r.nodeScope.equals(publicKeyHex) &
                r.contactKey.equals(contactKeyHex) &
                r.messageId.equals(messageId),
          ))
          .write(
            ContactMessageRowsCompanion(
              payload: Value(jsonEncode(_messageToJson(updated))),
            ),
          );
      return true;
    });
  }

  /// Scope-wide variant for ACK bookkeeping that only holds a messageId;
  /// returns (updated, contactKey).
  Future<(bool, String?)> updateAnyByMessageId(
    String messageId,
    Message Function(Message) transform,
  ) async {
    if (publicKeyHex.isEmpty) return (false, null);
    return _db.transaction(() async {
      final row =
          await (_db.select(_db.contactMessageRows)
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
        await upsertMessage(row.contactKey, transform(msg));
        return (true, row.contactKey);
      } catch (_) {
        return (false, null);
      }
    });
  }

  /// Fallback ACK bookkeeping when no id is known: flips the NEWEST
  /// outgoing row with status [from] to [to]; returns (updated, contactKey).
  Future<(bool, String?)> promoteLatestOutgoing({
    required MessageStatus from,
    required MessageStatus to,
  }) async {
    if (publicKeyHex.isEmpty) return (false, null);
    final row = await _db
        .customSelect(
          'SELECT contact_key AS k, message_id AS id '
          'FROM contact_message_rows '
          'WHERE node_scope = ?1 AND is_outgoing = 1 '
          "AND json_extract(payload, '\$.status') = ?2 "
          'ORDER BY received_at_us DESC LIMIT 1',
          variables: [
            Variable.withString(publicKeyHex),
            Variable.withInt(from.index),
          ],
          readsFrom: {_db.contactMessageRows},
        )
        .getSingleOrNull();
    if (row == null) return (false, null);
    final key = row.read<String>('k');
    final updated = await updateMessage(
      key,
      row.read<String>('id'),
      (m) => m.copyWith(status: to),
    );
    return (updated, key);
  }

  // --- Read marks: unread is a watched COUNT, never a mutable counter ----

  Future<void> markRead(String contactKeyHex) async {
    if (publicKeyHex.isEmpty) return;
    await _db
        .into(_db.contactReadMarks)
        .insertOnConflictUpdate(
          ContactReadMarksCompanion.insert(
            nodeScope: publicKeyHex,
            contactKey: contactKeyHex,
            lastReadMs: Value(DateTime.now().millisecondsSinceEpoch),
            // Watermark in the units the rows are ordered by. "Now" would be
            // wrong: it can sit above a message that arrives a moment later
            // with a lower stamp, silently marking it read.
            lastReadSeq: Value(await _newestArrival(contactKeyHex)),
          ),
        );
  }

  /// Arrival stamp of the newest message held for a conversation, or 0.
  Future<int> _newestArrival(String contactKeyHex) async {
    final newest =
        await (_db.select(_db.contactMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.contactKey.equals(contactKeyHex),
              )
              ..orderBy([(r) => OrderingTerm.desc(r.receivedAtUs)])
              ..limit(1))
            .getSingleOrNull();
    return newest?.receivedAtUs ?? 0;
  }

  /// Read marks known to exist, by scope and contact. Nothing deletes one, and
  /// every contact sync asks again for each contact.
  final Set<String> _readMarksPresent = {};

  /// First-use initialization so pre-existing history never floods unread.
  Future<void> initializeReadMarkIfAbsent(String contactKeyHex) async {
    if (publicKeyHex.isEmpty) return;
    final present = '$publicKeyHex:$contactKeyHex';
    if (!_readMarksPresent.add(present)) return;
    try {
      await _insertReadMarkIfAbsent(contactKeyHex);
    } catch (_) {
      _readMarksPresent.remove(present);
      rethrow;
    }
  }

  Future<void> _insertReadMarkIfAbsent(String contactKeyHex) async {
    final newest =
        await (_db.select(_db.contactMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.contactKey.equals(contactKeyHex),
              )
              ..orderBy([(r) => OrderingTerm.desc(r.receivedAtUs)])
              ..limit(1))
            .getSingleOrNull();
    await _db
        .into(_db.contactReadMarks)
        .insert(
          ContactReadMarksCompanion.insert(
            nodeScope: publicKeyHex,
            contactKey: contactKeyHex,
            lastReadMs: Value(newest?.timestampMs ?? 0),
            lastReadSeq: Value(newest?.receivedAtUs ?? 0),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Watched unread counts per contact — one query feeds every badge.
  Stream<Map<String, int>> watchUnreadCounts() {
    if (publicKeyHex.isEmpty) return Stream.value(const {});
    return _db
        .customSelect(
          'SELECT m.contact_key AS k, COUNT(*) AS c '
          'FROM contact_message_rows m '
          'WHERE m.node_scope = ?1 AND m.unread_eligible = 1 '
          'AND m.received_at_us > COALESCE((SELECT last_read_seq '
          'FROM contact_read_marks '
          'WHERE node_scope = ?1 AND contact_key = m.contact_key), 0) '
          'GROUP BY m.contact_key',
          variables: [Variable.withString(publicKeyHex)],
          readsFrom: {_db.contactMessageRows, _db.contactReadMarks},
        )
        .watch()
        .map((rows) => {
              for (final row in rows)
                row.read<String>('k'): row.read<int>('c'),
            });
  }

  /// Watched newest message per contact (chats screen subtitles/ordering).
  /// Newest message per contact plus when it arrived — see the channel
  /// store's watchLatestPerChannel for why the arrival stamp must ride along.
  Stream<Map<String, ({Message message, int arrivalUs})>>
      watchLatestPerContact() {
    if (publicKeyHex.isEmpty) return Stream.value(const {});
    return _db
        .customSelect(
          'SELECT m.contact_key AS k, m.payload AS p, '
          'latest.mx AS arrival '
          'FROM contact_message_rows m '
          'INNER JOIN (SELECT contact_key, MAX(received_at_us) AS mx '
          'FROM contact_message_rows WHERE node_scope = ?1 '
          'GROUP BY contact_key) latest '
          'ON m.contact_key = latest.contact_key '
          'AND m.received_at_us = latest.mx '
          'WHERE m.node_scope = ?1 GROUP BY m.contact_key',
          variables: [Variable.withString(publicKeyHex)],
          readsFrom: {_db.contactMessageRows},
        )
        .watch()
        .map((rows) {
          final latest = <String, ({Message message, int arrivalUs})>{};
          for (final row in rows) {
            try {
              latest[row.read<String>('k')] = (
                message: _messageFromJson(
                  jsonDecode(row.read<String>('p')) as Map<String, dynamic>,
                ),
                arrivalUs: row.read<int>('arrival'),
              );
            } catch (_) {}
          }
          return latest;
        });
  }

  /// Replace a conversation's stored messages atomically.
  ///
  /// TEST-ONLY — see the channel store's saveChannelMessages: this re-stamps
  /// every row from the sender's timestamp, which on a live conversation
  /// would rewrite the arrival order this store exists to preserve.
  @visibleForTesting
  Future<void> saveMessages(
    String contactKeyHex,
    List<Message> messages,
  ) async {
    if (publicKeyHex.isEmpty) {
      appLogger.warn('Public key hex is not set. Cannot save messages.');
      return;
    }
    await _db.transaction(() async {
      await (_db.delete(_db.contactMessageRows)..where(
            (r) =>
                r.nodeScope.equals(publicKeyHex) &
                r.contactKey.equals(contactKeyHex),
          ))
          .go();
      await _db.batch((b) {
        b.insertAll(
          _db.contactMessageRows,
          [
            for (final msg in messages)
              // This path clears the conversation first, so nothing survives
              // to preserve; seed from the sender's timestamp exactly as the
              // v6 migration seeded existing history.
              _toRow(
                contactKeyHex,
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
  Future<void> upsertMessage(String contactKeyHex, Message msg) async {
    if (publicKeyHex.isEmpty) return;
    await _db.into(_db.contactMessageRows).insert(
          _toRow(
            contactKeyHex,
            msg,
            receivedAtUs:
                await _arrivalStampFor(contactKeyHex, msg.messageId),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  /// Insert-or-update a batch WITHOUT touching any other rows — the only
  /// write live message paths may use. Unlike [saveMessages] this can NEVER
  /// shrink a conversation's stored history.
  Future<void> upsertMessages(
    String contactKeyHex,
    List<Message> messages,
  ) async {
    if (publicKeyHex.isEmpty || messages.isEmpty) return;
    // One query for the batch: these rewrite rows we already hold, and each
    // must keep the arrival time it was first given.
    final known = await _arrivalStampsFor(contactKeyHex);
    await _db.batch((b) {
      b.insertAll(
        _db.contactMessageRows,
        [
          for (final msg in messages)
            _toRow(
              contactKeyHex,
              msg,
              receivedAtUs: known[msg.messageId] ?? ArrivalClock.next(),
            ),
        ],
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  /// Remove exactly one message — explicit user deletion only.
  Future<void> deleteMessage(String contactKeyHex, String messageId) async {
    if (publicKeyHex.isEmpty) return;
    await (_db.delete(_db.contactMessageRows)..where(
          (r) =>
              r.nodeScope.equals(publicKeyHex) &
              r.contactKey.equals(contactKeyHex) &
              r.messageId.equals(messageId),
        ))
        .go();
  }

  /// Fails own sends still in flight (`pending` or `sent`) from before
  /// [cutoff]: their retry ladder died with the process that ran it, so
  /// nothing else will ever settle them (the channel store has the same
  /// rule). CLI rows are not retried sends. Returns how many rows changed.
  Future<int> failPendingSendsBefore(DateTime cutoff) async {
    if (publicKeyHex.isEmpty) return 0;
    // The payload, not the isOutgoing column: pre-v3 rows default that
    // column to false.
    final rows = await (_db.select(_db.contactMessageRows)
          ..where(
            (r) =>
                r.nodeScope.equals(publicKeyHex) &
                r.timestampMs.isSmallerThanValue(
                  cutoff.millisecondsSinceEpoch,
                ) &
                r.payload.like('%"isOutgoing":true,%'),
          ))
        .get();
    var failed = 0;
    for (final row in rows) {
      try {
        final msg = _messageFromJson(
          jsonDecode(row.payload) as Map<String, dynamic>,
        );
        if (!msg.isOutgoing ||
            msg.isCli ||
            (msg.status != MessageStatus.pending &&
                msg.status != MessageStatus.sent)) {
          continue;
        }
        await upsertMessage(
          row.contactKey,
          msg.copyWith(
            status: MessageStatus.failed,
            waitingForRepeater: false,
          ),
        );
        failed++;
      } catch (e) {
        appLogger.warn(
          'Could not fail orphaned send ${row.messageId}: $e',
          tag: 'MessageStore',
        );
      }
    }
    return failed;
  }

  /// Contacts with a message, either way, that this app saw since [since].
  Future<Set<String>> contactsWithMessagesSince(DateTime since) async {
    if (publicKeyHex.isEmpty) return const {};
    final t = _db.contactMessageRows;
    final keys = await (_db.selectOnly(t, distinct: true)
          ..addColumns([t.contactKey])
          ..where(
            t.nodeScope.equals(publicKeyHex) &
                t.receivedAtUs.isBiggerOrEqualValue(
                  since.microsecondsSinceEpoch,
                ),
          ))
        .map((r) => r.read(t.contactKey)!)
        .get();
    return keys.toSet();
  }

  /// When this phone last sent each of [contactKeys] a message, in arrival
  /// microseconds; one never sent one is left out.
  Future<Map<String, int>> lastSentUs(Iterable<String> contactKeys) async {
    final keys = contactKeys.toList();
    if (publicKeyHex.isEmpty || keys.isEmpty) return const {};
    final t = _db.contactMessageRows;
    final newest = t.receivedAtUs.max();
    final rows =
        await (_db.selectOnly(t)
              ..addColumns([t.contactKey, newest])
              ..where(
                t.nodeScope.equals(publicKeyHex) &
                    t.isOutgoing.equals(true) &
                    t.contactKey.isIn(keys),
              )
              ..groupBy([t.contactKey]))
            .get();
    return {for (final r in rows) r.read(t.contactKey)!: ?r.read(newest)};
  }

  /// [loadMessages] cut to the rows that arrived at or after [since]: the
  /// tail of it, in the same order (idx_contact_arrival).
  Future<List<Message>> loadMessagesArrivedSince(
    String contactKeyHex,
    DateTime since,
  ) async {
    if (publicKeyHex.isEmpty) return [];
    await _importLegacyBlobs(contactKeyHex);
    final rows =
        await (_db.select(_db.contactMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.contactKey.equals(contactKeyHex) &
                    r.receivedAtUs.isBiggerOrEqualValue(
                      since.microsecondsSinceEpoch,
                    ),
              )
              ..orderBy([
                (r) => OrderingTerm.asc(r.receivedAtUs),
                (r) => OrderingTerm.asc(r.id),
              ]))
            .get();
    return [for (final row in rows) ?_decodeRow(row)];
  }

  /// Incoming rows stored with a time within [window] of [at].
  Future<List<Message>> loadIncomingNear(
    String contactKeyHex,
    DateTime at,
    Duration window,
  ) async {
    if (publicKeyHex.isEmpty) return [];
    await _importLegacyBlobs(contactKeyHex);
    final rows =
        await (_db.select(_db.contactMessageRows)..where(
              (r) =>
                  r.nodeScope.equals(publicKeyHex) &
                  r.contactKey.equals(contactKeyHex) &
                  r.isOutgoing.equals(false) &
                  r.timestampMs.isBetweenValues(
                    at.subtract(window).millisecondsSinceEpoch,
                    at.add(window).millisecondsSinceEpoch,
                  ),
            ))
            .get();
    return [for (final row in rows) ?_decodeRow(row)];
  }

  Future<List<Message>> loadMessages(String contactKeyHex) async {
    if (publicKeyHex.isEmpty) {
      appLogger.warn('Public key hex is not set. Cannot load messages.');
      return [];
    }
    await _importLegacyBlobs(contactKeyHex);
    final rows =
        await (_db.select(_db.contactMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    r.contactKey.equals(contactKeyHex),
              )
              ..orderBy([
                (r) => OrderingTerm.asc(r.receivedAtUs),
                (r) => OrderingTerm.asc(r.id),
              ]))
            .get();
    return [for (final row in rows) ?_decodeRow(row)];
  }

  /// The map's pin candidates for [contactKeys]: each one's messages that
  /// could carry a Location or SOS pin ([possiblePinRowSql]), in
  /// [loadMessages] order. One query for everyone; the rest of the history
  /// is never decoded.
  Future<Map<String, List<Message>>> loadPossiblePinMessages(
    Iterable<String> contactKeys,
  ) async {
    final keys = contactKeys.toSet();
    if (publicKeyHex.isEmpty || keys.isEmpty) return {};
    for (final key in keys) {
      await _importLegacyBlobs(key);
    }
    final rows =
        await (_db.select(_db.contactMessageRows)
              ..where(
                (r) =>
                    r.nodeScope.equals(publicKeyHex) &
                    const CustomExpression<bool>(possiblePinRowSql),
              )
              ..orderBy([
                (r) => OrderingTerm.asc(r.receivedAtUs),
                (r) => OrderingTerm.asc(r.id),
              ]))
            .get();
    final byContact = <String, List<Message>>{};
    for (final row in rows) {
      if (!keys.contains(row.contactKey)) continue;
      final message = _decodeRow(row);
      if (message != null) (byContact[row.contactKey] ??= []).add(message);
    }
    return byContact;
  }

  Message? _decodeRow(ContactMessageRow row) {
    try {
      return _messageFromJson(jsonDecode(row.payload) as Map<String, dynamic>);
    } catch (e) {
      appLogger.warn('Skipping unreadable contact message row: $e');
      return null;
    }
  }

  /// One-time import of the JSON blobs written by the previous store
  /// generation: the node-scoped key and the ancient unscoped key.
  /// Existing rows win (insertOrIgnore).
  Future<void> _importLegacyBlobs(String contactKeyHex) async {
    final prefs = PrefsManager.instance;
    for (final oldKey in [
      '$keyFor$contactKeyHex',
      '$_keyPrefix$contactKeyHex',
    ]) {
      final legacy = prefs.getString(oldKey);
      // Long imported: nothing to remove. A remove is a platform call (on
      // Windows a rewrite of the whole prefs file), per key per load.
      if (legacy == null) continue;
      if (legacy.isNotEmpty) {
        appLogger.info(
          'Migrating contact messages from legacy key $oldKey into database',
        );
        try {
          final jsonList = jsonDecode(legacy) as List<dynamic>;
          final messages = [
            for (final json in jsonList)
              _messageFromJson(json as Map<String, dynamic>),
          ];
          await _db.batch((b) {
            b.insertAll(
              _db.contactMessageRows,
              [
                for (final msg in messages)
                  // Imported history was never witnessed arriving; seed from
                  // the sender's timestamp, as the v6 migration does.
                  _toRow(
                    contactKeyHex,
                    msg,
                    receivedAtUs:
                        ArrivalClock.fromSenderTimestamp(msg.timestamp),
                  ),
              ],
              mode: InsertMode.insertOrIgnore,
            );
          });
          appLogger.info('Imported ${messages.length} messages from $oldKey');
        } catch (e) {
          appLogger.warn('Failed to import legacy messages from $oldKey: $e');
        }
      }
      await prefs.remove(oldKey);
    }
  }

  Future<void> clearMessages(String contactKeyHex) async {
    if (publicKeyHex.isEmpty) {
      appLogger.warn('Public key hex is not set. Cannot clear messages.');
      return;
    }
    final prefs = PrefsManager.instance;
    await prefs.remove('$keyFor$contactKeyHex');
    await (_db.delete(_db.contactMessageRows)..where(
          (r) =>
              r.nodeScope.equals(publicKeyHex) &
              r.contactKey.equals(contactKeyHex),
        ))
        .go();
  }

  /// Deletes the messages of this conversation that arrived before [cutoff].
  Future<void> clearMessagesOlderThan(
    String contactKeyHex,
    DateTime cutoff,
  ) async {
    if (publicKeyHex.isEmpty) {
      appLogger.warn('Public key hex is not set. Cannot clear messages.');
      return;
    }
    // History still in an old blob would be imported later, past the cut.
    await _importLegacyBlobs(contactKeyHex);
    await (_db.delete(_db.contactMessageRows)..where(
          (r) =>
              r.nodeScope.equals(publicKeyHex) &
              r.contactKey.equals(contactKeyHex) &
              r.receivedAtUs.isSmallerThanValue(cutoff.microsecondsSinceEpoch),
        ))
        .go();
  }

  Map<String, dynamic> _messageToJson(Message msg) {
    return {
      'senderKey': base64Encode(msg.senderKey),
      'text': msg.text,
      'timestamp': msg.timestamp.millisecondsSinceEpoch,
      'isOutgoing': msg.isOutgoing,
      'isCli': msg.isCli,
      'status': msg.status.index,
      'messageId': msg.messageId,

      'retryCount': msg.retryCount,
      'estimatedTimeoutMs': msg.estimatedTimeoutMs,
      'expectedAckHash': msg.expectedAckHash,
      'sentAt': msg.sentAt?.millisecondsSinceEpoch,
      'deliveredAt': msg.deliveredAt?.millisecondsSinceEpoch,
      'tripTimeMs': msg.tripTimeMs,
      'pathLength': msg.pathLength,
      'deliveredLate': msg.deliveredLate,
      if (msg.waitingForRepeater) 'waitingForRepeater': true,
      'pathBytes': msg.pathBytes.isNotEmpty
          ? base64Encode(msg.pathBytes)
          : null,
      'pathHashSize': msg.pathHashSize,
      if (msg.pathFromPacket) 'pathFromPacket': true,
      'routeSource': msg.routeSource.name,
      'reactions': msg.reactions,
      'reactionSenders': msg.reactionSenders,
      'reactionStatuses': msg.reactionStatuses.map(
        (key, value) => MapEntry(key, value.index),
      ),
      'fourByteRoomContactKey': base64Encode(msg.fourByteRoomContactKey),
      if (msg.claimedAt != null)
        'claimedAt': msg.claimedAt!.millisecondsSinceEpoch,
      if (msg.passingCopyHopsLeft != null)
        'passingCopyHopsLeft': msg.passingCopyHopsLeft,
      if (msg.viaMeshTrax != null) 'viaMeshTrax': msg.viaMeshTrax,
    };
  }

  Message _messageFromJson(Map<String, dynamic> json) {
    final rawText = json['text'] as String;
    final isCli = json['isCli'] as bool? ?? false;
    final decodedText = isCli
        ? rawText
        : (Smaz.tryDecodePrefixed(rawText) ?? rawText);
    return Message(
      senderKey: Uint8List.fromList(base64Decode(json['senderKey'] as String)),
      text: decodedText,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      isOutgoing: json['isOutgoing'] as bool,
      isCli: isCli,
      status: MessageStatus.values[json['status'] as int],
      messageId: json['messageId'] as String?,

      retryCount: json['retryCount'] as int? ?? 0,
      estimatedTimeoutMs: json['estimatedTimeoutMs'] as int?,
      expectedAckHash: json['expectedAckHash'] as int? ?? 0,
      sentAt: json['sentAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['sentAt'] as int)
          : null,
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['deliveredAt'] as int)
          : null,
      tripTimeMs: json['tripTimeMs'] as int?,
      deliveredLate: json['deliveredLate'] as bool? ?? false,
      waitingForRepeater: json['waitingForRepeater'] as bool? ?? false,
      // Early rows stored the raw path_len byte; decoding a plain hop count
      // through the same helper is a no-op.
      pathLength: json['pathLength'] == null
          ? null
          : PathHelper.pathLenHops(json['pathLength'] as int),
      pathBytes: json['pathBytes'] != null
          ? Uint8List.fromList(base64Decode(json['pathBytes'] as String))
          : Uint8List(0),
      pathHashSize: json['pathHashSize'] as int?,
      pathFromPacket: json['pathFromPacket'] as bool? ?? false,
      routeSource: RouteSource.values
              .asNameMap()[json['routeSource'] as String?] ??
          RouteSource.firmware,
      reactions:
          (json['reactions'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, value as int),
          ) ??
          {},
      reactionSenders: ReactionHelper.decodeSenders(json['reactionSenders']),
      reactionStatuses:
          (json['reactionStatuses'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, MessageStatus.values[value as int]),
          ) ??
          {},
      fourByteRoomContactKey: json['fourByteRoomContactKey'] != null
          ? Uint8List.fromList(
              base64Decode(json['fourByteRoomContactKey'] as String),
            )
          : null,
      claimedAt: json['claimedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['claimedAt'] as int)
          : null,
      passingCopyHopsLeft: json['passingCopyHopsLeft'] as String?,
      viaMeshTrax: json['viaMeshTrax'] as bool?,
    );
  }
}
