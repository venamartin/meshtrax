import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Their packet never decides where my route starts: only a repeater that
// proved it hears this radio does (owner, 2026-12-12: "Why on earth would I
// try and send a message starting at a repeater I can hear but it can not
// hear me. That makes zero sense."). The routes a DM and its ACK take come
// from Pathfinder's chooser alike.

class _Connector extends MeshCoreConnector {
  @override
  String get selfPublicKeyHex => 'ab' * 32;
  @override
  int get pathHashByteWidth => 2;
  @override
  bool get isConnected => true;

  @override
  Future<void> requestSelfPosition() async {}

  @override
  Future<void> sendRepeaterDiscovery({bool automatic = false}) async {}
}

final _bob = Contact(
  publicKey: Uint8List.fromList([0xB0, 0xB0, ...List.filled(30, 0x11)]),
  name: 'Bob',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 12),
);

String _hex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join().toUpperCase();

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
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    addTearDown(service.stop);
    return (service, c);
  }

  /// [start] proved it hears this radio, by a send to Bob via BEEF that
  /// was delivered, and is heard now.
  void proved(PathGraphService service, List<int> start) {
    service.graph!.reportSendResult(
      Uint8List.fromList([...start, 0xBE, 0xEF]),
      true,
      contactPubkey: _bob.publicKeyHex,
    );
    service.graph!.observeRepeaterHeard(_hex(start));
  }

  /// Bob's routed DM came by 1312 then A277: this radio heard A277.
  void theirDm(_Connector c, {bool wholeWay = true}) => c.onRoutedCopyOpened!(
    _bob.publicKeyHex,
    Uint8List.fromList(const [0x13, 0x12, 0xA2, 0x77]),
    2,
    0x30,
    Uint8List.fromList(const [0xB0, 0xAB, 1, 2, 3, 4]),
    wholeWay: wholeWay,
  );

  String firstRoute(_Connector c) =>
      _hex(c.graphRouteCandidates!(_bob)!.first.pathBytes);

  test('their DM came by a repeater this radio only hears, while another '
      'proved it hears this radio: the route starts at that one', () async {
    final (service, c) = await started();
    proved(service, const [0xAA, 0x77]);
    service.graph!.observeRepeaterHeard('A277');
    theirDm(c);
    expect(firstRoute(c), startsWith('AA77'));
  });

  test('their DM came by a repeater this radio only hears, and none has '
      'proved it hears this radio: no route starts anywhere', () async {
    final (service, c) = await started();
    service.graph!.observeRepeaterHeard('A277');
    theirDm(c);
    expect(c.graphRouteCandidates!(_bob), isEmpty, reason: 'it floods');
  });

  // A long route is carried as its ends only: the packet names its first
  // two repeaters, not the ones near this radio.
  test(
    'a long route carried as its ends only says nothing of their way',
    () async {
      final (service, c) = await started();
      theirDm(c, wholeWay: false);
      expect(service.graph!.liveRouteHops(_bob.publicKeyHex), isNull);
      theirDm(c);
      expect(service.graph!.liveRouteHops(_bob.publicKeyHex), 2);
    },
  );
}
