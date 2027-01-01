import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/reaction_helper.dart';
import 'package:meshtrax/models/channel_datagram.dart';
import 'package:meshtrax/models/channel_request.dart';
import 'package:meshtrax/models/radio_settings.dart';
import 'package:meshtrax/services/channel_requests.dart';
import 'package:meshtrax/services/photo_rules.dart' show photoRulesApply;
import 'package:meshtrax/services/repair_settings.dart';
import 'package:meshtrax/services/voice_mesh.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxdtp/traxdtp.dart' show DtpRules;
import 'package:traxproto/traxproto.dart' show MeshTraxKind, meshTraxDataType;
import 'package:traxvoice/traxvoice.dart';

import 'dtp_chat_radio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const folders = MethodChannel('plugins.flutter.io/path_provider');
  late Directory dir;
  late ChatRadio radio;
  late VoiceMesh mesh;

  /// A note of [seconds] of made-up codes, 2 codebooks, uncoded (no tables
  /// needed): 53 frames, 4.2 s, to a packet.
  List<Uint8List> note(double seconds) => voiceBodies(
    [
      for (var i = 0; i < (seconds * 12.5).round(); i++)
        [i * 37 % 2048, i % 2048],
    ],
    codebooks: 2,
    tableId: voiceUncoded,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    RepairSettings.instance.restartForTest();
    ChannelRequests.resetForTest();
    dir = Directory.systemTemp.createTempSync('voicemesh');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(folders, (call) async => dir.path);
    radio = ChatRadio();
    mesh = VoiceMesh(radio, notes: VoiceStore(folder: () async => dir))
      ..start();
    radio.cardReads = mesh.notes.load;
  });

  tearDown(() async {
    mesh.dispose();
    VoiceMesh.receiving.value = const [];
    VoiceMesh.sending.value = {};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(folders, null);
    // A note heard whole is saved as it comes in, through the store's
    // queue. A read queued behind those writes ends after them, so none can
    // land in the folder once it's deleted (the same race as
    // local_repair_test.dart's, CI 2027-01-01).
    await mesh.notes.load('tear-down');
    dir.deleteSync(recursive: true);
  });

  /// Waits until [done], however long the disk takes.
  Future<void> until(bool Function() done) async {
    final clock = Stopwatch()..start();
    while (!done()) {
      await pumpEventQueue();
      if (clock.elapsed > const Duration(seconds: 10)) fail('still waiting');
    }
  }

  /// Someone else's packets, as heard in the radio's log.
  void hear(Iterable<Uint8List> blobs) {
    for (final blob in blobs) {
      for (final l in [...radio.rawChannelDataListeners]) {
        l(
          RawChannelDatagram(
            channelIndex: chatChannel.index,
            dataType: meshTraxDataType,
            blob: blob,
          ),
        );
      }
    }
  }

  test('a note goes as kind 6, its lost packets asked for as kind 3', () {
    expect(voiceLayout.kind, MeshTraxKind.voice);
    expect(MeshTraxKind.voice, 6);
    expect(ChannelRequestKind.voicePackets, 3);
  });

  test('5 packets on a MeshCore frequency, 15 off-grid and in TRAX mode', () {
    for (final (name, settings) in RadioSettings.presets) {
      final freq = settings.frequencyHz;
      expect(
        VoiceMesh.maxPackets(freq),
        name.startsWith('Off-Grid') ? 15 : 5,
        reason: name,
      );
      expect(VoiceMesh.maxPackets(freq), photoRulesApply(freq) ? 5 : 15);
    }
    expect(VoiceMesh.maxPackets(null), 15);
  });

  test('sending files my row with its length, then every packet', () async {
    final bodies = note(12);
    expect(bodies.length, greaterThan(1));
    final id = await mesh.send(chatChannel, bodies);
    expect(id, isNotNull);
    await until(() => !VoiceMesh.sending.value.containsKey(id));
    final row = radio.filed.single;
    expect(row.outgoing, isTrue);
    expect(row.hash, startsWith('voice:own:'));
    // A receiver files it under my key's prefix and its id: reactions to
    // either row carry one hash.
    expect(
      ReactionHelper.fixedHashOf(row.hash),
      ReactionHelper.fixedHashOf(
        'voice:${0xAABB}:${row.hash.split(':')[2]}:1',
      ),
    );
    expect(ReactionHelper.fixedHashOf(row.hash), hasLength(8));
    expect(row.text, startsWith('🎙 0:12 '));
    expect(row.readable, isNotNull, reason: 'packets kept before the row');
    expect(radio.sent.single, hasLength(bodies.length + 1), reason: 'repair');
    expect(radio.groups.single, id);
    expect(await mesh.notes.load(id!), bodies);
  });

  test('a note from someone else is filed whole, its packets kept', () async {
    final bodies = note(20);
    hear(voiceLayout.build(bodies: bodies, senderPrefix: 0x1234, id: 77));
    await until(() => radio.filed.isNotEmpty);
    final row = radio.filed.single;
    expect(row.outgoing, isFalse);
    expect(row.hash, startsWith('voice:${0x1234}:77:'));
    expect(row.text, '🎙 0:20 4d');
    expect(row.readable, isNotNull);
    expect(radio.quiet, isEmpty, reason: 'it notifies');
    expect(await mesh.notes.load(row.id), bodies);
  });

  test('one lost packet is rebuilt from the repair packet', () async {
    final bodies = note(20);
    final packets = voiceLayout.build(
      bodies: bodies,
      senderPrefix: 0x1234,
      id: 78,
    );
    hear([...packets.take(1), ...packets.skip(2)]);
    await until(() => radio.filed.isNotEmpty);
    expect(await mesh.notes.load(radio.filed.single.id), bodies);
  });

  test('a note that did not all arrive is filed quietly with what came; '
      'the rest fills in the same row', () async {
    mesh.dispose();
    mesh = VoiceMesh(
      radio,
      notes: VoiceStore(folder: () async => dir),
      rules: () => DtpRules(
        window: const Duration(milliseconds: 100),
        askWithin: const Duration(hours: 24),
        keepFor: const Duration(hours: 24, minutes: 20),
        askSilence: const Duration(minutes: 3),
        askRest: const Duration(minutes: 2),
        askWaitLeast: const Duration(milliseconds: 10),
        askWaitMost: const Duration(milliseconds: 20),
        askGather: const Duration(milliseconds: 50),
        askRounds: 6,
      ),
    )..start();
    radio.cardReads = mesh.notes.load;
    final bodies = note(16);
    expect(bodies, hasLength(4));
    final packets = voiceLayout.build(
      bodies: bodies,
      senderPrefix: 0x1234,
      id: 79,
    );
    // packets 1 and 3 and the repair packet lost
    hear([packets[0], packets[2]]);
    await until(() => VoiceMesh.receiving.value.isNotEmpty);
    expect(radio.filed, isEmpty, reason: 'not while it can still come');
    await Future<void>.delayed(const Duration(milliseconds: 150));
    await mesh.sweep();
    await until(() => radio.filed.isNotEmpty);
    final row = radio.filed.single;
    expect(row.hash, startsWith('voice:incomplete:${0x1234}:79:'));
    expect(row.outgoing, isFalse);
    expect(radio.quiet, [row.id], reason: 'filed quietly');
    expect(await mesh.notes.load(row.id), [bodies[0], null, bodies[2], null]);
    expect(VoiceMesh.receiving.value, isEmpty, reason: 'its row has it now');
    expect(mesh.incompleteOf(row.id)?.received, 2);
    // filed once, also at the next sweep
    await mesh.sweep();
    await pumpEventQueue();
    expect(radio.filed, hasLength(1));
    // the rest comes: the same row, now whole
    hear([packets[1], packets[3]]);
    await until(() => mesh.incompleteOf(row.id) == null);
    final clock = Stopwatch()..start();
    while ((await mesh.notes.load(row.id))!.contains(null)) {
      await pumpEventQueue();
      if (clock.elapsed > const Duration(seconds: 10)) fail('not filled in');
    }
    expect(await mesh.notes.load(row.id), bodies);
    expect(radio.filed, hasLength(1), reason: 'no second row');
  });

  test('a note filed incomplete can be cancelled: its row and what came go, '
      'and the rest is ignored', () async {
    mesh.dispose();
    mesh = VoiceMesh(
      radio,
      notes: VoiceStore(folder: () async => dir),
      rules: () => DtpRules(
        window: const Duration(milliseconds: 100),
        askWithin: const Duration(hours: 24),
        keepFor: const Duration(hours: 24, minutes: 20),
        askSilence: const Duration(minutes: 3),
        askRest: const Duration(minutes: 2),
        askWaitLeast: const Duration(milliseconds: 10),
        askWaitMost: const Duration(milliseconds: 20),
        askGather: const Duration(milliseconds: 50),
        askRounds: 6,
      ),
    )..start();
    radio.cardReads = mesh.notes.load;
    final bodies = note(16);
    final packets = voiceLayout.build(
      bodies: bodies,
      senderPrefix: 0x1234,
      id: 80,
    );
    hear([packets[0], packets[2]]);
    await until(() => VoiceMesh.receiving.value.isNotEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    await mesh.sweep();
    await until(() => radio.filed.isNotEmpty);
    final row = radio.filed.single;
    await mesh.cancel(mesh.incompleteOf(row.id)!);
    expect(radio.removed, [row.hash]);
    expect(await mesh.notes.load(row.id), isNull, reason: 'what came goes');
    expect(mesh.incompleteOf(row.id), isNull);
    hear([packets[1], packets[3]]);
    await pumpEventQueue();
    await mesh.sweep();
    expect(radio.filed, isEmpty, reason: 'the rest starts nothing');
    expect(VoiceMesh.receiving.value, isEmpty);
  });

  test('the store keeps a lost packet as nothing', () async {
    final bodies = note(20);
    final store = VoiceStore(folder: () async => dir);
    await store.save('row', [bodies[0], null, bodies[2]]);
    expect(await store.load('row'), [bodies[0], null, bodies[2]]);
    await store.delete('row');
    expect(await store.load('row'), isNull);
  });

  test('a deleted row takes its note, and stops answering', () async {
    final id = (await mesh.send(chatChannel, note(8)))!;
    await until(() => !VoiceMesh.sending.value.containsKey(id));
    expect(mesh.canSendAgain(id), isTrue);
    for (final l in radio.channelMessageDeletedListeners) {
      l(id);
    }
    expect(mesh.canSendAgain(id), isFalse);
    final clock = Stopwatch()..start();
    while (await mesh.notes.load(id) != null) {
      await pumpEventQueue();
      if (clock.elapsed > const Duration(seconds: 10)) fail('note still kept');
    }
  });
}
