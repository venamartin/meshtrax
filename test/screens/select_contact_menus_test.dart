import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/screens/new_chat_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/icon_help.dart';

// Owner, 2026-12-02: the + menu's contact menus get the app's look too
// (look only, no Pin there).
Contact _contact(int seed, String name, {bool active = true}) => Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => seed + i)),
  name: name,
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 12, 2, 9),
  isActive: active,
);

final _ana = _contact(0x11, 'Ana');
final _cal = _contact(0x31, 'Cal', active: false);

class _Radio extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  List<Contact> get allContacts => [_ana, _cal];

  @override
  DateTime heardAt(Contact c) => DateTime(2026, 12, 2, 9);
}

Future<void> _pump(WidgetTester tester) async {
  final radio = _Radio();
  addTearDown(radio.dispose);
  tester.view.physicalSize = const Size(412, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
        ChangeNotifierProvider.value(value: AppSettingsService()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const NewChatScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _inSheet(Finder f) =>
    find.descendant(of: find.byType(BottomSheet), matching: f);

void _expectLook(WidgetTester tester, String facts, String delete) {
  expect(_inSheet(find.text(facts, findRichText: true)), findsOneWidget);
  expect(_inSheet(find.text('Cancel')), findsNothing);
  expect(_inSheet(find.text('Pin')), findsNothing);
  expect(_inSheet(find.byType(Divider)), findsOneWidget);
  expect(
    tester.getTopLeft(_inSheet(find.byType(Divider))).dy,
    lessThan(tester.getTopLeft(_inSheet(find.text(delete))).dy),
  );
  expect(
    tester.widget<Text>(_inSheet(find.text(delete))).style?.color,
    Colors.red,
  );
}

/// Opens [title]'s long-press menu on a short screen with Android's
/// 3-button bar (48 px) and scrolls it to the end: [last] must end above
/// the bar.
Future<void> _expectAboveNavBar(
  WidgetTester tester,
  String title,
  String last,
) async {
  tester.view.physicalSize = const Size(412, 640);
  tester.view.padding = const FakeViewPadding(bottom: 48);
  addTearDown(tester.view.resetPadding);
  await tester.pumpAndSettle();
  await tester.longPress(find.text(title));
  await tester.pumpAndSettle();
  final scroll = tester.state<ScrollableState>(
    find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(Scrollable),
    ),
  );
  scroll.position.jumpTo(scroll.position.maxScrollExtent);
  await tester.pump();
  expect(
    tester.getRect(find.widgetWithText(ListTile, last)).bottom,
    lessThanOrEqualTo(640 - 48),
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({LocationButtonNote.prefKey: true});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets(
    "a saved contact's menu has a header and Delete after a divider",
    (tester) async {
      await _pump(tester);

      await tester.longPress(find.text('Ana'));
      await tester.pumpAndSettle();

      expect(_inSheet(find.text('Ana')), findsOneWidget);
      _expectLook(tester, 'Person', 'Delete Contact');
    },
  );

  testWidgets("a discovered contact's menu says Discovered and Delete is red", (
    tester,
  ) async {
    await _pump(tester);

    await tester.longPress(find.text('Cal'));
    await tester.pumpAndSettle();

    expect(_inSheet(find.text('Cal')), findsOneWidget);
    _expectLook(tester, 'Person · Discovered', 'Delete Discovered Contact');
  });

  // Owner, 2026-12-02: "Make sure none of these drag handle menus hide
  // behind the ||| 0 <".
  for (final (title, last) in [
    ('Ana', 'Delete Contact'),
    ('Cal', 'Delete Discovered Contact'),
  ]) {
    testWidgets("$title's menu ends above the 3-button bar", (tester) async {
      await _pump(tester);
      await _expectAboveNavBar(tester, title, last);
    });
  }
}
