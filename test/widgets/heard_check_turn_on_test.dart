import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxheard/traxheard.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/heard_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/heard_check_settings.dart';

// The owner, 2026-12-31: the health check suggests "Check sends with
// observers". Its Fix and the switch in App settings switch it on the same
// way (turnOnHeardCheck).
void main() {
  Future<void> pump(
    WidgetTester tester,
    WidgetBuilder body, {
    String server = '',
  }) async {
    SharedPreferences.setMockInitialValues({
      if (server.isNotEmpty) 'heard_check_server': server,
    });
    PrefsManager.reset();
    await PrefsManager.initialize();
    final radio = MeshCoreConnector();
    addTearDown(radio.dispose);
    HeardService.resetForTesting();
    HeardService.instance.attach(radio);
    addTearDown(HeardService.resetForTesting);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: Builder(builder: body)),
      ),
    );
  }

  Future<void> turnOn(WidgetTester tester, {String server = ''}) async {
    await pump(
      tester,
      (context) => TextButton(
        onPressed: () => turnOnHeardCheck(context),
        child: const Text('turn on'),
      ),
      server: server,
    );
    await tester.tap(find.text('turn on'));
    await tester.pumpAndSettle();
  }

  testWidgets('with a server saved it goes on at once', (tester) async {
    await turnOn(tester, server: knownServers.first.address);
    expect(find.byType(HeardServerDialog), findsNothing);
    expect(HeardService.instance.enabled, isTrue);
  });

  testWidgets('with no server it asks for one, and Cancel leaves it off', (
    tester,
  ) async {
    await turnOn(tester);
    expect(find.byType(HeardServerDialog), findsOneWidget);
    expect(HeardService.instance.enabled, isFalse);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(HeardServerDialog), findsNothing);
    expect(HeardService.instance.enabled, isFalse);
    expect(HeardService.instance.server, isEmpty);
  });

  testWidgets('with no server it goes on once one is saved', (tester) async {
    await turnOn(tester);

    // A test reaches no server, so the first one in the list doesn't answer.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('No answer from this address'), findsOneWidget);
    expect(HeardService.instance.enabled, isFalse);

    await tester.tap(find.text('Save anyway'));
    await tester.pumpAndSettle();
    expect(find.byType(HeardServerDialog), findsNothing);
    expect(HeardService.instance.server, knownServers.first.address);
    expect(HeardService.instance.enabled, isTrue);
  });

  testWidgets('the switch in App settings turns it on and off', (tester) async {
    await pump(
      tester,
      (_) => const HeardCheckSettings(),
      server: knownServers.first.address,
    );
    final theSwitch = find.text('Check sends with observers');

    await tester.tap(theSwitch);
    await tester.pumpAndSettle();
    expect(HeardService.instance.enabled, isTrue);
    expect(find.text('Observer server'), findsOneWidget);

    await tester.tap(theSwitch);
    await tester.pumpAndSettle();
    expect(HeardService.instance.enabled, isFalse);
    expect(find.text('Observer server'), findsNothing);
  });

  testWidgets('the switch asks for a server when none is saved', (
    tester,
  ) async {
    await pump(tester, (_) => const HeardCheckSettings());

    await tester.tap(find.text('Check sends with observers'));
    await tester.pumpAndSettle();
    expect(find.byType(HeardServerDialog), findsOneWidget);
    expect(HeardService.instance.enabled, isFalse);
  });
}
