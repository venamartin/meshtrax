import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Connector extends MeshCoreConnector {
  final sent = <Uint8List>[];

  /// What the radio answers a remove with; null for no answer.
  int? removeReply = respCodeOk;

  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    sent.add(data);
    final reply = removeReply;
    if (data[0] == cmdRemoveContact && reply != null) {
      scheduleMicrotask(() => handleFrameForTest([reply]));
    }
  }
}

/// A made-up key: [start], then bytes counting up from [tail].
Uint8List _key(List<int> start, int tail) => Uint8List.fromList([
  ...start,
  for (var i = start.length; i < 32; i++) (tail + i) & 0xFF,
]);

const _start = [0x5A, 0x11, 0x22, 0x33, 0x44, 0x55];
final _ann = _key(_start, 0x01);
final _bo = _key(_start, 0x80);
final _eve = _key(_start, 0xC0);
// The same first five bytes, not six.
final _cy = _key([0x5A, 0x11, 0x22, 0x33, 0x44, 0x56], 0x01);

/// A contact record, as RESP_CODE_CONTACT or PUSH_CODE_NEW_ADVERT carries it.
Uint8List _record(Uint8List key, String name, {int code = respCodeContact}) {
  final nameBytes = Uint8List(maxNameSize)..setAll(0, name.codeUnits);
  return (BytesBuilder()
        ..addByte(code)
        ..add(key)
        ..addByte(advTypeChat)
        ..addByte(0)
        ..addByte(0xFF)
        ..add(Uint8List(maxPathSize))
        ..add(nameBytes)
        ..add(Uint8List(4))
        ..add(Uint8List(8))
        ..add(Uint8List(4)))
      .toBytes();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;

  Future<void> download(Map<String, Uint8List> contacts) async {
    await c.getContacts();
    c.handleFrameForTest([respCodeContactsStart, contacts.length, 0, 0, 0]);
    for (final MapEntry(key: name, value: key) in contacts.entries) {
      c.handleFrameForTest(_record(key, name));
    }
    c.handleFrameForTest([respCodeEndOfContacts, 0, 0, 0, 0]);
  }

  List<List<String>> clashes() => [
    for (final group in c.keyClashes) [for (final x in group) x.name],
  ];

  Contact named(String name) => c.contacts.firstWhere((x) => x.name == name);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = _Connector();
  });

  tearDown(() => c.dispose());

  group('a key clash', () {
    test('is contacts on the radio whose keys start with the same six '
        'bytes', () async {
      await download({'Ann': _ann, 'Bo': _bo, 'Cy': _cy});

      expect(clashes(), [
        ['Ann', 'Bo'],
      ]);
      expect(c.keyClashWith(named('Ann')).map((x) => x.name), ['Bo']);
      expect(c.keyClashWith(named('Cy')), isEmpty);
    });

    test('of three is one clash', () async {
      await download({'Ann': _ann, 'Bo': _bo, 'Eve': _eve});

      expect(clashes(), [
        ['Ann', 'Bo', 'Eve'],
      ]);
      expect(c.keyClashWith(named('Bo')).map((x) => x.name), ['Ann', 'Eve']);
    });

    test('is none when the keys differ in the first six bytes', () async {
      await download({'Ann': _ann, 'Cy': _cy});

      expect(c.keyClashes, isEmpty);
    });

    test('shows up when the radio list changes', () async {
      await download({'Ann': _ann});
      expect(c.keyClashes, isEmpty);

      await download({'Ann': _ann, 'Bo': _bo});
      expect(clashes(), [
        ['Ann', 'Bo'],
      ]);
    });
  });

  group('removing one of a clash', () {
    setUp(() => download({'Ann': _ann, 'Bo': _bo}));

    test('sends its whole key and ends the clash', () async {
      expect(await c.removeContact(named('Bo')), isTrue);

      expect(c.sent.last, buildRemoveContactFrame(_bo));
      expect(c.keyClashes, isEmpty);
      expect(c.contacts.map((x) => x.name), ['Ann']);
    });

    test('heard again but not on the radio, it is no clash', () async {
      await c.removeContact(named('Bo'));

      c.handleFrameForTest(_record(_bo, 'Bo', code: pushCodeNewAdvert));

      expect(c.allContacts.map((x) => x.name), contains('Bo'));
      expect(c.keyClashes, isEmpty);
    });

    test('with no answer from the radio keeps the clash', () async {
      c.removeReply = null;

      expect(await c.removeContact(named('Bo')), isFalse);
      expect(clashes(), [
        ['Ann', 'Bo'],
      ]);
    });
  });
}
