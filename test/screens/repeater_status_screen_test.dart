import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/screens/repeater_status_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/cli_node_fakes.dart';

/// A room server that answers a status request as the firmware does: its
/// 52-byte stats, battery first, 300 ms later. [onStatusRequest] sees each
/// request go out; [batteries] keeps the readings the app takes.
class _StatusNode extends FakeCliNode {
  _StatusNode(Uint8List key, this.batteryMv) : super(key, {});

  final int batteryMv;
  final batteries = <(int, String)>[];
  var statusRequests = 0;
  void Function()? onStatusRequest;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (data[0] != cmdSendStatusReq) return super.sendFrame(data);
    statusRequests++;
    onStatusRequest?.call();
    final stats = Uint8List(52);
    stats.buffer.asByteData().setUint16(0, batteryMv, Endian.little);
    Timer(
      const Duration(milliseconds: 300),
      () => frames.add(
        Uint8List.fromList([
          pushCodeStatusResponse,
          0,
          ...key.sublist(0, 6),
          ...stats,
        ]),
      ),
    );
  }

  @override
  void updateRepeaterBatterySnapshot(
    String contactKeyHex,
    int millivolts, {
    String source = 'unknown',
  }) => batteries.add((millivolts, source));
}

final _room = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x30 + i)),
  name: 'Hilltop Room',
  type: advTypeRoom,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 12, 13),
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  testWidgets('a room post that reads like a status is none', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final radio = _StatusNode(_room.publicKey, 4100);
    const post = '{"battery_mv":1234,"uptime_secs":5,"queue_len":0,"errors":0}';
    // One while the request waits for its answer, one after.
    radio.onStatusRequest = () => radio.post(post);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: RepeaterStatusScreen(repeater: _room, password: 'admin'),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    // The service awaits its frame subscription's cancel, a future of the
    // root zone, which fake time never runs.
    await tester.runAsync(() => Future<void>.value());
    await tester.pump();
    expect(radio.statusRequests, 1);
    radio.post(post);
    await tester.pump();

    expect(radio.batteries, [(4100, 'status_binary')]);
    expect(find.textContaining('4.10V'), findsOneWidget);
    expect(find.textContaining('1.23V'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
