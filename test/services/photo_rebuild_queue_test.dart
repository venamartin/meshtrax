import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/photo_store.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/photo_message_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Owner, 2026-12-20: people said a photo opened full screen kept saying
// "Rebuilding…", and pressing X showed it sooner. The viewer queued a second
// rebuild behind the automatic one and didn't notice the picture the first
// one made.

final code = Uint8List.fromList(List<int>.generate(435, (i) => i & 0xFF));
final en = lookupAppLocalizations(const Locale('en'));

void main() {
  late Directory tmp;
  late Uint8List png;
  final store = PhotoStore.instance;

  PhotoRecord record(String id) =>
      PhotoRecord(messageId: id, bytes: code.length, packets: 4, outgoing: false);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await PrefsManager.initialize();
    tmp = Directory.systemTemp.createTempSync('photo-rebuild-queue');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tmp.path,
        );
    await store.load();
    // Model files present, so a rebuild goes on to start the codec, which
    // can't run here: it fails, and the store counts that it started.
    for (final p in store.bundle.allPaths) {
      File(p)
        ..createSync(recursive: true)
        ..writeAsBytesSync([0]);
    }
    png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQ'
      'GAhKmMIQAAAABJRU5ErkJggg==',
    );
  });

  tearDownAll(() => tmp.deleteSync(recursive: true));

  group('a rebuild that reaches the front of the queue', () {
    test('of a picture already made shows it, without the codec', () async {
      await store.save(record('made'), code, png: png);
      final before = store.codecSessions;
      expect(await store.rebuild('made'), RebuildOutcome.shown);
      expect(await store.rebuild('made', makeRoom: false), RebuildOutcome.shown);
      expect(store.codecSessions, before);
    });

    test('of a flagged photo stays flagged, without the codec', () async {
      await store.save(record('flagged'), code);
      store.recordFor('flagged')!.flagged = true;
      final before = store.codecSessions;
      expect(await store.rebuild('flagged'), RebuildOutcome.flagged);
      expect(store.codecSessions, before);
    });

    test('of one whose picture the cache dropped rebuilds it', () async {
      await store.save(record('dropped'), code, png: png);
      store.imageFor('dropped')!.deleteSync();
      final before = store.codecSessions;
      await store.rebuild('dropped');
      expect(store.codecSessions, before + 1);
    });

    test('of one never rebuilt rebuilds it', () async {
      await store.save(record('new'), code);
      final before = store.codecSessions;
      await store.rebuild('new');
      expect(store.codecSessions, before + 1);
    });
  });

  test('an enlarge whose screen closed before its turn is skipped', () async {
    await store.save(record('closed'), code, png: png);
    final before = store.codecSessions;
    final result = await store.enlarge('closed', wanted: () => false);
    expect(result.rgb, isNull);
    expect(store.codecSessions, before);
  });

  group('the full-screen photo', () {
    Future<void> open(WidgetTester tester, String id) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppSettingsService>(
          create: (_) => AppSettingsService(),
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: PhotoViewerScreen(
              messageId: id,
              bytes: code.length,
              photoTime: DateTime(2026, 12, 20),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('shows the picture the moment another rebuild makes it',
        (tester) async {
      await tester.runAsync(() => store.save(record('late'), code));
      // Its own rebuild can't run (no model here), so only the store can
      // bring the picture: as the automatic rebuild, queued first, would.
      final models = {
        for (final p in store.bundle.allPaths) p: File(p).readAsBytesSync(),
      };
      for (final p in models.keys) {
        File(p).deleteSync();
      }
      addTearDown(() => models.forEach((p, b) => File(p).writeAsBytesSync(b)));
      await open(tester, 'late');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(find.text(en.photo_modelMissing), findsOneWidget);
      await tester.runAsync(() => store.save(record('late'), code, png: png));
      await tester.pump();
      expect(find.text(en.photo_modelMissing), findsNothing);
      expect(find.byType(Image), findsWidgets);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('never shows a flagged photo, even with a picture left',
        (tester) async {
      await tester.runAsync(() => store.save(record('hidden'), code, png: png));
      store.recordFor('hidden')!.flagged = true;
      await open(tester, 'hidden');
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(en.photo_hiddenFlagged), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
