import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/screens/settings_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/trax_service.dart';
import 'package:meshtrax/services/trip_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

import '../helpers/los_fakes.dart';
import '../helpers/map_fakes.dart';

class _Radio extends MeshCoreConnector {
  Duration? period;
  bool takes = true;
  final sets = <Duration>[];

  @override
  bool get isConnected => true;
  @override
  String get selfPublicKeyHex => 'ab' * 32;
  @override
  Map<String, String>? get currentCustomVars => {'gps': '1'};
  @override
  Duration? get gpsPeriod => period;

  @override
  Future<bool> setGpsPeriod(Duration value) async {
    sets.add(value);
    if (takes) period = value;
    return takes;
  }

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {}
}

/// TRAX mode on.
class _Trax extends TraxService {
  _Trax(super.connector);

  @override
  bool get isOn => true;
}

late MapPacksService _maps;

Future<void> _openLocation(
  WidgetTester tester,
  _Radio radio, {
  TraxService? trax,
}) async {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
        ChangeNotifierProvider(create: (_) => AppSettingsService()),
        ChangeNotifierProvider.value(value: UiViewStateService()),
        ChangeNotifierProvider<MapPacksService>.value(value: _maps),
        if (trax != null) ChangeNotifierProvider.value(value: trax),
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
  await tester.tap(find.text('Location'));
  await tester.pumpAndSettle();
}

Finder _sleep() => find.byType(DropdownButtonFormField<int>);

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
    final tmp = await Directory.systemTemp.createTemp('gpssleep');
    addTearDown(() => tmp.delete(recursive: true));
    _maps = MapPacksService(
      manager: PackManager(Directory('${tmp.path}/packs')),
      downloader: RecordingDownloads(),
      cacheDir: tmp,
      styles: StyleRegistry(MemoryStyles()),
    );
  });

  testWidgets('firmware 1.19: the GPS sleep shows and is set on a tap', (
    tester,
  ) async {
    final radio = _Radio()..period = const Duration(minutes: 10);
    await _openLocation(tester, radio);

    expect(find.text('GPS sleep'), findsOneWidget);
    expect(find.text('Wakes every 10 minutes'), findsOneWidget);
    expect(
      find.text('Saves power. The position can be this old.'),
      findsOneWidget,
    );

    await tester.tap(_sleep());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wakes every hour').last);
    await tester.pumpAndSettle();

    expect(radio.sets, [const Duration(hours: 1)]);
    expect(find.text('Wakes every hour'), findsOneWidget);
  });

  testWidgets('a choice the radio refuses goes back, with a note', (
    tester,
  ) async {
    final radio = _Radio()
      ..period = Duration.zero
      ..takes = false;
    await _openLocation(tester, radio);
    expect(find.text('Always on'), findsOneWidget);

    await tester.tap(_sleep());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wakes every 5 minutes').last);
    await tester.pumpAndSettle();

    expect(radio.sets, [const Duration(minutes: 5)]);
    expect(find.text('Always on'), findsOneWidget);
    expect(find.text("The radio didn't change its GPS sleep"), findsOneWidget);
  });

  // The owner, 2026-12-08: it was greyed out on his phone with TRAX mode
  // off, because a trip channel was set up. His choice: always settable.
  testWidgets('a trip set up for TRAX leaves it settable', (tester) async {
    await PrefsManager.instance.setString(
      TripService.grantsKeyFor('ab' * 32),
      '{}',
    );
    final radio = _Radio()..period = const Duration(minutes: 10);
    await _openLocation(tester, radio);

    expect(find.text('Wakes every 10 minutes'), findsOneWidget);
    expect(
      find.text('Saves power. The position can be this old.'),
      findsOneWidget,
    );
    final field = tester.widget<DropdownButton<int>>(
      find.byType(DropdownButton<int>),
    );
    expect(field.onChanged, isNotNull);
  });

  testWidgets('TRAX mode keeping the GPS on says so, and it waits', (
    tester,
  ) async {
    final radio = _Radio()..period = Duration.zero;
    final trax = _Trax(radio);
    addTearDown(trax.dispose);
    await _openLocation(tester, radio, trax: trax);

    expect(find.text('Always on'), findsOneWidget);
    expect(find.text('TRAX keeps it on until you leave'), findsOneWidget);
    final field = tester.widget<DropdownButton<int>>(
      find.byType(DropdownButton<int>),
    );
    expect(field.onChanged, isNull);
  });

  testWidgets('in TRAX mode a GPS still asleep can be woken here', (
    tester,
  ) async {
    final radio = _Radio()..period = const Duration(minutes: 10);
    final trax = _Trax(radio);
    addTearDown(trax.dispose);
    await _openLocation(tester, radio, trax: trax);

    expect(find.text('TRAX keeps it on until you leave'), findsNothing);
    final field = tester.widget<DropdownButton<int>>(
      find.byType(DropdownButton<int>),
    );
    expect(field.onChanged, isNotNull);
  });

  testWidgets('older firmware: no GPS sleep', (tester) async {
    await _openLocation(tester, _Radio());
    expect(find.text('GPS sleep'), findsNothing);
  });
}
