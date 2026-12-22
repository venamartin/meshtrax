import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/screens/app_settings_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/gif_message.dart';

const _url = 'https://media.giphy.com/media/autoPlay0001/giphy.gif';

/// A GIF whose frames the test sends one by one.
class _Frames extends ImageStreamCompleter {
  void show(ImageInfo frame) => setImage(frame);
  bool get listening => hasListeners;
}

class _NoDownloads implements PackDownloader {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    PaintingBinding.instance.imageCache.clear();
  });

  Future<UiViewStateService> fresh() async {
    final s = UiViewStateService();
    await s.initialize();
    return s;
  }

  Future<List<ImageInfo>> frames(WidgetTester tester) async {
    final images = await tester.runAsync(() async {
      return [
        for (var i = 1; i <= 3; i++)
          await createTestImage(width: 40, height: 30),
      ];
    });
    return [for (final image in images!) ImageInfo(image: image)];
  }

  Future<_Frames> showGif(WidgetTester tester, UiViewStateService ui) async {
    final gif = _Frames();
    PaintingBinding.instance.imageCache.putIfAbsent(
      const NetworkImage(_url),
      () => gif,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: ui,
        child: const MaterialApp(
          home: Scaffold(
            body: GifMessage(
              url: _url,
              backgroundColor: Colors.transparent,
              fallbackTextColor: Colors.black,
            ),
          ),
        ),
      ),
    );
    return gif;
  }

  bool showing(WidgetTester tester, ImageInfo frame) => tester
      .widget<RawImage>(find.byType(RawImage))
      .image!
      .isCloneOf(frame.image);

  testWidgets('a GIF plays by itself unless that is turned off', (
    tester,
  ) async {
    final ui = await fresh();
    expect(ui.autoPlayGifs, isTrue);
    final [first, second, _] = await frames(tester);

    final gif = await showGif(tester, ui);
    gif.show(first);
    await tester.pump();
    gif.show(second);
    await tester.pump();

    expect(showing(tester, second), isTrue);
    expect(gif.listening, isTrue);
    expect(find.byIcon(Icons.play_arrow), findsNothing);
  });

  testWidgets('turned off, a GIF stays on its first frame until a tap', (
    tester,
  ) async {
    final ui = await fresh();
    ui.setAutoPlayGifs(false);
    final [first, second, third] = await frames(tester);

    final gif = await showGif(tester, ui);
    gif.show(first);
    await tester.pump();
    gif.show(second);
    await tester.pump();

    expect(showing(tester, first), isTrue);
    expect(gif.listening, isFalse, reason: 'no frames are decoded');
    expect(find.byIcon(Icons.play_arrow), findsOne);

    await tester.tap(find.byType(GifMessage));
    await tester.pump();
    expect(gif.listening, isTrue);
    expect(find.byIcon(Icons.play_arrow), findsNothing);
    gif.show(third);
    await tester.pump();
    expect(showing(tester, third), isTrue);

    // A tap pauses it again, as it always has.
    await tester.tap(find.byType(GifMessage));
    await tester.pump();
    expect(gif.listening, isFalse);
    expect(find.byIcon(Icons.play_arrow), findsOne);
  });

  testWidgets('a GIF waiting for a tap still plays after the image cache '
      'lets it go, and leaves cleanly', (tester) async {
    final ui = await fresh();
    ui.setAutoPlayGifs(false);
    final [first, second, _] = await frames(tester);

    final gif = await showGif(tester, ui);
    gif.show(first);
    await tester.pump();
    // As when Android trims memory while the app is out of sight.
    PaintingBinding.instance.imageCache.clear();
    await tester.pump();

    await tester.tap(find.byType(GifMessage));
    await tester.pump();
    expect(tester.takeException(), isNull);
    gif.show(second);
    await tester.pump();
    expect(showing(tester, second), isTrue);

    await tester.tap(find.byType(GifMessage));
    await tester.pump();
    PaintingBinding.instance.imageCache.clear();
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  test('the choice is kept', () async {
    (await fresh()).setAutoPlayGifs(false);
    await Future<void>.delayed(Duration.zero);
    expect((await fresh()).autoPlayGifs, isFalse);
  });

  testWidgets('the switch sits under Inline GIFs, shown while that is on', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tmp = Directory.systemTemp.createTempSync('gif_auto_play');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final ui = await fresh();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MeshCoreConnector()),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ChangeNotifierProvider(create: (_) => ChatTextScaleService()),
          ChangeNotifierProvider.value(value: ui),
          ChangeNotifierProvider(
            create: (_) => MapPacksService(
              manager: PackManager(Directory('${tmp.path}/packs')),
              downloader: _NoDownloads(),
              cacheDir: tmp,
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AppSettingsScreen(),
        ),
      ),
    );
    await tester.pump();

    final autoPlay = find.widgetWithText(SwitchListTile, 'Auto-play GIFs');
    expect(tester.widget<SwitchListTile>(autoPlay).value, isTrue);
    expect(
      tester.getTopLeft(autoPlay).dy,
      greaterThan(
        tester
            .getTopLeft(find.widgetWithText(SwitchListTile, 'Inline GIFs'))
            .dy,
      ),
    );
    await tester.tap(autoPlay);
    await tester.pump();
    expect(ui.autoPlayGifs, isFalse);

    ui.setRenderGifs(false);
    await tester.pump();
    expect(autoPlay, findsNothing);
  });
}
