import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/services/heard_service.dart';
import 'package:meshtrax/services/region_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/region_dialogs.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Owner, 2026-12-04: observers at the edge of "vena" heard a text now and
// then and no photo, so every photo packet went twice. The channel's
// Region popup gets a switch for the region's observer checks, and says
// what the app has learned of the region.
class _Connector extends MeshCoreConnector {
  @override
  bool get isConnected => true;
  @override
  bool get supportsRegions => true;
  @override
  Future<void> loadRadioDefaultRegion() async {}
}

final _channel = Channel(
  index: 1,
  name: '#mtpics',
  psk: Uint8List.fromList(List.generate(16, (i) => 0x30 + i)),
);

void main() {
  late RegionService regions;
  late _Connector radio;

  Future<void> setUpWith(Map<String, Object> prefs, {String? region}) async {
    SharedPreferences.setMockInitialValues({
      'heard_check_enabled': true,
      'heard_check_server': 'https://corescope.stonekitty.net',
      ...prefs,
    });
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    regions = RegionService();
    await regions.load();
    await regions.add('vena');
    if (region != null) await regions.setChannelRegion(_channel.idKey, region);
    radio = _Connector();
    addTearDown(radio.dispose);
    HeardService.resetForTesting();
    HeardService.instance.attach(radio);
    addTearDown(HeardService.resetForTesting);
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider<RegionService>.value(value: regions),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showChannelRegionDialog(context, _channel),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  final theSwitch = find.widgetWithText(SwitchListTile, 'Check with observers in vena');

  testWidgets('a channel in a region: the switch, on; off stops the checks '
      'there and says so, and stays off', (tester) async {
    await setUpWith({}, region: 'vena');
    await open(tester);
    expect(theSwitch, findsOneWidget);
    expect(tester.widget<SwitchListTile>(theSwitch).value, isTrue);
    expect(find.text('Asks observers whether each send here was heard'), findsOneWidget);

    await tester.tap(theSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(theSwitch).value, isFalse);
    expect(HeardService.instance.checksRegion('vena'), isFalse);
    expect(
      find.text('No observer checks here, and no extra send after only one repeater'),
      findsOneWidget,
    );
    expect(find.text('Region'), findsOneWidget, reason: 'the popup stays open');
    expect(PrefsManager.instance.getStringList('heard_check_regions_off'), ['vena']);
  });

  testWidgets('a region learned to have no observer says when it is tried '
      'again', (tester) async {
    final until = DateTime.now().add(const Duration(hours: 30));
    await setUpWith({
      'heard_check_regions': jsonEncode({
        'vena': {'misses': 2, 'quietUntil': until.millisecondsSinceEpoch},
      }),
    }, region: 'vena');
    await open(tester);
    expect(tester.widget<SwitchListTile>(theSwitch).value, isTrue);
    expect(find.textContaining('No observer heard the last 3 sends here. Trying again '),
        findsOneWidget);
  });

  testWidgets('no switch with Check sends with observers off, or for a '
      'channel in no region', (tester) async {
    await setUpWith({'heard_check_enabled': false}, region: 'vena');
    await open(tester);
    expect(find.byType(SwitchListTile), findsNothing);

    await setUpWith({});
    await open(tester);
    expect(find.byType(SwitchListTile), findsNothing);
  });
}
