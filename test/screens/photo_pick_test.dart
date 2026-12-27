import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/screens/photo_send_screen.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

final _channel = Channel(index: 1, name: 'Trip', psk: Uint8List(16));

/// One pixel.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

void main() {
  late Directory tmp;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tmp = Directory.systemTemp.createTempSync('photo_pick');
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  /// The photo screen, with the system's picker handing over [bytes].
  Future<GlobalKey<NavigatorState>> open(
    WidgetTester tester,
    List<int> bytes,
  ) async {
    final picked = File('${tmp.path}/picked.jpg')..writeAsBytesSync(bytes);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/image_picker'),
      (call) async => call.method == 'pickImage' ? picked.path : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/image_picker'),
        null,
      ),
    );
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ChangeNotifierProvider<MeshCoreConnector>(
        create: (_) => MeshCoreConnector(),
        child: MaterialApp(
          navigatorKey: navigator,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(body: Text('chat')),
        ),
      ),
    );
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => PhotoSendScreen(channel: _channel),
      ),
    );
    await tester.pumpAndSettle();
    return navigator;
  }

  /// Lets the file read and the decoding, which run outside the test's
  /// clock, finish.
  Future<void> letDecode(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
  }

  // Review, 2026-12-22: a file the system can't decode (HEIC on a desktop)
  // left the screen as it was, with nothing said.
  testWidgets('a file that is not a picture says so', (tester) async {
    await open(tester, utf8.encode('not a picture'));
    await tester.tap(find.text('Choose a photo'));
    await tester.pump();
    await letDecode(tester);

    expect(tester.takeException(), isNull);
    expect(find.textContaining('No photo: '), findsOneWidget);
    expect(find.text('Choose a photo'), findsOneWidget);
  });

  testWidgets('a photo still decoding when the screen closes is let go', (
    tester,
  ) async {
    final navigator = await open(tester, _png);
    await tester.tap(find.text('Choose a photo'));
    await tester.pump();
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.byType(PhotoSendScreen), findsNothing);
    await letDecode(tester);

    expect(tester.takeException(), isNull);
  });
}
