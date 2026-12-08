import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/trex_store.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/trex_photos.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxtrex/traxtrex.dart';

void main() {
  late Directory dir;
  late TrexStore store;
  late Trex trex;

  // On real time: database calls don't finish inside a widget test's fake
  // clock.
  setUp(() async {
    AppDatabase.useInMemoryForTesting();
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    dir = await Directory.systemTemp.createTemp('trex_photos');
    store = TrexStore(photoFolder: () async => dir);
    await store.load();
    trex = (await store.addDrafts([
      TrexDraft(
        name: 'Ridge road',
        line: TrexLine([
          [(lat: 36.40, lon: -116.80), (lat: 36.42, lon: -116.80)],
        ]),
        sourceText: 'Ridge road.gpx',
        waypoints: const [],
      ),
    ], source: TrexSource.gpx)).added.single;
  });

  tearDown(() async {
    PrefsManager.reset();
    await dir.delete(recursive: true);
  });

  /// Waits until [done], the database's, the disk's and the picture's real
  /// time included, however long they take.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final clock = Stopwatch()..start();
    while (!done()) {
      if (clock.elapsed > const Duration(seconds: 30)) fail('not done in 30 s');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
  }

  /// A screen with one button that adds a photo to [trex], the picker
  /// handing over [picked].
  Future<void> open(WidgetTester tester, Uint8List picked) => tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<TrexStore>.value(value: store),
        ChangeNotifierProvider(create: (_) => AppSettingsService()),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => addTrexPhoto(
                  context,
                  trex,
                  pick: (_) async => XFile.fromData(picked, name: 'p.jpg'),
                ),
                child: const Text('Photo'),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  // A review, 2026-12-08: a computer's picker hands a picture over as it
  // is, where a phone's makes it a 1600 px JPEG. 20 to 40 such pictures
  // fill all that a backup zip's photos may come to.
  testWidgets('a large picture picked on a computer is kept as a 1600 px '
      'JPEG, placed where it says it was taken', (tester) async {
    final big = tester.binding.runAsync(() async {
      final p = img.Image(width: 3200, height: 2400);
      img.fill(p, color: img.ColorRgb8(200, 120, 40));
      // 36.41 N, 116.80 W, as a camera writes them: degrees, minutes and
      // seconds, each a fraction.
      img.IfdValue dms(int d, int m, int s) {
        final b = ByteData(24);
        for (final (i, n) in [d, m, s].indexed) {
          b
            ..setUint32(i * 8, n, Endian.little)
            ..setUint32(i * 8 + 4, 1, Endian.little);
        }
        return img.IfdValueRational.data(
          img.InputBuffer(b.buffer.asUint8List()),
          3,
        );
      }

      p.exif.gpsIfd
        ..gpsLatitudeRef = 'N'
        ..[0x0002] = dms(36, 24, 36)
        ..gpsLongitudeRef = 'W'
        ..[0x0004] = dms(116, 48, 0);
      return img.encodeJpg(p, quality: 95);
    });
    final picked = (await big)!;
    expect(jpegGpsPosition(picked), isNotNull, reason: 'the test picture');

    await open(tester, picked);
    await tester.tap(find.text('Photo'));
    await until(tester, () => find.text('Add').evaluate().isNotEmpty);
    // Where the picture says it was taken is offered, and chosen.
    expect(find.text('From the photo'), findsOneWidget);
    await tester.tap(find.text('Add'));
    await until(tester, () => store.byId(trex.id)!.photos.isNotEmpty);

    final photo = store.byId(trex.id)!.photos.single;
    expect(photo.position.lat, closeTo(36.41, 1e-4));
    expect(photo.position.lon, closeTo(-116.80, 1e-4));
    final kept = store.photoFile(photo)!.readAsBytesSync();
    expect(kept.sublist(0, 3), [0xFF, 0xD8, 0xFF]);
    expect(kept.length, lessThan(picked.length));
    final size = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(kept);
      final image = (await codec.getNextFrame()).image;
      return (image.width, image.height);
    });
    expect(size, (1600, 1200));
  });

  testWidgets('a file that is no picture is not kept, and says so', (
    tester,
  ) async {
    await open(tester, Uint8List.fromList(List.filled(64, 7)));
    await tester.tap(find.text('Photo'));
    await until(
      tester,
      () => find.text("The photo couldn't be kept").evaluate().isNotEmpty,
    );
    expect(store.byId(trex.id)!.photos, isEmpty);
    expect(find.text('Add'), findsNothing);
  });
}
