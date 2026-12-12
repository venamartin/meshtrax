import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/helpers/date_time_helper.dart';
import 'package:meshtrax/helpers/structured_message.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/structured_message_card.dart';

void main() {
  final systemFormats = DateTimeHelper.systemFormats;
  setUp(() async {
    DateTimeHelper.systemFormats = () => null;
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });
  tearDown(() => DateTimeHelper.systemFormats = systemFormats);

  final event = EventMessage(
    title: 'Net night',
    when: EventWhen(
      start: DateTime(2026, 11, 18, 19),
      end: DateTime(2026, 11, 18, 20),
    ),
  );

  Future<void> show(WidgetTester tester, DateTime now) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: AppSettingsService(),
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: StructuredMessageCard(
              message: event,
              textScale: 1,
              now: now,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a coming event shows whole, with Add to calendar', (
    tester,
  ) async {
    await show(tester, DateTime(2026, 11, 18, 12));
    expect(find.text('Net night'), findsOneWidget);
    expect(find.text('Add to calendar'), findsOneWidget);
    expect(find.byIcon(Icons.expand_more), findsNothing);
  });

  testWidgets('a past event folds to one grey line that opens on a tap', (
    tester,
  ) async {
    await show(tester, DateTime(2026, 11, 18, 21));
    expect(find.text('Net night · Past'), findsOneWidget);
    expect(find.byType(ColorFiltered), findsOneWidget);
    expect(find.text('Add to calendar'), findsNothing);

    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pump();
    expect(find.text('Net night'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.expand_less));
    await tester.pump();
    expect(find.text('Net night · Past'), findsOneWidget);
  });
}
