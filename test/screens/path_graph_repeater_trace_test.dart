import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_graph/path_graph.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/screens/path_graph_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

// Owner, 2026-11-29: "In Pathfinder, when a repeater is chosen, can we add
// a trace route button for it. Then we use our own information to create
// the route." Out on Pathfinder's best route to the repeater, back on its
// best route back; with no route, a path typed by hand.
class _Connector extends MeshCoreConnector {
  _Connector(this.list);
  final List<Contact> list;

  @override
  String get selfPublicKeyHex => 'ab' * 32;

  @override
  int get pathHashByteWidth => 2;

  @override
  List<Contact> get contacts => list;

  @override
  List<Contact> get allContacts => list;
}

Contact _contact(int first, String name, int type) => Contact(
      publicKey: Uint8List.fromList([first, 0x77, ...List.filled(30, 0x11)]),
      name: name,
      type: type,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 2,
      lastSeen: DateTime(2026, 10, 14),
    );

void main() {
  final room = _contact(0x3F, 'HARBOUR ROOM', advTypeRoom);
  final hill = _contact(0xA2, 'HILL REPEATER', advTypeRepeater);

  late PathGraphService service;
  late _Connector connector;
  late AppSettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  Future<void> pump(WidgetTester tester, String target) async {
    await tester.runAsync(() async {
      settings = AppSettingsService();
      await settings.loadSettings();
      connector = _Connector([room, hill]);
      service = PathGraphService();
      await service.start(connector, database: NativeDatabase.memory());
      final graph = service.graph!;
      graph.ingestNode('3F77', name: 'HARBOUR ROOM', pubkey: room.publicKeyHex);
      graph.ingestNode('A277', name: 'HILL REPEATER', pubkey: hill.publicKeyHex);
      // A277 hears me, proven; BEEF is heard past it, and back from it.
      graph.reportSendResult(Uint8List.fromList([0xA2, 0x77]), true);
      for (var i = 0; i < 20; i++) {
        graph.observePath(Uint8List.fromList([0xA2, 0x77, 0xBE, 0xEF]), 2,
            const ObservationOrigin.anonymous(),
            lastHopHeard: false, messageId: 'out$i');
        graph.observePath(Uint8List.fromList([0xBE, 0xEF, 0xA2, 0x77]), 2,
            const ObservationOrigin.anonymous(),
            messageId: 'back$i');
      }
      // 1000 hears me too, and is known only as a hop: no contact record.
      graph.ingestNode('1000');
      graph.reportSendResult(Uint8List.fromList([0x10, 0x00]), true);
      // C0DE is known only as a name: nothing leads to it.
      graph.ingestNode('C0DE');
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
        ChangeNotifierProvider<PathGraphService>.value(value: service),
        ChangeNotifierProvider<AppSettingsService>.value(value: settings),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: PathGraphScreen(initialTargetKey: target),
      ),
    ));
    await tester.pump();
  }

  Future<void> stop(WidgetTester tester) =>
      tester.runAsync(() => service.stop());

  testWidgets('a repeater Pathfinder has a route to: Trace, out and back by '
      "Pathfinder's own routes", (tester) async {
    await pump(tester, '1000');
    expect(find.widgetWithText(OutlinedButton, 'Trace'), findsOneWidget);
    expect(
        find.textContaining("Trace goes out on Pathfinder's best route"),
        findsOneWidget);
    expect(find.textContaining('no contact record'), findsOneWidget,
        reason: 'known only as a hop, and traced all the same');
    expect(find.text('Trace a path I type'), findsNothing);
    await stop(tester);
  });

  testWidgets('a repeater that is a contact gets the button too', (
    tester,
  ) async {
    await pump(tester, hill.publicKeyHex);
    expect(find.widgetWithText(OutlinedButton, 'Trace'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('no route to it: a path typed by hand, starting with its code',
      (tester) async {
    await pump(tester, 'C0DE');
    expect(find.widgetWithText(OutlinedButton, 'Trace'), findsNothing);
    expect(find.textContaining('Pathfinder has no route to C0DE'),
        findsOneWidget);
    await tester.tap(find.text('Trace a path I type'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'C0DE'), findsOneWidget,
        reason: 'the box for a path, with the repeater in it');
    await stop(tester);
  });

  testWidgets('the sheet of a repeater tapped in the table has the button '
      'too', (tester) async {
    await pump(tester, '3F77');
    expect(find.widgetWithText(OutlinedButton, 'Trace'), findsNothing);
    await tester.tap(find.text('A277').first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'Trace'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('a room is not traced to: only a repeater turns a trace round',
      (tester) async {
    await pump(tester, '3F77');
    expect(find.widgetWithText(OutlinedButton, 'Trace'), findsNothing);
    expect(find.text('Trace a path I type'), findsNothing);
    await stop(tester);
  });
}
