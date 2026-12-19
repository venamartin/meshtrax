import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/path_graph/frame_adapter.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:path_graph/path_graph.dart'
    show FloodReason, FloodResult, ObservationOrigin;
import 'package:shared_preferences/shared_preferences.dart';

// Their way back (dm-rules.md section 1, rule 2): where a room's way back
// ends, from a routed post of theirs heard with hops still to go, and that
// it works while a routed post of theirs reached this radio itself in the
// last 10 minutes (owner, 2026-12-16). The repeaters are the real mesh's:
// A277 and F5EE, where a room's way back ends, and BEEF, heard where this
// radio is now.

class _Connector extends MeshCoreConnector {
  @override
  String get selfPublicKeyHex => 'e0' * 32;
  @override
  int get pathHashByteWidth => 2;
  @override
  bool get isConnected => true;

  @override
  Future<void> requestSelfPosition() async {}

  @override
  Future<void> sendRepeaterDiscovery({bool automatic = false}) async {}
}

final _room = Contact(
  publicKey: Uint8List.fromList([0x70, 0x70, ...List.filled(30, 0x22)]),
  name: 'Room',
  type: advTypeRoom,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 14),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;
  late PathGraphService service;
  late _Connector c;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    now = DateTime(2026, 12, 16, 9);
    c = _Connector();
    service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory(), now: () => now);
    addTearDown(service.stop);
  });

  /// [minutes] go by, with BEEF heard each minute and nothing else.
  void onlyBeefHeard(int minutes) {
    for (var i = 0; i < minutes; i++) {
      now = now.add(const Duration(minutes: 1));
      service.graph!.observeRepeaterHeard('BEEF', rxSnr: 6);
    }
  }

  test('SW-1: a routed post of the room heard with F5EE still to go names '
      "F5EE as its way back's end, and files nothing else", () {
    c.onPassingCopyHeard!(
      _room.publicKeyHex,
      const [0xF5, 0xEE],
      2,
      0x30,
      Uint8List.fromList(const [0xE0, 0x70, 0x31, 0x32, 1, 2, 3, 4]),
    );
    final graph = service.graph!;
    expect(
      graph.ingressCandidates(_room.publicKeyHex),
      isEmpty,
      reason: 'it never names the repeater that sent that copy',
    );
    expect(graph.liveRouteHops(_room.publicKeyHex), isNull);
    onlyBeefHeard(11);
    expect(
      service.roomNeedsRelearnAfterMove(_room),
      isTrue,
      reason: 'F5EE neither heard nor proved for 10 minutes, BEEF heard',
    );
  });

  test('SW-2: a routed post of the room that reached this radio itself '
      'says its way back works: no flooded login for 10 minutes after it', () {
    final graph = service.graph!;
    // A post of mine reached the room by A277: its way back ends there.
    graph.reportSendResult(
      Uint8List.fromList(const [0xA2, 0x77, 0xBE, 0xEF]),
      true,
      contactPubkey: _room.publicKeyHex,
    );
    onlyBeefHeard(10);
    now = now.add(const Duration(seconds: 30));
    // Its next routed post, heard with A277 still to go, then this radio's
    // own copy of it, from that last repeater.
    final post = Uint8List.fromList(const [0xE0, 0x70, 0x41, 0x42, 5, 6, 7]);
    c.onPassingCopyHeard!(
      _room.publicKeyHex,
      const [0xA2, 0x77],
      2,
      0x30,
      post,
    );
    // The id a passing copy and the arrival share: the packet's fingerprint
    // (an assumption of this test; the connector's tests pin it).
    c.onTheirRoutedArrival!(_room.publicKeyHex, payloadFingerprint(post));
    now = now.add(const Duration(seconds: 30));
    graph.observeRepeaterHeard('BEEF', rxSnr: 6);
    expect(
      service.roomNeedsRelearnAfterMove(_room),
      isFalse,
      reason: 'A277 unheard for 11 minutes, but their way back works',
    );
    onlyBeefHeard(9);
    now = now.add(const Duration(seconds: 31));
    graph.observeRepeaterHeard('BEEF', rxSnr: 6);
    expect(
      service.roomNeedsRelearnAfterMove(_room),
      isTrue,
      reason: '10 minutes after the arrival, with A277 still unheard',
    );
  });

  // Review, 2026-12-18: the way to a room's code stood in for the chooser's
  // flood whatever its reason, rule 2's too, so the room never learned its
  // new way back (dm-rules.md, rule 2).
  test('SW-3: a room whose way back is left behind gets no way to its code: '
      'its tries flood; a repeater with none known gets one', () {
    final graph = service.graph!;
    final hill = Contact(
      publicKey: Uint8List.fromList([0x71, 0x71, ...List.filled(30, 0x33)]),
      name: 'Hill',
      type: advTypeRepeater,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 2,
      lastSeen: DateTime(2026, 12, 14),
    );
    graph.updateConfig(graph.config.copyWith(newCodeConfirmMinutes: 0));
    // BEEF hears this radio, and carries to the room and to Hill.
    graph.observeOwnEcho(Uint8List.fromList(const [0xBE, 0xEF]), 2);
    for (var i = 0; i < 20; i++) {
      for (final to in const [
        [0x70, 0x70],
        [0x71, 0x71],
      ]) {
        graph.observePath(Uint8List.fromList([0xBE, 0xEF, ...to]), 2,
            const ObservationOrigin.anonymous(),
            messageId: 'beef-$to-$i', lastHopHeard: false);
      }
    }
    // The room's way back ends at F5EE, not heard since.
    c.onPassingCopyHeard!(
      _room.publicKeyHex,
      const [0xF5, 0xEE],
      2,
      0x30,
      Uint8List.fromList(const [0xE0, 0x70, 0x51, 0x52, 1, 2, 3, 4]),
    );
    onlyBeefHeard(11);
    expect(
      graph.findPath(_room.publicKeyHex),
      isA<FloodResult>().having(
          (r) => r.reason, 'reason', FloodReason.wayBackLeftBehind),
    );
    expect(service.candidatesFor(_room), isEmpty,
        reason: 'only a flood teaches the room its new way back');
    expect(
      [for (final s in service.candidatesFor(hill)!) s.pathBytes],
      [
        [0xBE, 0xEF],
      ],
      reason: 'with no way back known, the way to its code from BEEF',
    );
  });
}
