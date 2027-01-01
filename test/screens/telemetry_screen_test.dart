import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxroute/traxroute.dart';
import 'package:latlong2/latlong.dart' as ll;

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/map_focus.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/screens/map_screen.dart';
import 'package:meshtrax/screens/telemetry_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/routing_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/structured_message_card.dart';

import '../helpers/map_fakes.dart';

// A telemetry reply as the owner chose on 2026-12-08: the battery as a level,
// then flat tiles per channel, the GPS reading as its position (no map).
// Owner, 2026-12-18: "This location needs to be clickable to go to the map."
class _Radio extends MeshCoreConnector {
  _Radio(this.lpp, {this.loginWorks = true, this.silent = false});
  final List<int> lpp;
  final bool loginWorks;
  final bool silent;
  final sent = <int>[];

  /// The login's answer waits for this.
  Completer<void>? holdLogin;
  final _frames = StreamController<Uint8List>.broadcast();

  /// False ends the channel download the map starts, which this radio never
  /// answers.
  bool connected = true;

  @override
  bool get isConnected => connected;
  @override
  Stream<Uint8List> get receivedFrames => _frames.stream;
  @override
  Future<void> sendOnRoute(
    Contact contact,
    PathSelection selection,
    Future<void> Function() send,
  ) =>
      send();
  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    sent.add(data[0]);
    if (data[0] == cmdSendLogin) {
      final answer = loginWorks ? pushCodeLoginSuccess : pushCodeLoginFail;
      // After the login starts listening, as an answer over the air does.
      final held = holdLogin?.future ?? Future<void>.value();
      held.then((_) => Future<void>.delayed(
        const Duration(milliseconds: 10),
        () => _frames.add(
          Uint8List.fromList([answer, 0, ..._key.sublist(0, 6), 0, 0, 0, 0, 0]),
        ),
      ));
      return;
    }
    if (data[0] != cmdSendTelemetryReq || silent) return;
    scheduleMicrotask(() => _frames.add(Uint8List.fromList(
        [pushCodeTelemetryResponse, 0, ..._key.sublist(0, 6), ...lpp])));
  }
}

class _NoDownloads implements PackDownloader {
  @override
  Stream<PackDownload> get updates => const Stream.empty();
  @override
  List<PackDownload> get downloads => const [];
  @override
  Future<void> start(DownloadItem item) async {}
  @override
  Future<void> pause(String packId) async {}
  @override
  Future<void> resume(String packId) async {}
  @override
  Future<void> cancel(String packId) async {}
  @override
  Future<void> finish(String id, {String? error}) async {}
}

final _key = Uint8List.fromList(List.generate(32, (i) => 0x47 + i));

final _contact = Contact(
  publicKey: _key,
  name: 'Gus',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 10, 26),
);

// Channel 1: 4.15 V; GPS 36.9558, -121.7291 at 44.9 m; 40.0 °C.
const _battery = [1, 116, 0x01, 0x9F];
const _temperature = [1, 103, 0x01, 0x90];
const _gps = [1, 136, 0x05, 0xA3, 0x96, 0xED, 0x6C, 0xF5, 0x00, 0x11, 0x8A];
const _noFix = [1, 136, 0, 0, 0, 0, 0, 0, 0, 0, 0];
// A made-up place: 47.5, 8.25 at 500 m.
const _elsewhere = [1, 136, 0x07, 0x3F, 0x78, 0x01, 0x42, 0x44, 0, 0xC3, 0x50];
// Channel 2: 64 % humidity, 1012.3 hPa, 830 lux.
const _sensor = [2, 104, 128, 2, 115, 0x27, 0x8B, 2, 101, 0x03, 0x3E];

void main() {
  late Directory tmp;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tmp = await Directory.systemTemp.createTemp('telemetry');
  });
  tearDown(() => tmp.delete(recursive: true));

  Future<void> open(
    WidgetTester tester,
    List<int> lpp, {
    _Radio? radio,
    String? loginPassword,
    bool settle = true,
  }) async {
    final maps = MapPacksService(
      manager: PackManager(Directory('${tmp.path}/packs')),
      downloader: _NoDownloads(),
      cacheDir: tmp,
      styles: StyleRegistry(MemoryStyles()),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(
            value: radio ?? _Radio(lpp),
          ),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ChangeNotifierProvider<MapPacksService>.value(value: maps),
          ChangeNotifierProvider(create: (_) => UiViewStateService()),
          ChangeNotifierProvider(create: (_) => PathGraphService()),
          ChangeNotifierProvider(
            create: (_) => RoutingService(
              maps: maps,
              store: RoutingStore(Directory('${tmp.path}/routing')),
              engine: null,
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TelemetryScreen(
            contact: _contact,
            loginPassword: loginPassword,
          ),
        ),
      ),
    );
    // The request waits on real async work the fake clock never runs; then
    // the "received" snack bar and its timer.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (!settle) return;
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('the battery as a level, the repeater\'s readings as tiles', (
    tester,
  ) async {
    await open(tester, [..._battery, ..._gps, ..._temperature]);

    expect(find.text('Battery'), findsOneWidget);
    expect(find.text('4.15V'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.textContaining('Updated'), findsOneWidget);
    // A person's radio: their name heads its own readings.
    expect(find.text('Gus'), findsNWidgets(2));
    expect(find.text('MCU Temperature'), findsOneWidget);
    expect(find.text('40.0°C'), findsOneWidget);
    // No map: the position is a reading like the rest.
    expect(find.byType(StructuredMessageCard), findsNothing);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('36.955800, -121.729100'), findsOneWidget);
    expect(find.text('Altitude'), findsOneWidget);
    expect(find.text('45 m'), findsOneWidget);
    expect(find.textContaining('latitude'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sensor\'s readings under its own heading', (tester) async {
    await open(tester, [..._battery, ..._sensor]);

    expect(find.text('Sensor 2'), findsOneWidget);
    expect(find.text('Humidity'), findsOneWidget);
    expect(find.text('64 %'), findsOneWidget);
    expect(find.text('Pressure'), findsOneWidget);
    expect(find.text('1012.3 hPa'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('830 lux'), findsOneWidget);
  });

  testWidgets('a saved password logs in first, then asks', (tester) async {
    final radio = _Radio([..._battery, ..._temperature]);
    await open(tester, const [], radio: radio, loginPassword: 'secret');

    expect(radio.sent, [cmdSendLogin, cmdSendTelemetryReq]);
    expect(find.text('Battery'), findsOneWidget);
  });

  testWidgets('a login that fails says so and asks nothing', (tester) async {
    final radio = _Radio([..._battery], loginWorks: false);
    await open(
      tester,
      const [],
      radio: radio,
      loginPassword: 'old',
      settle: false,
    );

    expect(find.textContaining('Login failed'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(radio.sent, [cmdSendLogin]);
    expect(find.text('Battery'), findsNothing);
  });

  testWidgets('while it asks, a line says the try and the way; no answer '
      'says so', (tester) async {
    await open(
      tester,
      const [],
      radio: _Radio(const [], silent: true),
      settle: false,
    );

    expect(find.text('Asking by flood, try 1 of 3'), findsOneWidget);
    expect(find.text('No telemetry data available.'), findsNothing);

    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(seconds: 5));
    }
    expect(find.text('No answer after 3 tries'), findsOneWidget);
    expect(find.textContaining('Asking'), findsNothing);
  });

  testWidgets('the login before it says its try and way', (tester) async {
    final radio = _Radio([..._battery]);
    final maps = Completer<void>();
    radio.holdLogin = maps;
    await open(tester, const [], radio: radio, loginPassword: 'secret',
        settle: false);

    expect(find.text('Logging in by flood, try 1 of 5'), findsOneWidget);
    maps.complete();
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('Logging in'), findsNothing);
    expect(find.text('Battery'), findsOneWidget);
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  });

  testWidgets('no fix (0,0) shows a dash and no altitude', (tester) async {
    await open(tester, [..._battery, ..._noFix]);

    expect(find.text('Location'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Altitude'), findsNothing);
    expect(find.textContaining('latitude'), findsNothing);
    // Nowhere to show: no map icon, and a tap opens nothing.
    expect(find.byIcon(Icons.map_outlined), findsNothing);
    await tester.tap(find.text('—'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MapScreen), findsNothing);
  });

  /// The radio, and the map opened from its position: the radio goes, so
  /// the channel download the map started gives up.
  Future<void> leave(WidgetTester tester, _Radio radio) async {
    radio.connected = false;
    await tester.pump(const Duration(seconds: 3));
  }

  testWidgets('a tap on the position shows it on the map, named for the '
      'radio, over this screen', (tester) async {
    final radio = _Radio([..._battery, ..._elsewhere]);
    await open(tester, const [], radio: radio);
    expect(find.byIcon(Icons.map_outlined), findsOneWidget);

    await tester.tap(find.text('47.500000, 8.250000'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final map = tester.widget<MapScreen>(find.byType(MapScreen));
    final focus = map.focus! as MapFocusPoint;
    expect(focus.position, const ll.LatLng(47.5, 8.25));
    expect(focus.label, 'Gus');
    expect(focus.sos, isFalse);
    expect(map.overScreen, isTrue);

    // The pin's sheet, then the map: Telemetry again.
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .popUntil((route) => route.isFirst);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(MapScreen), findsNothing);
    expect(find.text('47.500000, 8.250000'), findsOneWidget);
    await leave(tester, radio);
  });

  testWidgets('the map icon opens it too', (tester) async {
    final radio = _Radio([..._battery, ..._elsewhere]);
    await open(tester, const [], radio: radio);

    await tester.tap(find.byIcon(Icons.map_outlined));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(MapScreen), findsOneWidget);
    await leave(tester, radio);
  });
}
