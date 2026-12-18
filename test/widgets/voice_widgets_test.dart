import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/dtp_chat.dart';
import 'package:meshtrax/services/voice_mesh.dart';
import 'package:meshtrax/services/voice_recorder.dart';
import 'package:meshtrax/services/voice_settings.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/voice_message_card.dart';
import 'package:meshtrax/widgets/voice_record_sheet.dart';
import 'package:meshtrax/widgets/voice_settings_section.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxdtp/traxdtp.dart';
import 'package:traxvoice/traxvoice.dart';
import 'package:traxvoice_litert/traxvoice_litert.dart' show VoiceProgress;

import '../services/dtp_chat_radio.dart';

/// A microphone that is never used: the stand-in recorder below runs none.
class _NoMic implements AudioRecorder {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A recorder that records nothing: the test says where it is and ends it.
class _Recorder extends VoiceRecorder {
  _Recorder(this.note) : super(mic: _NoMic());

  final List<Uint8List> note;
  Completer<List<Uint8List>>? _end;
  var started = 0;
  var cancelled = false;

  @override
  bool get recording => _end != null && !_end!.isCompleted;

  @override
  Future<List<Uint8List>>? get done => _end?.future;

  @override
  Future<VoiceRecordRefused?> start({
    required String dir,
    required int codebooks,
    required int maxPackets,
    bool filter = true,
  }) async {
    started++;
    _end = Completer();
    progress.value = (
      speech: Duration.zero,
      left: const Duration(seconds: 35),
      packets: 0,
      full: false,
    );
    return null;
  }

  void say(VoiceProgress p) => progress.value = p;

  /// The worker fails at the next Stop.
  var fails = false;

  @override
  Future<void> stop() async {
    if (!_end!.isCompleted) {
      fails
          ? _end!.completeError(StateError('worker gone'))
          : _end!.complete(note);
    }
    progress.value = null;
  }

  @override
  Future<void> cancel() async {
    cancelled = true;
    if (_end case final end? when !end.isCompleted) end.complete(const []);
  }
}

/// [seconds] of made-up codes, uncoded: 53 frames (4.2 s) to a packet.
List<Uint8List> _note(double seconds) => voiceBodies(
  [
    for (var i = 0; i < (seconds * 12.5).round(); i++)
      [i * 37 % 2048, i % 2048],
  ],
  codebooks: 2,
  tableId: voiceUncoded,
);

void main() {
  late Directory tmp;
  late VoiceMesh mesh;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tmp = Directory.systemTemp.createTempSync('voicecard');
    mesh = VoiceMesh(ChatRadio(), notes: VoiceStore(folder: () async => tmp));
  });

  tearDown(() {
    VoiceMesh.sending.value = {};
    VoiceMesh.receiving.value = const [];
    tmp.deleteSync(recursive: true);
  });

  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider.value(value: mesh),
        ChangeNotifierProvider(create: (_) => AppSettingsService()),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    ),
  );

  /// The card reads its note from the disk, on real time.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('a note on a desktop: its length, and to play it on a phone', (
    tester,
  ) async {
    final bodies = _note(12);
    await tester.runAsync(() => mesh.notes.save('in', bodies));
    await show(
      tester,
      const VoiceMessageCard(messageId: 'in', senderName: 'Ada'),
    );
    await settle(tester);
    expect(find.text('Voice note'), findsOneWidget);
    expect(find.text('0:12'), findsOneWidget);
    expect(find.text('Play it on your phone'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsNothing);
  });

  testWidgets('one that did not all arrive says how many packets came', (
    tester,
  ) async {
    final bodies = _note(16);
    await tester.runAsync(
      () => mesh.notes.save('in', [bodies[0], null, bodies[2], bodies[3]]),
    );
    await show(
      tester,
      const VoiceMessageCard(messageId: 'in', senderName: 'Ada'),
    );
    await settle(tester);
    expect(find.textContaining('3 of 4 packets'), findsOneWidget);
  });

  testWidgets('a note from a newer MeshTrax says so', (tester) async {
    final body = Uint8List.fromList(_note(4).first)..[0] = VoiceMeta(9, 2).byte;
    await tester.runAsync(() => mesh.notes.save('in', [body]));
    await show(
      tester,
      const VoiceMessageCard(messageId: 'in', senderName: 'Ada'),
    );
    await settle(tester);
    expect(find.text('This voice note needs a newer MeshTrax'), findsOneWidget);
  });

  testWidgets('mine going out says where its packets are, the last the '
      'repair', (tester) async {
    await tester.runAsync(() => mesh.notes.save('out', _note(8)));
    VoiceMesh.sending.value = {'out': const DtpSendState(2, 3)};
    await show(
      tester,
      const VoiceMessageCard(messageId: 'out', senderName: 'Me'),
    );
    await settle(tester);
    expect(find.text('Packet 2 of 3'), findsOneWidget);
    VoiceMesh.sending.value = {'out': const DtpSendState(3, 3)};
    await tester.pumpAndSettle();
    expect(find.text('Packet 3 of 3 (repair)'), findsOneWidget);
  });

  testWidgets('a card the chat hands to another row shows that row\'s note', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await mesh.notes.save('first', _note(12));
      await mesh.notes.save('second', _note(4));
    });
    await show(
      tester,
      const VoiceMessageCard(messageId: 'first', senderName: 'Me'),
    );
    await settle(tester);
    expect(find.text('0:12'), findsOneWidget);
    await show(
      tester,
      const VoiceMessageCard(messageId: 'second', senderName: 'Me'),
    );
    await settle(tester);
    expect(find.text('0:04'), findsOneWidget);
    expect(find.text('0:12'), findsNothing);
  });

  testWidgets('a note coming in has a strip, and Ask once packets are lost', (
    tester,
  ) async {
    VoiceMesh.receiving.value = [
      (
        key: const DtpKey(
          kind: 6,
          senderPrefix: 0x1234,
          id: 7,
          channelIndex: 2,
        ),
        senderName: 'Ada',
        received: 2,
        total: 5,
        lost: 1,
        canAsk: false,
        askableAt: null,
        asking: false,
        othersAsked: false,
        asked: 0,
        incompleteSince: null,
      ),
    ];
    await show(tester, const VoiceReceivingStrip(channelIndex: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('Voice note from Ada: 2 of 5'), findsOneWidget);
    expect(find.textContaining('1 lost'), findsOneWidget);
    await show(tester, const VoiceReceivingStrip(channelIndex: 3));
    await tester.pumpAndSettle();
    expect(find.textContaining('Voice note from'), findsNothing);
  });

  testWidgets('recording: what is kept and left, Stop, then Send closes with '
      'the note', (tester) async {
    final note = _note(12);
    final recorder = _Recorder(note);
    List<Uint8List>? sent;
    await show(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            sent = await showModalBottomSheet<List<Uint8List>>(
              context: context,
              builder: (_) => VoiceRecordSheet(
                channel: chatChannel,
                dir: '/none',
                maxPackets: 5,
                waits: true,
                openChannel: true,
                recorder: recorder,
              ),
            );
          },
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(recorder.started, 1);
    expect(find.textContaining('Recording', findRichText: true), findsWidgets);
    recorder.say((
      speech: const Duration(seconds: 5),
      left: const Duration(seconds: 30),
      packets: 1,
      full: false,
    ));
    await tester.pumpAndSettle();
    expect(find.text('0:05 · about 0:30 left'), findsOneWidget);
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.text('0:12 in 3 packets + repair'), findsOneWidget);
    expect(
      find.text('Low quality, so it fits'),
      findsOneWidget,
      reason: 'High asked for, and the note came at 2 codebooks',
    );
    expect(
      find.text(
        'Then photos, TREX and voice notes through repeaters wait 20 min',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('is open'), findsOneWidget);
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(sent, note);
    expect(recorder.cancelled, isTrue, reason: 'closing ends it');
  });

  testWidgets('a note at the quality asked for says nothing of it', (
    tester,
  ) async {
    VoiceSettings.instance.codebooks = 2;
    final recorder = _Recorder(_note(8));
    await show(
      tester,
      VoiceRecordSheet(
        channel: chatChannel,
        dir: '/none',
        maxPackets: 5,
        recorder: recorder,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.text('0:08 in 2 packets + repair'), findsOneWidget);
    expect(find.textContaining('so it fits'), findsNothing);
  });

  testWidgets('no speech: says so, and offers to record again', (tester) async {
    final recorder = _Recorder(const []);
    await show(
      tester,
      VoiceRecordSheet(
        channel: chatChannel,
        dir: '/none',
        maxPackets: 5,
        recorder: recorder,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('EXPERIMENTAL'), findsOneWidget, reason: 'it is new');
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.text('No speech was heard'), findsOneWidget);
    await tester.tap(find.text('Record again'));
    await tester.pumpAndSettle();
    expect(recorder.started, 2);
  });

  testWidgets('a recording that fails says it stopped, not that it heard '
      'nothing', (tester) async {
    final recorder = _Recorder(_note(8))..fails = true;
    await show(
      tester,
      VoiceRecordSheet(
        channel: chatChannel,
        dir: '/none',
        maxPackets: 5,
        recorder: recorder,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.text('The recording stopped'), findsOneWidget);
    expect(find.text('No speech was heard'), findsNothing);
  });

  testWidgets('settings: on shows the noise filter and the sound quality', (
    tester,
  ) async {
    final settings = VoiceSettings.instance;
    expect(settings.enabled, isFalse);
    expect(settings.noiseFilter, isTrue);
    expect(settings.codebooks, 4, reason: 'High by default');
    await show(
      tester,
      const SingleChildScrollView(child: VoiceSettingsSection()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Noise filter'), findsNothing);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(settings.enabled, isTrue);
    expect(find.text('Noise filter'), findsOneWidget);
    expect(
      find.text(
        'About 3.1 s of speech in each packet\n'
        'A longer note drops lower to fit',
      ),
      findsOneWidget,
    );
    expect(find.text('Medium'), findsOneWidget);
    await tester.tap(find.text('Low'));
    await tester.pumpAndSettle();
    expect(settings.codebooks, 2);
    expect(
      find.text('About 7.4 s of speech in each packet'),
      findsOneWidget,
      reason: 'Low has nothing lower',
    );
    settings.enabled = false;
    settings.codebooks = 4;
  });
}
