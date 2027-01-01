import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/photo_model_downloads.dart';
import 'package:meshtrax/services/photo_reports.dart';
import 'package:meshtrax/services/photo_store.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/photo_message_card.dart';
import 'package:meshtrax/widgets/photo_settings_section.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';

import '../helpers/map_fakes.dart';

// Owner, 2027-01-01: "Also ask if they would not want to participate in
// photos at all. The reason is that some people don't want to download the
// big model and so they do not want to see the photo loading indicator in
// the chat window."

class _Downloads implements PackDownloader {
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
  final store = PhotoStore.instance;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await PrefsManager.initialize();
    tmp = Directory.systemTemp.createTempSync('no-photos');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tmp.path,
        );
    await store.load();
    await store.save(
      PhotoRecord(messageId: 'm1', bytes: 400, packets: 4, outgoing: false),
      Uint8List(400),
    );
    await PhotoModelDownloads.start(
      MapPacksService(
        manager: PackManager(Directory('${tmp.path}/packs')),
        downloader: _Downloads(),
        cacheDir: tmp,
        styles: StyleRegistry(MemoryStyles()),
      ),
      dir: Directory('${tmp.path}/ft8'),
    );
  });
  tearDownAll(() => tmp.deleteSync(recursive: true));
  setUp(() {
    store.photosEnabled = false;
    store.noPhotos = false;
  });

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: AppSettingsService()),
        ChangeNotifierProvider.value(value: PhotoReports.instance),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );

  testWidgets('a photo that can\'t be shown offers Turn on photos and No '
      'photos, in a narrow phone\'s bubble', (tester) async {
    await pump(
      tester,
      PhotoMessageCard(
        messageId: 'm1',
        senderName: 'Bob',
        photoTime: DateTime(2027, 1, 1),
        // A 360 px wide phone.
        size: 226,
      ),
    );
    expect(find.text('Turn on photos'), findsOneWidget);

    await tester.tap(find.text('No photos'));
    await tester.pump();
    expect(store.noPhotos, isTrue);
    expect(
      find.text(
        'Photos from others are hidden. Change it in App settings, Messaging.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('App settings shows it while photos are off, and undoes it', (
    tester,
  ) async {
    store.noPhotos = true;
    await pump(tester, const PhotoSettingsSection());
    final hide = find.widgetWithText(SwitchListTile, 'Hide photos from others');
    expect(tester.widget<SwitchListTile>(hide).value, isTrue);

    await tester.tap(hide);
    await tester.pump();
    expect(store.noPhotos, isFalse);

    store.noPhotos = true;
    store.photosEnabled = true;
    await tester.pump();
    expect(hide, findsNothing);
    expect(store.noPhotos, isFalse);
    store.photosEnabled = false;
    expect(store.noPhotos, isFalse, reason: 'turning photos on ended it');
  });
}
