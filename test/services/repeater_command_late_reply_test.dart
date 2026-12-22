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

// Each try of a command goes with a new stamp from the radio (companion
// MyMesh.cpp), so the repeater runs every try it hears (simple_repeater
// MyMesh.cpp, onPeerDataRecv). A reply to the first try can come after the
// second try is on its way, and it is the real answer.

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
      final firstToken = _text(sent[0]).substring(0, 3);
      service.handleResponse(_repeater(), '${firstToken}OK');
      async.flushMicrotasks();
      expect(reply, 'OK');
      async.elapse(const Duration(seconds: 120));
      expect(_commands(c), hasLength(2), reason: 'no third try');
    });
  });

  test('a reply that comes as the next try starts stops that try', () {
    fakeAsync((async) {
      c.writeDelay = const Duration(seconds: 1);
      final service = RepeaterCommandService(c);
      String? reply;
      service
          // Two tries: the second floods, so the radio's route is reset first.
          .sendCommand(_repeater(), 'region remove marin', retries: 2)
          .then((r) => reply = r);
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 1));
      final token = _text(_commands(c).single).substring(0, 3);
      final framesAfterFirst = c.frames.length;
      while (c.frames.length == framesAfterFirst) {
        async.elapse(const Duration(milliseconds: 100));
      }
      // The route is being reset for the second try; its packet is not out.
      expect(_commands(c), hasLength(1));
      service.handleResponse(_repeater(), '${token}OK');
      async.elapse(const Duration(seconds: 5));
      expect(reply, 'OK');
      expect(_commands(c), hasLength(1), reason: 'the second try never went');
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
