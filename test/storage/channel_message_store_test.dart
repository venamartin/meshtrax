import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/channel_message_store.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Channel messages are stored one row per message, keyed by channel IDENTITY
// (the PSK) with a UNIQUE(nodeScope, idKey, messageId) constraint. Slot
// indexes never key storage; legacy JSON blobs import once and are removed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const idKeyA = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
  const idKeyB = 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';

  ChannelMessage msg(
    String text, {
    String? id,
    int? ts,
    String? hash,
    Uint8List? sender,
    bool outgoing = false,
    String name = 'Tester',
  }) {
    return ChannelMessage(
      senderKey: sender,
      senderName: name,
      text: text,
      timestamp: DateTime.fromMillisecondsSinceEpoch(ts ?? 1753000000000),
      isOutgoing: outgoing,
      status: ChannelMessageStatus.sent,
      channelIndex: 2,
      messageId: id,
      packetHash: hash,
    );
  }

  String legacyBlob(List<ChannelMessage> messages) {
    return jsonEncode([
      for (final m in messages)
        {
          'senderName': m.senderName,
          'text': m.text,
          'timestamp': m.timestamp.millisecondsSinceEpoch,
          'isOutgoing': m.isOutgoing,
          'status': m.status.index,
          'messageId': m.messageId,
        },
    ]);
  }

  late ChannelMessageStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    store = ChannelMessageStore();
    store.setPublicKeyHex = 'deadbeef00cafe';
  });

  test('messages saved under one identity are invisible to another', () async {
    await store.saveChannelMessages(idKeyA, [msg('hello A')]);

    final a = await store.loadChannelMessages(idKeyA);
    final b = await store.loadChannelMessages(idKeyB);

    expect(a.map((m) => m.text), ['hello A']);
    expect(b, isEmpty);
  });

  test('upserting the same messageId twice yields one row', () async {
    final original = msg('first', id: 'fixed-id');
    await store.upsertMessage(idKeyA, original);
    await store.upsertMessage(idKeyA, msg('edited', id: 'fixed-id'));

    final loaded = await store.loadChannelMessages(idKeyA);
    expect(loaded, hasLength(1));
    expect(loaded.single.text, 'edited');
  });

  test("a sender's rows in the channel, newest first", () async {
    for (var i = 0; i < 6; i++) {
      await store.insertIfNew(
        idKeyA,
        msg('post $i', id: 'p$i', ts: 1753000000000 + i * 1000,
            name: i.isEven ? 'Ann' : 'Bob'),
      );
    }
    await store.insertIfNew(idKeyB, msg('elsewhere', id: 'b0', name: 'Ann'));

    final ann = await store.loadChannelMessagesFrom(idKeyA, 'Ann');
    expect(ann.map((m) => m.text), ['post 4', 'post 2', 'post 0']);
  });

  // Audit, 2026-12-23: only the newest 500 were looked at, so a reaction to
  // an older post of a busy sender (a bot every 10 minutes) never landed.
  test("a busy sender's oldest post is among their rows", () async {
    await store.upsertMessages(idKeyA, [
      for (var i = 0; i < 600; i++)
        msg('bot $i', id: 'bot$i', ts: 1753000000000 + i * 600000, name: 'Bot'),
    ]);

    final bot = await store.loadChannelMessagesFrom(idKeyA, 'Bot');
    expect(bot, hasLength(600));
    expect(bot.last.text, 'bot 0');
  });

  // Review, 2026-12-22: a rewrite (a repeat heard, a reaction) worked the
  // unread mark out again, so a blocked sender's post became unread.
  test('a rewrite keeps a row out of unread', () async {
    final post = msg('from a blocked sender', id: 'blocked-1', name: 'X');
    await store.insertIfNew(idKeyA, post, unreadEligible: false);
    await store.upsertMessage(idKeyA, msg('heard again', id: 'blocked-1'));
    await store.upsertMessages(idKeyA, [msg('and again', id: 'blocked-1')]);
    await store.updateMessage(idKeyA, 'blocked-1', (m) => m);

    expect((await store.loadChannelMessages(idKeyA)).single.text, 'and again');
    expect(await store.watchUnreadCounts().first, isEmpty);

    await store.upsertMessages(idKeyA, [msg('a new one', id: 'new-1')]);
    expect(await store.watchUnreadCounts().first, {idKeyA: 1});
  });

  // Ordering follows the time a message SHOWS (the sender's clock as the
  // ingest clamp passed it), arrival breaking ties. The phone can write a
  // message down long after the radio heard it — a late queue drain, a slot
  // buffer flushed a day on — and a conversation has to read in the order of
  // its own dates. Here the message claiming to be OLDER arrives second, and
  // still displays first; unread and the read mark keep going by arrival.
  test('messages load in the order of their shown time, not arrival', () async {
    await store.upsertMessage(idKeyA, msg('arrived first', id: 'x2', ts: 2000));
    await store.upsertMessage(idKeyA, msg('arrived second', id: 'x1', ts: 1000));

    final loaded = await store.loadChannelMessages(idKeyA);
    expect(loaded.map((m) => m.text), ['arrived second', 'arrived first']);
  });

  test('the same shown time keeps arrival order', () async {
    await store.upsertMessage(idKeyA, msg('arrived first', id: 'y1', ts: 1000));
    await store.upsertMessage(idKeyA, msg('arrived second', id: 'y2', ts: 1000));

    final loaded = await store.loadChannelMessages(idKeyA);
    expect(loaded.map((m) => m.text), ['arrived first', 'arrived second']);
  });

  test('the latest per channel is the newest shown, with its time to sort by',
      () async {
    await store.upsertMessage(idKeyA, msg('today', id: 'l1', ts: 2000));
    await store.upsertMessage(
        idKeyA, msg('yesterday, written late', id: 'l2', ts: 1000));
    await store.upsertMessage(idKeyB, msg('b', id: 'l3', ts: 1500));

    final latest = await store.watchLatestPerChannel().first;
    expect(latest[idKeyA]!.message.text, 'today');
    expect(latest[idKeyA]!.sortUs, 2000 * 1000);
    expect(latest[idKeyB]!.sortUs, 1500 * 1000);
  });

  // A post written just before my send arrives after it, so it stands above
  // mine: the newest shown is my own message while the badge counts theirs
  // (Martin, 2026-11-07). The newest unread rides along for the Chats row.
  test('the latest per channel carries the newest unread beside my send',
      () async {
    await store.insertIfNew(idKeyA, msg('read', id: 'u1', ts: 1000));
    await store.markRead(idKeyA);
    await store.insertIfNew(
        idKeyA, msg('mine', id: 'u2', ts: 3000, outgoing: true));
    await store.insertIfNew(
        idKeyA, msg('theirs, written first', id: 'u3', ts: 2000));

    var latest = (await store.watchLatestPerChannel().first)[idKeyA]!;
    expect(latest.message.text, 'mine');
    expect(latest.sortUs, 3000 * 1000, reason: 'the row still sorts by it');
    expect(latest.unread?.text, 'theirs, written first');

    await store.markRead(idKeyA);
    latest = (await store.watchLatestPerChannel().first)[idKeyA]!;
    expect(latest.unread, isNull);
  });

  test('the oldest unread is among the newest arrivals, placed by shown time',
      () async {
    await store.insertIfNew(idKeyA, msg('read', id: 'r1', ts: 3000));
    await store.insertIfNew(idKeyA, msg('new, today', id: 'r2', ts: 4000));
    await store.insertIfNew(
        idKeyA, msg('new, earlier today', id: 'r3', ts: 3500));
    await store.insertIfNew(
        idKeyA, msg('mine', id: 'r4', ts: 1000, outgoing: true));

    expect((await store.oldestUnread(idKeyA, 1))?.text, 'new, earlier today');
    expect((await store.oldestUnread(idKeyA, 2))?.text, 'new, earlier today');
    expect((await store.oldestUnread(idKeyA, 3))?.text, 'read');
    expect(await store.oldestUnread(idKeyA, 0), isNull);
  });

  // The Chats row marks a chat read before it opens it (owner, 2026-11-07:
  // Public opened at the bottom with no NEW MESSAGES line), so the count the
  // chat opened with finds the line, not the read mark.
  test('the oldest unread is still found once the chat is marked read',
      () async {
    await store.insertIfNew(idKeyA, msg('read', id: 'm1', ts: 1000));
    await store.markRead(idKeyA);
    await store.insertIfNew(idKeyA, msg('new 1', id: 'm2', ts: 2000));
    await store.insertIfNew(idKeyA, msg('new 2', id: 'm3', ts: 3000));
    expect(await store.watchUnreadCount(idKeyA).first, 2);

    await store.markRead(idKeyA);
    expect(await store.watchUnreadCount(idKeyA).first, 0);
    expect((await store.oldestUnread(idKeyA, 2))?.text, 'new 1');
  });

  test('fromNewest counts the rows standing below a message in the chat',
      () async {
    await store.insertIfNew(idKeyA, msg('oldest', id: 'f1', ts: 1000));
    await store.insertIfNew(idKeyA, msg('newest', id: 'f2', ts: 4000));
    // Arrived last, but its sender's time puts it between the two.
    await store.insertIfNew(idKeyA, msg('late', id: 'f3', ts: 2000));
    await store.insertIfNew(idKeyB, msg('other channel', id: 'f4', ts: 9000));

    expect(await store.fromNewest(idKeyA, 'f2'), 0);
    expect(await store.fromNewest(idKeyA, 'f3'), 1);
    expect(await store.fromNewest(idKeyA, 'f1'), 2);
    expect(await store.fromNewest(idKeyA, 'missing'), isNull);
  });

  group('searchChannelMessages — SQL-side full-history search', () {
    setUp(() async {
      await store.upsertMessage(
          idKeyA, msg('Morning everyone', id: 's1', name: 'PIBER 📼'));
      await store.upsertMessage(
          idKeyA, msg('mentioning piber here', id: 's2', name: 'Vacasity'));
      await store.upsertMessage(
          idKeyA, msg('unrelated chatter', id: 's3', name: 'Vacasity'));
    });

    test('matches sender names AND text, case-insensitively', () async {
      final hits = await store.searchChannelMessages(idKeyA, 'piber');
      expect(hits.map((h) => h.message.messageId), ['s2', 's1'],
          reason: 'newest first: the mention, then the sender-name match');
    });

    test('fromNewest counts distance over ALL rows, not just matches',
        () async {
      final hits = await store.searchChannelMessages(idKeyA, 'morning');
      expect(hits.single.message.messageId, 's1');
      expect(hits.single.fromNewest, 2,
          reason: 's1 is the oldest of three rows');
    });

    test('queries the SQL prefilter cannot fold fall back to a full scan',
        () async {
      await store.upsertMessage(
          idKeyA, msg('Привет мир', id: 's4', name: 'Юра'));
      // Cased non-ASCII: SQLite lower() cannot fold, Dart can.
      final hits = await store.searchChannelMessages(idKeyA, 'привет');
      expect(hits.single.message.messageId, 's4');
      // JSON-escaped characters route to the fallback too.
      final quoted = await store.searchChannelMessages(idKeyA, '"');
      expect(quoted, isEmpty);
    });

    test('never matches JSON structure, only real fields', () async {
      // "senderName" appears in every payload as a JSON key.
      final hits = await store.searchChannelMessages(idKeyA, 'senderName');
      expect(hits, isEmpty);
    });

    test('a space at the query edge means word boundary', () async {
      await store.upsertMessage(idKeyA, msg('Yo Gus!', id: 'b1'));
      await store.upsertMessage(idKeyA, msg('hey yo', id: 'b2'));
      await store.upsertMessage(idKeyA, msg('yo, dude', id: 'b3'));
      await store.upsertMessage(idKeyA, msg('you there?', id: 'b4'));
      await store.upsertMessage(idKeyA, msg('mayo sandwich', id: 'b5'));

      // Trailing space: "yo" must END a word.
      final trailing = await store.searchChannelMessages(idKeyA, 'yo ');
      expect(trailing.map((h) => h.message.messageId).toSet(),
          {'b1', 'b2', 'b3', 'b5'},
          reason: '"mayo" ends a word too; "you" must not match');

      // Leading space too: "yo" must START the word — drops "mayo".
      final both = await store.searchChannelMessages(idKeyA, ' yo ');
      expect(both.map((h) => h.message.messageId).toSet(), {'b1', 'b2', 'b3'});

      // No edge spaces: plain substring — even "everYOne" (the seeded s1)
      // matches, which is exactly the noise the boundary form eliminates.
      final plain = await store.searchChannelMessages(idKeyA, 'yo');
      expect(plain.map((h) => h.message.messageId).toSet(),
          {'b1', 'b2', 'b3', 'b4', 'b5', 's1'});
    });

    test('interior spaces stay literal', () async {
      await store.upsertMessage(idKeyA, msg('go inside to pay', id: 'i1'));
      await store.upsertMessage(idKeyA, msg('go outside', id: 'i2'));
      final hits = await store.searchChannelMessages(idKeyA, 'go inside');
      expect(hits.single.message.messageId, 'i1');
    });
  });

  test('loadPossibleReactionRows prefilters the reaction shape in SQL',
      () async {
    await store.upsertMessage(idKeyA, msg('plain chatter', id: 'p1'));
    await store.upsertMessage(
        idKeyA, msg('👍@[Bob]\nhvejtq3z', id: 'r1')); // old order
    await store.upsertMessage(
        idKeyA, msg('@[Bob]👍\nhvejtq3z', id: 'r2')); // mention-first
    await store.upsertMessage(
        idKeyA, msg('@[Bob]\n>quote..\na longer reply body', id: 'q1'));

    final rows = await store.loadPossibleReactionRows(idKeyA);
    final ids = rows.map((m) => m.messageId).toSet();
    expect(ids, containsAll(['r1', 'r2']),
        reason: 'both reaction orders must survive the SQL prefilter');
    expect(ids, isNot(contains('p1')),
        reason: 'plain messages must never be decoded');
    expect(ids, isNot(contains('q1')),
        reason: 'a reply whose last line is not 8 chars is filtered in SQL');
  });

  test('loadChannelMessagesByWireWindow slices by the messageId wire prefix',
      () async {
    await store.upsertMessage(
        idKeyA, msg('old', id: '1000000000000_a_b', ts: 1000000000000));
    await store.upsertMessage(
        idKeyA, msg('near', id: '1000100000000_a_b', ts: 1000100000000));
    await store.upsertMessage(
        idKeyA, msg('far', id: '2000000000000_a_b', ts: 2000000000000));

    final rows = await store.loadChannelMessagesByWireWindow(
      idKeyA,
      fromMs: 999900000000,
      toMs: 1000200000000,
    );
    expect(rows.map((m) => m.text).toSet(), {'old', 'near'});
  });

  test('legacy index blob imports into identity rows once', () async {
    final prefs = PrefsManager.instance;
    await prefs.setString('${store.keyFor}2', legacyBlob([msg('seed')]));

    await store.migrateLegacyIndexKey(2, idKeyA);

    final migrated = await store.loadChannelMessages(idKeyA);
    expect(migrated.map((m) => m.text), ['seed']);
    expect(prefs.getString('${store.keyFor}2'), isNull);
  });

  test('legacy import never overwrites existing rows', () async {
    final keeper = msg('identity wins', id: 'same-id');
    await store.upsertMessage(idKeyA, keeper);
    final prefs = PrefsManager.instance;
    await prefs.setString(
      '${store.keyFor}2',
      legacyBlob([msg('imposter', id: 'same-id')]),
    );

    await store.migrateLegacyIndexKey(2, idKeyA);

    final kept = await store.loadChannelMessages(idKeyA);
    expect(kept.single.text, 'identity wins');
  });

  test('identity JSON blob from previous store imports on load', () async {
    final prefs = PrefsManager.instance;
    await prefs.setString(
      '${store.keyFor}id_$idKeyA',
      legacyBlob([msg('from blob')]),
    );

    final loaded = await store.loadChannelMessages(idKeyA);
    expect(loaded.map((m) => m.text), ['from blob']);
    expect(prefs.getString('${store.keyFor}id_$idKeyA'), isNull);
  });

  test('clearing one identity leaves others untouched', () async {
    await store.saveChannelMessages(idKeyA, [msg('keep me')]);
    await store.saveChannelMessages(idKeyB, [msg('delete me')]);

    await store.clearChannelMessages(idKeyB);

    expect(await store.loadChannelMessages(idKeyA), isNotEmpty);
    expect(await store.loadChannelMessages(idKeyB), isEmpty);
  });

  test('clearing older than a cutoff goes by arrival, one channel only',
      () async {
    await store.saveChannelMessages(idKeyA, [
      msg('old', id: 'old'),
      msg('new', id: 'new'),
    ]);
    await store.saveChannelMessages(idKeyB, [msg('other', id: 'b-old')]);
    final cutoff = DateTime.now().subtract(const Duration(days: 1));
    final longAgo = cutoff.subtract(const Duration(hours: 1));
    await AppDatabase.instance.customStatement(
      'UPDATE channel_message_rows SET received_at_us = '
      "${longAgo.microsecondsSinceEpoch} WHERE message_id IN ('old', 'b-old')",
    );
    await AppDatabase.instance.customStatement(
      'UPDATE channel_message_rows SET received_at_us = '
      "${DateTime.now().microsecondsSinceEpoch} WHERE message_id = 'new'",
    );

    await store.clearChannelMessagesOlderThan(idKeyA, cutoff);

    final kept = await store.loadChannelMessages(idKeyA);
    expect(kept.map((m) => m.messageId), ['new']);
    expect(await store.loadChannelMessages(idKeyB), hasLength(1));
  });

  test('node scopes are isolated', () async {
    await store.saveChannelMessages(idKeyA, [msg('node one')]);

    final other = ChannelMessageStore();
    other.setPublicKeyHex = 'feedface99beef';
    expect(await other.loadChannelMessages(idKeyA), isEmpty);
    expect(await store.loadChannelMessages(idKeyA), isNotEmpty);
  });

  test('upsertMessages can NEVER shrink history (stale window persist)',
      () async {
    for (var i = 0; i < 5; i++) {
      await store.upsertMessage(idKeyA, msg('old $i', id: 'o$i', ts: 1000 + i));
    }
    // A stale/windowed in-memory list persisting must only refresh its own
    // rows — the truncation class behind Public reverting to old snapshots.
    await store.upsertMessages(idKeyA, [msg('new', id: 'n1', ts: 9000)]);

    final loaded = await store.loadChannelMessages(idKeyA);
    expect(loaded, hasLength(6));
  });

  test('deleteMessage removes exactly one row', () async {
    await store.upsertMessage(idKeyA, msg('keep', id: 'k1'));
    await store.upsertMessage(idKeyA, msg('gone', id: 'g1'));

    await store.deleteMessage(idKeyA, 'g1');

    final loaded = await store.loadChannelMessages(idKeyA);
    expect(loaded.map((m) => m.text), ['keep']);
  });

  // --- Phase 3d: watched queries and DB-authoritative ingest -------------

  test('watchChannelMessages: newest N, oldest-first, live-updating',
      () async {
    expect(await store.watchChannelMessages(idKeyA).first, isEmpty);
    await store.upsertMessage(idKeyA, msg('one', id: 'w1', ts: 1000));
    await store.upsertMessage(idKeyA, msg('two', id: 'w2', ts: 2000));
    await store.upsertMessage(idKeyA, msg('three', id: 'w3', ts: 3000));

    final view = await store.watchChannelMessages(idKeyA, limit: 2).first;
    expect(view.map((m) => m.text), ['two', 'three']);
  });

  test('insertIfNew is the dedup authority', () async {
    expect(await store.insertIfNew(idKeyA, msg('x', id: 'dup')), isTrue);
    expect(
        await store.insertIfNew(idKeyA, msg('x again', id: 'dup')), isFalse);
    expect((await store.loadChannelMessages(idKeyA)).single.text, 'x');
  });

  test('findByPacketHash resolves repeats via SQL', () async {
    await store.upsertMessage(idKeyA, msg('orig', id: 'p1', hash: 'cafe01'));
    expect((await store.findByPacketHash(idKeyA, 'cafe01'))?.text, 'orig');
    expect(await store.findByPacketHash(idKeyA, 'beef99'), isNull);
  });

  test('unread is a watched COUNT against the read mark', () async {
    await store.insertIfNew(idKeyA, msg('new stuff', id: 'u1', ts: 5000));
    expect(await store.watchUnreadCount(idKeyA).first, 1);

    await store.markRead(idKeyA);
    expect(await store.watchUnreadCount(idKeyA).first, 0);
  });

  test('own and outgoing messages never count as unread', () async {
    final selfSender =
        Uint8List.fromList([0xde, 0xad, 0xbe, 0xef, 0x00, 1, 2, 3]);
    await store.insertIfNew(
        idKeyA, msg('mine echoed', id: 'u2', sender: selfSender));
    await store.insertIfNew(idKeyA, msg('sent by me', id: 'u3', outgoing: true));
    expect(await store.watchUnreadCount(idKeyA).first, 0);
  });

  test('initializeReadMarkIfAbsent shields pre-existing history', () async {
    await store.upsertMessage(idKeyA, msg('old history', id: 'h1', ts: 7000));
    await store.initializeReadMarkIfAbsent(idKeyA);
    expect(await store.watchUnreadCount(idKeyA).first, 0);

    await store.insertIfNew(idKeyA, msg('fresh', id: 'h2', ts: 9000));
    expect(await store.watchUnreadCount(idKeyA).first, 1);
  });

  // --- v6: arrival time ---------------------------------------------------
  //
  // Conversations will be ordered by when this app first SAW a message, not by
  // the sender's claimed clock. The stamp is therefore written once and must
  // survive every later rewrite — upsertMessage uses InsertMode.insertOrReplace,
  // which SQLite implements as delete-then-insert, so anything derived from the
  // row id would move a message to the bottom of the chat on every status
  // change.

  Future<int?> arrivalOf(String idKey, String messageId) async {
    final db = AppDatabase.instance;
    final rows = await (db.select(db.channelMessageRows)).get();
    for (final row in rows) {
      if (row.channelIdKey == idKey && row.messageId == messageId) {
        return row.receivedAtUs;
      }
    }
    return null;
  }

  test('a first insert stamps arrival time', () async {
    await store.insertIfNew(idKeyA, msg('hello', id: 'a1'));
    expect(await arrivalOf(idKeyA, 'a1'), greaterThan(0));
  });

  test('arrival time survives a status update', () async {
    await store.insertIfNew(idKeyA, msg('pending', id: 'a2'));
    final first = await arrivalOf(idKeyA, 'a2');

    await store.updateMessage(
      idKeyA,
      'a2',
      (m) => m.copyWith(status: ChannelMessageStatus.delivered),
    );

    expect(await arrivalOf(idKeyA, 'a2'), first,
        reason: 'a delivery receipt must not move the message in the chat');
  });

  test('arrival time survives a batch upsert', () async {
    await store.insertIfNew(idKeyA, msg('one', id: 'b1'));
    await store.insertIfNew(idKeyA, msg('two', id: 'b2'));
    final before = [
      await arrivalOf(idKeyA, 'b1'),
      await arrivalOf(idKeyA, 'b2'),
    ];

    // The shape the reaction and repeat-merge paths use.
    await store.upsertMessages(idKeyA, [
      msg('one', id: 'b1'),
      msg('two', id: 'b2'),
    ]);

    expect(
      [await arrivalOf(idKeyA, 'b1'), await arrivalOf(idKeyA, 'b2')],
      before,
    );
  });

  test('sentWireSecs round-trips and appends via updateMessage', () async {
    await store.insertIfNew(idKeyA, msg('wire', id: 'w9', outgoing: true));

    await store.updateMessage(
      idKeyA,
      'w9',
      (m) => m.copyWith(sentWireSecs: [...m.sentWireSecs, 1785711172]),
    );
    await store.updateMessage(
      idKeyA,
      'w9',
      (m) => m.copyWith(sentWireSecs: [...m.sentWireSecs, 1785711202]),
    );

    final loaded = await store.loadChannelMessages(idKeyA);
    expect(loaded.single.sentWireSecs, [1785711172, 1785711202]);
  });

  test('concurrent updates to one row both land', () async {
    await store.insertIfNew(
      idKeyA,
      msg('race', id: 'r1', outgoing: true)
          .copyWith(status: ChannelMessageStatus.pending),
    );

    // The radio's OK marks the row sent while the send path is still
    // recording its wire stamp; neither may overwrite the other.
    await Future.wait([
      store.updateAnyByMessageId(
        'r1',
        (m) => m.copyWith(status: ChannelMessageStatus.sent),
      ),
      store.updateMessage(
        idKeyA,
        'r1',
        (m) => m.copyWith(sentWireSecs: [...m.sentWireSecs, 1785711172]),
      ),
    ]);

    final loaded = (await store.loadChannelMessages(idKeyA)).single;
    expect(loaded.status, ChannelMessageStatus.sent);
    expect(loaded.sentWireSecs, [1785711172]);
  });

  // A send whose app was killed (or whose timers died with it) is saved as
  // pending and nothing would ever settle it — the timer icon forever.
  group('failPendingSendsBefore', () {
    const cutoffMs = 1753000500000;
    final cutoff = DateTime.fromMillisecondsSinceEpoch(cutoffMs);

    ChannelMessage pending(String id, {int ts = 1753000000000}) =>
        msg('hi', id: id, ts: ts, outgoing: true)
            .copyWith(status: ChannelMessageStatus.pending);

    Future<ChannelMessageStatus?> statusOf(String idKey, String id) async =>
        (await store.findByMessageId(idKey, id))?.status;

    test('fails own pending sends from before the cutoff, in every channel',
        () async {
      await store.upsertMessage(idKeyA, pending('old-a'));
      await store.upsertMessage(idKeyB, pending('old-b'));

      expect(await store.failPendingSendsBefore(cutoff), 2);
      expect(await statusOf(idKeyA, 'old-a'), ChannelMessageStatus.failed);
      expect(await statusOf(idKeyB, 'old-b'), ChannelMessageStatus.failed);
    });

    test('leaves sends from this run, settled sends and incoming rows alone',
        () async {
      await store.upsertMessage(idKeyA, pending('live', ts: cutoffMs + 1));
      await store.upsertMessage(
          idKeyA, msg('done', id: 'sent', outgoing: true));
      // Incoming rows default to pending too; they are not ours to fail.
      await store.upsertMessage(
        idKeyA,
        msg('theirs', id: 'in').copyWith(status: ChannelMessageStatus.pending),
      );

      expect(await store.failPendingSendsBefore(cutoff), 0);
      expect(await statusOf(idKeyA, 'live'), ChannelMessageStatus.pending);
      expect(await statusOf(idKeyA, 'sent'), ChannelMessageStatus.sent);
      expect(await statusOf(idKeyA, 'in'), ChannelMessageStatus.pending);
    });

    test('only touches the scoped node', () async {
      store.setPublicKeyHex = '0123456789ab';
      await store.upsertMessage(idKeyA, pending('other-node'));
      store.setPublicKeyHex = 'deadbeef00cafe';

      expect(await store.failPendingSendsBefore(cutoff), 0);
      store.setPublicKeyHex = '0123456789ab';
      expect(await statusOf(idKeyA, 'other-node'),
          ChannelMessageStatus.pending);
    });
  });

  // A photo or a Trex that carried no name, from a node not known yet, was
  // filed under a stand-in, "Node xxxx", and is renamed once a name is.
  group('renameUnknownSenders', () {
    String? toAnn(int prefix, String filedAs) =>
        prefix == 0xa1b2 && filedAs == 'Node a1b2' ? 'Ann' : null;

    Future<String?> nameOf(String idKey, String id) async =>
        (await store.findByMessageId(idKey, id))?.senderName;

    test("renames that sender's photos in every channel, and only those",
        () async {
      await store.upsertMessage(
          idKeyA,
          msg('📷 Photo #3a',
              id: 'p1', hash: 'photo:a1b2:58:1:x', name: 'Node a1b2'));
      await store.upsertMessage(
          idKeyB,
          msg('📷 Photo #3b',
              id: 'p2', hash: 'photo-incomplete:a1b2:59:2', name: 'Node a1b2'));
      await store.upsertMessage(
          idKeyA,
          msg('📷 Photo #3c',
              id: 'other', hash: 'photo:c3d4:60:3:x', name: 'Node c3d4'));
      await store.upsertMessage(
          idKeyA, msg('Node a1b2', id: 'text', name: 'Node a1b2'));

      expect(await store.renameUnknownSenders(['Node %'], toAnn), 2);
      expect(await nameOf(idKeyA, 'p1'), 'Ann');
      expect(await nameOf(idKeyB, 'p2'), 'Ann');
      expect(await nameOf(idKeyA, 'other'), 'Node c3d4');
      expect(await nameOf(idKeyA, 'text'), 'Node a1b2');
      expect(await store.renameUnknownSenders(['Node %'], toAnn), 0);
    });

    // A Trex's packet hash has its sender's prefix in decimal
    // (trex_mesh.dart); one of mine says "own" there.
    test("renames that sender's Trex too", () async {
      await store.upsertMessage(
          idKeyA,
          msg('🗺 TREX: Canyon loop 4d',
              id: 't1', hash: 'trex:${0xa1b2}:77:1', name: 'Node a1b2'));
      await store.upsertMessage(
          idKeyA,
          msg('🗺 TREX: Ridge 4e',
              id: 't2', hash: 'trex:${0xc3d4}:78:2', name: 'Node c3d4'));
      await store.upsertMessage(
          idKeyA,
          msg('🗺 TREX: Mine 05',
              id: 'mine', hash: 'trex:own:5:3', name: 'Node a1b2'));

      final asked = <(int, String)>[];
      expect(
          await store.renameUnknownSenders(['Node %'], (prefix, filedAs) {
            asked.add((prefix, filedAs));
            return toAnn(prefix, filedAs);
          }),
          1);
      expect(await nameOf(idKeyA, 't1'), 'Ann');
      expect(await nameOf(idKeyA, 't2'), 'Node c3d4');
      expect(await nameOf(idKeyA, 'mine'), 'Node a1b2');
      expect(asked,
          unorderedEquals([(0xa1b2, 'Node a1b2'), (0xc3d4, 'Node c3d4')]));
    });

    // A voice note's packet hash has its sender's prefix in decimal after its
    // kind, and after "incomplete" on one filed incomplete (dtp_chat.dart).
    test("renames that sender's voice notes, whole or incomplete", () async {
      await store.upsertMessage(
          idKeyA,
          msg('🎤 Voice note 4d',
              id: 'v1', hash: 'voice:${0xa1b2}:77:1', name: 'Node a1b2'));
      await store.upsertMessage(
          idKeyA,
          msg('🎤 Voice note 4e',
              id: 'v2',
              hash: 'voice:incomplete:${0xa1b2}:78:2',
              name: 'Node a1b2'));
      await store.upsertMessage(
          idKeyA,
          msg('🎤 Voice note 05',
              id: 'mine', hash: 'voice:own:5:3', name: 'Node a1b2'));
      await store.upsertMessage(
          idKeyA,
          msg('🎤 Voice note 06',
              id: 'old', hash: 'voice:${0xa1b2}:79:4', name: 'A1B2'));

      final asked = <(int, String)>[];
      expect(
          await store.renameUnknownSenders(['Node %'], (prefix, filedAs) {
            asked.add((prefix, filedAs));
            return toAnn(prefix, filedAs);
          }),
          2);
      expect(await nameOf(idKeyA, 'v1'), 'Ann');
      expect(await nameOf(idKeyA, 'v2'), 'Ann');
      expect(await nameOf(idKeyA, 'mine'), 'Node a1b2');
      expect(await nameOf(idKeyA, 'old'), 'A1B2',
          reason: 'no release filed a voice note under its bare prefix');
      expect(asked, hasLength(2));
    });

    // 1.14 filed a Trex from a node it had no name for under the sender's
    // prefix, "A1B2"; it never filed a photo so.
    test('asks of a Trex filed under 4 characters, not of a photo', () async {
      await store.upsertMessage(
          idKeyA,
          msg('🗺 TREX: Canyon loop 4d',
              id: 't1', hash: 'trex:${0xa1b2}:77:1', name: 'A1B2'));
      await store.upsertMessage(
          idKeyA,
          msg('🗺 TREX: Ridge 4e',
              id: 't2', hash: 'trex:${0xa1b2}:78:2', name: 'Annie'));
      await store.upsertMessage(
          idKeyA,
          msg('📷 Photo #3a',
              id: 'p1', hash: 'photo:a1b2:58:1:x', name: 'A1B2'));

      final asked = <(int, String)>[];
      expect(
          await store.renameUnknownSenders(['Node %'], (prefix, filedAs) {
            asked.add((prefix, filedAs));
            return filedAs == 'A1B2' ? 'Ann' : null;
          }),
          1);
      expect(await nameOf(idKeyA, 't1'), 'Ann');
      expect(await nameOf(idKeyA, 't2'), 'Annie');
      expect(await nameOf(idKeyA, 'p1'), 'A1B2');
      expect(asked, [(0xa1b2, 'A1B2')]);
    });

    // A row was filed in the app's language as it was then.
    test('asks of a row filed under any of the patterns', () async {
      await store.upsertMessage(
          idKeyA,
          msg('📷 Photo #3a',
              id: 'p1', hash: 'photo:a1b2:58:1:x', name: 'Knoten a1b2'));
      await store.upsertMessage(
          idKeyA,
          msg('🗺 TREX: Ridge 4e',
              id: 't1', hash: 'trex:${0xa1b2}:78:2', name: 'Nœud a1b2'));
      await store.upsertMessage(
          idKeyA,
          msg('📷 Photo #3b',
              id: 'p2', hash: 'photo:a1b2:59:1:x', name: 'Nodo a1b2'));

      final asked = <String>[];
      expect(
          await store.renameUnknownSenders(['Node %', 'Knoten %', 'Nœud %'],
              (prefix, filedAs) {
            asked.add(filedAs);
            return 'Ann';
          }),
          2);
      expect(asked, unorderedEquals(['Knoten a1b2', 'Nœud a1b2']));
      expect(await nameOf(idKeyA, 'p1'), 'Ann');
      expect(await nameOf(idKeyA, 't1'), 'Ann');
      expect(await nameOf(idKeyA, 'p2'), 'Nodo a1b2');
    });
  });

  test('messages arriving later get later stamps', () async {
    // Same sender timestamp on both: ordering must come from arrival, not the
    // sender's clock, which is the entire point of the column.
    await store.insertIfNew(idKeyA, msg('first', id: 'c1', ts: 5000));
    await store.insertIfNew(idKeyA, msg('second', id: 'c2', ts: 5000));

    expect(
      await arrivalOf(idKeyA, 'c2'),
      greaterThan((await arrivalOf(idKeyA, 'c1'))!),
    );
  });

  // Field 2026-11-13: #247 ordered chats by sender time with no index to
  // match, so opening a chat, and every write, sorted the whole history.
  test('the chat and the chats screen find the newest rows by index', () async {
    Future<String> plan(String sql, List<Variable> variables) async => [
          for (final row in await AppDatabase.instance
              .customSelect('EXPLAIN QUERY PLAN $sql', variables: variables)
              .get())
            row.read<String>('detail'),
        ].join('\n');
    final scope = Variable.withString('0123456789ab');

    // watchChannelMessages' order.
    final chat = await plan(
      'SELECT * FROM channel_message_rows '
      'WHERE node_scope = ?1 AND channel_id_key = ?2 '
      'ORDER BY timestamp_ms DESC, received_at_us DESC, id DESC LIMIT 200',
      [scope, Variable.withString(idKeyA)],
    );
    expect(chat, contains('idx_channel_shown_order'));
    expect(chat, isNot(contains('TEMP B-TREE')));

    final latest = await plan(ChannelMessageStore.latestPerChannelSql, [scope]);
    expect(latest, contains('COVERING INDEX idx_channel_shown_order'));
    expect(latest, contains('idx_channel_arrival'));
  });
}
