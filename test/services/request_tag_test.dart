import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/repeater_command_service.dart';

class _Connector extends MeshCoreConnector {
  final written = <Uint8List>[];
  int roundTripMs = 2000;

  @override
  bool get isConnected => true;

  @override
  int calculateRoundTripTimeout({
    required int pathLength,
    int messageBytes = 100,
    Contact? contact,
  }) => roundTripMs;

  // Writes go at once, as to a radio whose air is quiet: a SENT comes
  // within milliseconds, never seconds.
  @override
  int estimatePacketAirtimeMs(int bytes) => 20;

  @override
  Future<void> writeToTransport(Uint8List data) async => written.add(data);
}

Uint8List _sent(int tag, {bool flood = false}) => Uint8List.fromList([
  respCodeSent,
  flood ? 1 : 0,
  ...(ByteData(8)
        ..setUint32(0, tag, Endian.little)
        ..setUint32(4, 5000, Endian.little))
      .buffer
      .asUint8List(),
]);

Uint8List _binaryResponse(int tag, List<int> payload) => Uint8List.fromList([
  pushCodeBinaryResponse,
  0,
  ...(ByteData(4)..setUint32(0, tag, Endian.little)).buffer.asUint8List(),
  ...payload,
]);

final _repeater = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0xC0 + i)),
  name: 'HILL',
  type: advTypeRepeater,
  pathLength: 0,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime.now(),
);

final _other = Uint8List.fromList(List.generate(32, (i) => 0x31 + i));

const _route = PathSelection(
  pathBytes: [],
  hopCount: 0,
  hashSize: 1,
  useFlood: false,
  source: RouteSource.firmware,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Review, 2026-12-22: the first SENT after the write was taken as the
  // request's, but a write just before it (another request, a DM try) is
  // answered first.
  test("a request's reply is found by its own SENT, not the one of the "
      'write before it', () async {
    final c = _Connector();
    // Another request went out just before; its SENT has not come back yet.
    final before = buildSendStatusRequestFrame(_other);
    c.recordOutgoingForTest(before);
    c.written.add(before);

    final answer = RepeaterCommandService(c).sendBinaryRequest(
      _repeater,
      Uint8List.fromList([reqTypeGetTelemetry]),
      retries: 1,
      plan: const [_route],
    );
    for (var i = 0; i < 200 && c.written.length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(c.written.map((f) => f[0]), [cmdSendStatusReq, cmdSendBinaryReq]);

    c.handleFrameForTest(_sent(0x1111));
    c.handleFrameForTest(_sent(0x2222));
    await Future<void>.delayed(Duration.zero);
    c.handleFrameForTest(_binaryResponse(0x2222, [7, 8, 9]));

    expect(await answer.timeout(const Duration(seconds: 1)), [7, 8, 9]);
  });

  // Review, 2026-12-22: a refused request's claim stayed, so the next
  // attempt's SENT went to it and that attempt's reply was dropped.
  test('after a refused attempt the next one finds its reply', () async {
    final c = _Connector();
    final answer = RepeaterCommandService(c).sendBinaryRequest(
      _repeater,
      Uint8List.fromList([reqTypeGetTelemetry]),
      retries: 2,
      plan: const [_route],
    );
    Future<void> written(int count) async {
      for (var i = 0; i < 300 && c.written.length < count; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    }

    await written(1);
    c.handleFrameForTest([respCodeErr, 3]);
    await written(2);
    expect(c.written.map((f) => f[0]), [cmdSendBinaryReq, cmdSendBinaryReq]);
    c.handleFrameForTest(_sent(0x3333));
    await Future<void>.delayed(Duration.zero);
    c.handleFrameForTest(_binaryResponse(0x3333, [4, 5]));

    expect(await answer.timeout(const Duration(seconds: 5)), [4, 5]);
  });

  // Re-check, 2026-12-22: attempt 1's lost SENT left its claim, and
  // attempt 2's SENT went to it.
  test(
    "after an attempt whose SENT was lost the next one finds its reply",
    () async {
      final c = _Connector();
      final answer = RepeaterCommandService(c).sendBinaryRequest(
        _repeater,
        Uint8List.fromList([reqTypeGetTelemetry]),
        retries: 2,
        plan: const [_route],
      );
      for (var i = 0; i < 500 && c.written.length < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(c.written.map((f) => f[0]), [cmdSendBinaryReq, cmdSendBinaryReq]);
      c.handleFrameForTest(_sent(0x2222));
      await Future<void>.delayed(Duration.zero);
      c.handleFrameForTest(_binaryResponse(0x2222, [6]));

      expect(await answer.timeout(const Duration(seconds: 5)), [6]);
    },
  );

  // Audit, 2026-12-23: a SENT more than 3 s late was taken for lost, so
  // the request was sent again and its answer dropped. The radio is that
  // slow while it saves its contacts, 5 s after a contact changes.
  // Re-check, 2026-12-23: one later than the attempt's own time ended the
  // attempt, and the next one took it.
  test('a SENT that comes seconds late still answers its request', () async {
    // A direct attempt's time is shorter than the SENT is late.
    final c = _Connector();
    final answer = RepeaterCommandService(c).sendBinaryRequest(
      _repeater,
      Uint8List.fromList([reqTypeGetTelemetry]),
      retries: 2,
      plan: const [_route],
    );
    for (var i = 0; i < 200 && c.written.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(c.written, hasLength(1));
    await Future<void>.delayed(const Duration(milliseconds: 3500));
    c.handleFrameForTest(_sent(0x4444));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c.written, hasLength(1), reason: 'not sent again');
    c.handleFrameForTest(_binaryResponse(0x4444, [1, 2]));

    expect(await answer.timeout(const Duration(seconds: 2)), [1, 2]);
  });

  test("a refused request's ERR is its own, not a later write's", () async {
    final c = _Connector();
    final request = buildSendBinaryReq(
      _other,
      payload: Uint8List.fromList([1]),
    );
    final refused = c.sentFor(request);
    await c.sendFrame(request);
    final next = c.sendAndAwaitReply(
      Uint8List.fromList([cmdSetDeviceTime, 1, 2, 3, 4]),
    );
    for (var i = 0; i < 200 && c.written.length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    c.handleFrameForTest([respCodeErr, 2]);
    c.handleFrameForTest([respCodeOk]);

    expect(await refused, [respCodeErr, 2]);
    expect(await next, [respCodeOk]);
  });

  test('the SENT of each request goes to its own write, in order', () async {
    final c = _Connector();
    final first = buildSendBinaryReq(_other, payload: Uint8List.fromList([1]));
    final second = buildSendBinaryReq(_other, payload: Uint8List.fromList([2]));
    final sentFirst = c.sentFor(first);
    final sentSecond = c.sentFor(second);
    // Written one right after the other.
    c.recordOutgoingForTest(first);
    c.recordOutgoingForTest(second);

    c.handleFrameForTest(_sent(0x1111));
    c.handleFrameForTest(_sent(0x2222, flood: true));

    expect((await sentFirst)!.sublist(2, 6), [0x11, 0x11, 0, 0]);
    expect((await sentSecond)!.sublist(1, 6), [1, 0x22, 0x22, 0, 0]);
  });
}
