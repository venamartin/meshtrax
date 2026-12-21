import 'dart:convert';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/repeater_command_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// What a repeater does with a command (simple_repeater MyMesh.cpp,
// onPeerDataRecv): one stamped with the same second as the one before is
// taken for a retry, so it runs nothing and sends no reply; a retry stamped
// later runs again. A reply to the first try can come after the second try
// is on its way.

const _f = [0xBE, 0x41];

class _Connector extends MeshCoreConnector {
  final frames = <Uint8List>[];
  Duration writeDelay = Duration.zero;

  @override
  bool get isConnected => true;

  @override
  int get pathHashByteWidth => 2;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    frames.add(data);
    if (writeDelay > Duration.zero) await Future<void>.delayed(writeDelay);
  }
}

Contact _repeater({int? override, int type = advTypeRepeater}) => Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0xC0 + i)),
  name: 'HILL',
  type: type,
  pathLength: 1,
  path: Uint8List.fromList(_f),
  pathHashSize: 2,
  pathOverride: override,
  lastSeen: DateTime(2026, 10, 14),
);

List<Uint8List> _commands(_Connector c) => [
  for (final f in c.frames)
    if (f[0] == cmdSendTxtMsg) f,
];

int _stamp(Uint8List frame) =>
    ByteData.sublistView(frame, 3, 7).getUint32(0, Endian.little);

String _text(Uint8List frame) =>
    utf8.decode(frame.sublist(13, frame.length - 1));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = _Connector();
    // The radio holds the repeater: route writes go only to saved contacts.
    await c.getContacts();
    c.handleFrameForTest([respCodeContactsStart, 1, 0, 0, 0]);
    c.handleFrameForTest([
      respCodeContact,
      ..._repeater().publicKey,
      advTypeRepeater,
      0,
      0xFF,
      ...Uint8List(maxPathSize),
      ...Uint8List(maxNameSize)..setRange(0, 4, 'HILL'.codeUnits),
      ...Uint8List(16),
    ]);
    c.handleFrameForTest([respCodeEndOfContacts, 0, 0, 0, 0]);
    c.frames.clear();
  });

  test('each command to a node is stamped later than the one before', () {
    final key = Uint8List.fromList(List.generate(32, (i) => i));
    final first = nextCliTimestamp(key, nowSeconds: 1000);
    expect(nextCliTimestamp(key, nowSeconds: 1000), first + 1);
    expect(nextCliTimestamp(key, nowSeconds: 999), first + 2);
    expect(nextCliTimestamp(key, nowSeconds: 2000), 2000);
    final other = Uint8List.fromList(List.generate(32, (i) => 100 + i));
    expect(
      nextCliTimestamp(other, nowSeconds: 1000),
      1000,
      reason: 'each node keeps its own',
    );
  });

  test('a late reply to the first try answers the command', () {
    fakeAsync((async) {
      final service = RepeaterCommandService(c);
      String? reply;
      service
          .sendCommand(_repeater(), 'region remove marin', retries: 3)
          .then((r) => reply = r);
      async.flushMicrotasks();
      while (_commands(c).length < 2) {
        async.elapse(const Duration(milliseconds: 100));
      }
      final sent = _commands(c);
      expect(sent, hasLength(2), reason: 'the second try is out');
      expect(
        _stamp(sent[1]),
        greaterThan(_stamp(sent[0])),
        reason: 'a retry the repeater runs, not one it ignores',
      );
      final firstToken = _text(sent[0]).substring(0, 3);
      service.handleResponse(_repeater(), '${firstToken}OK');
      async.flushMicrotasks();
      expect(reply, 'OK');
      async.elapse(const Duration(seconds: 120));
      expect(_commands(c), hasLength(2), reason: 'no third try');
    });
  });

  test('once the command is done, its old tokens answer nothing', () {
    fakeAsync((async) {
      final service = RepeaterCommandService(c);
      service.sendCommand(_repeater(), 'get tx', retries: 3);
      async.flushMicrotasks();
      final token = _text(_commands(c).single).substring(0, 3);
      service.handleResponse(_repeater(), '${token}22');
      async.flushMicrotasks();
      String? next;
      service
          .sendCommand(_repeater(), 'get name', retries: 3)
          .then((r) => next = r);
      async.flushMicrotasks();
      service.handleResponse(_repeater(), '${token}22');
      async.flushMicrotasks();
      expect(next, isNull, reason: 'a stray copy of the old reply');
      final nextToken = _text(_commands(c).last).substring(0, 3);
      service.handleResponse(_repeater(), '${nextToken}HILL');
      async.flushMicrotasks();
      expect(next, 'HILL');
    });
  });
}
