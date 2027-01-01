import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_datagram.dart';
import 'package:meshtrax/models/channel_request.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/services/channel_requests.dart';
import 'package:meshtrax/services/repair_settings.dart';
import 'package:meshtrax/services/trex_mesh.dart';
import 'package:meshtrax/services/voice_mesh.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxdtp/traxdtp.dart';
import 'package:traxproto/traxproto.dart' show meshTraxDataType;
import 'package:traxtrex/traxtrex.dart';
import 'package:traxvoice/traxvoice.dart' show voiceLayout;

import 'dtp_chat_radio.dart';

// Local repair ("Help others get the rest", docs/technical/local-repair.md):
// a phone that holds a transfer answers another phone's ask for packets of
// it in the sender's place, by traxdtp's rules; the sender answers once,
// with the ask's number. TREX and voice notes here, through DtpChat; photos
// share DtpMesh (photo_send_repeats_test.dart).

const _perM = 1 / 111195.0;

TrailPoint _east(double m, [double n = 0]) =>
    (lat: 36.4 + n * _perM, lon: -116.8 + m * _perM / cos(36.4 * pi / 180));

/// A Trex long enough for several parts.
final _line = TrexLine([
  [
    for (var m = 0.0; m <= 40000; m += 50)
      _east(m, 300 * sin(m / 700) + 80 * sin(m / 130)),
  ],
]);

/// The body of [packet], a packet of a transfer.
Uint8List _body(Uint8List packet) =>
    Uint8List.sublistView(packet, DtpLayout.headerBytes);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const folders = MethodChannel('plugins.flutter.io/path_provider');
  late Directory dir;
  late ChatRadio radio;
  late TrexMesh trex;
  late VoiceMesh voice;

  /// What was said under the Repair tag.
  late List<String> said;

  final times = DtpRules(
    window: const Duration(minutes: 20),
    askWithin: const Duration(hours: 24),
    keepFor: const Duration(hours: 24, minutes: 20),
    askSilence: const Duration(minutes: 3),
    askRest: const Duration(minutes: 2),
    askWaitLeast: const Duration(milliseconds: 10),
    askWaitMost: const Duration(milliseconds: 20),
    askGather: const Duration(milliseconds: 50),
    askRounds: 6,
  );

  /// 1234's Trex 77: its parts and the repair packet.
  final theirs = trexLayout.build(
    bodies: trexBodies(
      name: 'Canyon loop',
      line: _line,
      waypoints: [TrexEditWaypoint(_east(1000), name: 'Spring')],
    ).bodies,
    senderPrefix: 0x1234,
    id: 77,
  );
  final parts = theirs.length - 1;

  /// Every store a test opened, for the tear-down to wait on.
  final shares = <TrexShareStore>[];
  final notes = <VoiceStore>[];

  void open() {
    final share = TrexShareStore(folder: () async => dir);
    final note = VoiceStore(folder: () async => dir);
    shares.add(share);
    notes.add(note);
    trex = TrexMesh(radio, shares: share, rules: () => times)..start();
    voice = VoiceMesh(radio, notes: note, rules: () => times)..start();
    radio.cardReads = (_) async => null;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    RepairSettings.instance.restartForTest();
    ChannelRequests.resetForTest();
    dir = Directory.systemTemp.createTempSync('localrepair');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(folders, (call) async => dir.path);
    // A full packet takes 50 ms on the air: tier 0 answers 100 to 400 ms
    // after the ask, and gives up 800 ms after it. Shorter packets leave a
    // slow run's late timers too little time: the repair gives up first.
    radio = ChatRadio()..airtimeMs = 50;
    said = [];
    AppLogger.tap = (level, tag, message) {
      if (tag == 'Repair') said.add(message);
    };
    open();
  });

  tearDown(() async {
    AppLogger.tap = null;
    trex.dispose();
    voice.dispose();
    TrexMesh.receiving.value = const [];
    VoiceMesh.receiving.value = const [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(folders, null);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    // A Trex or voice note heard whole is saved as it comes in, through its
    // store's queue. A read queued behind those writes ends after them, so
    // none can land in the folder once it's deleted (CI, 2027-01-01: a
    // slow runner's write was still going when the folder went).
    for (final share in shares) {
      await share.load('tear-down');
    }
    for (final note in notes) {
      await note.load('tear-down');
    }
    shares.clear();
    notes.clear();
    dir.deleteSync(recursive: true);
  });

  /// Waits until [done], or fails after 5 s.
  Future<void> until(bool Function() done) async {
    final clock = Stopwatch()..start();
    while (!done()) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      if (clock.elapsed > const Duration(seconds: 5)) fail('still waiting');
    }
  }

  /// [blob] in the radio's raw log, through [hops] repeaters.
  void hear(Uint8List blob, {int hops = 1}) {
    for (final listener in [...radio.rawChannelDataListeners]) {
      listener(
        RawChannelDatagram(
          channelIndex: chatChannel.index,
          dataType: meshTraxDataType,
          blob: blob,
          path: Uint8List(hops * 2),
          pathHashSize: 2,
        ),
      );
    }
  }

  /// [blob] in the radio's raw log, passed on by repeater [by].
  void passedOn(Uint8List blob, {List<int> by = const [0x42, 0x42]}) {
    for (final listener in [...radio.rawChannelDataListeners]) {
      listener(
        RawChannelDatagram(
          channelIndex: chatChannel.index,
          dataType: meshTraxDataType,
          blob: blob,
          path: Uint8List.fromList(by),
          pathHashSize: 2,
        ),
      );
    }
  }

  /// Waits until a line starting [start] is said under the Repair tag.
  Future<void> saidLine(String start) =>
      until(() => said.any((l) => l.startsWith(start)));

  /// Waits until a line starting with one of [starts] is said under the
  /// Repair tag.
  Future<void> saidOneOf(List<String> starts) =>
      until(() => said.any((l) => starts.any((s) => l.startsWith(s))));

  /// [asker] asks [sender] for packets [missing] of Trex [id] (of [total]
  /// parts, its first packet [first]) with answer [number]: heard live
  /// through [hops] repeaters, this phone sending on the channel as it came
  /// unless not [matches]; or only from the radio's queue unless [live].
  void ask(
    int missing, {
    int asker = 0x5678,
    int sender = 0x1234,
    int id = 77,
    int? total,
    Uint8List? first,
    int requestId = 1,
    int number = 9,
    int hops = 0,
    bool matches = true,
    bool live = true,
  }) {
    final bytes = ChannelRequest(
      kind: ChannelRequestKind.trexParts,
      id: requestId,
      asker: asker,
      asked: sender,
      body: DtpRequest(
        id: id,
        total: total ?? parts,
        missing: missing,
        answerNumber: number,
        fingerprintIndex: 0,
        fingerprint: dtpChecksum(_body(first ?? theirs[0])),
      ).encode(),
    ).encode();
    if (!live) {
      radio.datagrams.add(
        ChannelDatagram(
          channel: chatChannel,
          dataType: meshTraxDataType,
          payload: bytes,
          receivedAt: DateTime.now(),
          fromBacklog: false,
        ),
      );
      return;
    }
    for (final listener in [...radio.rawChannelDataListeners]) {
      listener(
        RawChannelDatagram(
          channelIndex: chatChannel.index,
          dataType: meshTraxDataType,
          blob: bytes,
          path: Uint8List(hops * 2),
          pathHashSize: 2,
          flood: hops > 0,
          sendModeMatches: matches,
        ),
      );
    }
  }

  /// The repairs that went: each packet, as the radio took it.
  List<Uint8List> repairs() => [
    for (var i = 0; i < radio.groups.length; i++)
      if (radio.groups[i].startsWith('repair-')) ...radio.went[i],
  ];

  /// When each repair that went was handed to the radio.
  List<DateTime> repairTimes() => [
    for (var i = 0; i < radio.groups.length; i++)
      if (radio.groups[i].startsWith('repair-') && radio.went[i].isNotEmpty)
        radio.wentAt[i],
  ];

  /// The start the repair drew, after the ask, as its log line says.
  Duration drawnStart() => Duration(
    milliseconds: int.parse(
      RegExp(r'start_ms=(\d+)')
          .firstMatch(said.firstWhere((l) => l.startsWith('repair kind=')))!
          .group(1)!,
    ),
  );

  test('a phone that holds a Trex answers another phone\'s ask at its turn: '
      'each packet asked for, with the ask\'s number', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    final asked = DateTime.now();
    ask(0x06);
    await saidLine('send kind=trex');
    expect(
      drawnStart(),
      allOf(
        greaterThanOrEqualTo(const Duration(milliseconds: 100)),
        lessThanOrEqualTo(const Duration(milliseconds: 400)),
      ),
      reason: 'its turn: 2 to 8 airtimes after the ask',
    );
    // By when it went: on a slow run, handling the ask can take longer than
    // the start the repair drew, and then its packet goes at once.
    expect(
      repairTimes().first.difference(asked),
      greaterThanOrEqualTo(drawnStart()),
      reason: 'not before its turn',
    );
    expect(repairs(), [trexLayout.again(theirs[1], 9)]);
    // Not heard passed on, a packet may go again (below) before the next.
    passedOn(trexLayout.again(theirs[1], 9));
    await until(() => repairs().length == 2);
    expect(repairs(), [
      trexLayout.again(theirs[1], 9),
      trexLayout.again(theirs[2], 9),
    ]);
    final groups = [
      for (var i = 0; i < radio.groups.length; i++)
        if (radio.groups[i].startsWith('repair-')) i,
    ];
    expect(groups.map((i) => radio.once[i]), everyElement(isTrue));
    expect(said, contains(startsWith('repair kind=trex key=1234/4d')));
    await saidLine('done kind=trex');
    expect(
      said.where((l) => l.startsWith('send kind=trex key=1234/4d')),
      hasLength(2),
    );
  });

  // Simulator, 2026-12-16: helpers by one repeater that can't hear each
  // other collided there on every packet, and the asker got nothing. A
  // packet no repeater is heard passing on goes again, at most twice.
  test('a packet no repeater is heard passing on goes again, the same '
      'bytes, twice at most; the repair is done after', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    ask(0x02);
    await saidLine('done kind=trex');
    final copy = trexLayout.again(theirs[1], 9);
    expect(repairs(), [copy, copy, copy]);
    expect(said.where((l) => l.startsWith('send kind=trex')), hasLength(1));
    expect(
      said,
      containsAllInOrder([
        'resend kind=trex key=1234/4d index=1 number=9 try=1 budget=1',
        'resend kind=trex key=1234/4d index=1 number=9 try=2 budget=1',
        'done kind=trex key=1234/4d sent=1 skipped=',
      ]),
    );
    expect(said.where((l) => l.startsWith('echo')), isEmpty);
    expect(RepairSettings.instance.budget.used(DateTime.now()), 1);
  });

  // Simulator, 2026-12-17: two helpers whose waits ended 0.7 s apart both
  // held for quiet air after the same packet, and went 18 ms apart.
  test('a packet due while the radio hears others waits for quiet air, then '
      'a fresh random wait, before it goes', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    ask(0x02);
    await saidLine('send kind=trex');
    // It goes again 6 to 12 airtimes after it went (300 to 600 ms), with no
    // tier window to miss; the radio hears others until 1 s after it went.
    final quiet = repairTimes().first.add(const Duration(seconds: 1));
    radio.quietAt = quiet;
    await saidOneOf(['resend kind=trex', 'stop kind=trex']);
    expect(
      repairTimes().last.difference(quiet),
      greaterThanOrEqualTo(Duration.zero),
      reason: 'not while the radio hears others',
    );
    expect(
      said,
      contains(startsWith('quiet wait kind=trex key=1234/4d index=1')),
    );
    final copy = trexLayout.again(theirs[1], 9);
    expect(repairs(), [copy, copy]);
    passedOn(copy);
    await saidLine('done kind=trex');
  });

  test('its packet heard passed on by a repeater in the radio\'s raw log '
      'goes no more', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    ask(0x02);
    await saidLine('send kind=trex');
    passedOn(trexLayout.again(theirs[1], 9));
    expect(said, contains('echo kind=trex key=1234/4d index=1'));
    await saidLine('done kind=trex');
    expect(repairs(), hasLength(1));
    expect(said.where((l) => l.startsWith('resend')), isEmpty);
  });

  test('passed on by a repeater whose code starts with 00, it goes no more',
      () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    ask(0x02);
    await saidLine('send kind=trex');
    passedOn(trexLayout.again(theirs[1], 9), by: const [0x00, 0x01]);
    expect(said, contains('echo kind=trex key=1234/4d index=1'));
    await saidLine('done kind=trex');
    expect(said.where((l) => l.startsWith('resend')), isEmpty);
  });

  test('a copy straight from a phone (no repeater), or one read from the '
      'radio\'s backlog, is not its packet passed on', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    ask(0x02);
    await saidLine('send kind=trex');
    final copy = trexLayout.again(theirs[1], 9);
    hear(copy, hops: 0);
    radio.datagrams.add(
      ChannelDatagram(
        channel: chatChannel,
        dataType: meshTraxDataType,
        payload: copy,
        receivedAt: DateTime.now(),
        fromBacklog: true,
        pathLen: 2,
      ),
    );
    await saidLine('done kind=trex');
    expect(repairs(), hasLength(3));
    expect(said.where((l) => l.startsWith('echo')), isEmpty);
  });

  test('a resend counts as gone only once the radio has it; refused, the '
      'repair stops', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    ask(0x02);
    await saidLine('send kind=trex');
    final ok = radio.holdOk = Completer<void>();
    await until(() => repairs().length == 2);
    await pumpEventQueue();
    expect(said.where((l) => l.startsWith('resend')), isEmpty);
    radio.holdOk = null;
    ok.complete();
    await until(
      () => said.contains(
        'resend kind=trex key=1234/4d index=1 number=9 try=1 budget=1',
      ),
    );
    radio.failNext = true;
    await saidLine('stop kind=trex');
    expect(said, contains(startsWith('failed kind=trex key=1234/4d index=1')));
    expect(said.where((l) => l.contains('try=2')), isEmpty);
    expect(said, contains('stop kind=trex key=1234/4d why=stopped sent=1'));
  });

  test('on a Nearby only channel its packets go zero hop: never '
      'again', () async {
    radio.nearbyOnly = true;
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    ask(0x02);
    await saidLine('done kind=trex');
    expect(repairs(), hasLength(1));
    expect(said.where((l) => l.startsWith('resend')), isEmpty);
  });

  test('a phone that heard every packet asked for go from another phone '
      'since the ask sends none', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    // Through a repeater: its turn comes 800 to 1100 ms after the ask, long
    // after the copies below, however slowly the ask was handled.
    ask(0x06, hops: 1);
    hear(trexLayout.again(theirs[1], 9), hops: 2);
    hear(trexLayout.again(theirs[2], 9), hops: 2);
    await saidOneOf(['done kind=trex', 'send kind=trex']);
    expect(repairs(), isEmpty);
    expect(said, contains(startsWith('skip kind=trex key=1234/4d index=1')));
    expect(said, contains('done kind=trex key=1234/4d sent= skipped=1,2'));
  });

  test('none for an ask heard only from the radio\'s queue, nor one that came '
      'otherwise than this phone sends, nor too late for its tier', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    ask(0x06, live: false);
    ask(0x06, requestId: 2, matches: false);
    // Past the latest turn, 400 ms after the ask.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    expect(repairs(), isEmpty);
    expect(
      said,
      containsAll([
        'no repair kind=trex key=1234/4d asker=5678 why=notLive',
        'no repair kind=trex key=1234/4d asker=5678 why=sendModeDiffers',
      ]),
    );
  });

  test('with the setting off nothing goes; the first ask it could have '
      'answered offers the setting once, and Turn on answers it', () async {
    theirs.forEach(hear);
    ask(0x02, hops: 2, live: false);
    expect(RepairSettings.instance.offer, isNull, reason: 'not live');
    ask(0x02, requestId: 2, matches: false);
    expect(RepairSettings.instance.offer, isNull, reason: 'sent otherwise');
    ask(0x06, requestId: 3);
    final offer = RepairSettings.instance.offer!;
    expect(offer.channel, 'Trip');
    expect(said, contains('offer kind=trex key=1234/4d'));
    expect(
      said.where((l) => l.startsWith('repair kind=')),
      isEmpty,
      reason: 'none started with the setting off',
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(repairs(), isEmpty);

    // Turned on from the question, within the ask's turn.
    await RepairSettings.instance.setEnabled(true);
    expect(RepairSettings.instance.asked, isTrue);
    expect(RepairSettings.instance.offer, isNull);
    offer.answer();
    await until(() => repairs().length == 2);

    await RepairSettings.instance.setEnabled(false);
    ask(0x08, requestId: 4, asker: 0x9999);
    expect(RepairSettings.instance.offer, isNull, reason: 'asked once');
  });

  // Review of 2026-12-15 (A1): the budget counted only what was heard or
  // sent, not the answer an ask was about to bring.
  test('an ask heard live counts its answer in the budget at once, on every '
      'phone: setting off, and the sender\'s too; one only from the queue '
      'doesn\'t', () async {
    final budget = RepairSettings.instance.budget;
    theirs.forEach(hear);
    ask(0x06, live: false);
    await pumpEventQueue();
    expect(budget.used(DateTime.now()), 0);
    ask(0x06, requestId: 2);
    expect(budget.used(DateTime.now()), 2, reason: 'setting off');
    ask(0x06, requestId: 3, number: 10, asker: 0x9999, sender: 0xAABB);
    expect(budget.used(DateTime.now()), 4, reason: 'asked of this phone');
    // The answer's copies, heard later, are that count.
    hear(trexLayout.again(theirs[1], 9), hops: 2);
    hear(trexLayout.again(theirs[2], 9), hops: 2);
    expect(budget.used(DateTime.now()), 4);
  });

  // Review of 2026-12-15 (B5): a packet counted as gone as it was handed
  // over, before the radio had it.
  test('a packet the radio refused didn\'t go: no mark on its asker, '
      'nothing held down', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    radio.failNext = true;
    ask(0x02);
    await until(() => said.any((l) => l.startsWith('failed kind=trex')));
    expect(said.where((l) => l.startsWith('send kind=trex')), isEmpty);
    expect(
      RepairSettings.instance.budget.repairedFor(0x5678, DateTime.now()),
      isFalse,
    );
    ask(0x02, requestId: 2);
    await until(() => repairs().length == 1);
    expect(repairs().single, trexLayout.again(theirs[1], 9));
  });

  // Review of 2026-12-15 (B2): turned off, a repair under way went on.
  test('turned off, a repair under way stops; what the budget counted '
      'stays', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    ask(0x06);
    expect(said, contains(startsWith('repair kind=trex key=1234/4d')));
    await RepairSettings.instance.setEnabled(false);
    final off = DateTime.now();
    // Past the latest turn, 400 ms after the ask.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    // By when they went: on a slow run, its turn can come before the switch.
    expect(repairTimes().where((t) => !t.isBefore(off)), isEmpty);
    expect(
      said,
      contains(startsWith('stop kind=trex key=1234/4d why=stopped')),
    );
    expect(RepairSettings.instance.budget.used(DateTime.now()), 2);
  });

  // Review of 2026-12-15 (A6): a repair found its channel by slot as it
  // sent, so a slot edited meanwhile would carry its bytes on another.
  test('a repair answers on the channel the ask came on: its slot changed '
      'meanwhile, it stops', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    // Through a repeater: its turn comes 800 to 1100 ms after the ask, long
    // after the slot changes below, however slowly the ask was handled.
    ask(0x06, hops: 1);
    radio.radioChannels = [
      Channel(
        index: chatChannel.index,
        name: 'Other',
        psk: Uint8List(16)..[0] = 7,
      ),
    ];
    await saidOneOf(['failed kind=trex', 'send kind=trex']);
    expect(repairs(), isEmpty);
    expect(
      said,
      contains('failed kind=trex key=1234/4d index=1: channel gone'),
    );
  });

  // Review of 2026-12-15 (B6): copies read from the radio's backlog counted
  // as heard now.
  test('a copy read from the radio\'s backlog says nothing of now: it isn\'t '
      'counted, nor stood down for', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    radio.datagrams.add(
      ChannelDatagram(
        channel: chatChannel,
        dataType: meshTraxDataType,
        payload: trexLayout.again(theirs[1], 10),
        receivedAt: DateTime.now(),
        fromBacklog: true,
      ),
    );
    await pumpEventQueue();
    expect(RepairSettings.instance.budget.used(DateTime.now()), 0);
    ask(0x02, number: 10);
    await until(() => repairs().length == 1);
  });

  // Review of 2026-12-15 (A7): written only 2 s after a change, so a
  // restart, or the app stopped in the background, could lose it.
  test('the budget is written as this phone answers, and as the app goes to '
      'the background', () async {
    await RepairSettings.instance.setEnabled(true);

    /// The answer packets the kept budget holds.
    int kept() {
      final json = PrefsManager.instance.getString('local_repair_budget');
      if (json == null) return 0;
      return ((jsonDecode(json) as Map)['p'] as List).length;
    }

    theirs.forEach(hear);
    ask(0x02);
    // Said once the radio's OK came and the budget's write began.
    await saidLine('send kind=trex');
    await pumpEventQueue();
    expect(kept(), 1, reason: 'at once');
    hear(trexLayout.again(theirs[2], 12), hops: 2);
    expect(kept(), 1, reason: 'a moment later');
    final binding = TestWidgetsFlutterBinding.instance;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await pumpEventQueue();
    expect(kept(), 2, reason: 'gone to the background');
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  // Review of 2026-12-15 (B1): an answer goes once, so the chat stopped
  // listening for it as the radio took it, and repeaters' copies of it
  // never reached its row.
  test('the sender\'s answers passed on by a repeater reach its row, as its '
      'own copies do', () async {
    final t = Trex(
      id: 't',
      name: 'Ridge road',
      colour: trexColours[0],
      source: TrexSource.gpx,
      line: _line,
      createdAt: DateTime(2026, 12, 4),
    );
    await trex.send(chatChannel, t);
    await until(() => radio.sent.isNotEmpty);
    final mine = radio.sent.single;
    final id = trexLayout.read(mine[0])!.id;
    expect(radio.delivered, isNull);
    ask(
      0x02,
      sender: 0xAABB,
      id: id,
      total: mine.length - 1,
      first: mine[0],
      number: 11,
    );
    await until(() => radio.groups.last.endsWith('-asked1'));
    final before = radio.repeaterHeard;
    hear(trexLayout.again(mine[1], 11));
    expect(radio.delivered, isNotNull);
    expect(radio.repeaterHeard, before + 1);
    // Another phone's answer, with another number, is not mine.
    hear(trexLayout.again(mine[1], 12));
    expect(radio.repeaterHeard, before + 1);
  });

  test('the sender answers once, with the ask\'s number, and leaves out a '
      'packet another phone answered since the ask', () async {
    final t = Trex(
      id: 't',
      name: 'Ridge road',
      colour: trexColours[0],
      source: TrexSource.gpx,
      line: _line,
      createdAt: DateTime(2026, 12, 4),
    );
    await trex.send(chatChannel, t);
    await until(() => radio.sent.isNotEmpty);
    final mine = radio.sent.single;
    final id = trexLayout.read(mine[0])!.id;
    ask(
      0x06,
      sender: 0xAABB,
      id: id,
      total: mine.length - 1,
      first: mine[0],
      number: 11,
    );
    hear(trexLayout.again(mine[2], 11));
    await until(() => radio.groups.last.endsWith('-asked1'));
    expect(radio.sent.last, [trexLayout.again(mine[1], 11)]);
    expect(radio.once.last, isTrue, reason: 'no retries, no repeat wait');
    final key = 'aabb/${id.toRadixString(16).padLeft(2, '0')}';
    expect(
      said,
      containsAll([
        'sender heard kind=trex key=$key index=2 number=11',
        'sender answer kind=trex key=$key packets=1 numbers=11 skipped=2',
      ]),
    );
    expect(
      RepairSettings.instance.budget.used(DateTime.now()),
      2,
      reason: 'its answer and the other phone\'s count',
    );
  });

  // Night of 2026-12-16 (simulator LR3b): another phone's answer, heard
  // after the gather but before this phone's copy went, didn't stop it.
  test('the sender leaves out, just before the radio takes it, a packet '
      'another phone answered after its gather', () async {
    final t = Trex(
      id: 't',
      name: 'Ridge road',
      colour: trexColours[0],
      source: TrexSource.gpx,
      line: _line,
      createdAt: DateTime(2026, 12, 4),
    );
    await trex.send(chatChannel, t);
    await until(() => radio.sent.isNotEmpty);
    final mine = radio.sent.single;
    await until(() => radio.went.single.length == mine.length);
    final id = trexLayout.read(mine[0])!.id;
    radio.holdOk = Completer<void>();
    ask(
      0x06,
      sender: 0xAABB,
      id: id,
      total: mine.length - 1,
      first: mine[0],
      number: 11,
    );
    await until(() => radio.groups.last.endsWith('-asked1'));
    // Packet 1 is with the radio; another phone's answer of packet 2, with
    // the ask's number and so the same bytes, comes before packet 2 goes.
    passedOn(trexLayout.again(mine[2], 11));
    radio.holdOk!.complete();
    final key = 'aabb/${id.toRadixString(16).padLeft(2, '0')}';
    await saidLine('sender skip kind=trex key=$key index=2');
    expect(radio.went.last, [trexLayout.again(mine[1], 11)]);
    expect(said, contains('sender heard kind=trex key=$key index=2 number=11'));
    expect(said.where((l) => l.startsWith('sender send')), hasLength(1));
  });

  test('one budget for every kind: 15 answer packets heard lately, TREX and '
      'voice notes, leave no room; a restart keeps it', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    for (var i = 0; i < 8; i++) {
      final other = trexLayout.build(
        bodies: [Uint8List.fromList(List.filled(20, i))],
        senderPrefix: 0x2222,
        id: i,
      );
      hear(trexLayout.again(other[0], 8));
    }
    for (var i = 0; i < 7; i++) {
      final note = voiceLayout.build(
        bodies: [Uint8List.fromList(List.filled(20, i))],
        senderPrefix: 0x3333,
        id: i,
      );
      hear(voiceLayout.again(note[0], 8));
    }
    expect(RepairSettings.instance.budget.used(DateTime.now()), 15);
    ask(0x02);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    expect(repairs(), isEmpty);
    expect(said, contains(endsWith('why=budget')));

    // Closed and opened again: the budget and the Trex as they were.
    await trex.loaded;
    await trex.sweep();
    await voice.sweep();
    await RepairSettings.instance.saveForTest();
    trex.dispose();
    voice.dispose();
    RepairSettings.instance.restartForTest();
    ChannelRequests.resetForTest();
    said.clear();
    open();
    await trex.loaded;
    await trex.sweep();
    expect(
      RepairSettings.instance.budget.used(DateTime.now()),
      16,
      reason: 'and the answer to the ask, counted as it was heard',
    );
    ask(0x02, requestId: 2, asker: 0x9999);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    expect(repairs(), isEmpty);
    expect(
      said,
      contains('no repair kind=trex key=1234/4d asker=9999 why=budget'),
      reason: 'held as it was: first heard as its sender\'s own',
    );
  });

  test('a Trex kept across a restart is still answered for', () async {
    await RepairSettings.instance.setEnabled(true);
    theirs.forEach(hear);
    await trex.loaded;
    await trex.sweep();
    trex.dispose();
    voice.dispose();
    RepairSettings.instance.restartForTest();
    ChannelRequests.resetForTest();
    open();
    await trex.loaded;
    await trex.sweep();
    ask(0x02);
    await until(() => repairs().length == 1);
    expect(repairs().single, trexLayout.again(theirs[1], 9));
  });

  // Review of 2026-12-15 (A5): after a restart the asker named 8 again,
  // which the repeaters may still know.
  test('the answer numbers its asks named are kept with the Trex across a '
      'restart: the next ask names another', () async {
    hear(theirs[0]);
    hear(theirs[3]);
    int? asked() =>
        DtpRequest.decode(ChannelRequest.decode(radio.sent.last.single)!.body)!
            .answerNumber;
    expect(await trex.askForRest(TrexMesh.receiving.value.single), isTrue);
    expect(asked(), 8);
    await trex.loaded;
    await trex.sweep();
    trex.dispose();
    voice.dispose();
    ChannelRequests.resetForTest();
    open();
    await trex.loaded;
    await trex.sweep();
    expect(await trex.askForRest(TrexMesh.receiving.value.single), isTrue);
    expect(asked(), 9);
  });

  test('an ask names an answer number no one used for the Trex yet, and a '
      'fingerprint; it rests until the farthest repairers have had their '
      'turn', () async {
    hear(theirs[0]);
    hear(theirs[3]);
    // Another phone asked for part 2 with number 8.
    ask(0x02, number: 8);
    final incoming = TrexMesh.receiving.value.single;
    expect(incoming.lost, 2);
    final before = DateTime.now();
    expect(await trex.askForRest(incoming), isTrue);
    final request = ChannelRequest.decode(radio.sent.last.single)!;
    expect(request.asked, 0x1234);
    final asked = DtpRequest.decode(request.body)!;
    expect(packetIndexes(asked.missing), [2], reason: 'part 2 was asked for');
    expect(asked.answerNumber, 9);
    expect(asked.fingerprintIndex, 0);
    expect(asked.fingerprint, dtpChecksum(_body(theirs[0])));
    expect(
      said,
      contains(
        'asker ask kind=trex key=1234/4d packets=2 number=9 '
        'fingerprint=0',
      ),
    );

    final after = TrexMesh.receiving.value.single;
    expect(after.canAsk, isFalse);
    expect(
      after.askableAt!.difference(before),
      greaterThanOrEqualTo(times.askRest),
    );
  });
}
