import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/helpers/report_helper.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';

void main() {
  testWidgets('a report with no email app says so in the app language', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ReportHelper.reportMessage(
                context,
                sender: 'Bob',
                text: 'Hi',
                timestamp: DateTime.utc(2026, 12, 27),
              ),
              child: const Text('report'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('report'));
    // The platform's answer (no email app here) comes in real time.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Keine E-Mail-App zum Senden der Meldung vorhanden.'),
      findsOneWidget,
    );
  });
}
