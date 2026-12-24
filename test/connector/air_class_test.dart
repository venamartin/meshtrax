import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/air_queue.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 2026-12-20, 1.16.0: with the map following and the speed panel
// up, the app asks its own radio for its position every 3 s. That request
// took the urgent turn on the air and counted as a packet of this phone's,
// so the air was never quiet for 3 s and a TRAX post waited 75 s and more.
// A request with no contact key never leaves the radio: it takes no turn.
void main() {
  late MeshCoreConnector c;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = MeshCoreConnector();
  });

  tearDown(() => c.dispose());

  test("asking this radio for its own position takes no turn on the air", () {
    expect(c.airOfForTest(buildSendTelemetryReq(null)), isNull);
  });

  test("asking a contact for telemetry still waits an urgent turn", () {
    expect(c.airOfForTest(buildSendTelemetryReq(Uint8List(pubKeySize))),
        Air.waiting);
  });

  test("a channel post and an advert still wait their turn", () {
    expect(c.airOfForTest(buildSendSelfAdvertFrame()), Air.message);
  });

  test("other questions to the radio itself take no turn", () {
    expect(c.airOfForTest(buildGetDeviceTimeFrame()), isNull);
    expect(c.airOfForTest(buildSyncNextMessageFrame()), isNull);
  });
}
