import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/screens/new_chat_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Radio extends MeshCoreConnector {
  final calls = <String>[];

  @override
  bool get isConnected => true;

  @override
  void removeAllDiscoveredContacts({bool includeRepeaters = false}) =>
      calls.add('discovered, repeaters: $includeRepeaters');

  @override
  void removeDiscoveredContactsOlderThan(
    Duration maxAge, {
    bool includeRepeaters = false,
  }) => calls.add('discovered older, repeaters: $includeRepeaters');

  @override
  Future<void> removeRepeaters({Duration? maxAge}) async =>
      calls.add('saved repeaters');
}

// Review, 2026-12-22: Delete Discovered Contacts with Include Repeaters also
// deleted every saved repeater from the radio, and its history.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets('Include Repeaters deletes discovered ones, never saved ones', (
    tester,
  ) async {
    final radio = _Radio();
    addTearDown(radio.dispose);
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider.value(value: AppSettingsService()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          // The test font draws every letter as wide as it is tall: at full
          // size the menu's entry runs past the menu.
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(0.5)),
            child: child!,
          ),
          home: const NewChatScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Discovered Contacts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Include Repeaters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All Discovered Contacts'));
    await tester.pumpAndSettle();

    expect(radio.calls, ['discovered, repeaters: true']);
  });
}
