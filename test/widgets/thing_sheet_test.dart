import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/widgets/thing_sheet.dart';

void main() {
  Future<void> open(WidgetTester tester, ThingSheet sheet) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    // Android's 3-button navigation bar.
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => sheet,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('the buttons clear the navigation bar', (tester) async {
    await open(
      tester,
      ThingSheet(
        color: Colors.green,
        icon: Icons.router,
        name: 'Hill',
        actions: [
          SheetAction(Icons.visibility_outlined, 'Line of sight', () {}),
          SheetAction(Icons.wifi_tethering, 'Radio reach', () {}),
        ],
      ),
    );
    expect(
      tester.getBottomLeft(find.text('Radio reach')).dy,
      lessThan(915 - 48),
    );
  });

  testWidgets('a warning follows the facts, in the error colour', (
    tester,
  ) async {
    await open(
      tester,
      const ThingSheet(
        color: Colors.orange,
        icon: Icons.person,
        name: 'Bo',
        facts: ['5:25 PM', '3m ago'],
        warning: 'May be old',
      ),
    );
    final rich = tester.widget<Text>(find.textContaining('3m ago'));
    final warning = (rich.textSpan! as TextSpan).children!.single as TextSpan;
    expect(warning.text, ' · May be old');
    expect(
      warning.style!.color,
      Theme.of(tester.element(find.text('Bo'))).colorScheme.error,
    );
  });
}
