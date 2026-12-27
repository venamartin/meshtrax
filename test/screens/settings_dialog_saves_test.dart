import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/screens/settings_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

/// A radio over a slow link: each save waits for [link].
class _Radio extends MeshCoreConnector {
  int width = 1;
  final modes = <int>[];
  final link = Completer<void>();

  @override
  bool get isConnected => true;

  @override
  int get pathHashByteWidth => width;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {}

  @override
  Future<void> refreshRadioSettings() async {}

  @override
  Future<void> setPathHashMode(int mode) async {
    modes.add(mode);
    await link.future;
  }

  @override
  Future<void> setNodeName(String name) => link.future;

  @override
  Future<void> setTelemetryModeBase(
    int base,
    int location,
    int env,
    int advert,
  ) => link.future;
}

Future<void> _openSettings(WidgetTester tester, _Radio radio) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
        ChangeNotifierProvider(create: (_) => AppSettingsService()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    ),
  );
  await tester.pump();
  addTearDown(() => tester.pump(const Duration(minutes: 1)));
}

/// Taps Save in the dialog, and lets the radio answer after a slow link's
/// two seconds.
Future<void> _save(WidgetTester tester, _Radio radio) async {
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 2));
  if (!radio.link.isCompleted) radio.link.complete();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'MeshTrax',
      packageName: 'test',
      version: '1',
      buildNumber: '1',
      buildSignature: '',
    );
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  // Review, 2026-12-22: Save on a radio at 3-byte hashes, which the dialog
  // doesn't offer, set it to 2 bytes.
  group('Path Hash Size', () {
    testWidgets('Save leaves a 3-byte radio at 3 bytes', (tester) async {
      final radio = _Radio()..width = 3;
      await _openSettings(tester, radio);
      await tester.tap(find.text('Path Hash Size'));
      await tester.pumpAndSettle();
      await _save(tester, radio);

      expect(radio.modes, isEmpty);
    });

    testWidgets('a new size is saved, and the screen says so', (tester) async {
      final radio = _Radio();
      await _openSettings(tester, radio);
      await tester.tap(find.text('Path Hash Size'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 Byte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2 Bytes').last);
      await tester.pumpAndSettle();
      await _save(tester, radio);

      expect(radio.modes, [1]);
      expect(find.text('Path hash size updated.'), findsOneWidget);
    });
  });

  // Review, 2026-12-22: the word that a save went through came from the
  // closed dialog, so over a slow link it never showed.
  testWidgets('a name saved over a slow link is confirmed', (tester) async {
    final radio = _Radio();
    await _openSettings(tester, radio);
    await tester.tap(find.text('Node Name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ridge');
    await _save(tester, radio);

    expect(find.text('Name updated'), findsOneWidget);
  });

  testWidgets('privacy settings saved over a slow link are confirmed', (
    tester,
  ) async {
    final radio = _Radio();
    await _openSettings(tester, radio);
    await tester.ensureVisible(find.text('Privacy Settings'));
    await tester.tap(find.text('Privacy Settings'));
    await tester.pumpAndSettle();
    await _save(tester, radio);

    expect(find.text('Telemetry mode updated'), findsOneWidget);
  });
}
