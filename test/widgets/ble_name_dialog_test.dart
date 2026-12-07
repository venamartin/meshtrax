import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/widgets/ble_name_dialog.dart';

// Firmware 1.19, `set ble.name`: 31 bytes at most, and none of the
// characters its name check refuses. Empty goes back to the radio's own.
Future<String?> _open(WidgetTester tester, String saved) async {
  String? popped = 'not closed';
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => popped = await showDialog<String>(
            context: context,
            builder: (_) => BleNameDialog(savedName: saved),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return popped;
}

FilledButton _save(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'));

void main() {
  testWidgets('shows the saved name and saves a new one, trimmed',
      (tester) async {
    await _open(tester, 'MeshCore-1A2B3C4D');
    expect(find.text('MeshCore-1A2B3C4D'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Trail radio ');
    await tester.pump();
    expect(_save(tester).onPressed, isNotNull);
  });

  testWidgets('a character the radio refuses can\'t be saved', (tester) async {
    await _open(tester, '');
    for (final bad in ['a:b', 'a,b', 'a[b', 'a]b', r'a\b', 'a?b', 'a*b']) {
      await tester.enterText(find.byType(TextField), bad);
      await tester.pump();
      expect(_save(tester).onPressed, isNull, reason: bad);
    }
    expect(find.text("A name can't have [ ] \\ : , ? or * in it"),
        findsOneWidget);
  });

  testWidgets('31 bytes fit, 32 don\'t, and an accent counts as two',
      (tester) async {
    await _open(tester, '');
    await tester.enterText(find.byType(TextField), 'a' * 31);
    await tester.pump();
    expect(_save(tester).onPressed, isNotNull);

    await tester.enterText(find.byType(TextField), 'a' * 32);
    await tester.pump();
    expect(_save(tester).onPressed, isNull);
    expect(find.text('That name is too long'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '${'a' * 30}é');
    await tester.pump();
    expect(_save(tester).onPressed, isNull);
  });

  testWidgets('empty is allowed: back to the radio\'s own name',
      (tester) async {
    await _open(tester, 'Trail radio');
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(_save(tester).onPressed, isNotNull);
  });
}
