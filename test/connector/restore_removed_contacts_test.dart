import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/device_backup.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Radio extends MeshCoreConnector {
  final sent = <Uint8List>[];
  Map<int, List<int>> answers = {};
  List<List<int>> stream = [];

  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    sent.add(data);
    if (data[0] == cmdExportPrivateKey) {
      scheduleMicrotask(() => handleFrameForTest([respCodeDisabled]));
      return;
    }
    if (data[0] == cmdGetContacts) {
      final frames = List.of(stream);
      scheduleMicrotask(() {
        for (final f in frames) {
          handleFrameForTest(f);
        }
      });
      return;
    }
    final answer =
        answers[data[0]] ?? (expectsGenericAck ? [respCodeOk] : null);
    if (answer != null) scheduleMicrotask(() => handleFrameForTest(answer));
  }
}

final _selfKey = Uint8List(32)..fillRange(0, 32, 0x11);
final _friendKey = Uint8List(32)..fillRange(0, 32, 0x22);
final _staleKey = Uint8List(32)..fillRange(0, 32, 0x33);

Uint8List _deviceInfo({String version = 'v1.18.0', int code = 14}) {
  final frame = Uint8List(82);
  frame[0] = respCodeDeviceInfo;
  frame[1] = code;
  frame.setRange(60, 60 + version.length, version.codeUnits);
  return frame;
}

Uint8List _selfInfo({int multiAcks = 0, int manualAdd = 1}) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(_selfKey);
  w.add(Uint8List(8));
  w.add([multiAcks, 0, 0, manualAdd]);
  w.add(
    (ByteData(8)
          ..setUint32(0, 910525, Endian.little)
          ..setUint32(4, 62500, Endian.little))
        .buffer
        .asUint8List(),
  );
  w.add([7, 5]);
  w.add(utf8.encode('Gus'));
  return w.toBytes();
}

Uint8List _contactsStart(int total) =>
    (BytesBuilder()
          ..addByte(respCodeContactsStart)
          ..add(
            (ByteData(
              4,
            )..setUint32(0, total, Endian.little)).buffer.asUint8List(),
          ))
        .toBytes();

Uint8List _endOfContacts() =>
    Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]);

Uint8List _contact(Uint8List key, String name, {int type = advTypeChat}) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(key);
  w.addByte(type);
  w.addByte(0);
  w.addByte(0xFF);
  w.add(Uint8List(maxPathSize));
  final nameBytes = Uint8List(maxNameSize);
  nameBytes.setRange(0, name.length, name.codeUnits);
  w.add(nameBytes);
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

Future<void> _settle() async {
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

List<String> _names(Iterable c) => [for (final x in c) x.name as String];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  Future<_Radio> synced(List<List<int>> contacts) async {
    final radio = _Radio()..initialize(retryService: MessageRetryService());
    radio.handleFrameForTest(_deviceInfo());
    radio.handleFrameForTest(_selfInfo());
    await _settle();
    radio.handleFrameForTest(_contactsStart(contacts.length));
    for (final c in contacts) {
      radio.handleFrameForTest(c);
    }
    radio.handleFrameForTest(_endOfContacts());
    await _settle();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    radio.markInitialSyncCompleteForTest();
    radio.sent.clear();
    radio.answers = {
      cmdDeviceQuery: _deviceInfo(),
      cmdAppStart: _selfInfo(multiAcks: 1),
      cmdGetBattAndStorage: [respCodeBattAndStorage, 0, 0],
      cmdGetAutoAddConfig: [respCodeAutoAddConfig, autoAddChatFlag, 0],
    };
    return radio;
  }

  // Review, 2026-12-26: the contacts a restore removed came back from the
  // saved list when its SELF_INFO reloaded it, and the download after it
  // listed them as ones the radio had dropped.
  test("a contact the restore removed isn't listed as discovered", () async {
    final radio = await synced([
      _contact(_friendKey, 'Friend'),
      _contact(_staleKey, 'Stale'),
    ]);
    expect(_names(radio.contacts), ['Friend', 'Stale']);
    final friend = radio.contacts.firstWhere((c) => c.name == 'Friend');
    radio.stream = [
      _contactsStart(1),
      _contact(_friendKey, 'Friend'),
      _endOfContacts(),
    ];

    final report = await radio.restoreDeviceBackup(
      DeviceBackup(
        publicKeyHex: pubKeyToHex(_selfKey),
        name: 'Gus',
        contacts: [BackupContact(contact: friend)],
      ),
    );
    await _settle();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await _settle();

    expect(report.contactsRemoved, 1);
    expect(_names(radio.contacts), ['Friend']);
    expect(_names(radio.allContacts), ['Friend']);
    expect(radio.discoveredContacts, isEmpty);
  });

  test(
    'a restore whose contact list goes quiet says it did not sync back',
    () async {
      final radio = await synced([_contact(_friendKey, 'Friend')]);
      final friend = radio.contacts.single;
      radio.stream = [_contactsStart(1), _contact(_friendKey, 'Friend')];
      MeshCoreConnector.contactDownloadQuietLimit = const Duration(
        milliseconds: 200,
      );
      addTearDown(
        () => MeshCoreConnector.contactDownloadQuietLimit = const Duration(
          seconds: 15,
        ),
      );

      final report = await radio.restoreDeviceBackup(
        DeviceBackup(
          publicKeyHex: pubKeyToHex(_selfKey),
          name: 'Gus',
          contacts: [BackupContact(contact: friend)],
        ),
      );

      expect(
        report.failures,
        contains(
          'Contact list was still syncing back when the restore finished',
        ),
      );
    },
  );
}
