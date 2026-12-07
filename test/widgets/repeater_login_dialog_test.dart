import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/repeater_login_dialog.dart';

import '../helpers/map_fakes.dart';

// Owner, 2026-11-30: "in the repeater login add find in map and ping under
// the mini map. Make sure enough space in the dialog that everything still
// fits. No scrolling."
class _Radio extends MeshCoreConnector {
  _Radio(this.repeater);
  final Contact repeater;

  @override
  List<Contact> get contacts => [repeater];

  @override
  List<Contact> get allContacts => [repeater];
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

Contact _repeater({double? lat, double? lon}) => Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0xA2 + i)),
  name: 'Hilltop',
  type: advTypeRepeater,
  pathLength: 1,
  path: Uint8List.fromList([0x5B, 0x98]),
  pathHashSize: 2,
  latitude: lat,
  longitude: lon,
  lastSeen: DateTime(2026, 11, 30),
);

void main() {
  late Directory tmp;
  late MapPacksService maps;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tmp = await Directory.systemTemp.createTemp('login');
    maps = MapPacksService(
      manager: PackManager(Directory('${tmp.path}/packs')),
      downloader: _NoDownloads(),
      cacheDir: tmp,
      styles: StyleRegistry(MemoryStyles()),
    );
  });
  tearDown(() => tmp.delete(recursive: true));

  /// The dialog on a phone: 412 wide, and 780 tall once the status and
  /// navigation bars are taken off.
  Future<void> open(WidgetTester tester, Contact repeater) async {
    tester.view.physicalSize = const Size(412, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(
            value: _Radio(repeater),
          ),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ChangeNotifierProvider<MapPacksService>.value(value: maps),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => RepeaterLoginDialog(
                      repeater: repeater,
                      onLogin: (_, _, _) {},
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  double scrollLeft(WidgetTester tester) => tester
      .state<ScrollableState>(
        // The dialog's own; the password field has one too.
        find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position
      .maxScrollExtent;

  testWidgets('with a place: Show on map and Ping under the map, and '
      'nothing to scroll', (tester) async {
    await open(tester, _repeater(lat: 37.3, lon: -122.0));
    expect(find.widgetWithText(OutlinedButton, 'Show on map'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Ping'), findsOneWidget);
    expect(
      tester.getSize(find.text('Show on map')).height,
      lessThan(30),
      reason: 'one line, not wrapped in its half',
    );
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(scrollLeft(tester), 0, reason: 'it all fits on a phone');
  });

  testWidgets('without a place: Ping only, and nothing to scroll', (
    tester,
  ) async {
    await open(tester, _repeater());
    expect(find.text('Show on map'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Ping'), findsOneWidget);
    expect(scrollLeft(tester), 0);
  });
}
