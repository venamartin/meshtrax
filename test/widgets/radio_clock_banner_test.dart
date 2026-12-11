import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/widgets/connection_status_banner.dart';

class _Connector extends MeshCoreConnector {
  _Connector(this.warning);

  Duration? warning;
  var closed = false;

  @override
  bool get isConnected => true;

  @override
  Duration? get deviceClockWarning => closed ? null : warning;

  @override
  void closeDeviceClockWarning() {
    closed = true;
    notifyListeners();
  }
}

void main() {
  Future<void> show(WidgetTester tester, _Connector connector) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListenableBuilder(
              listenable: connector,
              builder: (context, _) =>
                  ConnectionStatusBanner.forRadio(context, connector) ??
                  const SizedBox.shrink(),
            ),
          ),
        ),
      );

  testWidgets('a fast radio clock shows how fast, and a tap says what to do', (
    tester,
  ) async {
    await show(
      tester,
      _Connector(const Duration(hours: 7, minutes: 36, seconds: 20)),
    );
    expect(
      find.text('Radio clock is 7 h 36 min fast. Tap for how to fix it.'),
      findsOneWidget,
    );

    await tester.tap(find.textContaining('Radio clock is'));
    await tester.pumpAndSettle();
    expect(find.text('Radio clock is fast'), findsOneWidget);
    expect(find.textContaining('turn the radio fully off'), findsOneWidget);
    expect(find.textContaining('for up to 7 h 36 min'), findsOneWidget);
    expect(find.textContaining('a fast clock stays fast'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Radio clock is fast'), findsNothing);
  });

  testWidgets('its X closes it', (tester) async {
    final connector = _Connector(const Duration(days: 400));
    await show(tester, connector);
    expect(find.textContaining('400 days fast'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    // The connector gathers its change notices before passing them on.
    await tester.pump(const Duration(seconds: 1));
    expect(connector.closed, isTrue);
    expect(find.textContaining('Radio clock is'), findsNothing);
  });

  testWidgets('nothing while the clock is right', (tester) async {
    await show(tester, _Connector(null));
    expect(find.textContaining('Radio clock'), findsNothing);
  });
}
