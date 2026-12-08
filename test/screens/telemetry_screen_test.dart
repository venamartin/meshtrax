import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/screens/telemetry_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/structured_message_card.dart';

import '../helpers/map_fakes.dart';

// A telemetry reply as the owner chose on 2026-12-08: the battery as a level,
// then flat tiles per channel, the GPS reading as its position (no map).
class _Radio extends MeshCoreConnector {
  _Radio(this.lpp, {this.loginWorks = true});
  final List<int> lpp;
  final bool loginWorks;
  final sent = <int>[];
  final _frames = StreamController<Uint8List>.broadcast();

  @override
  bool get isConnected => true;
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
      Future<void>.delayed(
        const Duration(milliseconds: 10),
        () => _frames.add(
          Uint8List.fromList([answer, 0, ..._key.sublist(0, 6), 0, 0, 0, 0, 0]),
        ),
      );
      return;
    }
    if (data[0] != cmdSendTelemetryReq) return;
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
  name: 'GWQ',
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
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(
            value: radio ?? _Radio(lpp),
          ),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ChangeNotifierProvider(
            create: (_) => MapPacksService(
              manager: PackManager(Directory('${tmp.path}/packs')),
              downloader: _NoDownloads(),
              cacheDir: tmp,
              styles: StyleRegistry(MemoryStyles()),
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
    expect(find.text('GWQ'), findsNWidgets(2));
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

  testWidgets('no fix (0,0) shows a dash and no altitude', (tester) async {
    await open(tester, [..._battery, ..._noFix]);

    expect(find.text('Location'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Altitude'), findsNothing);
    expect(find.textContaining('latitude'), findsNothing);
  });
}
