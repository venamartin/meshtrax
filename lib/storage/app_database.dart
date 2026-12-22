import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

import 'app_data_dir.dart';
import 'arrival_clock.dart';
import 'prefs_manager.dart';

part 'app_database.g.dart';

/// True for every message row whose text could parse as a Location or SOS
/// pin (StructuredMessage.parse): a pin's position always comes from bare
/// coordinates (a digit, a dot, three more digits), a maps link (all of
/// them say "maps"), a geo: URI or a legacy m: marker. SMAZ-compressed text
/// (s:) is only readable once decoded, so it always passes. A row this
/// rejects can never be a pin; a row it passes still goes through the
/// parser. Over-matching only costs a decode.
const possiblePinRowSql =
    "json_valid(payload) AND ("
    "json_extract(payload, '\$.text') GLOB '*[0-9].[0-9][0-9][0-9]*' "
    "OR json_extract(payload, '\$.text') LIKE '%maps%' "
    "OR json_extract(payload, '\$.text') LIKE '%geo:%' "
    "OR json_extract(payload, '\$.text') LIKE '%m:%' "
    "OR json_extract(payload, '\$.text') LIKE '%s:%')";

/// One row per channel message. The keys are real columns so the database
/// enforces what the JSON-blob store never could: a message exists exactly
/// once per (node, channel identity), writes are transactional, and order
/// is a query — not a fragile in-memory list.
@TableIndex(
  name: 'idx_channel_packet_hash',
  columns: {#nodeScope, #channelIdKey, #packetHash},
)
@TableIndex(
  name: 'idx_channel_arrival',
  columns: {#nodeScope, #channelIdKey, #receivedAtUs},
)
@TableIndex(
  name: 'idx_channel_shown_order',
  columns: {#nodeScope, #channelIdKey, #timestampMs, #receivedAtUs},
)
class ChannelMessageRows extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Scope: the connected node's pubkey prefix (one phone, many radios).
  TextColumn get nodeScope => text()();

  /// Channel identity (Channel.idKey == pskHex) — never a slot index.
  TextColumn get channelIdKey => text()();

  TextColumn get messageId => text()();

  /// When the SENDER says it sent this. Display only, and not trustworthy:
  /// mesh clocks drift, reset on a flat battery, and the firmware refuses to
  /// wind one backwards. Ingest also rewrites this when it looks implausible.
  /// Chats show messages in this order (idx_channel_shown_order); unread,
  /// the read mark and deduplication never use it.
  IntColumn get timestampMs => integer()();

  /// When THIS app first saw the message, in microseconds. The radio hands
  /// its offline queue over strictly in receive order, so this is a fact we
  /// know even when the sender's clock is nonsense — which makes it the only
  /// sound basis for ordering a conversation (v6).
  ///
  /// Written once, at first insert, and preserved by every later upsert: a
  /// status change must not move a message in the chat.
  IntColumn get receivedAtUs => integer().withDefault(const Constant(0))();

  /// Firmware packet hash when known — repeat/echo dedup is a SQL lookup,
  /// not an in-memory scan (v3).
  TextColumn get packetHash => text().nullable()();

  /// Promoted so ordering/unread queries never parse JSON (v3).
  BoolColumn get isOutgoing => boolean().withDefault(const Constant(false))();

  /// Decided ONCE at ingest: true only for messages that should count
  /// toward unread (not outgoing, not authored by this node) (v3).
  BoolColumn get unreadEligible =>
      boolean().withDefault(const Constant(false))();

  /// Remaining message fields as JSON. Keys live in real columns; promoting
  /// more fields to columns later is an additive migration.
  TextColumn get payload => text()();

  // v12: what tells copies of one message apart from other messages, the
  // same on every companion (message_match.dart). Nothing reads them yet:
  // they are for showing several companions' channels as one.

  /// The time the message went on the air, in seconds.
  IntColumn get wireSecs => integer().nullable()();

  TextColumn get senderName => text().nullable()();

  /// A stable hash of the text as sent; null until written or backfilled,
  /// '' for a row that can't be read.
  TextColumn get textKey => text().nullable()();

  /// 0 text, 1 SOS, 2 photo.
  IntColumn get msgKind => integer().withDefault(const Constant(0))();

  /// A photo's sender and number, the same on every companion.
  TextColumn get photoKey => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {nodeScope, channelIdKey, messageId},
  ];
}

/// Every companion this phone has connected to (v12).
class CompanionRows extends Table {
  /// The first 10 hex characters of the public key, as node_scope.
  TextColumn get scope => text()();
  TextColumn get publicKeyHex => text()();
  TextColumn get nodeName => text().withDefault(const Constant(''))();

  /// 'ble', 'usb' or 'tcp'.
  TextColumn get transport => text()();

  /// What reconnects use: the Bluetooth id, the USB port, or host:port.
  TextColumn get deviceRef => text().nullable()();
  IntColumn get firstConnectedUs => integer()();
  IntColumn get lastConnectedUs => integer()();

  @override
  Set<Column> get primaryKey => {scope};
}

/// A user's clear of a conversation's history, on any companion (v12). Kept
/// so rows that arrive later from another companion can stay cleared.
class ConversationClearRows extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'channel' or 'contact'.
  TextColumn get kind => text()();

  /// The channel's idKey, or the contact's public key hex.
  TextColumn get convKey => text()();
  TextColumn get nodeScope => text()();

  /// 'clear', 'older_than' or 'channel_deleted'.
  TextColumn get action => text()();

  /// Rows that arrived before this (received_at_us) are cleared.
  IntColumn get beforeUs => integer()();
  IntColumn get atUs => integer()();
}

/// A message a user deleted, on any companion (v12). Pruned after
/// [AppDatabase.messageDeleteKeep]: a companion's backlog is long drained by
/// then, and a deleted message's traces shouldn't stay for good.
class MessageDeleteRows extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'channel' or 'contact'.
  TextColumn get kind => text()();
  TextColumn get convKey => text()();
  TextColumn get nodeScope => text()();
  TextColumn get messageId => text()();
  IntColumn get wireSecs => integer().nullable()();
  TextColumn get senderName => text().nullable()();
  TextColumn get textKey => text().nullable()();
  TextColumn get photoKey => text().nullable()();
  IntColumn get atUs => integer()();
}

/// Last-read watermark per channel identity; unread is a watched COUNT of
/// eligible rows newer than this — never a mutable counter (v3).
class ChannelReadMarks extends Table {
  TextColumn get nodeScope => text()();
  TextColumn get idKey => text()();
  IntColumn get lastReadMs => integer().withDefault(const Constant(0))();

  /// The watermark in the same units the rows are ordered by (v6). Unread is
  /// a comparison, so it has to move to arrival time along with the messages
  /// or every badge goes wrong the moment ordering changes.
  IntColumn get lastReadSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {nodeScope, idKey};
}

/// Same watermark model for DM conversations (wired in the DM cut) (v3).
class ContactReadMarks extends Table {
  TextColumn get nodeScope => text()();
  TextColumn get contactKey => text()();
  IntColumn get lastReadMs => integer().withDefault(const Constant(0))();

  /// Arrival-time watermark, mirroring ChannelReadMarks (v6).
  IntColumn get lastReadSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {nodeScope, contactKey};
}

/// Saved-contact cache, one row per contact (v5). The RADIO is the source
/// of truth for saved contacts; these rows are the offline mirror, so
/// whole-list replacement on sync is the correct write here.
class ContactRows extends Table {
  TextColumn get nodeScope => text()();
  TextColumn get publicKeyHex => text()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {nodeScope, publicKeyHex};
}

/// Discovered-but-not-saved contacts (v5) — app-only state with no radio
/// backstop. Deliberately unscoped (scope='global'), matching the legacy
/// store's semantics: discovery results are shared across radios.
class DiscoveredContactRows extends Table {
  TextColumn get nodeScope => text()();
  TextColumn get publicKeyHex => text()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {nodeScope, publicKeyHex};
}

/// Cached channel slot table (v5) — mirror of the radio's slots for offline
/// display and identity mapping before the first live sync.
class CachedChannelRows extends Table {
  TextColumn get nodeScope => text()();
  IntColumn get slotIndex => integer()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {nodeScope, slotIndex};
}

/// The full name and note the user gave a contact (v10), and a nickname
/// (v11). App-only and shared across radios: a person keeps the names
/// whichever radio is connected. Never sent anywhere.
class ContactNoteRows extends Table {
  TextColumn get publicKeyHex => text()();
  TextColumn get realName => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get nickname => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {publicKeyHex};
}

/// One row per contact (DM) message — same contract as channel rows: a
/// message exists exactly once per (node, contact), writes are transactional.
@TableIndex(
  name: 'idx_contact_arrival',
  columns: {#nodeScope, #contactKey, #receivedAtUs},
)
class ContactMessageRows extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Scope: the connected node's pubkey prefix (one phone, many radios).
  TextColumn get nodeScope => text()();

  /// The other party's full pubkey hex — contacts' stable identity.
  TextColumn get contactKey => text()();

  TextColumn get messageId => text()();

  /// The sender's claimed send time — display only. See the note on
  /// ChannelMessageRows.timestampMs.
  IntColumn get timestampMs => integer()();

  /// When THIS app first saw the message, in microseconds (v6). DMs drain
  /// from the same receive-ordered offline queue as channel messages, so they
  /// have the same problem and the same fix.
  IntColumn get receivedAtUs => integer().withDefault(const Constant(0))();

  /// Promoted so unread/ordering queries never parse JSON (v4).
  BoolColumn get isOutgoing => boolean().withDefault(const Constant(false))();

  /// Decided ONCE at ingest: counts toward unread only when not outgoing,
  /// not CLI traffic, and the contact tracks unread (v4).
  BoolColumn get unreadEligible =>
      boolean().withDefault(const Constant(false))();

  /// Remaining message fields as JSON; keys live in real columns.
  TextColumn get payload => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {nodeScope, contactKey, messageId},
  ];
}

/// One row per Trex, a line to follow (docs/technical/trex-plan.md). The
/// line and heights are blobs in traxtrex's stored formats (`TrexLine`,
/// `TrexHeights`).
class TrexRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get colour => integer()();

  /// Where it came from: gpx, trax, built, found or radio.
  TextColumn get source => text()();

  /// The file's name and its author, copyright and link lines, or the
  /// sender's name.
  TextColumn get sourceText => text().withDefault(const Constant(''))();

  /// The line's edges that run straight, off paths, as
  /// `TrexLine.encodeStraight` stores them; null when none do.
  BlobColumn get straight => blob().nullable()();
  BlobColumn get line => blob()();
  RealColumn get lengthM => real()();
  RealColumn get minLat => real()();
  RealColumn get minLon => real()();
  RealColumn get maxLat => real()();
  RealColumn get maxLon => real()();

  /// Null until worked out from the contours packs.
  BlobColumn get heights => blob().nullable()();
  RealColumn get heightStepM => real().withDefault(const Constant(30))();
  RealColumn get climbM => real().nullable()();
  RealColumn get descentM => real().nullable()();
  RealColumn get highestM => real().nullable()();
  RealColumn get lowestM => real().nullable()();
  RealColumn get heightsUnknownM => real().nullable()();
  BoolColumn get heightsAtLeast =>
      boolean().withDefault(const Constant(false))();

  /// The contours packs the heights came from, so a newer pack starts the
  /// sum again.
  TextColumn get heightsFrom => text().withDefault(const Constant(''))();

  /// The photo its card shows; null for the picture of its line.
  TextColumn get coverPhotoId => text().nullable()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A Trex's photos, placed against its line. The pictures are files in
/// trex_photos/, kept out of backups: a restored phone has these rows and
/// not the photos.
@TableIndex(name: 'idx_trex_photo_trex', columns: {#trexId, #alongM})
class TrexPhotoRows extends Table {
  TextColumn get id => text()();
  TextColumn get trexId => text()();

  /// Its file's name in trex_photos/.
  TextColumn get file => text()();
  TextColumn get caption => text().withDefault(const Constant(''))();
  RealColumn get lat => real()();
  RealColumn get lon => real()();

  /// Metres from the start of the line to its point nearest the photo,
  /// and how far off the line the photo is.
  RealColumn get alongM => real()();
  RealColumn get offM => real()();
  IntColumn get createdAtMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A Trex's waypoints, placed against its line.
@TableIndex(name: 'idx_trex_waypoint_trex', columns: {#trexId, #alongM})
class TrexWaypointRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get trexId => text()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// The GPX file's `sym`, which the app maps onto an icon.
  TextColumn get symbol => text().withDefault(const Constant(''))();
  RealColumn get lat => real()();
  RealColumn get lon => real()();

  /// Metres from the start of the line to its point nearest the waypoint,
  /// and how far off the line the waypoint is.
  RealColumn get alongM => real()();
  RealColumn get offM => real()();
}

@DriftDatabase(
  tables: [
    ChannelMessageRows,
    ContactMessageRows,
    ChannelReadMarks,
    ContactReadMarks,
    ContactRows,
    DiscoveredContactRows,
    CachedChannelRows,
    ContactNoteRows,
    CompanionRows,
    ConversationClearRows,
    MessageDeleteRows,
    TrexRows,
    TrexWaypointRows,
    TrexPhotoRows,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase._(super.e);

  static AppDatabase? _instance;

  static AppDatabase get instance => _instance ??= AppDatabase._(
    driftDatabase(
      name: 'meshtrax',
      native: const DriftNativeOptions(databaseDirectory: AppDataDir.get),
    ),
  );

  @visibleForTesting
  static void useInMemoryForTesting() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    _instance?.close();
    _instance = AppDatabase._(NativeDatabase.memory());
  }

  /// Opens a database file, e.g. a [snapshotTo] copy for a replay test.
  @visibleForTesting
  static void useFileForTesting(String path) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    _instance?.close();
    _instance = AppDatabase._(NativeDatabase(File(path)));
  }

  /// A consistent copy of the whole database at [path], which must not
  /// exist yet (SQLite's VACUUM INTO).
  Future<void> snapshotTo(String path) =>
      customStatement('VACUUM INTO ?', [path]);

  @override
  int get schemaVersion => 13;

  /// Set in preferences once ChannelMessageStore.backfillMatchColumns has
  /// filled every row. The v12 step clears it: a database from before v12
  /// (restored after the flag was set) has rows to fill again.
  static const matchBackfillDoneKey = 'match_columns_backfilled_v12';

  /// How long a [MessageDeleteRows] row is kept.
  static const messageDeleteKeep = Duration(days: 30);

  /// v7: cached routes predate the persisted hash width, and a guessed width
  /// is how 2-byte routes read as four 1-byte hops. Clear every cached route
  /// (the firmware's, and the advert's inbound path) and keep the rest of the
  /// row — discovered repeaters, overrides, last-message times. The radio
  /// re-sends its routes on the next full download (ContactStore renames its
  /// sync cursor for that); inbound paths return with the next advert.
  @visibleForTesting
  static Future<void> clearCachedRoutesV7(AppDatabase db) async {
    for (final table in ['contact_rows', 'discovered_contact_rows']) {
      await db.customStatement(
        "UPDATE $table SET payload = json_set(payload, "
        "'\$.pathLength', -1, '\$.path', '', '\$.pathHashSize', 1, "
        "'\$.inboundPath', '', '\$.inboundHopCount', NULL) "
        'WHERE json_valid(payload)',
      );
    }
  }

  /// CREATE INDEX that a second run skips. drift runs onUpgrade outside a
  /// transaction and stamps the new version only after beforeOpen, so a
  /// first launch that stops in between keeps the index at the old version;
  /// a plain CREATE INDEX then fails on every launch after, and the
  /// database never opens.
  Future<void> _createIndexIfMissing(Index index) => customStatement(
    index.createStatementsByDialect.values.first
        .replaceFirst('CREATE INDEX ', 'CREATE INDEX IF NOT EXISTS '),
  );

  /// ADD COLUMN that a second run skips, for the same reason; a table
  /// created in this same upgrade has the column already.
  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo table,
    GeneratedColumn column,
  ) async {
    final columns = await customSelect(
      'SELECT name FROM pragma_table_info(?)',
      variables: [Variable.withString(table.actualTableName)],
    ).get();
    if (columns.any((c) => c.read<String>('name') == column.name)) return;
    await m.addColumn(table, column);
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(contactMessageRows);
      }
      if (from < 3) {
        await m.addColumn(channelMessageRows, channelMessageRows.packetHash);
        await m.addColumn(channelMessageRows, channelMessageRows.isOutgoing);
        await m.addColumn(
          channelMessageRows,
          channelMessageRows.unreadEligible,
        );
        await m.createTable(channelReadMarks);
        await m.createTable(contactReadMarks);
        await m.createIndex(idxChannelPacketHash);
        // Pre-v3 rows never count as unread: read marks initialize to the
        // newest existing message per channel on first use.
      }
      if (from < 4) {
        await m.addColumn(contactMessageRows, contactMessageRows.isOutgoing);
        await m.addColumn(
          contactMessageRows,
          contactMessageRows.unreadEligible,
        );
      }
      if (from < 5) {
        await m.createTable(contactRows);
        await m.createTable(discoveredContactRows);
        await m.createTable(cachedChannelRows);
      }
      if (from < 6) {
        await m.addColumn(channelMessageRows, channelMessageRows.receivedAtUs);
        await m.addColumn(contactMessageRows, contactMessageRows.receivedAtUs);
        await m.addColumn(channelReadMarks, channelReadMarks.lastReadSeq);
        await m.addColumn(contactReadMarks, contactReadMarks.lastReadSeq);

        // Seed arrival time from the sender's timestamp. Conversations are
        // ordered by timestamp_ms today, so x1000 reproduces exactly the order
        // every existing chat already displays — nobody's history rearranges
        // on upgrade. Only messages arriving from here on get a true arrival
        // time, which is right: they are the only ones we actually witnessed.
        //
        // MAX(..., 1): a stamp of 0 means "unstamped" to the preservation
        // logic, so a legacy row with timestamp_ms = 0 would be handed a
        // fresh stamp by its next status update and teleport to the newest
        // position. Floor it at 1µs — still sorts oldest, never re-stamps.
        await customStatement(
          'UPDATE channel_message_rows '
          'SET received_at_us = MAX(timestamp_ms, 1) * 1000',
        );
        await customStatement(
          'UPDATE contact_message_rows '
          'SET received_at_us = MAX(timestamp_ms, 1) * 1000',
        );
        // Same scaling for the watermarks, so unread counts do not shift.
        await customStatement(
          'UPDATE channel_read_marks SET last_read_seq = last_read_ms * 1000',
        );
        await customStatement(
          'UPDATE contact_read_marks SET last_read_seq = last_read_ms * 1000',
        );
      }
      if (from < 7) {
        await clearCachedRoutesV7(this);
      }
      // v8: reactions and replies search only recent arrivals.
      if (from < 8) {
        await _createIndexIfMissing(idxChannelArrival);
        await _createIndexIfMissing(idxContactArrival);
      }
      // v9: a chat and the chats screen find the newest rows in shown order
      // by index instead of sorting every row.
      if (from < 9) {
        await _createIndexIfMissing(idxChannelShownOrder);
      }
      // v10: the real names and notes the user gives contacts. drift
      // creates a table IF NOT EXISTS, so a second run is safe.
      if (from < 10) {
        await m.createTable(contactNoteRows);
      }
      // v11: a nickname for each contact, beside the full name.
      if (from < 11) {
        await _addColumnIfMissing(
          m,
          contactNoteRows,
          contactNoteRows.nickname,
        );
      }
      // v12: the companions, users' clears and deletes, and the matching
      // columns. ChannelMessageStore.backfillMatchColumns fills old rows
      // after open.
      if (from < 12) {
        await m.createTable(companionRows);
        await m.createTable(conversationClearRows);
        await m.createTable(messageDeleteRows);
        for (final column in [
          channelMessageRows.wireSecs,
          channelMessageRows.senderName,
          channelMessageRows.textKey,
          channelMessageRows.msgKind,
          channelMessageRows.photoKey,
        ]) {
          await _addColumnIfMissing(m, channelMessageRows, column);
        }
        try {
          await PrefsManager.instance.remove(matchBackfillDoneKey);
        } on StateError {
          // Preferences not loaded (a test): no flag to clear.
        }
      }
      // v13: Trex, the lines people follow, their waypoints and photos.
      if (from < 13) {
        await m.createTable(trexRows);
        await m.createTable(trexWaypointRows);
        await m.createTable(trexPhotoRows);
        await _createIndexIfMissing(idxTrexWaypointTrex);
        await _createIndexIfMissing(idxTrexPhotoTrex);
      }
    },
    beforeOpen: (details) async {
      // Seed the arrival clock past everything already stored, every open.
      // Without this, a phone clock that stepped backwards between sessions
      // would stamp new messages below existing rows — mid-conversation, and
      // invisibly read if they land under the watermark.
      final row = await customSelect(
        'SELECT MAX('
        '  COALESCE((SELECT MAX(received_at_us) FROM channel_message_rows), 0),'
        '  COALESCE((SELECT MAX(received_at_us) FROM contact_message_rows), 0)'
        ') AS m',
      ).getSingleOrNull();
      ArrivalClock.seed(row?.read<int?>('m') ?? 0);
      await customStatement(
        'DELETE FROM message_delete_rows WHERE at_us < ?',
        [
          DateTime.now().subtract(messageDeleteKeep).microsecondsSinceEpoch,
        ],
      );
    },
  );
}
