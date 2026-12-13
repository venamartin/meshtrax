import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/room_announcement_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/cli_node_fakes.dart';

final _room = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x30 + i)),
  name: 'Hilltop Room',
  type: advTypeRoom,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 12, 13),
);

const _post = 'room.post Gate code changed';

/// Opens the dialog on [radio] and sends "Gate code changed".
Future<void> _send(WidgetTester tester, FakeCliNode radio) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<MeshCoreConnector>.value(
      value: radio,
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => RoomAnnouncementDialog(room: _room),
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
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'Gate code changed');
  await tester.pump();
  await tester.tap(find.text('Send message'));
  await tester.pump();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  testWidgets('the room\'s own reply posts the announcement', (tester) async {
    final radio = FakeCliNode(_room.publicKey, {_post: 'OK'});
    await _send(tester, radio);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(radio.sent, [_post]);
    expect(find.text('Announcement posted'), findsOneWidget);
    expect(find.byType(RoomAnnouncementDialog), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a room post, or a reply with no token, is not the room\'s '
      'answer', (tester) async {
    // The room never answers. A post carrying the command's token, and an
    // untokened CLI reply (a "clock sync" sent elsewhere), arrive while it
    // waits: taken for the answer, either would post it.
    final radio = FakeCliNode(_room.publicKey, {});
    radio.onSent = (command, token) {
      radio.post('${token}OK');
      radio.deliver('OK - clock set: 09:30 - 13/12/2026 UTC');
    };
    await _send(tester, radio);
    // Five tries: 3, 3, 3, 4, then 8 s.
    await tester.pump(const Duration(seconds: 25));
    expect(radio.sent, List.filled(5, _post));
    expect(find.text('Posting the announcement failed'), findsOneWidget);
    expect(find.byType(RoomAnnouncementDialog), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
