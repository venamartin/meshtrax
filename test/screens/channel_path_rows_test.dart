import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/screens/channel_message_path_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

import '../helpers/map_fakes.dart';

/// A radio that knows two repeaters but not its own position.
class _NoPositionConnector extends MeshCoreConnector {
  _NoPositionConnector(this.nodes);
  final List<Contact> nodes;
  @override
  List<Contact> get allContacts => nodes;
  @override
  double? get selfLatitude => null;
  @override
  double? get selfLongitude => null;
}

class _NoDownloads implements PackDownloader {
  @override
  Stream<PackDownload> get updates => const Stream.empty();
  @override
  List<PackDownload> get downloads => const [];
  @override
  Future<void> start(DownloadItem item) async {}
  @override
  Future<void> pause(String packId) async {}
  @override
  Future<void> resume(String packId) async {}
  @override
  Future<void> cancel(String packId) async {}
  @override
  Future<void> finish(String id, {String? error}) async {}
}

void main() {
  late Directory tmp;
  late MapPacksService maps;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tmp = await Directory.systemTemp.createTemp('pathrows');
    maps = MapPacksService(
      manager: PackManager(Directory('${tmp.path}/packs')),
      downloader: _NoDownloads(),
      cacheDir: tmp,
      styles: StyleRegistry(MemoryStyles()),
    );
  });
  tearDown(() => tmp.delete(recursive: true));

  Future<void> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(
            value: _NoPositionConnector(const []),
          ),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ChangeNotifierProvider<MapPacksService>.value(value: maps),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final a = Uint8List.fromList([0xA1, 0xA2]);
  final b = Uint8List.fromList([0xB1, 0xB2, 0xB3]);
  final c = Uint8List.fromList([0xC1]);

  String hex(Uint8List path) =>
      PathHelper.wrapBetweenHops(PathHelper.formatPathHex(path, stride: 1));

  // Review, 2026-12-22: a row showed the hex of the path at its index in
  // all the paths heard, the primary one included.
  testWidgets('each other observed path shows its own hops', (tester) async {
    await show(
      tester,
      ChannelMessagePathScreen(
        channelMessage: true,
        message: ChannelMessage(
          senderName: 'Alice',
          text: 'hi',
          timestamp: DateTime(2026, 12, 22),
          isOutgoing: false,
          pathBytes: b,
          pathVariants: [a, b, c],
        ),
      ),
    );

    final rows = find.byType(ListTile);
    String subtitleOf(String hops) {
      final row = rows.evaluate().firstWhere(
        (e) =>
            (e.widget as ListTile).title is Text &&
            ((e.widget as ListTile).title as Text).data!.contains(hops),
      );
      return ((row.widget as ListTile).subtitle as Text).data!;
    }

    expect(subtitleOf('2 hops'), hex(a));
    expect(subtitleOf('1 hop'), hex(c));
  });

  // Review, 2026-12-22: the picker looked the path up reversed, so it
  // stayed on path 1 for my own channel posts.
  testWidgets('the path picker shows the path picked, for my own post', (
    tester,
  ) async {
    final c2 = Uint8List.fromList([0xC1, 0xC2]);
    final a1 = Uint8List.fromList([0xA1]);
    await show(
      tester,
      ChannelMessagePathMapScreen(
        channelMessage: true,
        initialPath: c2,
        message: ChannelMessage(
          senderName: 'Me',
          text: 'hi',
          timestamp: DateTime(2026, 12, 22),
          isOutgoing: true,
          pathBytes: b,
          pathVariants: [a1, b, c2],
        ),
      ),
    );

    final picker = tester.widget<DropdownButton<int>>(
      find.byType(DropdownButton<int>),
    );
    expect(picker.value, 2);
    expect(find.textContaining(hex(c2)), findsWidgets);
  });
}
