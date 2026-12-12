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

// The way a routed DM of theirs came, turned round, is their own word in
// Pathfinder (DM rules, rule 3): the routes a DM and its ACK take come from
// there, and it leads only where a route may start (owner, 2026-12-12: "If
// you have a repeater next to you with 12db why on Earth would you go to
// one that you can't reach or have hardly ever reached?").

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

  test('their DM came by a repeater that proved it hears this radio: the '
      'way it came, turned round, leads', () async {
    final (service, c) = await started();
    proved(service, const [0xA2, 0x77]);
    theirDm(c);
    expect(firstRoute(c), 'A2771312');
  });

  test('their DM came by a repeater this radio only hears, while another '
      'proved it hears this radio: the route starts at that one', () async {
    final (service, c) = await started();
    proved(service, const [0xAA, 0x77]);
    service.graph!.observeRepeaterHeard('A277');
    theirDm(c);
    expect(firstRoute(c), startsWith('AA77'));
  });

  test('a long route carried as its ends only is no way back', () async {
    final (service, c) = await started();
    proved(service, const [0xA2, 0x77]);
    theirDm(c, wholeWay: false);
    expect(firstRoute(c), isNot('A2771312'));
  });
}
