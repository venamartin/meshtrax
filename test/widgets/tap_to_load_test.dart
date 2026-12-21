import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/helpers/youtube_link.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/gif_message.dart';
import 'package:meshtrax/widgets/youtube_thumbnail.dart';

// A GIF or YouTube picture that loads on a tap shows a flat button a screen
// reader names, at least 48 tall; nothing loads until it is tapped.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AppSettingsService(),
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      ),
    ),
  );

  Future<void> expectButton(WidgetTester tester, String label) async {
    final node = tester.getSemantics(find.text(label));
    expect(
      node,
      isSemantics(label: label, isButton: true, hasTapAction: true),
    );
    expect(node.rect.height, greaterThanOrEqualTo(48));
    final material = tester.widget<Material>(
      find
          .ancestor(of: find.text(label), matching: find.byType(Material))
          .first,
    );
    expect(material.elevation, 0, reason: 'flat');
  }

  for (final maxSize in [200.0, 80.0]) {
    testWidgets('a GIF ${maxSize.round()} wide at most', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        GifMessage(
          url:
              'https://media.giphy.com/media/tapTile${maxSize.round()}/giphy.gif',
          backgroundColor: Colors.transparent,
          fallbackTextColor: Colors.black,
          maxSize: maxSize,
          askFirst: true,
        ),
      );
      await expectButton(tester, 'Tap to load GIF');
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.text('Tap to load GIF'));
      await tester.pump();
      expect(find.text('Tap to load GIF'), findsNothing);
      semantics.dispose();
    });
  }

  testWidgets('a YouTube picture', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      YouTubeThumbnail(
        link: const YouTubeLink('TapTileVid1', 'https://youtu.be/TapTileVid1'),
        style: const TextStyle(fontSize: 14),
        askFirst: true,
      ),
    );
    await expectButton(tester, 'Tap to load preview');
    expect(find.text('youtu.be/TapTileVid1'), findsOneWidget);
    semantics.dispose();
  });
}
