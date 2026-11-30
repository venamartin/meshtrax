import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/services/path_trace_run.dart';
import 'package:meshtrax/services/path_trace_session.dart';
import 'package:meshtrax/widgets/path_trace_sheet.dart';
import 'package:meshtrax/widgets/path_trace_timeline.dart';

// Owner, 2026-11-29: the result shows in the same sheet, on the same map;
// "make the results look more modern. The db levels and such"; "the pills
// should be the same width"; "We do need to include the two byte prefix";
// up to three tries, and a late answer shown whenever it comes.
void main() {
  // Out by Beef Ridge to Hill Repeater, back by Pine Top.
  final way = PathTraceWay(
    Uint8List.fromList([0xBE, 0xEF, 0xA2, 0x77, 0x10, 0x00]),
    2,
    outHops: 2,
  );
  String? nameOf(String code, int width) => switch (code) {
        'BEEF' => 'Beef Ridge',
        'A277' => 'Hill Repeater',
        _ => null, // 1000 is known by its code alone
      };

  late StreamController<Uint8List> frames;
  late List<Uint8List> sent;
  late PathTraceRun run;
  var now = DateTime(2026, 11, 29);
  var again = 0, change = 0;

  int tagOf(int send) =>
      ByteData.sublistView(sent[send]).getUint32(1, Endian.little);

  void took(int send) => frames.add(Uint8List.fromList([
        respCodeSent,
        0,
        ...(ByteData(8)
              ..setUint32(0, tagOf(send), Endian.little)
              ..setUint32(4, 5000, Endian.little))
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

  Future<void> pump(WidgetTester tester, {List<PathTraceWay>? ways}) async {
    frames = StreamController<Uint8List>.broadcast(sync: true);
    sent = [];
    now = DateTime(2026, 11, 29);
    again = change = 0;
    run = PathTraceRun(
      frames: frames.stream,
      send: sent.add,
      ways: ways ?? [way, way, way],
      random: Random(3),
      clock: () => now,
    );
    addTearDown(run.dispose);
    final session = PathTraceSession(radioWidth: 2, graphOf: () => null);
    addTearDown(session.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 1200);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: PathTraceSheet(
          session: session,
          side: true,
          run: run,
          spreadingFactor: 7,
          onClose: () {},
          onTrace: () {},
          nodes: () => const [],
          onTraceAgain: () => again++,
          onChangeWay: () => change++,
          nameOf: nameOf,
        ),
      ),
    ));
  }

  testWidgets('while it is out: the way dimmed, no buttons yet', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Tracing…'), findsWidgets);
    expect(find.text('Try 1 of 3'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Beef Ridge'), findsOneWidget);
    expect(find.text('BEEF'), findsOneWidget,
        reason: 'the two-byte code under the name');
    expect(find.text('1000'), findsOneWidget,
        reason: 'a repeater no contact has, by its code');
    expect(find.text('OUT'), findsOneWidget);
    expect(find.text('BACK'), findsOneWidget);
    expect(find.text('Trace again'), findsNothing);
    expect(find.textContaining('dB'), findsNothing);
  });

  testWidgets('reached: a level on every link, the weakest named', (
    tester,
  ) async {
    await pump(tester);
    took(0);
    now = now.add(const Duration(milliseconds: 2100));
    // +6 dB to Beef Ridge, -3 to Hill Repeater, +1 to 1000, +5 home.
    answer(0, [24, -12, 4, 20]);
    await tester.pump();

    expect(find.text('Reached'), findsOneWidget);
    expect(find.text('2.1 s · first try'), findsOneWidget);
    expect(
      find.text('There and back. The weakest link is Beef Ridge to '
          'Hill Repeater.'),
      findsOneWidget,
    );
    expect(find.text('+6 dB'), findsOneWidget);
    expect(find.text('−3 dB'), findsOneWidget);
    expect(find.text('+1 dB'), findsOneWidget);
    expect(find.text('+5 dB'), findsOneWidget);
    expect(find.text('Strong'), findsNWidgets(2));
    expect(find.text('Fair'), findsOneWidget, reason: '-3 dB at SF 7');
    expect(find.text('Good'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    // The pills are one width, so bars, word and number line up.
    final pills = tester
        .widgetList<Semantics>(find.byWidgetPredicate(
            (w) => w is Semantics && (w.properties.label ?? '').contains('dB')))
        .toList();
    expect(pills, hasLength(4));
    final widths = {
      for (final e in find
          .byWidgetPredicate((w) =>
              w is Semantics && (w.properties.label ?? '').contains('dB'))
          .evaluate())
        e.size!.width,
    };
    expect(widths, hasLength(1));

    await tester.tap(find.text('Trace again'));
    await tester.tap(find.text('Change the way'));
    expect(again, 1);
    expect(change, 1);
  });

  testWidgets('no answer to the first try: trying again, and it says why', (
    tester,
  ) async {
    await pump(tester);
    took(0);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Trying again'), findsOneWidget);
    expect(find.text('Try 2 of 3'), findsOneWidget);
    expect(find.textContaining('one busy moment loses it'), findsOneWidget);
    expect(sent, hasLength(2));
  });

  testWidgets('no answer after every try, then one that comes late', (
    tester,
  ) async {
    await pump(tester, ways: [way]);
    took(0);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('No answer'), findsOneWidget);
    expect(find.text('1 try'), findsOneWidget);
    expect(find.text('The trace did not come back.'), findsOneWidget);
    expect(find.text('Trace again'), findsOneWidget);

    now = now.add(const Duration(seconds: 20));
    answer(0, [8, 8, 8, 8]);
    await tester.pump();
    expect(find.text('Reached'), findsOneWidget);
    expect(find.text('20.0 s · first try'), findsOneWidget);
    expect(find.textContaining('after the tries were given up'),
        findsOneWidget);
  });

  testWidgets('not sent: it says why, and offers the way again', (
    tester,
  ) async {
    final wide = PathTraceWay(Uint8List.fromList([1, 2, 3]), 3);
    await pump(tester, ways: [wide]);
    await tester.pump();
    expect(find.text('Not sent'), findsOneWidget);
    expect(find.textContaining('3-byte codes'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Change the way'), findsOneWidget);
  });

  test('a level is graded as the rest of the app grades it', () {
    expect(pathTraceLevelTier(6, 7), 0);
    expect(pathTraceLevelTier(0, 7), 1);
    expect(pathTraceLevelTier(-3, 7), 2);
    expect(pathTraceLevelTier(-5, 7), 3);
    expect(pathTraceLevelTier(-9, 7), 4);
    expect(pathTraceLevelTier(-2.25, 7), 1,
        reason: 'graded as shown: it reads -2 dB');
    expect(pathTraceLevelTier(-9, 12), 1, reason: 'SF 12 hears far lower');
    expect(pathTraceDb(-2.4), '−2 dB');
    expect(pathTraceDb(0.2), '0 dB');
  });
}
