import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/helpers/terms_gate.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  testWidgets('the first-launch guidelines are in the app language', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => TermsGate.ensureAccepted(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Community-Richtlinien'), findsOneWidget);
    expect(find.textContaining('Nutzungsbedingungen'), findsOneWidget);
    expect(find.text('Ablehnen'), findsOneWidget);
    await tester.tap(find.text('Zustimmen'));
    await tester.pumpAndSettle();

    expect(TermsGate.isAccepted, isTrue);
  });
}
