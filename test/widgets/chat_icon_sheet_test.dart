import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_icon_photos.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/chat_avatar.dart';
import 'package:meshtrax/widgets/chat_icon_sheet.dart';

const _key = 'channel:aa';

/// A 300 x 200 PNG, as the gallery might give.
Future<Uint8List> _png() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    const Rect.fromLTWH(0, 0, 300, 200),
    Paint()..color = const Color(0xFF43A047),
  );
  final image = await recorder.endRecording().toImage(300, 200);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

Future<AppSettingsService> _pump(WidgetTester tester, PickPhoto pick) async {
  final settings = AppSettingsService();
  tester.view.physicalSize = const Size(412, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: settings,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showChatIconSheet(
                  context,
                  chatKey: _key,
                  name: 'Camp crew',
                  pick: pick,
                  avatar: (chosen, size) => ChatAvatar(
                    size: size,
                    color: Colors.blue,
                    chosen: chosen,
                    badge: Icons.lock,
                    badgeColor: Colors.blue,
                    child: const Icon(Icons.lock),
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
  await tester.pumpAndSettle();
  await tester.tap(find.text('Photo'));
  await tester.pumpAndSettle();
  return settings;
}

void main() {
  late Directory dir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    dir = Directory.systemTemp.createTempSync('chat_icons_');
    ChatIconPhotos.dir = dir;
  });

  tearDown(() {
    ChatIconPhotos.dir = null;
    dir.deleteSync(recursive: true);
  });

  testWidgets('a photo is cropped round to a 192 px square and saved', (
    tester,
  ) async {
    final png = (await tester.runAsync(_png))!;
    // Decoded for real up front: a decode begun in the test's fake time
    // never ends.
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    await tester.runAsync(() => precacheImage(MemoryImage(png), context));
    final picked = <ImageSource>[];
    final settings = await _pump(tester, (source) async {
      picked.add(source);
      return png;
    });

    await tester.tap(find.text('Choose photo'));
    await tester.pumpAndSettle();
    expect(picked, [ImageSource.gallery]);
    expect(find.text('Move and scale'), findsOneWidget);

    // The crop, the PNG and the file are real work: let real time pass.
    await tester.tap(find.text('Use photo'));
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      final save = tester.widgetList<FilledButton>(
        find.widgetWithText(FilledButton, 'Save'),
      );
      if (save.isNotEmpty && save.first.onPressed != null) break;
    }
    await tester.pumpAndSettle();
    expect(find.text('Move and scale'), findsNothing);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final name = settings.settings.chatIcons[_key]!.photo!;
    final saved = ChatIconPhotos.file(name)!;
    final size = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(saved.readAsBytesSync());
      final frame = await codec.getNextFrame();
      return Size(frame.image.width.toDouble(), frame.image.height.toDouble());
    });
    expect(size, const Size(192, 192));
    expect(dir.listSync(), hasLength(1));
  });

  testWidgets('a refused photo pick says so and changes nothing', (
    tester,
  ) async {
    final settings = await _pump(
      tester,
      (_) async => throw PlatformException(code: 'camera_access_denied'),
    );

    await tester.tap(find.text('Choose photo'));
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(settings.settings.chatIcons, isEmpty);
    expect(dir.listSync(), isEmpty);
  });
}
