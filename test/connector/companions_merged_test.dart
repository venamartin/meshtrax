import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/models/app_settings.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/channel_message_store.dart';
import 'package:meshtrax/storage/channel_store.dart';
import 'package:meshtrax/storage/history_record_store.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The app with no radio, and every companion's channels as one: what the
// connector hands the screens.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final pocketKey = 'ab12cd34ef${'00' * 27}';
  final homeKey = '0b99887766${'11' * 27}';
  final public = Channel(
    index: 0,
    name: 'Public',
    psk: Uint8List.fromList(List.generate(16, (i) => i)),
  );
  final hike = Channel(
    index: 1,
    name: '#hike',
    psk: Uint8List.fromList(List.generate(16, (i) => 100 + i)),
  );

  ChannelMessage heard(String text, int secs) => ChannelMessage(
    senderName: 'Bob',
    text: text,
    timestamp: DateTime.fromMillisecondsSinceEpoch(secs * 1000),
    isOutgoing: false,
    status: ChannelMessageStatus.sent,
    channelIndex: 0,
  );

  late MeshCoreConnector connector;
  late AppSettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'app_settings': jsonEncode(AppSettings().toJson()),
    });
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();

    // Two companions used before: the pocket one last, with Public; the
    // home one with Public and #hike.
    await HistoryRecordStore.instance.noteCompanion(
      publicKeyHex: homeKey,
      nodeName: 'Home',
      transport: 'ble',
    );
    await HistoryRecordStore.instance.noteCompanion(
      publicKeyHex: pocketKey,
      nodeName: 'Pocket',
      transport: 'ble',
    );
    await (ChannelStore()..setPublicKeyHex = pocketKey).saveChannels([public]);
    await (ChannelStore()..setPublicKeyHex = homeKey).saveChannels([
      public,
      hike,
    ]);
    await (ChannelMessageStore()..setPublicKeyHex = pocketKey).insertIfNew(
      public.idKey,
      heard('hi', 1753000000),
    );
    final onHome = ChannelMessageStore()..setPublicKeyHex = homeKey;
    await onHome.insertIfNew(public.idKey, heard('hi', 1753000000));
    await onHome.insertIfNew(public.idKey, heard('home only', 1753000060));
    await onHome.insertIfNew(hike.idKey, heard('summit', 1753000100));

    settings = AppSettingsService();
    await settings.loadSettings();
    connector = MeshCoreConnector()
      ..initialize(
        retryService: MessageRetryService(),
        appSettingsService: settings,
      );
  });

  test('with no radio, the last companion\'s channels and chats open',
      () async {
    final last = await HistoryRecordStore.instance.lastCompanionKey();
    expect(last, pocketKey);
    await connector.openWithoutRadio(last!);
    expect(connector.isConnected, isFalse);
    expect(connector.loadedNodeKeyHex, pocketKey);
    expect(connector.channels.map((c) => c.name), ['Public']);
  });

  test('merged, a channel shows every companion\'s messages once', () async {
    await connector.openWithoutRadio(pocketKey);
    final shown = await connector.watchChannelMessages(public).first;
    expect(shown.map((m) => m.text), ['hi', 'home only']);
  });

  test('kept apart, a channel shows this companion\'s only', () async {
    await settings.setMergeCompanionChannels(false);
    await connector.openWithoutRadio(pocketKey);
    final shown = await connector.watchChannelMessages(public).first;
    expect(shown.map((m) => m.text), ['hi']);
  });

  test('another companion\'s channel is listed with whose it is', () async {
    await connector.openWithoutRadio(pocketKey);
    await pumpEventQueue(times: 50);
    final others = connector.otherCompanionChannels;
    expect(others.map((o) => (o.channel.name, o.companion)), [
      ('#hike', 'Home'),
    ]);
    // A slot of its own, below this radio's.
    expect(others.single.channel.index, lessThan(0));
    final shown = await connector.watchChannelMessages(
      others.single.channel,
    ).first;
    expect(shown.map((m) => m.text), ['summit']);
  });

  test('an upgrade keeps companions apart; a new install merges', () {
    expect(AppSettings().mergeCompanionChannels, isTrue);
    expect(AppSettings.olderInstall().mergeCompanionChannels, isFalse);
    expect(AppSettings.fromJson(const {}).mergeCompanionChannels, isFalse);
  });
}
