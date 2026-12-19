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
import 'package:meshtrax/widgets/key_clash.dart';

// Owner, 2026-12-18: contacts on the radio that share the first six bytes
// of their keys get a warning, and the others can be removed on a tap.
// Made-up names and keys.
Contact _contact(
  List<int> start,
  int tail,
  String name, {
  bool favourite = false,
  int heardHour = 9,
}) => Contact(
  publicKey: Uint8List.fromList([
    ...start,
    for (var i = start.length; i < 32; i++) (tail + i) & 0xFF,
  ]),
  name: name,
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 12, 2, heardHour),
  flags: favourite ? contactFlagFavorite : 0,
);

const _start = [0x5A, 0x11, 0x22, 0x33, 0x44, 0x55];
final _ann = _contact(_start, 0x01, 'Ann');
final _bo = _contact(_start, 0x80, 'Bo');
final _eve = _contact(_start, 0xC0, 'Eve');
final _cy = _contact([0x7C, 0x01, 0x02, 0x03, 0x04, 0x05], 0x01, 'Cy');

class _Radio extends MeshCoreConnector {
  List<Contact> onRadio;
  Map<String, DateTime> sentTo = const {};
  bool connected = true;
  bool answers = true;
  bool autoAdds = false;
  final removed = <Contact>[];

  _Radio(this.onRadio);

  @override
  bool get isConnected => connected;

  @override
  List<Contact> get allContacts => onRadio;

  @override
  List<List<Contact>> get keyClashes {
    final left = [_ann, _bo, _eve].where(onRadio.contains).toList();
    return left.length > 1 ? [left] : const [];
  }

  @override
  Future<Map<String, DateTime>> lastSentTo(Iterable<Contact> contacts) async =>
      sentTo;

  @override
  Future<bool> removeContact(Contact contact) async {
    if (!answers) return false;
    removed.add(contact);
    onRadio = [...onRadio]..remove(contact);
    notifyListeners();
    return true;
  }

  @override
  bool radioAutoAdds(int type) => autoAdds;

  @override
  bool runsMeshTrax(String contactKeyHex) => contactKeyHex == _bo.publicKeyHex;

  @override
  DateTime heardAt(Contact c) => c.lastSeen;
}

Future<(_Radio, AppSettingsService)> _pump(
  WidgetTester tester,
  List<Contact> onRadio, {
  Map<String, DateTime> sentTo = const {},
}) async {
  final radio = _Radio(onRadio)..sentTo = sentTo;
  final settings = AppSettingsService();
  addTearDown(radio.dispose);
  tester.view.physicalSize = const Size(412, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
        ChangeNotifierProvider.value(value: settings),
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
  return (radio, settings);
}

const _strip = '3 contacts on the radio share a key start';
const _remove = 'Remove the others from the radio';

Finder _inSheet(Finder f) =>
    find.descendant(of: find.byType(BottomSheet), matching: f);

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.text(_strip));
  await tester.pumpAndSettle();
}

String? _kept(WidgetTester tester) => tester
    .widget<RadioGroup<String>>(find.byType(RadioGroup<String>))
    .groupValue;

bool _removeEnabled(WidgetTester tester) => tester
    .widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text(_remove),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    )
    .enabled;

Future<void> _removeOthers(
  WidgetTester tester, {
  String answer = 'Remove',
}) async {
  await tester.tap(find.text(_remove));
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(of: find.byType(AlertDialog), matching: find.text(answer)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  group('the contacts list', () {
    testWidgets('has no strip with no clash', (tester) async {
      await _pump(tester, [_ann, _cy]);

      expect(find.textContaining('share a key start'), findsNothing);
    });

    testWidgets('counts the contacts that clash in a strip on top', (
      tester,
    ) async {
      await _pump(tester, [_cy, _ann, _bo, _eve]);

      expect(find.text(_strip), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(_strip)).dy,
        lessThan(tester.getTopLeft(find.text('Cy')).dy),
      );
    });

    testWidgets("a clashing contact's own menu names the others", (
      tester,
    ) async {
      await _pump(tester, [_cy, _ann, _bo, _eve]);

      await tester.longPress(find.text('Ann'));
      await tester.pumpAndSettle();

      expect(
        _inSheet(
          find.textContaining('Key clash with Bo, Eve', findRichText: true),
        ),
        findsOneWidget,
      );
    });

    testWidgets("one not in the clash has no warning", (tester) async {
      await _pump(tester, [_cy, _ann, _bo, _eve]);

      await tester.longPress(find.text('Cy'));
      await tester.pumpAndSettle();

      expect(
        _inSheet(find.textContaining('Key clash', findRichText: true)),
        findsNothing,
      );
    });
  });

  group('the key clash sheet', () {
    testWidgets('shows the shared start, the risk and a row each, the one '
        'last messaged picked', (tester) async {
      await _pump(
        tester,
        [_cy, _ann, _bo, _eve],
        sentTo: {_bo.publicKeyHex: DateTime(2026, 12, 14, 15, 5)},
      );

      await _openSheet(tester);

      expect(_inSheet(find.text('Key clash on the radio')), findsOneWidget);
      expect(
        _inSheet(
          find.text(
            '5a1122334455 · Standard DMs may go to the wrong one or show in '
            'the wrong chat',
            findRichText: true,
          ),
        ),
        findsOneWidget,
      );
      for (final name in ['Ann', 'Bo', 'Eve']) {
        expect(_inSheet(find.text(name)), findsOneWidget);
      }
      expect(_inSheet(find.text('Cy')), findsNothing);
      expect(_kept(tester), _bo.publicKeyHex);
      expect(_inSheet(find.textContaining('Messaged 12/14')), findsOneWidget);
      expect(_inSheet(find.text('Never messaged · Flood')), findsNWidgets(2));
    });

    testWidgets('removes all but the picked one from the radio, on a yes', (
      tester,
    ) async {
      final (radio, settings) = await _pump(
        tester,
        [_cy, _ann, _bo, _eve],
        sentTo: {_bo.publicKeyHex: DateTime(2026, 12, 14)},
      );
      await settings.pinChat('contact:${_ann.publicKeyHex}');
      await _openSheet(tester);

      await tester.tap(find.text(_remove));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Remove Ann, Eve from the radio? Your chats with them are deleted '
          'too.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();

      expect(radio.removed, [_ann, _eve]);
      expect(settings.settings.pinnedChats, isEmpty);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(_strip), findsNothing);
    });

    testWidgets('keeps the row tapped instead', (tester) async {
      final (radio, _) = await _pump(
        tester,
        [_cy, _ann, _bo, _eve],
        sentTo: {_bo.publicKeyHex: DateTime(2026, 12, 14)},
      );
      await _openSheet(tester);

      await tester.tap(_inSheet(find.text('Eve')));
      await tester.pumpAndSettle();
      expect(_kept(tester), _eve.publicKeyHex);
      await _removeOthers(tester);

      expect(radio.removed, [_ann, _bo]);
    });

    testWidgets('Cancel removes nothing', (tester) async {
      final (radio, _) = await _pump(tester, [_ann, _bo, _eve]);
      await _openSheet(tester);

      await _removeOthers(tester, answer: 'Cancel');

      expect(radio.removed, isEmpty);
      expect(find.text('Key clash on the radio'), findsOneWidget);
    });

    testWidgets('says when the radio would save them again by itself', (
      tester,
    ) async {
      final (radio, _) = await _pump(tester, [_ann, _bo, _eve]);
      radio.autoAdds = true;
      await _openSheet(tester);

      await tester.tap(find.text(_remove));
      await tester.pumpAndSettle();

      expect(find.textContaining('comes back the next time'), findsOneWidget);
    });

    testWidgets('with no radio the button is off', (tester) async {
      final (radio, _) = await _pump(tester, [_ann, _bo, _eve]);
      radio.connected = false;
      await _openSheet(tester);

      expect(_removeEnabled(tester), isFalse);
    });

    testWidgets('says so when the radio does not answer', (tester) async {
      final (radio, _) = await _pump(tester, [_ann, _bo, _eve]);
      radio.answers = false;
      await _openSheet(tester);

      await _removeOthers(tester);

      expect(find.text('Failed to delete Bo, Eve.'), findsOneWidget);
      expect(find.text(_strip), findsOneWidget);
    });
  });

  group('the one kept', () {
    final sent = {_ann.publicKeyHex: DateTime(2026, 12, 1)};
    DateTime heard(Contact c) => c.lastSeen;

    test('is the one last messaged, over a favourite', () {
      final fave = _contact(_start, 0x80, 'Bo', favourite: true);
      expect(keyClashKeeper([fave, _ann], sent, heard), _ann);
    });

    test('with none messaged, a favourite', () {
      final fave = _contact(_start, 0x80, 'Bo', favourite: true);
      expect(keyClashKeeper([_ann, fave], const {}, heard), fave);
    });

    test('with neither, the one heard last', () {
      final late = _contact(_start, 0xC0, 'Eve', heardHour: 20);
      expect(keyClashKeeper([_ann, late, _bo], const {}, heard), late);
    });
  });
}
