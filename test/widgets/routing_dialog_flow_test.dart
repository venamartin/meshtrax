import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/widgets/custom_path_sheet.dart';
import 'package:meshtrax/widgets/routing_dialog.dart';

class _FakeMeshCoreConnector extends MeshCoreConnector {
  _FakeMeshCoreConnector({
    required this.contact,
    this.connected = false,
    this.saved = true,
  });

  Contact contact;
  final bool connected;
  bool saved;
  int setPathOverrideCalls = 0;
  int? lastPathLen;
  Uint8List? lastPathBytes;
  int getContactsCalls = 0;
  int importCalls = 0;

  @override
  bool get isConnected => connected;

  @override
  int get pathHashByteWidth => 2;

  @override
  List<Contact> get contacts => saved ? [contact] : [];

  @override
  List<Contact> get allContacts => [contact];

  @override
  Future<bool> importDiscoveredContact(
    Contact contact, {
    int? lastAdvertEpochSeconds,
  }) async {
    importCalls++;
    saved = true;
    notifyListeners();
    return true;
  }

  @override
  Future<void> getContacts({int? since, bool preserveExisting = false}) async {
    getContactsCalls++;
    // Simulate the contact sync notifying listeners while dialogs are open.
    notifyListeners();
  }

  @override
  Future<void> setPathOverride(
    Contact contact, {
    int? pathLen,
    Uint8List? pathBytes,
  }) async {
    setPathOverrideCalls++;
    lastPathLen = pathLen;
    lastPathBytes = pathBytes;
    this.contact = this.contact.copyWith(
      pathOverride: pathLen,
      pathOverrideBytes: pathBytes,
      clearPathOverride: pathLen == null && pathBytes == null,
    );
    notifyListeners();
  }

  @override
  Future<void> clearContactPath(Contact contact) async {}
}

Contact _repeater() {
  final pubKey = Uint8List.fromList(List<int>.generate(32, (i) => i + 1));
  return Contact(
    publicKey: pubKey,
    name: 'MADONNA',
    type: 2, // repeater
    pathLength: 2,
    path: Uint8List.fromList([0xA2, 0x77, 0xBE, 0xEF]),
    pathHashSize: 2,
    lastSeen: DateTime.now(),
  );
}

Widget _host(MeshCoreConnector connector, Contact contact) {
  return ChangeNotifierProvider<MeshCoreConnector>.value(
    value: connector,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => RoutingDialog.show(context, contact: contact),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _openCustomPathDialog(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  expect(find.text('Routing'), findsOneWidget);

  // The 2-byte fixture must read as two hops, never A2,77,BE,EF.
  expect(
    find.textContaining(PathHelper.wrapBetweenHops('A277,BEEF')),
    findsOneWidget,
  );

  await tester.tap(find.text('Custom path'));
  await tester.pumpAndSettle();
  expect(find.byType(CustomPathSheet), findsOneWidget);
}

/// Closes the custom path sheet by a tap outside it.
Future<void> _tapOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(20, 20));
  await tester.pumpAndSettle();
}

/// Removes the path's [n]th repeater, from 0.
Future<void> _remove(WidgetTester tester, int n) async {
  await tester.tap(find.byTooltip('Remove').at(n));
  await tester.pumpAndSettle();
}

/// The routing choice the popup shows as chosen.
RoutingMode? _chosen(WidgetTester tester) => tester
    .widget<RadioGroup<RoutingMode>>(find.byType(RadioGroup<RoutingMode>))
    .groupValue;

void main() {
  // Owner, 2026-11-30: the old box for a typed path was "clunky"; a path
  // is picked as the trace sheet picks one, repeater by repeater.
  testWidgets('custom path sheet: the route so far, one row each; Save '
      'applies and closes', (tester) async {
    final contact = _repeater();
    final connector = _FakeMeshCoreConnector(contact: contact);
    await tester.pumpWidget(_host(connector, contact));

    await _openCustomPathDialog(tester);
    expect(find.text('To MADONNA'), findsOneWidget);
    expect(find.byTooltip('Remove'), findsNWidgets(2));
    expect(find.text('BEEF', findRichText: true), findsOneWidget);

    await _remove(tester, 1);
    expect(find.text('BEEF', findRichText: true), findsNothing);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(CustomPathSheet), findsNothing,
        reason: 'Save must close the sheet');
    expect(connector.setPathOverrideCalls, 1);
    expect(connector.lastPathBytes, [0xA2, 0x77]);
  });

  testWidgets('custom path sheet: a code typed is added after the others',
      (tester) async {
    final contact = _repeater();
    final connector = _FakeMeshCoreConnector(contact: contact);
    await tester.pumpWidget(_host(connector, contact));

    await _openCustomPathDialog(tester);
    await tester.enterText(find.byType(TextField), 'c0de');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(connector.lastPathBytes, [0xA2, 0x77, 0xBE, 0xEF, 0xC0, 0xDE]);
  });

  testWidgets('custom path sheet: no repeaters is Direct', (tester) async {
    final contact = _repeater();
    final connector = _FakeMeshCoreConnector(contact: contact);
    await tester.pumpWidget(_host(connector, contact));

    await _openCustomPathDialog(tester);
    await _remove(tester, 1);
    await _remove(tester, 0);
    expect(find.text('Direct — no repeaters'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(connector.lastPathLen, 0);
    expect(connector.lastPathBytes, isEmpty);
  });

  testWidgets('custom path sheet: closed without Save, nothing changes',
      (tester) async {
    final contact = _repeater();
    final connector = _FakeMeshCoreConnector(contact: contact);
    await tester.pumpWidget(_host(connector, contact));

    await _openCustomPathDialog(tester);
    await _remove(tester, 0);
    await _tapOutside(tester);

    expect(find.byType(CustomPathSheet), findsNothing);
    expect(connector.setPathOverrideCalls, 0);
  });

  testWidgets(
    'unsaved discovered repeater: routing change imports it first, then applies',
    (tester) async {
      final contact = _repeater();
      final connector = _FakeMeshCoreConnector(
        contact: contact,
        connected: true,
        saved: false,
      );
      await tester.pumpWidget(_host(connector, contact));

      await _openCustomPathDialog(tester);

      await _remove(tester, 1);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.byType(CustomPathSheet), findsNothing);
      expect(connector.importCalls, 1,
          reason: 'repeater must be saved before the override can stick');
      expect(connector.setPathOverrideCalls, 1);
      expect(connector.lastPathBytes, [0xA2, 0x77]);
    },
  );

  testWidgets(
    'unsaved discovered repeater: flood mode imports it first, then applies',
    (tester) async {
      final contact = _repeater();
      final connector = _FakeMeshCoreConnector(
        contact: contact,
        connected: true,
        saved: false,
      );
      await tester.pumpWidget(_host(connector, contact));

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Always flood'));
      await tester.pumpAndSettle();

      expect(connector.importCalls, 1);
      expect(connector.setPathOverrideCalls, 1);
      expect(connector.lastPathLen, -1);
    },
  );

  testWidgets(
    'custom path sheet survives connector rebuilds while open (connected)',
    (tester) async {
      final contact = _repeater();
      final connector = _FakeMeshCoreConnector(contact: contact, connected: true);
      await tester.pumpWidget(_host(connector, contact));

      await _openCustomPathDialog(tester);

      // Contact sync pushes while the dialog is open.
      connector.notifyListeners();
      await tester.pumpAndSettle();

      expect(find.byType(CustomPathSheet), findsOneWidget,
          reason: 'exactly one sheet expected');

      await _tapOutside(tester);
      expect(find.byType(CustomPathSheet), findsNothing);
    },
  );

  // Owner, 2026-12-01: Direct was hard to set, every repeater removed or
  // typed; it is one tap in the Routing popup, like Always flood.
  testWidgets('Direct is one tap: no repeaters, and it shows as chosen', (
    tester,
  ) async {
    final contact = _repeater();
    final connector = _FakeMeshCoreConnector(contact: contact);
    await tester.pumpWidget(_host(connector, contact));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(_chosen(tester), RoutingMode.auto);

    await tester.tap(find.text('Direct'));
    await tester.pumpAndSettle();

    expect(find.byType(CustomPathSheet), findsNothing);
    expect(connector.setPathOverrideCalls, 1);
    expect(connector.lastPathLen, 0);
    expect(connector.lastPathBytes, isEmpty);
    expect(_chosen(tester), RoutingMode.direct);
    expect(find.text('Choose the repeaters yourself'), findsOneWidget);
  });

  testWidgets('a saved Direct path shows as Direct, not as a custom path', (
    tester,
  ) async {
    final contact = _repeater().copyWith(
      pathOverride: 0,
      pathOverrideBytes: Uint8List(0),
    );
    final connector = _FakeMeshCoreConnector(contact: contact);
    await tester.pumpWidget(_host(connector, contact));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(_chosen(tester), RoutingMode.direct);
    expect(find.byTooltip('Custom path'), findsNothing);
  });

  testWidgets(
    'unsaved discovered repeater: Direct imports it first, then applies',
    (tester) async {
      final contact = _repeater();
      final connector = _FakeMeshCoreConnector(
        contact: contact,
        connected: true,
        saved: false,
      );
      await tester.pumpWidget(_host(connector, contact));

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Direct'));
      await tester.pumpAndSettle();

      expect(connector.importCalls, 1);
      expect(connector.setPathOverrideCalls, 1);
      expect(connector.lastPathLen, 0);
    },
  );
}
