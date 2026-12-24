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
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/storage_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/room_login_dialog.dart';

class _Radio extends MeshCoreConnector {
  _Radio(this.room);
  final Contact room;

  /// What the room answers a login with, 0.5 s after it goes out: none
  /// when null.
  int? answer;

  /// The password of each login sent.
  final logins = <String>[];

  @override
  List<Contact> get contacts => [room];

  @override
  List<Contact> get allContacts => [room];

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
        ...room.publicKey.sublist(0, 6),
        ...[0, 0, 0, 0, 0, 0],
      ]),
    );
  }
}

final _room = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x31 + i)),
  name: 'Basecamp',
  type: advTypeRoom,
  pathLength: 1,
  path: Uint8List.fromList([0x5B, 0x98]),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 22),
);

// Review, 2026-12-22: a room login had no way to stop. Closed, its
// attempts went on, floods included, and a late success still recorded
// the login.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets('closing the dialog mid-login stops it and records nothing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final radio = _Radio(_room);
    final opened = <String>[];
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
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => RoomLoginDialog(
                      room: _room,
                      onLogin: (password, _) => opened.add(password),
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

    await tester.enterText(find.byType(TextField), 'pw');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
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
    expect(await StorageService().getRepeaterPassword(_room.publicKeyHex),
        isNull);
  });
}
