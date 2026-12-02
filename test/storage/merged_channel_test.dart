import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/channel_message_store.dart';
import 'package:meshtrax/storage/history_record_store.dart';
import 'package:meshtrax/storage/merged_channel.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Several companions' rows of one channel, shown as one conversation: each
// message once, in its place, and what any companion heard about it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const idKey = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
  const pocket = 'ab12cd34ef00';
  const home = '0b99887766aa';
  const t0 = 1753000000;

  late ChannelMessageStore onPocket;
  late ChannelMessageStore onHome;

  ChannelMessage heard(
    String text, {
    String name = 'Bob',
    int secs = t0,
    Map<String, List<String>>? reactors,
  }) => ChannelMessage(
    senderName: name,
    text: text,
    timestamp: DateTime.fromMillisecondsSinceEpoch(secs * 1000),
    isOutgoing: false,
    status: ChannelMessageStatus.sent,
    channelIndex: 0,
    reactionSenders: reactors,
    reactions: reactors?.map((k, v) => MapEntry(k, v.length)),
  );

  ChannelMessage mine(String text, {int secs = t0}) => ChannelMessage(
    senderName: 'Ann',
    text: text,
    timestamp: DateTime.fromMillisecondsSinceEpoch(secs * 1000 + 400),
    isOutgoing: true,
    status: ChannelMessageStatus.sent,
    channelIndex: 0,
    sentWireSecs: [secs],
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    onPocket = ChannelMessageStore()..setPublicKeyHex = pocket;
    onHome = ChannelMessageStore()..setPublicKeyHex = home;
  });

  Future<List<ChannelMessage>> shown(ChannelMessageStore store) =>
      store.watchMergedChannelMessages(idKey, channelIndex: 3).first;

  test('a message both companions heard shows once, its reactions joined',
      () async {
    await onPocket.insertIfNew(
      idKey,
      heard('hi', reactors: {'👍': ['Cy']}),
    );
    await onHome.insertIfNew(
      idKey,
      heard('hi', reactors: {'👍': ['Di']}),
    );
    await onHome.insertIfNew(idKey, heard('only home', secs: t0 + 60));

    final list = await shown(onPocket);
    expect(list.map((m) => m.text), ['hi', 'only home']);
    expect(list.first.reactionSenders['👍'], unorderedEquals(['Cy', 'Di']));
    expect(list.first.reactions['👍'], 2);
    // Filed under the open chat's slot, whichever companion stored it.
    expect(list.map((m) => m.channelIndex), [3, 3]);
  });

  test('my send shows, not the other companion\'s heard copy of it',
      () async {
    await onPocket.insertIfNew(idKey, mine('on my way'));
    await onHome.insertIfNew(idKey, heard('on my way', name: 'Ann'));
    final list = await shown(onHome);
    expect(list, hasLength(1));
    expect(list.single.isOutgoing, isTrue);
  });

  test('a retry heard by only one companion is still one message', () async {
    await onPocket.insertIfNew(idKey, heard('hi'));
    await onHome.insertIfNew(idKey, heard('hi', secs: t0 + 40));
    expect(await shown(onPocket), hasLength(1));
  });

  test('two of one companion\'s messages with the same text stay two',
      () async {
    await onPocket.insertIfNew(idKey, heard('ok'));
    await onPocket.insertIfNew(idKey, heard('ok', secs: t0 + 30));
    await onHome.insertIfNew(idKey, heard('ok'));
    await onHome.insertIfNew(idKey, heard('ok', secs: t0 + 30));
    expect(await shown(onPocket), hasLength(2));
  });

  test('unread counts each message once, and not my own', () async {
    await onPocket.insertIfNew(idKey, heard('a'), unreadEligible: true);
    await onHome.insertIfNew(idKey, heard('a'), unreadEligible: true);
    await onHome.insertIfNew(
      idKey,
      heard('b', secs: t0 + 10),
      unreadEligible: true,
    );
    await onPocket.insertIfNew(idKey, mine('c', secs: t0 + 20));
    await onHome.insertIfNew(
      idKey,
      heard('c', name: 'Ann', secs: t0 + 20),
      unreadEligible: true,
    );
    final counts = await onPocket.watchMergedUnreadCounts().first;
    expect(counts[idKey], 2);

    await onPocket.markRead(idKey);
    expect((await onPocket.watchMergedUnreadCounts().first)[idKey], isNull);
  });

  test('the newest message per channel comes from any companion', () async {
    await onPocket.insertIfNew(idKey, heard('old'));
    await onHome.insertIfNew(idKey, heard('newer', secs: t0 + 99));
    final latest = await onPocket.watchMergedLatestPerChannel().first;
    expect(latest[idKey]!.message.text, 'newer');
  });

  test('a delete takes every companion\'s copy, and its record keeps a '
      'later copy out of sight', () async {
    final m = heard('oops');
    await onPocket.insertIfNew(idKey, m);
    await onHome.insertIfNew(idKey, m);
    await onPocket.deleteMessageEverywhere(idKey, m.messageId);
    expect(await shown(onPocket), isEmpty);

    await HistoryRecordStore.instance.noteChannelDelete(
      idKey: idKey,
      scope: pocket.substring(0, 10),
      message: m,
      allCompanions: true,
    );
    final third = ChannelMessageStore()..setPublicKeyHex = 'cccccccccccc';
    await third.insertIfNew(idKey, heard('oops', secs: t0 + 20));
    expect(await shown(onPocket), isEmpty);
  });

  test('a clear of what is older keeps what came after, on every companion',
      () async {
    await onPocket.insertIfNew(idKey, heard('old'));
    await onHome.insertIfNew(idKey, heard('old'));
    await Future<void>.delayed(const Duration(milliseconds: 2));
    final cutoff = DateTime.now();
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await onPocket.insertIfNew(idKey, heard('new', secs: t0 + 60));
    await onHome.insertIfNew(idKey, heard('newer', secs: t0 + 120));

    await onPocket.clearChannelEverywhere(idKey, cutoff: cutoff);
    await HistoryRecordStore.instance.noteClear(
      kind: 'channel',
      convKey: idKey,
      scope: pocket.substring(0, 10),
      action: 'older_than',
      beforeUs: cutoff.microsecondsSinceEpoch,
      allCompanions: true,
    );
    expect((await shown(onPocket)).map((m) => m.text), ['new', 'newer']);

    // A companion that wasn't there brings in its copy of the old one later.
    final third = ChannelMessageStore()..setPublicKeyHex = 'cccccccccccc';
    await third.insertIfNew(idKey, heard('old'));
    expect((await shown(onPocket)).map((m) => m.text), ['new', 'newer']);
  });

  test('search and places follow the merged chat', () async {
    await onPocket.insertIfNew(idKey, heard('alpha'));
    await onHome.insertIfNew(idKey, heard('alpha'));
    await onHome.insertIfNew(idKey, heard('beta', secs: t0 + 5));
    final found = await onPocket.mergedSearchChannelMessages(idKey, 'alpha');
    expect(found.map((f) => f.fromNewest), [1]);
    final beta = (await shown(onPocket)).last;
    expect(await onPocket.mergedFromNewest(idKey, beta.messageId), 0);
  });

  test('copies group across companions only', () {
    MatchRow row(int id, String scope, int wire) => MatchRow(
      id: id,
      scope: scope,
      messageId: 'm$id',
      timestampMs: wire * 1000,
      receivedAtUs: id,
      isOutgoing: false,
      unreadEligible: true,
      senderName: 'Bob',
      textKey: 'k',
      wireSecs: wire,
    );
    final groups = mergeCopies([
      row(1, 'a', 0),
      row(2, 'b', 1),
      row(3, 'a', 60),
      row(4, 'b', 61),
    ]);
    expect(groups.map((g) => g.rows.map((r) => r.id).toSet()), [
      {3, 4},
      {1, 2},
    ]);
  });
}
