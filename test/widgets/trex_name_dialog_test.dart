import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/widgets/trex_name_dialog.dart';

void main() {
  testWidgets('the name is selected; Save waits for a name', (tester) async {
    String? result = 'not yet';
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await askTrexName(
              context,
              title: 'Rename',
              initial: 'New Trex',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.selection.textInside('New Trex'), 'New Trex');

    await tester.enterText(find.byType(TextField), '  ');
    await tester.pump();
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await tester.enterText(find.byType(TextField), ' Ridge road ');
    await tester.pump();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(result, 'Ridge road');
  });
}
