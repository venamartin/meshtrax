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
import 'package:path_graph/path_graph.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The owner's example (2026-12-14), through the service's hooks: "I always
// need to send via A277 because it can hear me really well. Bob always
// needs to send via AB77 because it can hear him really well." Bob's flood
// reached me on AB77,1000,A277; my route to Bob is A277,1000,AB77. A277 and
// 1000 are repeaters of the real mesh, and A277 to 1000 a link it carries.

class _Connector extends MeshCoreConnector {
  // Not 0xAB: AB77 is Bob's repeater, and a key starting with its first
  // byte would read some of his packets as my own.
  @override
  String get selfPublicKeyHex => 'e0' * 32;
  @override
  int get pathHashByteWidth => 2;
  @override
  bool get isConnected => true;
  @override
  bool get canSendMeshTraxDms => true;
  @override
  bool sendsMeshTrax(String contactKeyHex) =>
      contactKeyHex.toLowerCase() == _bob.publicKeyHex.toLowerCase();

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
  lastSeen: DateTime(2026, 12, 14),
);

const _a277 = [0xA2, 0x77];
const _k1000 = [0x10, 0x00];
const _ab77 = [0xAB, 0x77];

Uint8List _path(List<int> bytes) => Uint8List.fromList(bytes);

String _hex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join().toUpperCase();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    now = DateTime(2026, 12, 14, 9);
  });

  /// The mesh of the example, seeded through the service's graph:
  /// - the links A277→1000 and 1000→AB77, each heard carrying 30 packets;
  /// - at t0, 1000 proves it hears this radio: three echoes of my floods;
  /// - a minute later 1000 is heard loud (+9 dB), and A277 proves itself by
  ///   passing on 20 DM tries of mine, each counted in its record.
  Future<(PathGraphService, _Connector, PathGraph)> ownersMesh() async {
    final c = _Connector();
    final service = PathGraphService()..autoDiscoverJitterMax = Duration.zero;
    await service.start(c, database: NativeDatabase.memory(), now: () => now);
    addTearDown(service.stop);
    final graph = service.graph!;
    graph.updateConfig(graph.config.copyWith(newCodeConfirmMinutes: 0));
    for (var i = 0; i < 30; i++) {
      graph.observePath(
        _path([..._a277, ..._k1000]),
        2,
        const ObservationOrigin.anonymous(),
        messageId: 'a277-1000-$i',
        lastHopHeard: false,
      );
      graph.observePath(
        _path([..._k1000, ..._ab77]),
        2,
        const ObservationOrigin.anonymous(),
        messageId: '1000-ab77-$i',
        lastHopHeard: false,
      );
    }
    for (var i = 0; i < 3; i++) {
      graph.observeOwnEcho(_path(_k1000), 2);
    }
    now = now.add(const Duration(minutes: 1));
    for (var i = 0; i < 10; i++) {
      graph.observeRepeaterHeard('1000', rxSnr: 9);
    }
    for (var i = 0; i < 20; i++) {
      graph.observePassedOn(_path([..._a277, ..._k1000]), 2);
    }
    return (service, c, graph);
  }

  /// Bob's flood, opened from the copy that came AB77,1000,A277, and the
  /// list his phone sent: AB77 at +11 dB, 1000 at +2 dB.
  void bobsFloodAndList(_Connector c) {
    c.onFloodCopyOpened!(
      _bob.publicKeyHex,
      _path([..._ab77, ..._k1000, ..._a277]),
      2,
      32,
      _path(const [0xB0, 0xE0, 0x51, 0x52, 1, 2, 3, 4]),
    );
    c.onMeshTraxEnds!(
      _bob,
      _path([..._ab77, 11 + 128, ..._k1000, 2 + 128]),
      Uint8List(0),
      2,
    );
  }

  List<String> routes(_Connector c) => [
    for (final PathSelection r in c.graphRouteCandidates!(_bob)!)
      _hex(r.pathBytes),
  ];

  test('OS-1: my route to Bob is A277,1000,AB77, and none starts at 1000, '
      'though 1000 is heard loud and proved itself once', () async {
    final (_, c, _) = await ownersMesh();
    bobsFloodAndList(c);
    final all = routes(c);
    expect(all.first, 'A2771000AB77');
    expect(
      all.where((r) => r.startsWith('1000')),
      isEmpty,
      reason: '1000 proved itself before A277 last did: it starts nothing',
    );
  });

  test("OS-2: Bob's routed DM came through 1000: my ACK still starts at "
      'A277, never at 1000', () async {
    final (_, c, _) = await ownersMesh();
    bobsFloodAndList(c);
    // His routed MeshTrax DM, sent AB77,1000,A277, opened from 1000's
    // copy: the way it came never says where my ACK starts.
    c.onRoutedCopyOpened!(
      _bob.publicKeyHex,
      _path([..._ab77, ..._k1000]),
      2,
      24,
      _path(const [0xB0, 0xE0, 0x61, 0x62, 5, 6, 7, 8]),
      wholeWay: true,
    );
    final all = routes(c);
    expect(all, isNotEmpty);
    expect(all.first, 'A2771000AB77');
    expect(all.where((r) => r.startsWith('1000')), isEmpty);
    expect(all, isNot(contains('1000A277')));
    expect(all, isNot(contains('1000AB77')));
  });

  test('OS-3: the start in use, as the connector reads it, is A277; ten '
      'minutes unheard it is silent and in doubt, and 1000, heard all along, '
      'does not take it', () async {
    final (_, c, graph) = await ownersMesh();
    bobsFloodAndList(c);
    expect(c.graphStartState!(), (
      inUse: 'A277',
      inDoubt: false,
      silent: false,
    ));
    for (var i = 0; i < 11; i++) {
      now = now.add(const Duration(minutes: 1));
      graph.observeRepeaterHeard('1000', rxSnr: 9);
    }
    final state = c.graphStartState!();
    expect(state, (
      inUse: 'A277',
      inDoubt: true,
      silent: true,
    ), reason: 'hearing never lets a repeater in: only a proof does');
    expect(graph.startState(), state);
  });

  test('OS-4: 1000 answers a Discover after A277 last proved itself, at '
      '-5.3 dB: its share, about 0.5, does not take the start from A277 '
      '(21/22)', () async {
    final (_, c, graph) = await ownersMesh();
    bobsFloodAndList(c);
    now = now.add(const Duration(seconds: 30));
    graph.observeDiscoverResults([
      const DiscoverResponse(repeaterHash: '1000', uplinkSnr: -5.3),
    ]);
    expect(c.graphStartState!(), (
      inUse: 'A277',
      inDoubt: false,
      silent: false,
    ));
    expect(
      routes(c).first,
      'A2771000AB77',
      reason: 'A277 is searched to every end of his before 1000 is',
    );
  });
}
