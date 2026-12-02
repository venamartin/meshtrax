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

class _Radio extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {}
}

Uint8List _deviceInfo({required int code, int pin = 0}) {
  final frame = Uint8List(82);
  frame[0] = respCodeDeviceInfo;
  frame[1] = code;
  ByteData.sublistView(frame).setUint32(4, pin, Endian.little);
  return frame;
}

Future<void> _openSettings(WidgetTester tester, _Radio radio) async {
  tester.view.physicalSize = const Size(400, 2400);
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

Finder _row() => find.ancestor(
  of: find.text('Bluetooth PIN'),
  matching: find.byType(ListTile),
);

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

  testWidgets('shows the saved PIN', (tester) async {
    await _openSettings(
      tester,
      _Radio()..handleFrameForTest(_deviceInfo(code: 14, pin: 482913)),
    );

    expect(
      find.descendant(of: _row(), matching: find.text('482913')),
      findsOneWidget,
    );
  });

  testWidgets("shows the radio's default when none is saved", (tester) async {
    await _openSettings(
      tester,
      _Radio()..handleFrameForTest(_deviceInfo(code: 14)),
    );

    expect(
      find.descendant(of: _row(), matching: find.text("Radio's default")),
      findsOneWidget,
    );
    await tester.tap(_row());
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('not offered before firmware 1.4.0', (tester) async {
    await _openSettings(
      tester,
      _Radio()..handleFrameForTest(_deviceInfo(code: 2, pin: 482913)),
    );

    expect(find.text('Bluetooth PIN'), findsNothing);
  });
}
