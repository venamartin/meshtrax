import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/map_focus.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/screens/trex_preview_screen.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/trex_mesh.dart';
import 'package:meshtrax/services/trex_store.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/trex_message_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxtrex/traxtrex.dart';

void main() {
  late Directory tmp;
  late TrexStore store;
  late TrexMesh mesh;
  late Trex mine;
  late int packets;
  late UiViewStateService view;

  // On real time: database calls don't finish inside a widget test's fake
  // clock.
  setUp(() async {
    AppDatabase.useInMemoryForTesting();
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    view = UiViewStateService();
    store = TrexStore();
    await store.load();
    // A line with more points than go over the radio: what is sent is
    // thinned, so it is not the line I keep.
    const perM = 1 / 111195.0;
    mine = (await store.addLine(
      'Ridge road',
      TrexLine([
        [
          for (var m = 0.0; m <= 6000; m += 20)
            (lat: 36.4 + 200 * sin(m / 500) * perM, lon: -116.8 + m * perM),
        ],
      ]),
      const [],
      source: TrexSource.gpx,
    ))!;
    tmp = Directory.systemTemp.createTempSync('trexcard');
    mesh = TrexMesh(
      MeshCoreConnector(),
      shares: TrexShareStore(folder: () async => tmp),
    );
    final share = TrexMesh.bodiesFor(mine);
    packets = share.packets;
    await mesh.shares.save('out', share.bodies, from: mine.id);
    await mesh.shares.save('in', share.bodies);
    await mesh.shares.load('out');
    await mesh.shares.load('in');
  });

  tearDown(() {
    TrexMesh.sending.value = {};
    tmp.deleteSync(recursive: true);
  });

  Future<void> show(WidgetTester tester, String row, {bool trip = false}) =>
      tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider.value(value: mesh),
            ChangeNotifierProvider.value(value: store),
            ChangeNotifierProvider.value(value: view),
            ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TrexMessageCard(
                messageId: row,
                senderName: 'Me',
                tripChannel: trip,
              ),
            ),
          ),
        ),
      );

  testWidgets('my Trex going out says where its packets are, and no more', (
    tester,
  ) async {
    TrexMesh.sending.value = {'out': TrexSendState(1, packets)};
    await show(tester, 'out', trip: true);
    await tester.pumpAndSettle();
    expect(find.text('Packet 1 of $packets'), findsOneWidget);
    expect(find.text('Follow'), findsNothing);
    expect(find.text('Open'), findsNothing);
  });

  testWidgets('once it has gone, my card is the one the others get', (
    tester,
  ) async {
    TrexMesh.sending.value = {'out': TrexSendState(1, packets)};
    await show(tester, 'out', trip: true);
    await tester.pumpAndSettle();
    TrexMesh.sending.value = {};
    await tester.pumpAndSettle();
    expect(find.textContaining('Packet'), findsNothing);
    expect(find.text('For the trip: follow it together'), findsOneWidget);
    expect(find.text('Follow'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget, reason: 'it is mine already');
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('Follow on my card follows my own Trex, not a copy of what '
      'was sent', (tester) async {
    await show(tester, 'out', trip: true);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Follow'));
      for (var i = 0; i < 300 && store.active == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pump();
    expect(store.active?.id, mine.id);
    expect(store.all, hasLength(1));
    expect(find.text('Follow'), findsNothing, reason: 'followed now');
  });

  testWidgets('off the trip channel my card offers Open, as theirs does', (
    tester,
  ) async {
    await show(tester, 'out');
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Follow'), findsNothing);
  });

  testWidgets('Open on a Trex I keep shows it on the map itself, to follow', (
    tester,
  ) async {
    await show(tester, 'out');
    await tester.pumpAndSettle();
    // The map this chat is over, as MapScreen.show finds it.
    MapFocus? shown;
    final route = ModalRoute.of(tester.element(find.byType(TrexMessageCard)))!;
    view.openMaps[route] = (focus) => shown = focus;
    await tester.tap(find.text('Open'));
    await tester.pump();
    expect(shown, isA<MapFocusTrex>());
    expect((shown! as MapFocusTrex).id, mine.id);
    expect(find.byType(TrexPreviewScreen), findsNothing);
  });

  testWidgets('one that came in and is not kept offers Save', (tester) async {
    await show(tester, 'in');
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
  });
}
