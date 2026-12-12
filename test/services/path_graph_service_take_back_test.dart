import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Second review, 2026-12-12: Pathfinder held one failure per route, so of
// two tries on one route told failed and both delivered after all, the
// second found nothing to take back, and its delivery was lost.

class _Connector extends MeshCoreConnector {
  @override
  String get selfPublicKeyHex => 'ab' * 32;
  @override
  int get pathHashByteWidth => 2;
  @override
  bool get isConnected => true;
  @override
  bool get hasDmSendsInFlight => true;

  @override
  Future<void> requestSelfPosition() async {}

  @override
  Future<void> sendRepeaterDiscovery({bool automatic = false}) async {}
}

final _ann = Contact(
  publicKey: Uint8List.fromList([0xA0, 0xA0, ...List.filled(30, 0x22)]),
  name: 'Ann',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 12),
);

const _route = PathSelection(
  pathBytes: [0xAA, 0x77, 0xA2, 0x77],
  hopCount: 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  Future<(PathGraphService, _Connector)> started() async {
    final c = _Connector();
    final service = PathGraphService()..autoDiscoverJitterMax = Duration.zero;
    await service.start(c, database: NativeDatabase.memory());
    addTearDown(service.stop);
    return (service, c);
  }

  test('two tries on one route told failed: each delivery after all takes '
      'one failure back', () async {
    final (service, c) = await started();
    c.onSendAttemptResult!(_ann, _route, false, null, 1);
    c.onSendAttemptResult!(_ann, _route, false, null, 1);
    expect(service.graphFailed, 2);
    // Her ACK of the second try lists the first; then that ACK itself,
    // late for the second try's timeout.
    c.onMeshTraxTryArrived!(_ann, _route);
    c.onSendArrivedAfterAll!(_ann, _route, 1);
    expect(service.graphFailed, 0);
    expect(service.graphDelivered, 2);
  });

  test(
    'a late ACK with no failure held against its route is a delivery',
    () async {
      final (service, c) = await started();
      c.onSendAttemptResult!(_ann, _route, false, null, 1);
      // A delivery on the route since clears what was held.
      c.onSendAttemptResult!(_ann, _route, true, 900, 2);
      c.onSendArrivedAfterAll!(_ann, _route, 1);
      expect(service.graphFailed, 1);
      expect(service.graphDelivered, 2);
    },
  );
}
