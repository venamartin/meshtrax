import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/cayenne_lpp.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// CMD_APP_START stops the radio's contact stream, and only that stream sends
// END_OF_CONTACTS (companion_radio MyMesh.cpp). These tests answer the way the
// firmware does, so they see what a radio that never replies cannot show.
class _Radio extends MeshCoreConnector {
  final sent = <Uint8List>[];

  /// When each frame of [sent] went, on one clock.
  final sentAt = <Duration>[];
  final _clock = Stopwatch()..start();
  final tracked = <int>[];
  Map<int, List<int>> answers = {};

  List<int> get commands => [for (final f in sent) f[0]];

  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    sent.add(data);
    sentAt.add(_clock.elapsed);
    // The bookkeeping the real write does.
    recordOutgoingForTest(data);
    if (expectsGenericAck) tracked.add(data[0]);
    // A radio built without key export refuses the key read at once.
    final answer = data[0] == cmdExportPrivateKey
        ? [respCodeDisabled]
        : answers[data[0]];
    if (answer != null) scheduleMicrotask(() => handleFrameForTest(answer));
  }
}

final _selfKey = Uint8List(32)..fillRange(0, 32, 0x11);
final _friendKey = Uint8List(32)..fillRange(0, 32, 0x22);

Uint8List _deviceInfo({
  String version = 'v1.18.0',
  int code = 14,
  int maxContacts = 0,
}) {
  final frame = Uint8List(82);
  frame[0] = respCodeDeviceInfo;
  frame[1] = code;
  frame[2] = maxContacts ~/ 2;
  frame.setRange(60, 60 + version.length, version.codeUnits);
  return frame;
}

Uint8List _selfInfo({int multiAcks = 0, int manualAdd = 1}) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(_selfKey);
  w.add(Uint8List(8)); // lat, lon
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

Uint8List _contact(Uint8List key, String name) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(key);
  w.addByte(advTypeChat);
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

Uint8List _clockNow() {
  final secs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  return (BytesBuilder()
        ..addByte(respCodeCurrTime)
        ..add(
          (ByteData(4)..setUint32(0, secs, Endian.little)).buffer.asUint8List(),
        ))
      .toBytes();
}

/// The radio's own GPS reading at 41.8301, -71.4012 and [altitude] metres.
Uint8List _selfGps(double altitude) {
  List<int> int24(int v) => [v >> 16 & 0xFF, v >> 8 & 0xFF, v & 0xFF];
  return Uint8List.fromList([
    pushCodeTelemetryResponse,
    0,
    ..._selfKey.sublist(0, 6),
    1,
    CayenneLpp.lppGps,
    ...int24(418301),
    ...int24(-714012 & 0xFFFFFF),
    ...int24((altitude * 100).round()),
  ]);
}

Future<void> _settle() async {
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  _Radio radioStillDownloading({int maxContacts = 0}) {
    final radio = _Radio()..initialize(retryService: MessageRetryService());
    radio.handleFrameForTest(_deviceInfo(maxContacts: maxContacts));
    radio.handleFrameForTest(_selfInfo());
    return radio;
  }

  /// A radio past its first sync, with one contact and every reply ready.
  Future<_Radio> syncedRadio({int maxContacts = 0}) async {
    final radio = radioStillDownloading(maxContacts: maxContacts);
    await _settle();
    radio.handleFrameForTest(_contactsStart(1));
    radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
    radio.handleFrameForTest(_endOfContacts());
    await _settle();
    radio.markInitialSyncCompleteForTest();
    radio.sent.clear();
    radio.tracked.clear();
    radio.answers = {
      cmdDeviceQuery: _deviceInfo(),
      cmdAppStart: _selfInfo(multiAcks: 1),
      cmdGetBattAndStorage: [respCodeBattAndStorage, 0, 0],
      cmdGetAutoAddConfig: [respCodeAutoAddConfig, autoAddChatFlag, 0],
      cmdGetDeviceTime: _clockNow(),
    };
    return radio;
  }

  group('reading the settings', () {
    test('reads fresh values and leaves the contact list alone', () async {
      final radio = await syncedRadio();
      expect(radio.contacts, hasLength(1));

      expect(await radio.readRadioSettings(), isTrue);
      await _settle();

      expect(radio.commands, [
        cmdDeviceQuery,
        cmdAppStart,
        cmdGetBattAndStorage,
        cmdGetAutoAddConfig,
        cmdGetDeviceTime,
      ]);
      expect(radio.multiAcks, 1);
      expect(radio.autoAddUsers, isTrue);
      expect(radio.contacts, hasLength(1));
      expect(radio.isLoadingContacts, isFalse);
    });

    // By when each ask went, not by how much the machine got done in the
    // wait: on a busy machine (MESHTRAX PI, 2026-12-07) a wait of 10 ms was
    // over before the test looked, and it saw the asks after the first.
    test('asks for one thing at a time', () async {
      final radio = await syncedRadio();
      radio.answers = {};
      radio.sentAt.clear();
      const wait = Duration(milliseconds: 50);

      expect(
        await radio.readRadioSettings(replyTimeout: wait),
        isFalse,
        reason: 'the radio did not answer',
      );
      expect(radio.commands.first, cmdDeviceQuery);
      expect(radio.commands.length, greaterThan(1));
      // A timer may fire a millisecond or two early by the stopwatch.
      const early = Duration(milliseconds: 5);
      for (var i = 1; i < radio.sentAt.length; i++) {
        expect(
          radio.sentAt[i] - radio.sentAt[i - 1],
          greaterThanOrEqualTo(wait - early),
          reason: 'ask ${i + 1} went before the wait for ask $i was over',
        );
      }
    });

    test('never asks while the contact list is still streaming', () async {
      final radio = radioStillDownloading();
      await _settle();
      expect(radio.isLoadingContacts, isTrue);
      radio.sent.clear();

      expect(
        await radio.readRadioSettings(syncTimeout: Duration.zero),
        isFalse,
      );
      expect(radio.sent, isEmpty);
    });

    test('a reply later than the wait still starts no download', () async {
      final radio = await syncedRadio();
      radio.answers.remove(cmdAppStart);
      await radio.readRadioSettings(
        replyTimeout: const Duration(milliseconds: 10),
      );
      radio.sent.clear();

      radio.handleFrameForTest(_selfInfo(multiAcks: 1));
      await _settle();

      expect(radio.multiAcks, 1);
      expect(radio.commands, isNot(contains(cmdGetContacts)));
      expect(radio.contacts, hasLength(1));
    });

    test('two reads at once start no download', () async {
      final radio = await syncedRadio();
      await Future.wait([radio.readRadioSettings(), radio.readRadioSettings()]);
      await _settle();

      expect(radio.commands, isNot(contains(cmdGetContacts)));
      expect(radio.contacts, hasLength(1));
    });

    test('the next SELF_INFO after the reads is a normal one again', () async {
      final radio = await syncedRadio();
      await radio.readRadioSettings();
      radio.sent.clear();

      radio.handleFrameForTest(_selfInfo());
      await _settle();
      expect(radio.commands, contains(cmdGetContacts));
    });

    test('a live GPS position stays live', () async {
      final radio = await syncedRadio();
      radio.markSelfPositionLiveForTest();
      await radio.readRadioSettings();
      expect(radio.selfPositionIsLive, isTrue);

      radio.handleFrameForTest(_selfInfo());
      expect(radio.selfPositionIsLive, isFalse, reason: 'a handshake may not');
    });

    // Every health check reads the settings: neither a good fix may go
    // grey, nor a frozen one turn blue.
    test('a fresh GPS position stays fresh, and a stale one stale', () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(_selfGps(30.7));
      radio.handleFrameForTest(_selfGps(30.9));
      final changedAt = radio.selfGpsChangedAt;
      expect(radio.selfGpsIsFresh, isTrue);
      await radio.readRadioSettings();
      expect(radio.selfGpsIsFresh, isTrue);
      expect(radio.selfGpsChangedAt, changedAt);

      // The same reading again is still a repeat, not a change.
      radio.backdateSelfGpsChangeForTest(const Duration(hours: 1));
      radio.handleFrameForTest(_selfGps(30.9));
      expect(radio.selfGpsIsFresh, isFalse);
      await radio.readRadioSettings();
      radio.handleFrameForTest(_selfGps(30.9));
      expect(radio.selfGpsIsFresh, isFalse);

      radio.handleFrameForTest(_selfGps(31.0));
      expect(radio.selfGpsIsFresh, isTrue);
      radio.handleFrameForTest(_selfInfo());
      expect(radio.selfGpsIsFresh, isFalse, reason: 'a handshake may not');
      expect(radio.selfGpsChangedAt, isNull);
      radio.handleFrameForTest(_selfGps(31.1));
      expect(radio.selfGpsIsFresh, isFalse, reason: 'nothing to compare with');
    });

    test('a clock far ahead is reported, and Check again sees it go', () async {
      final radio = await syncedRadio();
      final ahead = DateTime.now().add(const Duration(hours: 1));
      radio.answers[cmdGetDeviceTime] =
          (BytesBuilder()
                ..addByte(respCodeCurrTime)
                ..add(
                  (ByteData(4)..setUint32(
                        0,
                        ahead.millisecondsSinceEpoch ~/ 1000,
                        Endian.little,
                      ))
                      .buffer
                      .asUint8List(),
                ))
              .toBytes();
      await radio.readRadioSettings();
      expect(radio.deviceClockStuckAhead, isTrue);

      radio.answers[cmdGetDeviceTime] = _clockNow();
      await radio.readRadioSettings();
      expect(radio.deviceClockStuckAhead, isFalse);
    });
  });

  group('after a settings save', () {
    test('reads the settings and custom vars, and downloads nothing', () async {
      final radio = await syncedRadio();
      radio.answers[cmdGetCustomVar] = [respCodeCustomVars];

      await radio.refreshRadioSettings();
      await _settle();

      expect(radio.commands, contains(cmdAppStart));
      expect(radio.commands, contains(cmdGetCustomVar));
      expect(radio.commands, isNot(contains(cmdGetContacts)));
      expect(radio.isLoadingContacts, isFalse);
      expect(radio.contacts, hasLength(1));
    });

    test('waits for a running download rather than stopping it', () async {
      final radio = radioStillDownloading();
      await _settle();
      radio.handleFrameForTest(_contactsStart(1));
      radio.sent.clear();

      unawaited(radio.refreshRadioSettings());
      await _settle();

      expect(radio.commands, isNot(contains(cmdAppStart)));
      expect(radio.isLoadingContacts, isTrue);
      radio.handleFrameForTest(_endOfContacts());
    });

    test('a saved position is no longer the live one', () async {
      final radio = await syncedRadio();
      radio.markSelfPositionLiveForTest();
      radio.handleFrameForTest(_selfGps(30.7));
      radio.handleFrameForTest(_selfGps(30.9));

      await radio.setNodeLocation(lat: 40, lon: 2);
      await radio.refreshRadioSettings();
      await _settle();

      expect(radio.selfPositionIsLive, isFalse);
      expect(radio.selfGpsIsFresh, isFalse);
    });

    test('saved radio values show before the read answers', () async {
      final radio = await syncedRadio();

      radio.noteRadioSettingsSaved(
        freqKhz: 920000,
        bwHz: 250000,
        sf: 9,
        cr: 6,
        txPower: 15,
      );
      await radio.setPathHashMode(1);

      expect(radio.currentFreqHz, 920000);
      expect(radio.currentSf, 9);
      expect(radio.currentTxPower, 15);
      expect(radio.pathHashByteWidth, 2);
    });

    test('a saved name and position show before the read answers', () async {
      final radio = await syncedRadio();

      await radio.setNodeName('New');
      await radio.setNodeLocation(lat: 40, lon: 2);

      expect(radio.selfName, 'New');
      expect(radio.selfLatitude, 40);
    });
  });

  group('a contact stream the radio stopped', () {
    test('a SELF_INFO after CONTACTS_START asks for the list again', () async {
      final radio = radioStillDownloading();
      await _settle();
      radio.handleFrameForTest(_contactsStart(300));
      radio.sent.clear();

      radio.handleFrameForTest(_selfInfo());
      await _settle();

      expect(radio.commands, contains(cmdGetContacts));
      expect(radio.isLoadingContacts, isTrue, reason: 'the new request');
    });

    test('a SELF_INFO before CONTACTS_START does not ask twice', () async {
      final radio = radioStillDownloading();
      await _settle();
      expect(radio.isLoadingContacts, isTrue);
      radio.sent.clear();

      // Its APP_START reached the radio before GET_CONTACTS, so the stream is
      // still coming, and a second request would be refused.
      radio.handleFrameForTest(_selfInfo());
      await _settle();

      expect(radio.commands, isNot(contains(cmdGetContacts)));
    });
  });

  test('a contact the radio overwrote can be added back', () async {
    final radio = await syncedRadio();
    expect(radio.contacts, hasLength(1));

    radio.handleFrameForTest([pushCodeContactDeleted, ..._friendKey]);
    expect(radio.contacts, isEmpty);
    expect(radio.allContacts.map((c) => c.name), ['Friend']);
  });

  test(
    'one overwritten with no app connected is listed after a full sync',
    () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest([pushCodeContactDeleted, ..._friendKey]);
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      expect(radio.discoveredContacts.single.isActive, isTrue);

      // The radio no longer has them, and no push ever said so.
      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(0));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(radio.contacts, isEmpty);
      expect(radio.allContacts.map((c) => c.name), ['Friend']);
    },
  );

  group('one overwritten with no app connected, never heard by the app', () {
    Future<_Radio> afterFullSyncWithoutIt() async {
      final radio = await syncedRadio();
      expect(radio.discoveredContacts, isEmpty);
      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(0));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();
      return radio;
    }

    test('is listed after a full sync, and can be added back', () async {
      final radio = await afterFullSyncWithoutIt();

      expect(radio.contacts, isEmpty);
      expect(radio.knownContactKeys, isEmpty);
      expect(radio.allContacts.map((c) => c.name), ['Friend']);
      expect(radio.wasDroppedByRadio(radio.allContacts.single), isTrue);
    });

    test('is still listed after the app starts again', () async {
      await afterFullSyncWithoutIt();

      final radio = radioStillDownloading();
      await _settle();
      expect(radio.contacts, isEmpty);
      expect(radio.allContacts.map((c) => c.name), ['Friend']);
    });

    test('a download for changes alone moves nothing', () async {
      final radio = await syncedRadio();
      await radio.refreshContactsSinceLastmod();
      radio.handleFrameForTest(_contactsStart(1));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(radio.contacts.map((c) => c.name), ['Friend']);
      expect(radio.discoveredContacts, isEmpty);
    });
  });

  test(
    'one overwritten with no app connected keeps its current details',
    () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(
        _contact(_friendKey, 'Old name')..[0] = pushCodeNewAdvert,
      );
      radio.handleFrameForTest(_contact(_friendKey, 'New name'));

      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(0));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(radio.contacts, isEmpty);
      expect(radio.allContacts.map((c) => c.name), ['New name']);
    },
  );

  test(
    'an advert the radio saved is fetched, even with a discovered row',
    () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest([pushCodeContactDeleted, ..._friendKey]);
      radio.sent.clear();

      radio.handleFrameForTest([pushCodeAdvert, ..._friendKey]);
      await _settle();
      expect(radio.commands, contains(cmdGetContactByKey));
    },
  );

  test('a download under way brings that contact without a lookup', () async {
    final radio = await syncedRadio();
    radio.handleFrameForTest([pushCodeContactDeleted, ..._friendKey]);
    await radio.getContacts();
    radio.sent.clear();

    radio.handleFrameForTest([pushCodeAdvert, ..._friendKey]);
    await _settle();
    expect(radio.commands, isNot(contains(cmdGetContactByKey)));
  });

  test('a contact fetched on its own is listed once', () async {
    final radio = await syncedRadio();
    radio.handleFrameForTest([pushCodeContactDeleted, ..._friendKey]);
    expect(radio.allContacts, hasLength(1), reason: 'its row is inactive');

    radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
    expect(radio.contacts, hasLength(1));
    expect(radio.allContacts, hasLength(1));
  });

  test('a contact overwritten during a download is still listed', () async {
    final radio = await syncedRadio();
    expect(radio.discoveredContacts, isEmpty);
    await radio.getContacts();
    expect(radio.contacts, hasLength(1), reason: 'the list stays in place');

    radio.handleFrameForTest([pushCodeContactDeleted, ..._friendKey]);
    expect(radio.contacts, isEmpty);
    expect(radio.allContacts.map((c) => c.name), ['Friend']);
  });

  group('a full download', () {
    final otherKey = Uint8List.fromList(List.generate(32, (i) => 0x90 + i));
    final lateKey = Uint8List.fromList(List.generate(32, (i) => 0xB0 + i));
    List<String> names(MeshCoreConnector r) =>
        r.contacts.map((c) => c.name).toList();
    final friend = (key: _friendKey, name: 'Friend');
    // Nineteen more, for lists long enough that a download a row or two
    // short of the radio's total is judged.
    final crowd = [
      for (var n = 0; n < 19; n++)
        (key: Uint8List(32)..fillRange(0, 32, 0x50 + n), name: 'C$n'),
    ];

    /// A radio past its first sync, with Friend and the first [more] of
    /// [crowd] saved.
    Future<_Radio> savedWith(int more) async {
      final radio = await syncedRadio();
      for (final c in crowd.take(more)) {
        radio.handleFrameForTest(_contact(c.key, c.name));
      }
      return radio;
    }

    /// A full download in which the radio says it holds [total] and sends
    /// [rows].
    Future<void> download(
      _Radio radio,
      int total,
      Iterable<({Uint8List key, String name})> rows,
    ) async {
      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(total));
      for (final c in rows) {
        radio.handleFrameForTest(_contact(c.key, c.name));
      }
      radio.handleFrameForTest(_endOfContacts());
      await _settle();
    }

    test('keeps the list until the radio says what is gone', () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      expect(names(radio), ['Friend', 'Other']);

      await radio.getContacts();
      expect(names(radio), ['Friend', 'Other']);
      radio.handleFrameForTest(_contactsStart(1));
      expect(names(radio), ['Friend', 'Other']);
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      expect(names(radio), ['Friend', 'Other']);

      radio.handleFrameForTest(_endOfContacts());
      expect(names(radio), ['Friend']);
      expect(radio.knownContactKeys, hasLength(1));
    });

    // A frame can be lost, and a row the radio counts may never come.
    test('shorter than the radio said it holds keeps the rest', () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(_contact(otherKey, 'Other'));

      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(2));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      radio.handleFrameForTest(_endOfContacts());

      expect(names(radio), ['Friend', 'Other']);
      expect(radio.discoveredContacts, isEmpty);
    });

    // Review, 2026-12-26: rows the radio counts and never sends usefully
    // (lastmod 0, a damaged row) kept every download short, and a contact
    // the radio had dropped was kept as saved for good.
    test(
      'short by the same rows twice: one missing from both is gone',
      () async {
        final radio = await savedWith(9);
        await download(radio, 10, crowd.take(9));
        expect(names(radio), contains('Friend'), reason: 'once proves nothing');
        await download(radio, 10, crowd.take(9));

        expect(names(radio), hasLength(9));
        expect(names(radio), isNot(contains('Friend')));
        final dropped = radio.allContacts.firstWhere((c) => c.name == 'Friend');
        expect(radio.wasDroppedByRadio(dropped), isTrue);
      },
    );

    test('so after the app starts again in between', () async {
      final first = await savedWith(9);
      await download(first, 10, crowd.take(9));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final radio = radioStillDownloading();
      await _settle();
      expect(names(radio), contains('Friend'));
      radio.handleFrameForTest(_contactsStart(10));
      for (final c in crowd.take(9)) {
        radio.handleFrameForTest(_contact(c.key, c.name));
      }
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(names(radio), hasLength(9));
      expect(names(radio), isNot(contains('Friend')));
    });

    test('a contact whose frame was lost once is kept', () async {
      final radio = await savedWith(9);
      await download(radio, 10, crowd.take(9));
      await download(radio, 10, [friend, ...crowd.take(8)]);

      expect(names(radio), hasLength(10));
      expect(radio.discoveredContacts, isEmpty);
    });

    test('short by different numbers moves nothing', () async {
      final radio = await savedWith(19);
      await download(radio, 20, crowd.take(18));
      await download(radio, 20, crowd.take(19));

      expect(names(radio), contains('Friend'));
      expect(radio.discoveredContacts, isEmpty);
    });

    // Review, 2026-12-26: a contact sent twice in one download (a fetch's
    // reply) made up a contact the radio had skipped.
    test('a contact sent twice in one download counts once', () async {
      final radio = await savedWith(9);
      await download(radio, 10, [friend, friend, ...crowd.take(8)]);

      expect(names(radio), hasLength(10));
      expect(radio.discoveredContacts, isEmpty);
    });

    // Review, 2026-12-26: a BLE+WiFi radio writes every reply to every app.
    // Another app's lists of the contacts changed since its last, twice
    // short by as many, moved every other saved contact.
    test("another app's list of changes moves nothing", () async {
      final radio = await savedWith(9);
      // This app's request, answered by the other app's list.
      await download(radio, 10, [crowd.first]);
      await download(radio, 10, [crowd.first]);

      expect(names(radio), hasLength(10));
      expect(radio.discoveredContacts, isEmpty);
    });

    test('nor do lists one short while another app is connected', () async {
      final radio = await savedWith(9);
      // A list this app did not ask for.
      radio.handleFrameForTest(_contactsStart(10));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();
      expect(radio.secondAppSuspected, isTrue);

      await download(radio, 10, crowd.take(9));
      await download(radio, 10, crowd.take(9));

      expect(names(radio), contains('Friend'));
    });

    test('nor do lists the radio said it was busy during', () async {
      final radio = await savedWith(9);
      for (var i = 0; i < 2; i++) {
        await radio.getContacts();
        radio.handleFrameForTest(_contactsStart(10));
        // It refused this app's request: the list is another app's.
        radio.handleFrameForTest([respCodeErr, errCodeBadState]);
        for (final c in crowd.take(9)) {
          radio.handleFrameForTest(_contact(c.key, c.name));
        }
        radio.handleFrameForTest(_endOfContacts());
        await _settle();
      }

      expect(names(radio), contains('Friend'));
    });

    test(
      'a list that proves nothing leaves the last short one standing',
      () async {
        final radio = await savedWith(9);
        await download(radio, 10, crowd.take(9));
        await radio.getContacts();
        radio.handleFrameForTest(_contactsStart(10));
        radio.handleFrameForTest([respCodeErr, errCodeBadState]);
        for (final c in crowd.take(9)) {
          radio.handleFrameForTest(_contact(c.key, c.name));
        }
        radio.handleFrameForTest(_endOfContacts());
        await _settle();
        expect(names(radio), contains('Friend'));

        await download(radio, 10, crowd.take(9));
        expect(names(radio), isNot(contains('Friend')));
      },
    );

    test('lists longer than their total move nothing', () async {
      final radio = await savedWith(10);
      final added = [
        for (var n = 0; n < 2; n++)
          (key: Uint8List(32)..fillRange(0, 32, 0x70 + n), name: 'New$n'),
      ];
      // Another app removed C0 once it was sent, so the radio skipped C1,
      // and it added two contacts, of which this app sees only the OKs.
      for (var i = 0; i < 2; i++) {
        await download(radio, 11, [
          friend,
          crowd[0],
          ...crowd.sublist(2, 10),
          ...added,
        ]);
      }

      expect(names(radio), contains('C1'));
      expect(radio.discoveredContacts, isEmpty);
    });

    // Review, 2026-12-26: a list another app asked for, coming before this
    // app's own download at connect, was judged as this app's.
    test(
      'a list this app did not ask for proves nothing; its own comes after',
      () async {
        final radio = await syncedRadio();
        radio.handleFrameForTest(_contact(otherKey, 'Other'));

        radio.handleFrameForTest(_contactsStart(1));
        radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
        await radio.getContacts();
        expect(radio.commands, isNot(contains(cmdGetContacts)));
        radio.handleFrameForTest(_endOfContacts());
        await _settle();
        expect(names(radio), containsAll(['Friend', 'Other']));

        expect(radio.commands, contains(cmdGetContacts));
        radio.handleFrameForTest(_contactsStart(1));
        radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
        radio.handleFrameForTest(_endOfContacts());
        await _settle();
        expect(names(radio), ['Friend']);
      },
    );

    test('a full request during another app\'s list downloads once, even if '
        'a SELF_INFO ends that list', () async {
      final radio = await syncedRadio();
      int asks() => radio.commands.where((c) => c == cmdGetContacts).length;

      radio.handleFrameForTest(_contactsStart(1));
      await radio.getContacts();
      radio.handleFrameForTest(_selfInfo());
      await _settle();
      expect(asks(), 1);
      radio.handleFrameForTest(_contactsStart(1));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(asks(), 1);
    });

    // Review, 2026-12-26: a contact removed during the stream makes the radio
    // skip the next one, and a contact added in the same window made up the
    // count.
    test('a contact removed while it streams moves nothing', () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      radio.handleFrameForTest(_contact(lateKey, 'Third'));
      radio.answers[cmdRemoveContact] = [respCodeOk];
      final friend = radio.contacts.firstWhere((c) => c.name == 'Friend');
      final newKey = Uint8List.fromList(List.generate(32, (i) => 0xC0 + i));

      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(3));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      await radio.removeContact(friend);
      // Other was skipped; New was added at the end.
      radio.handleFrameForTest(_contact(lateKey, 'Third'));
      radio.handleFrameForTest(_contact(newKey, 'New'));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(names(radio), containsAll(['Other', 'Third', 'New']));
      expect(
        radio.discoveredContacts.map((c) => c.name),
        isNot(contains('Other')),
      );
    });

    test('the next whole download moves what that one did not send', () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      radio.handleFrameForTest(_contact(lateKey, 'Third'));
      radio.answers[cmdRemoveContact] = [respCodeOk];

      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(3));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      await radio.removeContact(
        radio.contacts.firstWhere((c) => c.name == 'Friend'),
      );
      radio.handleFrameForTest(_contact(lateKey, 'Third'));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();
      expect(names(radio), containsAll(['Other', 'Third']));

      await download(radio, 1, [(key: lateKey, name: 'Third')]);
      expect(names(radio), ['Third']);
    });

    test('a contact the radio adds while it streams moves nothing', () async {
      final radio = await syncedRadio(maxContacts: 350);
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      final newKey = Uint8List.fromList(List.generate(32, (i) => 0xC0 + i));

      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(2));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      // Other's frame is lost. The radio saves New from its advert and sends
      // it at the end, over the total it began with.
      radio.handleFrameForTest([pushCodeAdvert, ...newKey]);
      radio.handleFrameForTest(_contact(newKey, 'New'));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(names(radio), containsAll(['Friend', 'Other', 'New']));
      expect(radio.discoveredContacts, isEmpty);
    });

    test('nor does one it adds back that the app still has saved', () async {
      final radio = await syncedRadio(maxContacts: 350);
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      radio.handleFrameForTest(_contact(lateKey, 'Gone'));

      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(2));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      // Other's frame is lost. Gone, dropped while the app was away, is
      // saved again from its advert and sent at the end.
      radio.handleFrameForTest([pushCodeAdvert, ...lateKey]);
      radio.handleFrameForTest(_contact(lateKey, 'Gone'));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(names(radio), containsAll(['Friend', 'Other', 'Gone']));
      expect(radio.discoveredContacts, isEmpty);
    });

    test(
      'so does an advert from a radio that never said how many it holds',
      () async {
        // Its max stays at the default, below the radio's total.
        final radio = await syncedRadio();
        final many = [
          for (var n = 0; n < 33; n++)
            (key: Uint8List(32)..fillRange(0, 32, 0x80 + n), name: 'M$n'),
        ];
        for (final c in many) {
          radio.handleFrameForTest(_contact(c.key, c.name));
        }
        final newKey = Uint8List.fromList(List.generate(32, (i) => 0xC0 + i));

        await radio.getContacts();
        radio.handleFrameForTest(_contactsStart(34));
        radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
        // M0's frame is lost. New is saved from its advert and sent at the end.
        for (final c in many.skip(1)) {
          radio.handleFrameForTest(_contact(c.key, c.name));
        }
        radio.handleFrameForTest([pushCodeAdvert, ...newKey]);
        radio.handleFrameForTest(_contact(newKey, 'New'));
        radio.handleFrameForTest(_endOfContacts());
        await _settle();

        expect(names(radio), contains('M0'));
      },
    );

    // Review, 2026-12-26: in a full table the radio only overwrites in place,
    // so an advert from a contact still in its slot voided a whole list for
    // nothing.
    test('an advert in a full table moves on all the same', () async {
      final radio = await syncedRadio(maxContacts: 2);
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      radio.handleFrameForTest(_contact(lateKey, 'Gone'));

      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(2));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      radio.handleFrameForTest([pushCodeAdvert, ...otherKey]);
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(names(radio), ['Friend', 'Other']);
    });

    test('nor does an advert pushed before the list began', () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      radio.handleFrameForTest(_contact(lateKey, 'Gone'));
      final newKey = Uint8List.fromList(List.generate(32, (i) => 0xC0 + i));

      await radio.getContacts();
      // The radio saved New before it counted its contacts.
      radio.handleFrameForTest([pushCodeAdvert, ...newKey]);
      radio.handleFrameForTest(_contactsStart(3));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      radio.handleFrameForTest(_contact(newKey, 'New'));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(names(radio), unorderedEquals(['Friend', 'Other', 'New']));
    });

    test('nor does a route this app writes before the list starts', () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      radio.answers[cmdAddUpdateContact] = [respCodeOk];
      final friend = radio.contacts.firstWhere((c) => c.name == 'Friend');

      await radio.getContacts();
      // The radio had dropped Friend: the route write adds it back, at the
      // end of the list and over its total.
      await radio.setContactPath(friend, Uint8List.fromList([0xA2]), 1);
      radio.handleFrameForTest(_contactsStart(1));
      // Other's frame is lost.
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(names(radio), containsAll(['Friend', 'Other']));
    });

    test('nor does one this app adds', () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      final newKey = Uint8List.fromList(List.generate(32, (i) => 0xC0 + i));
      radio.handleFrameForTest(
        _contact(newKey, 'New')..[0] = pushCodeNewAdvert,
      );
      final heard = radio.discoveredContacts.single;
      radio.answers[cmdAddUpdateContact] = [respCodeOk];

      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(2));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      expect(await radio.importDiscoveredContact(heard), isTrue);
      // Other's frame is lost; New comes at the end.
      radio.handleFrameForTest(_contact(newKey, 'New'));
      radio.handleFrameForTest(_endOfContacts());
      await _settle();

      expect(names(radio), containsAll(['Friend', 'Other', 'New']));
    });

    test('keeps a contact added after it began', () async {
      final radio = await syncedRadio();
      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(1));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
      radio.handleFrameForTest(_contact(lateKey, 'Late'));
      radio.handleFrameForTest(_endOfContacts());
      expect(names(radio), ['Friend', 'Late']);
    });

    test('that stops removes nothing', () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      await pumpEventQueue(times: 100);
      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(2));
      radio.handleFrameForTest(_contact(_friendKey, 'Friend'));

      radio.handleFrameForTest(_selfInfo());
      expect(names(radio), ['Friend', 'Other']);
      await _settle();
      expect(names(radio), containsAll(['Friend', 'Other']));

      // The next download starts its own count.
      radio.handleFrameForTest(_contactsStart(1));
      radio.handleFrameForTest(_contact(otherKey, 'Other'));
      radio.handleFrameForTest(_endOfContacts());
      expect(names(radio), ['Other']);
    });

    test('that stops keeps a route choice made during it', () async {
      final radio = await syncedRadio();
      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(1));
      await radio.setPathOverride(radio.contacts.single, pathLen: -1);

      radio.handleFrameForTest(_selfInfo());
      await _settle();

      expect(radio.contacts.single.pathOverride, -1);
    });

    test('that stops keeps a route choice cleared during it', () async {
      final radio = await syncedRadio();
      await radio.setPathOverride(radio.contacts.single, pathLen: -1);
      await radio.getContacts();
      radio.handleFrameForTest(_contactsStart(1));
      await radio.setPathOverride(radio.contacts.single, pathLen: null);

      radio.handleFrameForTest(_selfInfo());
      await _settle();

      expect(radio.contacts.single.pathOverride, isNull);
    });
  });

  test('an overwritten contact is listed with its current details', () async {
    final radio = await syncedRadio();
    radio.handleFrameForTest(
      _contact(_friendKey, 'Old name')..[0] = pushCodeNewAdvert,
    );
    radio.handleFrameForTest(_contact(_friendKey, 'New name'));

    radio.handleFrameForTest([pushCodeContactDeleted, ..._friendKey]);
    expect(radio.allContacts.map((c) => c.name), ['New name']);
  });

  test('so can one with a row from an earlier advert', () async {
    final radio = await syncedRadio();
    radio.handleFrameForTest([pushCodeContactDeleted, ..._friendKey]);
    radio.handleFrameForTest(_contact(_friendKey, 'Friend'));
    expect(radio.discoveredContacts.single.isActive, isTrue);
    expect(radio.allContacts, hasLength(1));

    radio.handleFrameForTest([pushCodeContactDeleted, ..._friendKey]);
    expect(radio.contacts, isEmpty);
    expect(radio.allContacts.map((c) => c.name), ['Friend']);
  });

  group('sharing a contact by advert', () {
    test('reports that the radio sent it', () async {
      final radio = await syncedRadio();
      radio.answers[cmdShareContact] = [respCodeOk];
      expect(await radio.shareContactZeroHop(_friendKey), isTrue);
    });

    test('reports that the radio refused', () async {
      final radio = await syncedRadio();
      radio.answers[cmdShareContact] = [respCodeErr, errCodeTableFull];
      expect(await radio.shareContactZeroHop(_friendKey), isFalse);
    });

    test('claims its reply, so a channel send keeps its own', () async {
      final radio = await syncedRadio();
      radio.answers[cmdShareContact] = [respCodeOk];
      await radio.shareContactZeroHop(_friendKey);
      expect(radio.tracked, [cmdShareContact]);
    });

    test('a refusal does not say the contact table is full', () async {
      final radio = await syncedRadio();
      radio.handleFrameForTest(_deviceInfo()..[2] = 1); // room for 2 contacts
      final fullEvents = <void>[];
      final subscription = radio.contactTableFullEvents.listen(fullEvents.add);
      addTearDown(subscription.cancel);

      radio.answers[cmdShareContact] = [respCodeErr, errCodeTableFull];
      await radio.shareContactZeroHop(_friendKey);
      await _settle();
      expect(fullEvents, isEmpty);

      radio.handleFrameForTest([respCodeErr, errCodeTableFull]);
      await _settle();
      expect(fullEvents, hasLength(1), reason: 'any other command still does');
    });
  });

  test('nothing is written before the radio has been read', () async {
    final radio = _Radio()..initialize(retryService: MessageRetryService());
    await radio.setTelemetryModeBase(0, 0, 0, 0);
    expect(radio.sent, isEmpty);
  });

  // No caller chooses the radio's extra ACK: with the app not sending the
  // second ACK itself (no Pathfinder here), the radio sends both.
  group('the write that carries the extra-ACK setting', () {
    test('keeps the on/off switch of firmware that has nothing else', () async {
      final radio = _Radio()..initialize(retryService: MessageRetryService());
      radio.handleFrameForTest(_deviceInfo(version: 'v1.9.0', code: 8));
      radio.handleFrameForTest(_selfInfo(manualAdd: 0));
      radio.sent.clear();

      await radio.setTelemetryModeBase(0, 0, 0, 0);

      final frame = radio.sent.single;
      expect(frame[0], cmdSetOtherParams);
      expect(frame[1], 0, reason: 'auto-add stays on');
      expect(frame[4], 1);
    });

    test('per-type firmware stays on its filter flags', () async {
      final radio = _Radio()..initialize(retryService: MessageRetryService());
      radio.handleFrameForTest(_deviceInfo());
      radio.handleFrameForTest(_selfInfo());
      radio.sent.clear();

      await radio.setTelemetryModeBase(0, 0, 0, 0);

      expect(radio.sent.single[1], 1);
    });
  });
}
