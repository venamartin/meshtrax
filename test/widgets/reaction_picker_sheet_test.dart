import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as epf;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/helpers/quick_reactions.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/legacy_material_bridge.dart';
import 'package:meshtrax/widgets/reaction_picker_sheet.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  Future<(AppSettingsService, List<String>)> pump(
    WidgetTester tester, {
    Locale? locale,
    bool desktop = false,
    bool remember = true,
  }) async {
    if (desktop) {
      // A Windows window at its default size, less the title bar.
      tester.view.physicalSize = const Size(1280, 681);
      tester.view.devicePixelRatio = 1;
    } else {
      // A phone with a navigation bar.
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      tester.view.padding = const FakeViewPadding(top: 100, bottom: 126);
    }
    addTearDown(tester.view.reset);
    final settings = AppSettingsService();
    final picked = <String>[];
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          // As in the app: the package's picker needs it.
          builder: (_, child) => LegacyMaterialBridge(child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => ReactionPickerSheet(
                      onEmojiSelected: picked.add,
                      remember: remember,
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
    return (settings, picked);
  }

  testWidgets('twelve quick reactions in two rows of six', (tester) async {
    await pump(tester);
    final cells = [
      for (final e in QuickReactions.defaults) tester.getCenter(find.text(e).first),
    ];
    final rows = cells.map((c) => c.dy.round()).toSet();
    expect(rows, hasLength(2));
    expect(cells.where((c) => c.dy.round() == rows.first), hasLength(6));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a pick is sent and becomes the first quick reaction',
      (tester) async {
    final (settings, picked) = await pump(tester);
    await tester.tap(find.text('🔥').first);
    await tester.pumpAndSettle();
    expect(picked, ['🔥']);
    expect(settings.settings.recentReactions.first, '🔥');
    expect(QuickReactions.of(settings.settings.recentReactions).first, '🔥');
  });

  // A chat icon's emoji is not a reaction.
  testWidgets('a pick for a chat icon stays out of the quick reactions', (
    tester,
  ) async {
    final (settings, picked) = await pump(tester, remember: false);
    await tester.tap(find.text('🔥').first);
    await tester.pumpAndSettle();
    expect(picked, ['🔥']);
    expect(settings.settings.recentReactions, isEmpty);
  });

  testWidgets('search finds emoji by keyword', (tester) async {
    final (_, picked) = await pump(tester);
    await tester.enterText(find.byType(TextField), 'pizza');
    await tester.pumpAndSettle();
    expect(find.text('🍕'), findsOneWidget);
    await tester.tap(find.text('🍕'));
    await tester.pumpAndSettle();
    expect(picked, ['🍕']);
  });

  // Owner, 2026-12-19: "MeshTrax doesn't have garlic as a reaction".
  // emoji_picker_flutter 4.x stopped at Unicode 11 (2018); 5.0 has them all.
  // In French, which no other test here searches in: the sheet keeps each
  // language's search list once found, and one found in an earlier test
  // never finishes in this one. "garlic" still finds it: English words count
  // in every language.
  testWidgets('newer emoji are there: garlic', (tester) async {
    await pump(tester, locale: const Locale('fr'));
    await tester.enterText(find.byType(TextField), 'garlic');
    await tester.pumpAndSettle();
    expect(find.text('🧄'), findsOneWidget);
  });

  testWidgets('search knows the app language, and English too',
      (tester) async {
    await pump(tester, locale: const Locale('de'));
    await tester.enterText(find.byType(TextField), 'Herz');
    await tester.pumpAndSettle();
    expect(find.text('❤️'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'heart');
    await tester.pumpAndSettle();
    expect(find.text('❤️'), findsWidgets);
  });

  // Review, 2026-12-22: 5.0 also brought emoji from Unicode 15.1 on, which
  // an iPhone before iOS 17.4, Windows 10 or Ubuntu 22.04 draws as empty
  // boxes. Only on Android does the picker ask which ones the system draws.
  // In Spanish, which no other test here searches in.
  testWidgets('off Android, emoji from Unicode 15.1 on are left out', (
    tester,
  ) async {
    await pump(tester, locale: const Locale('es'));
    final picker = tester.widget<epf.EmojiPicker>(find.byType(epf.EmojiPicker));
    final offered = [
      for (final c in picker.config.emojiSet!(const Locale('en')))
        for (final e in c.emoji) e.emoji,
    ];
    expect(offered, contains('🧄'));
    expect(offered, contains('🫚'), reason: 'ginger, Unicode 15.0');
    expect(offered, isNot(contains('🪉')), reason: 'harp, Unicode 16.0');
    expect(
      offered,
      isNot(contains('\u{1F426}\u{200D}\u{1F525}')),
      reason: 'phoenix, Unicode 15.1',
    );
    expect(
      offered.where((e) => e.contains('\u{200D}\u{27A1}')),
      isEmpty,
      reason: 'people facing right, Unicode 15.1',
    );

    await tester.enterText(find.byType(TextField), 'harp');
    await tester.pumpAndSettle();
    expect(find.text('🪉'), findsNothing);
    await tester.enterText(find.byType(TextField), 'ginger');
    await tester.pumpAndSettle();
    expect(find.text('🫚'), findsOneWidget);
  });

  testWidgets('a desktop window keeps rows of emoji below the quick grid',
      (tester) async {
    await pump(tester, desktop: true);
    expect(tester.takeException(), isNull);
    // Fixed-height quick rows leave the category picker real room.
    expect(
      tester.getSize(find.byType(epf.EmojiPicker)).height,
      greaterThan(140),
    );
  });
}
