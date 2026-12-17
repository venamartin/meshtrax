import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/radio_settings.dart';
import 'package:meshtrax/screens/settings_screen.dart';
import 'package:meshtrax/services/app_debug_log_service.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/custom_radio_presets.dart';
import 'package:meshtrax/services/photo_rules.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

// Owner, 2026-12-16: "See how the Preset is cut off. Also, we need to add
// custom presets. Allow the user to create their own."
class _Radio extends MeshCoreConnector {
  _Radio(this.khz, {this.sf = 7});

  final int khz;
  final int sf;

  @override
  bool get isConnected => true;
  @override
  int? get currentFreqHz => khz;
  @override
  int? get currentBwHz => 62500;
  @override
  int? get currentSf => sf;
  @override
  int? get currentCr => 5;
  @override
  int? get currentTxPower => 20;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {}
}

Future<void> _openRadioSettings(WidgetTester tester, _Radio radio) async {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
        ChangeNotifierProvider(create: (_) => AppSettingsService()),
        ChangeNotifierProvider(create: (_) => AppDebugLogService()),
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
  await tester.tap(find.text('Radio Settings'));
  await tester.pumpAndSettle();
}

Finder _inDialog(Finder f) =>
    find.descendant(of: find.byType(AlertDialog).last, matching: f);

String _presetShown(WidgetTester tester) {
  final field = tester.widget<DropdownButtonFormField<int>>(
    find.byType(DropdownButtonFormField<int>),
  );
  final i = field.initialValue;
  if (i == null) return '';
  final item = tester
      .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
      .items!
      .firstWhere((m) => m.value == i);
  return (item.child as Text).data!;
}

RadioSettings _settings(double mhz, {int sf = 7}) => RadioSettings(
  frequencyMHz: mhz,
  bandwidth: LoRaBandwidth.bw62_5,
  spreadingFactor: LoRaSpreadingFactor.values.firstWhere((s) => s.value == sf),
  codingRate: LoRaCodingRate.cr4_5,
  txPowerDbm: 20,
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

  testWidgets('the Presets label is inside the dialog, not cut off', (
    tester,
  ) async {
    await _openRadioSettings(tester, _Radio(910525));
    final view = tester.getRect(_inDialog(find.byType(SingleChildScrollView)));
    final label = tester.getRect(_inDialog(find.text('Presets')));
    expect(label.top, greaterThanOrEqualTo(view.top));
  });

  testWidgets('values that are no preset are saved as one, under a name, and '
      'it is picked', (tester) async {
    await _openRadioSettings(tester, _Radio(910000, sf: 9));
    expect(_presetShown(tester), '');
    await tester.tap(find.text('Save as preset'));
    await tester.pumpAndSettle();
    await tester.enterText(_inDialog(find.byType(TextField)), 'Valley trip');
    await tester.pump();
    await tester.tap(_inDialog(find.text('Save')));
    await tester.pumpAndSettle();

    expect(_presetShown(tester), 'Valley trip');
    expect(find.text('Save as preset'), findsNothing);
    expect(find.byTooltip('Delete preset'), findsOneWidget);
    final saved = CustomRadioPresets.load().single;
    expect(saved.$1, 'Valley trip');
    expect(saved.$2.frequencyMHz, 910.0);
    expect(saved.$2.bandwidth, LoRaBandwidth.bw62_5);
    expect(saved.$2.spreadingFactor, LoRaSpreadingFactor.sf9);
    expect(saved.$2.codingRate, LoRaCodingRate.cr4_5);
    expect(saved.$2.txPowerDbm, 20);
  });

  testWidgets('a name a preset has already is refused', (tester) async {
    await CustomRadioPresets.save([('Valley trip', _settings(910.0, sf: 9))]);
    await _openRadioSettings(tester, _Radio(911000));
    await tester.tap(find.text('Save as preset'));
    await tester.pumpAndSettle();
    for (final name in ['usa/canada', 'VALLEY TRIP']) {
      await tester.enterText(_inDialog(find.byType(TextField)), name);
      await tester.pump();
      expect(find.text('A preset has that name'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(_inDialog(find.byType(FilledButton)))
            .onPressed,
        isNull,
      );
    }
  });

  testWidgets('mine come first, and picking one fills in its values', (
    tester,
  ) async {
    await CustomRadioPresets.save([('Valley trip', _settings(910.0, sf: 9))]);
    await _openRadioSettings(tester, _Radio(910525));
    expect(_presetShown(tester), 'USA/Canada');
    final items = tester
        .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
        .items!;
    expect((items.first.child as Text).data, 'Valley trip');
    expect(items[1].child, isA<Divider>(), reason: 'a line under mine');
    expect(items[1].enabled, isFalse);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valley trip').last);
    await tester.pumpAndSettle();
    expect(_presetShown(tester), 'Valley trip');
    expect(
      find.widgetWithText(TextField, '910.0'),
      findsOneWidget,
      reason: 'its frequency',
    );
    expect(find.text('SF9'), findsOneWidget);
  });

  testWidgets('Delete forgets mine; the values stay, to be saved again', (
    tester,
  ) async {
    await CustomRadioPresets.save([('Valley trip', _settings(910.0, sf: 9))]);
    await _openRadioSettings(tester, _Radio(910000, sf: 9));
    expect(_presetShown(tester), 'Valley trip');
    expect(find.byTooltip('Delete preset'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete preset'));
    await tester.pumpAndSettle();
    expect(CustomRadioPresets.load(), isEmpty);
    expect(_presetShown(tester), '');
    expect(find.text('Save as preset'), findsOneWidget);
    expect(find.widgetWithText(TextField, '910.000'), findsOneWidget);
  });

  testWidgets('a built-in preset has no Delete', (tester) async {
    await _openRadioSettings(tester, _Radio(910525));
    expect(_presetShown(tester), 'USA/Canada');
    expect(find.byTooltip('Delete preset'), findsNothing);
    expect(find.text('Save as preset'), findsNothing);
    final items = tester
        .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
        .items!;
    expect(
      items.where((m) => m.child is Divider),
      isEmpty,
      reason: 'no line without presets of mine',
    );
  });

  test("mine are not MeshCore's: the photo and voice rules go by MeshCore's "
      'presets alone', () async {
    await CustomRadioPresets.save([('Lake', _settings(433.0))]);
    expect(CustomRadioPresets.load(), hasLength(1));
    expect(photoRulesApply(433000), isFalse);
  });

  test('kept sorted by name, and a damaged entry is skipped', () async {
    await CustomRadioPresets.save([
      ('zulu', _settings(915.0)),
      ('Alpha', _settings(914.0)),
    ]);
    expect(CustomRadioPresets.load().map((p) => p.$1), ['Alpha', 'zulu']);
    await PrefsManager.instance.setString(
      'radio_custom_presets',
      '[{"name":"Good","mhz":915.0,"bw":62500,"sf":7,"cr":5,"tx":20},'
          '{"name":"Bad","mhz":915.0,"bw":1,"sf":7,"cr":5,"tx":20}]',
    );
    expect(CustomRadioPresets.load().map((p) => p.$1), ['Good']);
    await PrefsManager.instance.setString('radio_custom_presets', 'not json');
    expect(CustomRadioPresets.load(), isEmpty);
  });
}
