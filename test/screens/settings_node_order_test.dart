import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/screens/settings_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

/// A radio that offers every row: PIN and command line (firmware code 14),
/// Bluetooth name, buzzer and Wi-Fi.
class _Radio extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  String? get bleName => 'MeshTrax-1234';

  @override
  bool? get buzzerOn => true;

  @override
  bool? get hasWifi => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {}
}

Uint8List _deviceInfo() {
  final frame = Uint8List(82);
  frame[0] = respCodeDeviceInfo;
  frame[1] = 14;
  return frame;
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

  // The owner's order, 2026-12-18: the nine asked for, in that order, with
  // TRAX settings kept under Radio Settings (2026-11-18); then the other
  // settings, the tools, and the one that wipes something last.
  testWidgets('Node Settings rows come in the owner\'s order', (tester) async {
    tester.view.physicalSize = const Size(400, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(
            value: _Radio()..handleFrameForTest(_deviceInfo()),
          ),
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

    final card = find.ancestor(
      of: find.text('Node Settings'),
      matching: find.byType(Card),
    );
    const order = [
      'Node Name',
      'Radio Settings',
      'TRAX settings',
      'Bluetooth PIN',
      'Bluetooth name',
      'Path Hash Size',
      'Location',
      'Buzzer',
      'Regions',
      'Contact Settings',
      'WiFi',
      'Privacy Settings',
      'Radio stats',
      'Command line',
      'Forget all routes',
    ];
    final tops = [
      for (final title in order)
        tester
            .getTopLeft(
              find.descendant(of: card, matching: find.text(title)).first,
            )
            .dy,
    ];
    for (var i = 1; i < order.length; i++) {
      expect(
        tops[i],
        greaterThan(tops[i - 1]),
        reason: '${order[i]} comes after ${order[i - 1]}',
      );
    }
  });
}
