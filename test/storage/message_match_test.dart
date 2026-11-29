import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshtrax/helpers/structured_message.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/channel_message_store.dart';
import 'package:meshtrax/storage/history_record_store.dart';
import 'package:meshtrax/storage/message_match.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// v12: every channel row carries what makes it the same message on another
// companion, and users' clears and deletes are recorded. Nothing reads them
// yet; these tests pin what is written.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const idKey = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
  const mobile = 'ab12cd34ef00';
  const home = '0b99887766aa';

  ChannelMessage heard(
    String text, {
    String name = 'Bob',
    int secs = 1753000000,
    String? hash,
  }) => ChannelMessage(
    senderName: name,
    text: text,
    timestamp: DateTime.fromMillisecondsSinceEpoch(secs * 1000),
    isOutgoing: false,
    status: ChannelMessageStatus.sent,
    channelIndex: 0,
    packetHash: hash,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  ChannelMessageStore storeFor(String scope) =>
      ChannelMessageStore()..setPublicKeyHex = scope;

  Future<List<Map<String, Object?>>> rows() async => [
    for (final r in await AppDatabase.instance
        .customSelect(
          'SELECT node_scope, message_id, wire_secs, sender_name, text_key, '
          'msg_kind, photo_key FROM channel_message_rows ORDER BY id',
        )
        .get())
      r.data,
  ];

  test('a heard text gets its air time, sender and text hash', () async {
    await storeFor(mobile).insertIfNew(idKey, heard('hi'));
    final row = (await rows()).single;
    expect(row['wire_secs'], 1753000000);
    expect(row['sender_name'], 'Bob');
    expect(row['text_key'], textKeyOf('hi'));
    expect(row['msg_kind'], MessageKind.text);
    expect(row['photo_key'], isNull);
  });

  test('two companions storing one message write the same match', () async {
    await storeFor(mobile).insertIfNew(idKey, heard('hi'));
    await storeFor(home).insertIfNew(idKey, heard('hi'));
    final both = await rows();
    expect(both, hasLength(2));
    for (final column in ['wire_secs', 'sender_name', 'text_key']) {
      expect(both[0][column], both[1][column], reason: column);
    }
  });

  test('my send is timed by its first send, not when it was written', () {
    final mine = ChannelMessage(
      senderName: 'Ann',
      text: 'on my way',
      timestamp: DateTime.fromMillisecondsSinceEpoch(1753000000500),
      isOutgoing: true,
      status: ChannelMessageStatus.sent,
      sentWireSecs: const [1753000003, 1753000040],
    );
    expect(messageMatch(mine, mobile).wireSecs, 1753000003);
  });

  test('a reply sent as a bare mention matches its heard copy', () {
    final mine = ChannelMessage(
      senderName: 'Ann',
      text: 'thanks',
      wireText: '@[Bob]\nthanks',
      timestamp: DateTime.fromMillisecondsSinceEpoch(1753000000000),
      isOutgoing: true,
      status: ChannelMessageStatus.sent,
    );
    final theirs = heard('@[Bob]\nthanks', name: 'Ann');
    expect(
      messageMatch(mine, mobile).textKey,
      messageMatch(theirs, home).textKey,
    );
  });

  test('an SOS is kind SOS, and its new text changes the hash', () async {
    final first = const SosMessage(
      position: LatLng(47.07, 15.43),
      text: 'fell',
    ).toWire();
    final store = storeFor(mobile);
    final sos = heard(first);
    await store.insertIfNew(idKey, sos);
    expect((await rows()).single['msg_kind'], MessageKind.sos);

    final moved = const SosMessage(
      position: LatLng(47.08, 15.44),
      text: 'fell',
    ).toWire();
    await store.updatePayload(
      idKey,
      sos.messageId,
      (m) => m.copyWith(text: moved),
    );
    expect((await rows()).single['text_key'], textKeyOf(moved));
  });

  test('a photo is keyed by sender and number, mine as others see it', () {
    expect(
      messageMatch(heard('📷', hash: 'photo:ab12:7:1753000000000'), home)
          .photoKey,
      'ab12:7',
    );
    final own = heard('📷', hash: 'photo:own:7:1753000099999');
    final match = messageMatch(own, mobile);
    expect(match.photoKey, 'ab12:7');
    expect(match.kind, MessageKind.photo);
    // A receiver writes the prefix without leading zeros.
    expect(messageMatch(own, home).photoKey, 'b99:7');
    // Part of a photo, filed before the rest came, pairs with the whole.
    expect(
      messageMatch(heard('📷', hash: 'photo-incomplete:ab12:7:1'), home)
          .photoKey,
      'ab12:7',
    );
  });

  test('the backfill fills old rows, marks unreadable ones and ends',
      () async {
    final store = storeFor(mobile);
    await store.insertIfNew(idKey, heard('one'));
    await store.insertIfNew(idKey, heard('two', secs: 1753000100));
    final db = AppDatabase.instance;
    await db.customStatement(
      'UPDATE channel_message_rows SET wire_secs = NULL, sender_name = NULL, '
      'text_key = NULL, msg_kind = 0',
    );
    await db.customStatement(
      'INSERT INTO channel_message_rows (node_scope, channel_id_key, '
      "message_id, timestamp_ms, payload) VALUES (?, ?, 'bad', 1, '{}')",
      [mobile, idKey],
    );

    expect(
      await store.backfillMatchColumns(batch: 1, pause: Duration.zero),
      3,
    );
    final filled = await rows();
    expect(filled[0]['text_key'], textKeyOf('one'));
    expect(filled[1]['wire_secs'], 1753000100);
    expect(filled[2]['text_key'], '');

    // Once a pass has finished, later launches skip the scan.
    await db.customStatement(
      'UPDATE channel_message_rows SET text_key = NULL WHERE id = 1',
    );
    expect(await store.backfillMatchColumns(), 0);
    expect((await rows())[0]['text_key'], isNull);
  });

  group('HistoryRecordStore', () {
    final records = HistoryRecordStore.instance;

    test('a companion keeps its first connect and takes a new name', () async {
      final key = 'ab12cd34ef${'00' * 27}';
      await records.noteCompanion(
        publicKeyHex: key,
        nodeName: 'Pocket',
        transport: 'ble',
        deviceRef: 'AA:BB',
      );
      await records.noteCompanion(
        publicKeyHex: key,
        nodeName: 'Car',
        transport: 'usb',
      );
      final row = await AppDatabase.instance
          .customSelect('SELECT * FROM companion_rows')
          .getSingle();
      expect(row.read<String>('scope'), 'ab12cd34ef');
      expect(row.read<String>('node_name'), 'Car');
      expect(row.read<String>('transport'), 'usb');
      expect(
        row.read<int>('last_connected_us'),
        greaterThan(row.read<int>('first_connected_us')),
      );
    });

    test('a clear and a delete are recorded', () async {
      await records.noteClear(
        kind: 'channel',
        convKey: idKey,
        scope: mobile,
        action: 'older_than',
        beforeUs: 42,
      );
      await records.noteChannelDelete(
        idKey: idKey,
        scope: mobile,
        message: heard('oops'),
      );
      final clear = await AppDatabase.instance
          .customSelect('SELECT * FROM conversation_clear_rows')
          .getSingle();
      expect(clear.read<String>('action'), 'older_than');
      expect(clear.read<int>('before_us'), 42);
      final deleted = await AppDatabase.instance
          .customSelect('SELECT * FROM message_delete_rows')
          .getSingle();
      expect(
        deleted.read<String>('text_key'),
        HistoryRecordStore.deletedTextKey(textKeyOf('oops')),
      );
      // Not the plain fingerprint the message's own row carries.
      expect(deleted.read<String>('text_key'), isNot(textKeyOf('oops')));
      expect(deleted.read<int>('wire_secs'), 1753000000);
    });

    test('nothing is recorded without a companion', () async {
      await records.noteClear(
        kind: 'contact',
        convKey: 'x',
        scope: '',
        action: 'clear',
      );
      final count = await AppDatabase.instance
          .customSelect('SELECT COUNT(*) AS c FROM conversation_clear_rows')
          .getSingle();
      expect(count.read<int>('c'), 0);
    });

    test('a delete record older than 30 days goes at the next open',
        () async {
      final dir = await Directory.systemTemp.createTemp('meshtrax_deletes_');
      final path = '${dir.path}${Platform.pathSeparator}meshtrax.sqlite';
      try {
        AppDatabase.useFileForTesting(path);
        await records.noteChannelDelete(
          idKey: idKey,
          scope: mobile,
          message: heard('old'),
        );
        await records.noteChannelDelete(
          idKey: idKey,
          scope: mobile,
          message: heard('new'),
        );
        final old = DateTime.now()
            .subtract(const Duration(days: 31))
            .microsecondsSinceEpoch;
        await AppDatabase.instance.customStatement(
          'UPDATE message_delete_rows SET at_us = ? WHERE id = 1',
          [old],
        );
        await AppDatabase.instance.close();
        AppDatabase.useFileForTesting(path);
        final left = await AppDatabase.instance
            .customSelect('SELECT text_key FROM message_delete_rows')
            .get();
        expect(left.map((r) => r.read<String>('text_key')), [
          HistoryRecordStore.deletedTextKey(textKeyOf('new')),
        ]);
      } finally {
        await AppDatabase.instance.close();
        AppDatabase.useInMemoryForTesting();
        await dir.delete(recursive: true);
      }
    });
  });
}
