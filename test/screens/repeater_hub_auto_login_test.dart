import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/screens/repeater_hub_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/storage_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

// The owner, 2026-12-17: a repeater that has been logged into answers
// without a new login ("I think it behaves like a room server"). It does:
// it keeps an admin login across restarts (firmware 1.9 and later) and a
// guest or read-only one until it restarts. So with Auto login its page
// opens at once, and the login runs behind it to show it can be reached
// ("How does it know it is connected? What if the path is wrong, how would
// I set it?").
class _Radio extends MeshCoreConnector {
  _Radio(this.repeater);
  final Contact repeater;

  /// The role the repeater answers a login with, half a second after it
  /// goes out: none when null.
  int? role;

  /// The password of each login sent.
  final logins = <String>[];

  @override
  List<Contact> get contacts => [repeater];

  @override
  List<Contact> get allContacts => [repeater];

  @override
  bool get isConnected => true;

  @override
  List<PathSelection> planRequestAttempts(
    Contact contact,
    int attempts, {
    bool floodOnly = false,
  }) => List.filled(attempts, const PathSelection.flood(1));

  // Each attempt waits 1 s.
  @override
  int calculateRoundTripTimeout({
    required int pathLength,
    int messageBytes = 100,
    Contact? contact,
  }) => 1000;

  @override
  Future<void> sendOnRoute(
    Contact contact,
    PathSelection selection,
    Future<void> Function() send,
  ) => send();

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (data[0] != cmdSendLogin) return;
    logins.add(utf8.decode(data.sublist(33, data.length - 1)));
    final given = role;
    if (given == null) return;
    Timer(
      const Duration(milliseconds: 500),
      () => handleFrameForTest([
        pushCodeLoginSuccess,
        given == 3 ? 1 : 0,
        ...repeater.publicKey.sublist(0, 6),
        ...[0, 0, 0, 0],
        given,
        0,
      ]),
    );
  }
}

final _hilltop = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0xA2 + i)),
  name: 'Hilltop',
  type: advTypeRepeater,
  pathLength: 1,
  path: Uint8List.fromList([0x5B, 0x98]),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 17),
);

final _key = _hilltop.publicKeyHex;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  /// The repeater's password saved with Auto login on, and the role an
  /// earlier login gave, if any.
  Future<void> saved({int? role}) async {
    final storage = StorageService();
    await storage.saveRepeaterPassword(_key, 'pw');
    await storage.setRepeaterAutoLogin(_key, true);
    if (role != null) await storage.setRepeaterRole(_key, role);
  }

  /// Opens the repeater as the Repeaters list does, on a phone.
  Future<_Radio> open(WidgetTester tester, {int? answer}) async {
    tester.view.physicalSize = const Size(412, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final radio = _Radio(_hilltop)..role = answer;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => RepeaterHubScreen.open(context, _hilltop),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    return radio;
  }

  testWidgets('opens at once as admin, logs in behind the page, and shows '
      'that it answered', (tester) async {
    await saved(role: 3);
    final radio = await open(tester, answer: 3);
    expect(find.byType(AlertDialog), findsNothing, reason: 'no login popup');
    expect(find.text('Repeater Management'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget, reason: 'tools at once');
    expect(find.text('Logging in… 1/5'), findsOneWidget);
    expect(radio.logins, ['pw']);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Logged in'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Routing'), findsOneWidget);
    expect(radio.logins, ['pw'], reason: 'one login');
  });

  testWidgets('no answer says so, with Retry beside Routing', (tester) async {
    await saved(role: 3);
    final radio = await open(tester);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pump();
    expect(find.text('No answer'), findsOneWidget);
    expect(radio.logins, hasLength(5));
    expect(find.text('Settings'), findsOneWidget, reason: 'still usable');

    radio.role = 3;
    await tester.tap(find.widgetWithText(OutlinedButton, 'Retry'));
    await tester.pump();
    expect(find.text('Logging in… 1/5'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Logged in'), findsOneWidget);
    expect(radio.logins, hasLength(6));
  });

  testWidgets('a different role from the login changes the page and is '
      'kept', (tester) async {
    await saved(role: 3);
    await open(tester, answer: 0);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Logged in'), findsOneWidget);
    expect(find.text('Repeater Information'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
    expect(await StorageService().getRepeaterRole(_key), 0);
  });

  testWidgets('with no role kept yet, the login popup logs in first, and '
      'the role is kept for next time', (tester) async {
    await saved();
    await open(tester, answer: 3);
    expect(find.text('Cancel auto login'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Repeater Management'), findsOneWidget);
    expect(find.text('Logged in'), findsNothing, reason: 'no login behind');
    expect(await StorageService().getRepeaterRole(_key), 3);
  });

  testWidgets('the key opens the login form, not the auto login', (
    tester,
  ) async {
    await saved(role: 3);
    final radio = await open(tester, answer: 3);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('Login'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Auto login'), findsOneWidget);
    expect(find.text('Cancel auto login'), findsNothing);
    expect(radio.logins, ['pw'], reason: 'nothing more sent');
  });
}
