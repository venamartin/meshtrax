import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/storage_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/repeater_login_dialog.dart';

import '../helpers/map_fakes.dart';

// Owner, 2026-11-30: "in the repeater login add find in map and ping under
// the mini map. Make sure enough space in the dialog that everything still
// fits. No scrolling."
class _Radio extends MeshCoreConnector {
  _Radio(this.repeater);
  final Contact repeater;

  /// What the repeater answers a login with, 2 s after it goes out: none
  /// when null.
  int? answer;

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
    final code = answer;
    if (code == null) return;
    Timer(
      const Duration(milliseconds: 500),
      () => handleFrameForTest([
        code,
        1,
        ...repeater.publicKey.sublist(0, 6),
        ...[0, 0, 0, 0, 0, 0],
      ]),
    );
  }
}

class _NoDownloads implements PackDownloader {
  @override
  Stream<PackDownload> get updates => const Stream.empty();
  @override
  List<PackDownload> get downloads => const [];
  @override
  Future<void> start(DownloadItem item) async {}
  @override
  Future<void> pause(String packId) async {}
  @override
  Future<void> resume(String packId) async {}
  @override
  Future<void> cancel(String packId) async {}
  @override
  Future<void> finish(String id, {String? error}) async {}
}

Contact _repeater({double? lat, double? lon}) => Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0xA2 + i)),
  name: 'Hilltop',
  type: advTypeRepeater,
  pathLength: 1,
  path: Uint8List.fromList([0x5B, 0x98]),
  pathHashSize: 2,
  latitude: lat,
  longitude: lon,
  lastSeen: DateTime(2026, 11, 30),
);

void main() {
  late Directory tmp;
  late MapPacksService maps;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    tmp = await Directory.systemTemp.createTemp('login');
    maps = MapPacksService(
      manager: PackManager(Directory('${tmp.path}/packs')),
      downloader: _NoDownloads(),
      cacheDir: tmp,
      styles: StyleRegistry(MemoryStyles()),
    );
  });
  tearDown(() => tmp.delete(recursive: true));

  /// The dialog on a phone: 412 wide, and 780 tall once the status and
  /// navigation bars are taken off.
  Future<_Radio> open(
    WidgetTester tester,
    Contact repeater, {
    int? answer,
    void Function(String password)? onLogin,
  }) async {
    tester.view.physicalSize = const Size(412, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final radio = _Radio(repeater)..answer = answer;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ChangeNotifierProvider<MapPacksService>.value(value: maps),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => RepeaterLoginDialog(
                      repeater: repeater,
                      onLogin: (password, _, _) => onLogin?.call(password),
                    ),
                  ),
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

  double scrollLeft(WidgetTester tester) => tester
      .state<ScrollableState>(
        // The dialog's own; the password field has one too.
        find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position
      .maxScrollExtent;

  testWidgets('with a place: Show on map and Ping under the map, and '
      'nothing to scroll', (tester) async {
    await open(tester, _repeater(lat: 37.3, lon: -122.0));
    expect(find.widgetWithText(OutlinedButton, 'Show on map'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Ping'), findsOneWidget);
    expect(
      tester.getSize(find.text('Show on map')).height,
      lessThan(30),
      reason: 'one line, not wrapped in its half',
    );
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(scrollLeft(tester), 0, reason: 'it all fits on a phone');
  });

  testWidgets('without a place: Ping only, and nothing to scroll', (
    tester,
  ) async {
    await open(tester, _repeater());
    expect(find.text('Show on map'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Ping'), findsOneWidget);
    expect(scrollLeft(tester), 0);
  });

  // Review, 2026-12-22: closing the dialog mid-login left the attempts
  // going, floods included, and a late success still saved the password.
  testWidgets('closing the dialog mid-login stops it and saves nothing', (
    tester,
  ) async {
    final hilltop = _repeater();
    final opened = <String>[];
    // Its answer is on the air already when the dialog closes.
    final radio = await open(
      tester,
      hilltop,
      answer: pushCodeLoginSuccess,
      onLogin: opened.add,
    );
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'pw');
    await tester.tap(find.text('Save password'));
    await tester.pump();
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(radio.logins, ['pw']);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.byType(AlertDialog), findsNothing);
    radio.answer = pushCodeLoginSuccess;
    await tester.pump(const Duration(seconds: 10));
    expect(radio.logins, ['pw'], reason: 'no more attempts went out');
    expect(opened, isEmpty);
    expect(await StorageService().getRepeaterPassword(hilltop.publicKeyHex),
        isNull);
    expect(await StorageService().getRepeaterRole(hilltop.publicKeyHex),
        isNull);
  });

  // The owner, 2026-12-16: a repeater with a saved password can log in by
  // itself and go straight to its page, with a moment to cancel. Once a
  // login has given its role, the page opens at once and logs in behind it
  // (test/screens/repeater_hub_auto_login_test.dart); this popup is the
  // first time.
  group('Auto login', () {
    final hilltop = _repeater();
    final key = hilltop.publicKeyHex;

    Future<void> autoLogin() async {
      await StorageService().saveRepeaterPassword(key, 'pw');
      await StorageService().setRepeaterAutoLogin(key, true);
    }

    Checkbox checkbox(WidgetTester tester, String label) => tester.widget(
      find.descendant(
        of: find.widgetWithText(InkWell, label),
        matching: find.byType(Checkbox),
      ),
    );

    testWidgets('logs in by itself with the saved password and opens the '
        'repeater', (tester) async {
      await autoLogin();
      final opened = <String>[];
      final radio = await open(
        tester,
        hilltop,
        answer: pushCodeLoginSuccess,
        onLogin: opened.add,
      );
      expect(find.text('Cancel auto login'), findsOneWidget);
      expect(
        find.text('Logging in with the saved password…\nAttempt 1/5'),
        findsOneWidget,
      );
      expect(find.text('Password'), findsNothing);
      expect(radio.logins, ['pw']);

      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(opened, ['pw']);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('Cancel auto login shows the login, no more attempts go out, '
        'and a login by hand still works', (tester) async {
      await autoLogin();
      final opened = <String>[];
      final radio = await open(tester, hilltop, onLogin: opened.add);
      await tester.tap(find.text('Cancel auto login'));
      await tester.pump();
      expect(find.text('Password'), findsOneWidget);
      expect(checkbox(tester, 'Auto login').value, isTrue);

      await tester.pump(const Duration(seconds: 10));
      expect(radio.logins, ['pw'], reason: 'the ladder stopped');
      expect(opened, isEmpty);

      radio.answer = pushCodeLoginSuccess;
      await tester.tap(find.text('Login'));
      await tester.pump();
      expect(find.text('Attempt 1/5'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(opened, ['pw']);
    });

    testWidgets('a refused auto login shows the login with its error', (
      tester,
    ) async {
      await autoLogin();
      await open(tester, hilltop, answer: pushCodeLoginFail);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('Cancel auto login'), findsNothing);
      expect(find.textContaining('Login failed.'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
    });

    testWidgets('it needs Save password, and is kept for that repeater', (
      tester,
    ) async {
      await open(tester, hilltop);
      expect(checkbox(tester, 'Auto login').onChanged, isNull);

      await tester.tap(find.text('Save password'));
      await tester.pump();
      await tester.tap(find.text('Auto login'));
      await tester.pump();
      expect(checkbox(tester, 'Auto login').value, isTrue);
      expect(await StorageService().getRepeaterAutoLogin(key), isTrue);

      await tester.tap(find.text('Save password'));
      await tester.pump();
      expect(checkbox(tester, 'Auto login').value, isFalse);
      expect(checkbox(tester, 'Auto login').onChanged, isNull);
      expect(await StorageService().getRepeaterAutoLogin(key), isFalse);
    });
  });
}
