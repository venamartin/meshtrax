import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/link_handler.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Radio extends MeshCoreConnector {
  final imported = <Contact>[];
  List<Contact> saved = const [];
  List<Contact> heard = const [];

  @override
  bool get isConnected => true;

  @override
  List<Contact> get contacts => saved;

  @override
  List<Contact> get discoveredContacts => heard;

  @override
  Future<bool> importDiscoveredContact(
    Contact contact, {
    int? lastAdvertEpochSeconds,
  }) async {
    imported.add(contact);
    return true;
  }
}

final _key = 'cd' * 32;

// Review, 2026-12-22: a tapped link that carries a contact asks first, as a
// channel link does.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  Future<_Radio> tapLink(
    WidgetTester tester,
    String url, {
    List<Contact> saved = const [],
    List<Contact> heard = const [],
    bool meshCoreLink = false,
  }) async {
    final radio = _Radio()
      ..saved = saved
      ..heard = heard;
    addTearDown(radio.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<MeshCoreConnector>.value(
        value: radio,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => meshCoreLink
                    ? LinkHandler.handleMeshCoreLink(context, url)
                    : LinkHandler.handleLinkTap(context, url),
                child: const Text('link'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('link'));
    await tester.pumpAndSettle();
    return radio;
  }

  final link =
      'https://example.com/p?public_key=$_key&name=${Uri.encodeComponent('Ann 🦊')}&type=1';

  testWidgets('a contact link asks before it adds anyone; Cancel adds no one', (
    tester,
  ) async {
    final radio = await tapLink(tester, link);
    expect(find.text('Add Ann 🦊 to your contacts?'), findsOneWidget);
    expect(find.text('CDCDCDCD…'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(radio.imported, isEmpty);
  });

  testWidgets('Add adds the contact the link names', (tester) async {
    final radio = await tapLink(tester, link);
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(radio.imported.single.name, 'Ann 🦊');
    expect(radio.imported.single.type, advTypeChat);
    expect(
      radio.imported.single.publicKey,
      Uint8List.fromList(hex2Uint8List(_key)),
    );
  });

  Contact contact(String name, int type) => Contact(
    publicKey: Uint8List.fromList(hex2Uint8List(_key)),
    name: name,
    type: type,
    pathLength: -1,
    path: Uint8List(0),
    pathHashSize: 1,
    lastSeen: DateTime(2026, 12, 22),
  );

  testWidgets('a contact already saved is not asked about', (tester) async {
    final radio = await tapLink(
      tester,
      link,
      saved: [contact('Ann', advTypeChat)],
    );
    expect(find.textContaining('to your contacts?'), findsNothing);
    expect(find.textContaining('Ann'), findsOneWidget, reason: 'already');
    expect(radio.imported, isEmpty);
  });

  testWidgets('one heard on air is named as its advert names it', (
    tester,
  ) async {
    final radio = await tapLink(
      tester,
      link,
      heard: [contact('Summit', advTypeChat)],
    );
    expect(find.text('Add Summit to your contacts?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(radio.imported.single.name, 'Summit');
  });

  testWidgets('a meshcore:// contact link asks too', (tester) async {
    final radio = await tapLink(
      tester,
      'meshcore://contact/add?name=Ann&public_key=$_key&type=1',
      meshCoreLink: true,
    );
    expect(find.text('Add Ann to your contacts?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(radio.imported, isEmpty);
  });

  test('a long name reaches the radio cut between characters', () {
    final frame = buildSetChannelFrame(1, '山' * 20, Uint8List(16));
    // [cmd][index][name x32][psk x16]
    final name = frame.sublist(2, 34);
    final end = name.indexOf(0);
    expect(end, 30, reason: 'ten whole 3-byte characters, then a 0');
    expect(utf8.decode(name.sublist(0, end)), '山' * 10);
  });
}
