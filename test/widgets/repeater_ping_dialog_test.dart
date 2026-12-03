import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/repeater_ping_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Owner, 2026-11-29: "I think the Ping is different. Let's not bring it to
// the new trace route." A ping answers in a small dialog over the list.
class _Radio extends MeshCoreConnector {
  final frames = StreamController<Uint8List>.broadcast(sync: true);
  final sent = <Uint8List>[];

  @override
  Stream<Uint8List> get receivedFrames => frames.stream;

  @override
  int get pathHashByteWidth => 2;

  @override
  int? get currentSf => 7;

  @override
  set pendingTraceTag(int? tag) {} // the real one starts a timer

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    sent.add(data);
  }

  void took(int send) => frames.add(Uint8List.fromList([
        respCodeSent,
        0,
        ...sent[send].sublist(1, 5),
        ...(ByteData(4)..setUint32(0, 3000, Endian.little))
            .buffer
            .asUint8List(),
      ]));

  void answer(int send, List<int> quarterDb) {
    final path = sent[send].sublist(10);
    frames.add(Uint8List.fromList([
      pushCodeTraceData,
      0,
      path.length,
      1,
      ...sent[send].sublist(1, 5),
      0, 0, 0, 0,
      ...path,
      ...quarterDb,
    ]));
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  final hill = Contact(
    publicKey: Uint8List.fromList([0xA2, 0x77, ...List.filled(30, 0x11)]),
    name: 'Hill Repeater',
    type: advTypeRepeater,
    pathLength: -1,
    path: Uint8List(0),
    pathHashSize: 2,
    lastSeen: DateTime(2026, 11, 29),
  );

  Future<_Radio> pump(WidgetTester tester) async {
    final radio = _Radio();
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: RepeaterPingDialog(connector: radio, repeater: hill),
      ),
    ));
    return radio;
  }

  testWidgets('a ping goes straight to the repeater, and both levels show', (
    tester,
  ) async {
    final radio = await pump(tester);
    expect(radio.sent.single[0], cmdSendTracePath);
    expect(radio.sent.single.sublist(10), [0xA2, 0x77]);
    expect(find.text('Pinging…'), findsOneWidget);
    expect(find.text('Hill Repeater'), findsOneWidget);
    expect(find.text('A277'), findsOneWidget);
    expect(find.text('Ping again'), findsNothing);

    radio.took(0);
    radio.answer(0, [24, -12]); // it heard me at +6 dB, I heard it at -3
    await tester.pump();
    expect(find.textContaining('Reached'), findsOneWidget);
    expect(find.text('+6 dB'), findsOneWidget);
    expect(find.text('−3 dB'), findsOneWidget);

    await tester.tap(find.text('Ping again'));
    await tester.pump();
    expect(radio.sent, hasLength(2));
    expect(find.text('Pinging…'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no answer: tried three times, then it says so', (tester) async {
    final radio = await pump(tester);
    // Each try waits 5.3 s: the radio's 3 s wait leaves no room for a
    // stall on the way (TimeoutHelper.traceTryMs).
    for (var i = 0; i < 3; i++) {
      radio.took(i);
      await tester.pump(const Duration(milliseconds: 5200));
      expect(radio.sent, hasLength(i + 1));
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(radio.sent, hasLength(3));
    expect(find.text('No answer · 3 tries'), findsOneWidget);
    expect(find.text('Ping again'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
