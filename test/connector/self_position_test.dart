import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/cayenne_lpp.dart';
import 'package:meshtrax/models/radio_gps_status.dart';
import 'package:meshtrax/services/companion_cli_service.dart';
import 'package:meshtrax/services/app_debug_log_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The app keeps the radio's position current by asking a radio with its GPS
// on for its own telemetry every 30 s. SELF_INFO would also carry the
// position, but it reloads the contacts and starts a sync each time.
class _Connector extends MeshCoreConnector {
  final sent = <Uint8List>[];

  /// Firmware 1.19's GPS report, each command's reply; null on older
  /// firmware.
  Map<String, String>? gpsReplies;
  final asked = <String>[];

  /// Holds the CLI's replies until completed.
  Completer<void>? hold;

  /// Whether the link is up.
  bool linked = true;

  /// When set, a settings write throws, as one does on a link going.
  bool writesFail = false;

  @override
  bool get isConnected => linked;
  @override
  bool get supportsGpsStatus => gpsReplies != null;
  late final _cli = _Cli(this);
  @override
  CompanionCliService get companionCli => _cli;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (writesFail && data[0] == cmdSetCustomVar) throw StateError('gone');
    sent.add(data);
  }

  int sentOf(int command) => sent.where((f) => f[0] == command).length;
}

class _Cli extends CompanionCliService {
  _Cli(this.radio) : super(radio);

  final _Connector radio;

  @override
  Future<String> run(String command) async {
    radio.asked.add(command);
    await radio.hold?.future;
    return radio.gpsReplies?[command] ?? 'Unknown command';
  }
}

Uint8List _selfInfo(Uint8List pubKey, double lat, double lon) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(pubKey);
  w.add(
    (ByteData(8)
          ..setInt32(0, (lat * 1e6).round(), Endian.little)
          ..setInt32(4, (lon * 1e6).round(), Endian.little))
        .buffer
        .asUint8List(),
  );
  w.add([0, 0, 0, 1]);
  w.add(Uint8List(8));
  w.add([7, 5]);
  w.add(utf8.encode('Gus'));
  return w.toBytes();
}

List<int> _int24(double value, int scale) {
  final v = (value * scale).round() & 0xFFFFFF;
  return [v >> 16 & 0xFF, v >> 8 & 0xFF, v & 0xFF];
}

/// PUSH_CODE_TELEMETRY_RESPONSE: [0x8B][reserved][key prefix x6][LPP].
Uint8List _telemetry(
  Uint8List pubKey,
  double lat,
  double lon, {
  double alt = 0,
}) => Uint8List.fromList([
  pushCodeTelemetryResponse,
  0,
  ...pubKey.sublist(0, 6),
  1, CayenneLpp.lppVoltage, 0x01, 0x8D, // 3.97 V
  1, CayenneLpp.lppGps,
  ..._int24(lat, 10000), ..._int24(lon, 10000), ..._int24(alt, 100),
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final selfKey = Uint8List.fromList(List.generate(32, (i) => 0xAB + i));
  final peerKey = Uint8List.fromList(List.generate(32, (i) => 0x5B + i));
  late _Connector c;

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  void radio({required int verCode, required String gps}) {
    c.handleFrameForTest([respCodeDeviceInfo, verCode, 50, 8]);
    c.handleFrameForTest([respCodeCustomVars, ...utf8.encode('gps:$gps'), 0]);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = _Connector();
    c.handleFrameForTest(_selfInfo(selfKey, 41.812345, -71.412345));
    await settle();
  });
  // GPS off stops the refresh timer.
  tearDown(() => radio(verCode: 9, gps: '0'));

  test('GPS on: asks every 60 s, every 10 s while shown, never APP_START', () {
    fakeAsync((async) {
      final appStarts = c.sentOf(cmdAppStart);
      radio(verCode: 9, gps: '1');
      async.elapse(const Duration(seconds: 61));
      expect(c.sentOf(cmdSendTelemetryReq), 1);

      c.addSelfPositionViewer();
      expect(c.sentOf(cmdSendTelemetryReq), 2, reason: 'asks on opening');
      async.elapse(const Duration(seconds: 21));
      expect(c.sentOf(cmdSendTelemetryReq), 4);

      c.removeSelfPositionViewer();
      async.elapse(const Duration(seconds: 59));
      expect(c.sentOf(cmdSendTelemetryReq), 4, reason: 'back to 60 s');
      async.elapse(const Duration(seconds: 2));
      expect(c.sentOf(cmdSendTelemetryReq), 5);

      radio(verCode: 9, gps: '0');
      async.elapse(const Duration(seconds: 61));
      expect(c.sentOf(cmdSendTelemetryReq), 5, reason: 'GPS off: no asking');
      expect(c.sentOf(cmdAppStart), appStarts);
    });
  });

  test('every 3 s while the speed shows, then back to 10 s', () {
    fakeAsync((async) {
      radio(verCode: 9, gps: '1');
      c.addSelfPositionViewer();
      final asked = c.sentOf(cmdSendTelemetryReq);
      c.addSpeedViewer();
      expect(c.sentOf(cmdSendTelemetryReq), asked + 1, reason: 'asks at once');
      async.elapse(const Duration(seconds: 10));
      expect(c.sentOf(cmdSendTelemetryReq), asked + 4);

      c.removeSpeedViewer();
      async.elapse(const Duration(seconds: 9));
      expect(c.sentOf(cmdSendTelemetryReq), asked + 4, reason: 'back to 10 s');
      async.elapse(const Duration(seconds: 1));
      expect(c.sentOf(cmdSendTelemetryReq), asked + 5);
      c.removeSelfPositionViewer();
    });
  });

  test("GPS on from the app sets the radio's default refresh", () {
    fakeAsync((async) {
      expect(c.hasGps, isFalse, reason: 'no gps setting: no module');
      radio(verCode: 9, gps: '0');
      expect((c.hasGps, c.gpsOn), (true, false));

      unawaited(c.setGps(true));
      async.flushMicrotasks();
      expect(
        c.sent
            .where((f) => f[0] == cmdSetCustomVar)
            .map((f) => utf8.decode(f.sublist(1)).replaceAll('\x00', '')),
        ['gps:1', 'gps_interval:0'],
      );
      expect(c.gpsOn, isTrue);
      async.elapse(const Duration(seconds: 61));
      expect(c.sentOf(cmdSendTelemetryReq), 1, reason: 'the refresh started');
    });
  });

  test('asks only a radio with its GPS on and self telemetry', () async {
    radio(verCode: 9, gps: '0');
    await c.requestSelfPosition();
    radio(verCode: 5, gps: '1');
    await c.requestSelfPosition();
    expect(c.sentOf(cmdSendTelemetryReq), 0);

    radio(verCode: 9, gps: '1');
    await c.requestSelfPosition();
    expect(
      c.sent.where((f) => f[0] == cmdSendTelemetryReq).single,
      buildSendTelemetryReq(null),
      reason: 'no key: the radio answers for itself',
    );
  });

  test('the reply moves the radio, with no contact sync', () async {
    final syncs = c.sentOf(cmdGetContacts);
    c.handleFrameForTest(_telemetry(selfKey, 41.8301, -71.4012, alt: 34.3));
    expect(c.selfLatitude, closeTo(41.8301, 1e-9));
    expect(c.selfLongitude, closeTo(-71.4012, 1e-9));
    expect(c.selfGps.value?.altitude, closeTo(34.3, 1e-9));
    await settle();
    expect(c.sentOf(cmdGetContacts), syncs);
  });

  test("a contact's telemetry isn't the radio's", () {
    c.handleFrameForTest(_telemetry(peerKey, 40.0, -70.0));
    expect(c.selfLatitude, closeTo(41.812345, 1e-9));
  });

  test("standing still keeps SELF_INFO's finer figure", () {
    c.handleFrameForTest(_telemetry(selfKey, 41.8123, -71.4123, alt: 30.7));
    expect(c.selfLatitude, closeTo(41.812345, 1e-9));
    expect(c.selfLongitude, closeTo(-71.412345, 1e-9));
    expect(
      c.selfGps.value?.altitude,
      closeTo(30.7, 1e-9),
      reason: 'the GPS dialog still sees the new reading',
    );
  });

  // After a restart with no fix, a radio reports the position it stored at
  // its last settings save, with altitude 0 (firmware MyMesh.cpp), and the
  // same SELF_INFO gave at connect. Pathfinder must not take it for a fix.
  test("a restarted radio's stored position is never live or fresh", () {
    for (var i = 0; i < 3; i++) {
      c.handleFrameForTest(_telemetry(selfKey, 41.8123, -71.4123));
    }
    expect(c.selfPositionIsLive, isFalse);
    expect(c.selfGpsIsFresh, isFalse);
  });

  test('a reading that moved off the position at connect is live', () {
    c.handleFrameForTest(_telemetry(selfKey, 41.8301, -71.4012, alt: 34.3));
    expect(c.selfPositionIsLive, isTrue);
  });

  group('every way off a radio forgets its fix', () {
    void liveFix() {
      radio(verCode: 9, gps: '1');
      c.handleFrameForTest(_telemetry(selfKey, 41.8301, -71.4012, alt: 34.3));
      c.handleFrameForTest(_telemetry(selfKey, 41.8301, -71.4012, alt: 34.5));
      expect(c.selfPositionIsLive, isTrue);
      expect(c.selfGps.value, isNotNull);
      expect(c.selfGpsIsFresh, isTrue);
    }

    void forgotten() {
      expect(c.selfPositionIsLive, isFalse);
      expect(c.selfGps.value, isNull);
      expect(c.selfGpsIsFresh, isFalse);
      expect(c.selfGpsChangedAt, isNull);
    }

    test('a disconnect, and its poll stops', () {
      fakeAsync((async) {
        liveFix();
        unawaited(c.disconnect());
        async.flushMicrotasks();
        forgotten();

        // The next radio answers DEVICE_INFO before its GPS setting comes:
        // the old poll must not ask it.
        final asked = c.sentOf(cmdSendTelemetryReq);
        c.handleFrameForTest([respCodeDeviceInfo, 9, 50, 8]);
        async.elapse(const Duration(minutes: 2));
        expect(c.sentOf(cmdSendTelemetryReq), asked);
      });
    });

    test('a Bluetooth drop', () {
      fakeAsync((async) {
        liveFix();
        c.handleBleDropForTest();
        forgotten();
      });
    });

    test('back on the radio, its first reading is not fresh', () {
      fakeAsync((async) {
        liveFix();
        c.handleBleDropForTest();
        c.handleFrameForTest(_selfInfo(selfKey, 41.812345, -71.412345));
        radio(verCode: 9, gps: '1');
        c.handleFrameForTest(_telemetry(selfKey, 41.8301, -71.4012, alt: 34.9));
        expect(c.selfGpsIsFresh, isFalse, reason: 'grey for one poll');
        expect(c.selfPositionMayBeOld, isTrue);
      });
    });
  });

  // The map's blue dot (safety review CH-07): a radio that lost its fix
  // keeps reporting the last one, exactly. For the screen only: Pathfinder
  // keeps selfPositionIsLive, which never expires (#206).
  group('a fresh GPS position', () {
    // A radio with a fix standing still: its altitude moves in centimetres.
    void reading(double alt, {double lat = 41.8301, double lon = -71.4012}) =>
        c.handleFrameForTest(_telemetry(selfKey, lat, lon, alt: alt));

    test('takes two readings that differ', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        expect(c.selfGpsIsFresh, isFalse, reason: 'nothing to compare it with');
        expect(c.selfPositionMayBeOld, isTrue);
        reading(34.5);
        expect(c.selfGpsIsFresh, isTrue);
        expect(c.selfPositionMayBeOld, isFalse);
        expect(c.selfGpsChangedAt, isNotNull);
      });
    });

    test('ends 3 min after the last change, and says so', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(34.5);
        final changedAt = c.selfGpsChangedAt;
        async.elapse(const Duration(milliseconds: 100));
        var notified = 0;
        c.addListener(() => notified++);

        // The fix is lost: every poll gets the last reading again.
        for (var i = 0; i < 2; i++) {
          async.elapse(const Duration(seconds: 60));
          reading(34.5);
          expect(c.selfGpsIsFresh, isTrue);
        }
        async.elapse(const Duration(seconds: 59));
        expect(c.selfGpsIsFresh, isTrue);
        async.elapse(const Duration(seconds: 1));
        expect(c.selfGpsIsFresh, isFalse);
        expect(c.selfPositionMayBeOld, isTrue);
        async.elapse(const Duration(milliseconds: 100));
        expect(notified, 1, reason: 'the dot turns grey with no new reading');
        expect(c.selfGpsChangedAt, changedAt, reason: '"Last known" time');
        expect(
          c.selfPositionIsLive,
          isTrue,
          reason: "Pathfinder's flag never expires",
        );

        reading(34.6);
        expect(c.selfGpsIsFresh, isTrue, reason: 'a fix again');
        async.elapse(const Duration(milliseconds: 100));
        expect(notified, 2);
      });
    });

    test('a phone that slept past the 3 min: the next repeat ends it', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(34.5);
        c.backdateSelfGpsChangeForTest(const Duration(hours: 1));
        expect(c.selfGpsIsFresh, isTrue, reason: 'its timer has not run');
        reading(34.5);
        expect(c.selfGpsIsFresh, isFalse);
      });
    });

    test('a reading of no position is no fix', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(0, lat: 0, lon: 0);
        expect(c.selfGpsIsFresh, isFalse);
      });
    });

    test('a typed position ends it, and the radio reporting it is no fix', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(34.5);
        unawaited(c.setNodeLocation(lat: 40, lon: 2));
        async.flushMicrotasks();
        expect(c.selfGpsIsFresh, isFalse);
        expect(c.selfGpsChangedAt, isNull);

        // A radio with no fix reports the typed spot from then on.
        reading(34.5, lat: 40, lon: 2);
        reading(34.5, lat: 40, lon: 2);
        expect(c.selfGpsIsFresh, isFalse);
      });
    });

    test('GPS off: a typed position is never "may be old"', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '0');
        expect(c.selfGpsIsFresh, isFalse);
        expect(c.selfPositionMayBeOld, isFalse);
      });
    });
  });

  // 2026-11-30: a radio's GPS chip ran 4,000 km and 900 km up in two hours
  // on a desk, calling every fix valid.
  group('a reading that cannot be true', () {
    late AppDebugLogService log;
    void reading(double alt, {double lat = 41.8301, double lon = -71.4012}) =>
        c.handleFrameForTest(_telemetry(selfKey, lat, lon, alt: alt));
    List<String> gpsLog() => [
      for (final e in log.entries)
        if (e.tag == 'GPS') e.message,
    ];
    int gpsSets(String value) => c.sent
        .where((f) => listEquals(f, buildSetCustomVarFrame(value)))
        .length;

    setUp(() {
      log = AppDebugLogService();
      appLogger.initialize(log, enabled: true);
    });
    tearDown(() => appLogger.initialize(AppDebugLogService()));

    test('is dropped: the position stays, as no fix from that moment', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(34.5);
        expect(c.selfGpsIsFresh, isTrue);

        reading(-1169, lat: 41.8240, lon: -71.4070);
        expect(c.selfGps.value?.altitude, closeTo(34.5, 1e-9));
        expect(c.selfLatitude, closeTo(41.8301, 1e-9));
        expect(c.selfGpsIsFresh, isFalse);
        expect(c.selfPositionMayBeOld, isTrue);
        async.elapse(MeshCoreConnector.gpsRestartOffFor);
      });
    });

    // The radio keeps the refused position, also over its own restart, and
    // reports it at the next connect.
    test('is not taken at a reconnect to the same radio either', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(40, lat: 45.9301);
        async.elapse(MeshCoreConnector.gpsRestartOffFor);

        c.handleFrameForTest(_selfInfo(selfKey, 45.9301, -71.4012));
        async.elapse(const Duration(milliseconds: 100));
        expect(c.selfLatitude, closeTo(41.8301, 1e-9));
        reading(40, lat: 45.9301);
        expect(c.selfLatitude, closeTo(41.8301, 1e-9));
        expect(c.selfGps.value?.latitude, closeTo(41.8301, 1e-9));
      });
    });

    test('another radio starts with nothing held against it', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(40, lat: 45.9301);
        async.elapse(MeshCoreConnector.gpsRestartOffFor);

        c.handleFrameForTest(_selfInfo(peerKey, 45.9301, -71.4012));
        async.elapse(const Duration(milliseconds: 100));
        expect(c.selfLatitude, closeTo(45.9301, 1e-9));
      });
    });

    test('turns the GPS off and on, and the log says so', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(-1169);
        async.flushMicrotasks();
        expect(gpsSets('gps:0'), 1);
        expect(gpsSets('gps:1'), 0);
        expect(c.gpsOn, isTrue, reason: "the app's setting stays on");
        async.elapse(MeshCoreConnector.gpsRestartOffFor);
        expect(gpsSets('gps:1'), 1);
        expect(gpsLog(), [
          'GPS reading refused: altitude -1169 m',
          'GPS off and on number 1; the next after 15 min if still refused',
          'GPS is on again',
        ]);
      });
    });

    test('a link gone while the GPS was off turns it on when the radio is '
        'back', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(-1169);
        async.flushMicrotasks();
        c.linked = false;
        c.handleBleDropForTest();
        async.elapse(MeshCoreConnector.gpsRestartOffFor);
        expect(gpsSets('gps:1'), 0);

        c.linked = true;
        c.handleFrameForTest(_selfInfo(selfKey, 41.812345, -71.412345));
        radio(verCode: 9, gps: '0');
        async.flushMicrotasks();
        expect(gpsSets('gps:1'), 1);
        expect(c.gpsOn, isTrue);
        expect(gpsLog().last, 'GPS is on again');
      });
    });

    test('a report of the GPS off on the same link waits for the restart to '
        'end', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(-1169);
        async.flushMicrotasks();
        radio(verCode: 9, gps: '0');
        async.flushMicrotasks();
        expect(gpsSets('gps:1'), 0);
        expect(c.gpsOn, isTrue, reason: "the app's setting stays on");

        async.elapse(MeshCoreConnector.gpsRestartOffFor);
        expect(gpsSets('gps:1'), 1);
      });
    });

    test('a GPS setting the user made meanwhile is left as it is', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(-1169);
        async.flushMicrotasks();
        unawaited(c.setCustomVar('gps:0'));
        async.elapse(MeshCoreConnector.gpsRestartOffFor);
        expect(gpsSets('gps:1'), 0);
        expect(c.gpsOn, isFalse);
      });
    });

    test('a write that fails is logged, not thrown', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        c.writesFail = true;
        reading(-1169);
        async.elapse(MeshCoreConnector.gpsRestartOffFor);
        expect(gpsLog().last, startsWith('GPS off and on not sent'));
        c.writesFail = false;
      });
    });

    test('goes off and on once in 15 min, however many are refused', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        for (var i = 0; i < 12; i++) {
          reading(-1169.0 - i);
        }
        async.elapse(MeshCoreConnector.gpsRestartOffFor);
        expect(gpsSets('gps:0'), 1);
        expect(
          gpsLog(),
          contains('GPS readings still refused, 10 so far: altitude -1178 m'),
        );
      });
    });

    test('a jump no aircraft makes is one too', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(40, lat: 41.9301);
        expect(c.selfGps.value?.latitude, closeTo(41.8301, 1e-9));
        expect(gpsLog().first, contains('11.1 km in 0 s'));
        async.elapse(MeshCoreConnector.gpsRestartOffFor);
      });
    });

    // Parts of the false run looked like a flight.
    test('after one, three in a row must agree, and the log says so', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        reading(-1169);
        async.elapse(MeshCoreConnector.gpsRestartOffFor);
        reading(35.1);
        reading(35.2);
        expect(c.selfGps.value?.altitude, closeTo(34.3, 1e-9));
        reading(35.3);
        expect(c.selfGps.value?.altitude, closeTo(35.3, 1e-9));
        expect(
          gpsLog().last,
          'GPS readings taken again after 3 refused, '
          '0 min after GPS off and on number 1',
        );
      });
    });

    test('a refused one repeated is the chip with no fix: never taken', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(34.3);
        for (var i = 0; i < 6; i++) {
          reading(40, lat: 41.9301);
        }
        expect(c.selfGps.value?.latitude, closeTo(41.8301, 1e-9));
        async.elapse(MeshCoreConnector.gpsRestartOffFor);
      });
    });

    test('indoor wander and no position yet are left alone', () {
      fakeAsync((async) {
        radio(verCode: 9, gps: '1');
        reading(0, lat: 0, lon: 0);
        reading(34.3);
        reading(180, lat: 41.8310);
        reading(40, lat: 41.8296, lon: -71.4020);
        expect(c.selfGps.value?.altitude, closeTo(40, 1e-9));
        expect(gpsLog(), isEmpty);
        expect(gpsSets('gps:0'), 0);
      });
    });
  });
  // Firmware 1.19 says how old its position is (`gps`), so a radio
  // standing still with a fix is current: its reading never changes, and
  // the map, TRAX and TREX took it as old.
  group("firmware 1.19: the radio's own GPS report", () {
    void reading(double alt) =>
        c.handleFrameForTest(_telemetry(selfKey, 41.8301, -71.4012, alt: alt));
    void report(String state, [String fix = '']) {
      c.gpsReplies = {'gps': '> $state', 'gps fix': '> $fix', 'gps diag': ''};
      unawaited(c.readGpsStatus());
    }

    test('standing still with a fix is fresh and live, until it is 3 min '
        'old', () {
      fakeAsync((async) {
        radio(verCode: 14, gps: '1');
        reading(34.3);
        reading(34.3);
        expect(c.selfGpsIsFresh, isFalse, reason: 'the reading never moved');

        report('on, active, 7 sats 1s ago, continuous', 'Fix (7 sat): 1, 2');
        async.flushMicrotasks();
        expect(c.selfGpsIsFresh, isTrue);
        expect(c.selfPositionMayBeOld, isFalse);
        expect(c.selfPositionIsLive, isTrue);
        expect(c.radioGps?.satellites, 7);
        expect(
          DateTime.now().difference(c.selfGpsChangedAt!).inMilliseconds,
          inInclusiveRange(1000, 2500),
          reason: '"1s" is 1 to 2 s: the older end',
        );

        reading(34.3);
        expect(c.selfGpsIsFresh, isTrue, reason: 'the report knows better');
        async.elapse(const Duration(minutes: 3));
        expect(c.selfGpsIsFresh, isFalse, reason: 'no newer report');
      });
    });

    test(
      "a fix now with an older kept position goes by the position's age",
      () {
        fakeAsync((async) {
          radio(verCode: 14, gps: '1');
          report('on, active, 7 sats 4m ago, continuous', 'Fix (5 sat): 1, 2');
          async.flushMicrotasks();
          expect(c.radioGps?.fix, isTrue);
          expect(c.selfGpsIsFresh, isFalse);
        });
      },
    );

    test('an old fix is no fix; a GPS asleep since its last wake still '
        'works', () {
      fakeAsync((async) {
        radio(verCode: 14, gps: '1');
        report('on, active, 4 sats 12m ago, continuous');
        async.flushMicrotasks();
        expect(c.selfGpsIsFresh, isFalse);
        expect(c.gpsAsleepWithFix, isFalse);
        expect(
          DateTime.now().difference(c.selfGpsChangedAt!).inMinutes,
          13,
          reason: '"12m" is 12 to 13 min: the older end',
        );

        report('on, waiting, 8 sats 6m ago, periodic (900s)');
        async.flushMicrotasks();
        expect(c.selfGpsIsFresh, isFalse, reason: 'the position is 6 min old');
        expect(c.gpsAsleepWithFix, isTrue);

        report('on, waiting, 8 sats 5h ago, periodic (900s)');
        async.flushMicrotasks();
        expect(c.gpsAsleepWithFix, isFalse, reason: 'its wakes find no fix');
      });
    });

    test('off, or readings refused as impossible: no fix', () {
      fakeAsync((async) {
        radio(verCode: 14, gps: '1');
        report('off, continuous');
        async.flushMicrotasks();
        expect(c.selfGpsIsFresh, isFalse);

        reading(34.3);
        reading(-1169);
        report('on, active, 7 sats 1s ago, continuous', 'Fix (7 sat): 1, 2');
        async.flushMicrotasks();
        expect(c.selfGpsIsFresh, isFalse);
        async.elapse(MeshCoreConnector.gpsRestartOffFor);
      });
    });

    test('a report counts for 2 min, then the reading changing does', () {
      fakeAsync((async) {
        radio(verCode: 14, gps: '1');
        report('on, active, no fix, continuous', 'No fix, acq 45s');
        async.flushMicrotasks();
        reading(34.3);
        reading(34.5);
        expect(c.selfGpsIsFresh, isFalse, reason: 'the report says no fix');

        var notified = 0;
        c.addListener(() => notified++);
        c.gpsReplies = null; // stops answering
        async.elapse(MeshCoreConnector.radioGpsCountsFor);
        expect(c.radioGps, isNull);
        expect(notified, greaterThan(0));
        reading(34.7);
        expect(c.selfGpsIsFresh, isTrue);
      });
    });

    test('asked with the position, never twice within 9 s, not while the '
        'radio syncs, and the details only for the My location sheet', () {
      fakeAsync((async) {
        c.gpsReplies = {
          'gps': '> on, active, no fix, continuous',
          'gps fix': '> No fix, acq 45s',
          'gps diag': '> sat:0',
        };
        radio(verCode: 14, gps: '1');
        async.elapse(const Duration(seconds: 61));
        expect(c.asked, isEmpty, reason: 'still syncing');

        c.markInitialSyncCompleteForTest();
        async.elapse(const Duration(seconds: 60));
        expect(c.asked, ['gps']);
        c.addSelfPositionViewer(); // the map
        async.flushMicrotasks();
        expect(c.asked, ['gps'], reason: 'asked just now');
        async.elapse(const Duration(seconds: 10));
        expect(c.asked, ['gps', 'gps'], reason: 'the map shows no details');
        c.addGpsDetailViewer();
        async.flushMicrotasks();
        expect(c.asked.skip(2), [
          'gps',
          'gps fix',
          'gps diag',
        ], reason: 'the sheet waits for them');
        c.askRadioGps();
        async.flushMicrotasks();
        expect(c.asked, hasLength(5), reason: 'they are in');
        c.removeGpsDetailViewer();
        c.removeSelfPositionViewer();
      });
    });

    test('the My location sheet gets the details at once, even right after '
        'a read without them', () {
      fakeAsync((async) {
        c.gpsReplies = {
          'gps': '> on, active, 7 sats 1s ago, continuous',
          'gps fix': '> Fix (7 sat): 1, 2',
          'gps diag': '> sat:7 fm:3',
        };
        c.markInitialSyncCompleteForTest();
        radio(verCode: 14, gps: '1');
        c.hold = Completer();
        async.elapse(const Duration(seconds: 60));
        expect(c.asked, ['gps']);

        c.addGpsDetailViewer();
        c.hold!.complete();
        async.flushMicrotasks();
        expect(c.asked, ['gps', 'gps', 'gps fix', 'gps diag']);
        expect(c.radioGps?.detailed, isTrue);
        expect(c.radioGps?.fix, isTrue);
        c.removeGpsDetailViewer();
      });
    });

    test('a radio that does not answer is asked no more than every 9 s, '
        'even while the sheet waits for the details', () {
      fakeAsync((async) {
        c.gpsReplies = {}; // every command unknown: no report
        c.markInitialSyncCompleteForTest();
        radio(verCode: 14, gps: '1');
        c.addGpsDetailViewer();
        async.flushMicrotasks();
        expect(c.asked, ['gps', 'gps fix', 'gps diag']);
        c.addSpeedViewer();
        async.elapse(const Duration(seconds: 8));
        expect(c.asked, hasLength(3));
        async.elapse(const Duration(seconds: 5));
        expect(c.asked, hasLength(6), reason: 'once more, after 9 s');
        c.removeSpeedViewer();
        c.removeGpsDetailViewer();
      });
    });

    test('a report that makes the position live says so', () {
      fakeAsync((async) {
        radio(verCode: 14, gps: '1');
        // Where the radio already was: only the altitude moves.
        c.handleFrameForTest(_telemetry(selfKey, 41.8123, -71.4123, alt: 3));
        c.handleFrameForTest(_telemetry(selfKey, 41.8123, -71.4123, alt: 4));
        expect(c.selfGpsIsFresh, isTrue);
        expect(c.selfPositionIsLive, isFalse);
        async.elapse(const Duration(seconds: 1)); // notified

        var notified = 0;
        c.addListener(() => notified++);
        report('on, active, 7 sats 1s ago, continuous', 'Fix (7 sat): 1, 2');
        async.elapse(const Duration(seconds: 1));
        expect(c.selfPositionIsLive, isTrue);
        expect(notified, 1);
      });
    });

    test('Locate now wakes the GPS and reads its report; a refusal reads '
        'nothing', () {
      fakeAsync((async) {
        radio(verCode: 14, gps: '1');
        c.gpsReplies = {
          'gps once': 'OK - waking gps',
          'gps': '> on, active, 8 sats 6m ago, periodic (900s)',
        };
        bool? ok;
        c.locateNow().then((v) => ok = v);
        async.flushMicrotasks();
        expect(ok, isTrue);
        expect(c.asked, ['gps once', 'gps']);
        expect(c.radioGps?.activity, GpsActivity.active);

        c.gpsReplies!['gps once'] = 'Error, gps hw switch off';
        c.locateNow().then((v) => ok = v);
        async.flushMicrotasks();
        expect(ok, isFalse);
        expect(c.asked, ['gps once', 'gps', 'gps once']);
      });
    });

    test('older firmware is never asked', () {
      fakeAsync((async) {
        c.markInitialSyncCompleteForTest();
        radio(verCode: 9, gps: '1');
        async.elapse(const Duration(seconds: 61));
        c.addSelfPositionViewer();
        async.flushMicrotasks();
        expect(c.asked, isEmpty);
        expect(c.radioGps, isNull);
        c.removeSelfPositionViewer();
      });
    });
  });
}
