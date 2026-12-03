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
import 'package:meshtrax/widgets/unread_badge.dart';

class _NoDownloads implements PackDownloader {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Whether the circle named [name] carries the tick.
bool _ticked(WidgetTester tester, String name) => find
    .descendant(of: find.byTooltip(name), matching: find.byIcon(Icons.check))
    .evaluate()
    .isNotEmpty;

void main() {
  late Directory tmp;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tmp = await Directory.systemTemp.createTemp('muted_count');
  });
  tearDown(() => tmp.delete(recursive: true));

  // Owner, 2026-12-03: a colour picker like Change icon's: red by default,
  // grey, then other colours, in App settings under Appearance.
  testWidgets("a muted chat's count colour is picked from circles", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = AppSettingsService();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MeshCoreConnector()),
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider(create: (_) => ChatTextScaleService()),
          ChangeNotifierProvider(create: (_) => UiViewStateService()),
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

    final appearance = find.ancestor(
      of: find.text('Appearance'),
      matching: find.byType(Card),
    );
    expect(
      find.descendant(
        of: appearance,
        matching: find.text('Unread count on muted chats'),
      ),
      findsOne,
    );
    expect(
      find.byType(CircleAvatar),
      findsNWidgets(UnreadBadge.mutedColors.length),
    );
    expect(_ticked(tester, 'Red'), isTrue, reason: 'red by default');

    await tester.tap(find.byTooltip('Teal'));
    await tester.pump();

    expect(settings.settings.mutedCountColor, 'teal');
    expect(_ticked(tester, 'Teal'), isTrue);
    expect(_ticked(tester, 'Red'), isFalse);

    await tester.tap(find.byTooltip('Grey'));
    await tester.pump();

    expect(settings.settings.mutedCountColor, 'grey');
  });
}
