import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/widgets/ble_pin_dialog.dart';

class _FakeConnector extends MeshCoreConnector {
  _FakeConnector({this.pin = 0, this.accept = true});

  int pin;
  final bool accept;
  final saved = <int>[];
  int reboots = 0;

  @override
  int? get blePin => pin;

  @override
  Future<bool> setBlePin(int pin) async {
    saved.add(pin);
    if (accept) this.pin = pin;
    return accept;
  }

  @override
  Future<void> rebootDevice() async => reboots++;
}

Future<void> _open(WidgetTester tester, _FakeConnector connector) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showBlePinDialog(context, connector),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

bool _saveEnabled(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

bool? _chosenFixed(WidgetTester tester) =>
    tester.widget<RadioGroup<bool>>(find.byType(RadioGroup<bool>)).groupValue;

void main() {
  testWidgets('no PIN saved: the default is chosen and Save keeps it', (
    tester,
  ) async {
    final connector = _FakeConnector();
    await _open(tester, connector);

    expect(_chosenFixed(tester), isFalse);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(connector.saved, [0]);
  });

  testWidgets('a fixed PIN needs 6 digits, not starting with 0', (
    tester,
  ) async {
    final connector = _FakeConnector();
    await _open(tester, connector);

    await tester.tap(find.text('Fixed PIN'));
    await tester.pump();
    expect(_saveEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField), '48291');
    await tester.pump();
    expect(_saveEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField), '082913');
    await tester.pump();
    expect(find.text("Can't start with 0"), findsOneWidget);
    expect(_saveEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField), '');
    await tester.enterText(find.byType(TextField), '48a2913x7');
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '482913',
      reason: 'digits only, at most 6',
    );
    expect(_saveEnabled(tester), isTrue);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(connector.saved, [482913]);
    expect(
      find.text('PIN saved. The radio uses it after a reboot.'),
      findsOneWidget,
    );
  });

  testWidgets('a saved PIN shows, and the default can come back', (
    tester,
  ) async {
    final connector = _FakeConnector(pin: 482913);
    await _open(tester, connector);

    expect(_chosenFixed(tester), isTrue);
    expect(find.text('482913'), findsOneWidget);

    await tester.tap(find.text("Radio's default"));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(connector.saved, [0]);
  });

  testWidgets('Reboot in the snack bar restarts the radio', (tester) async {
    final connector = _FakeConnector();
    await _open(tester, connector);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reboot'));
    await tester.pumpAndSettle();

    expect(connector.reboots, 1);
  });

  testWidgets('a refused PIN says so and offers no reboot', (tester) async {
    final connector = _FakeConnector(accept: false);
    await _open(tester, connector);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't save the PIN"), findsOneWidget);
    expect(find.text('Reboot'), findsNothing);
  });

  testWidgets('Cancel saves nothing', (tester) async {
    final connector = _FakeConnector();
    await _open(tester, connector);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(connector.saved, isEmpty);
  });
}
