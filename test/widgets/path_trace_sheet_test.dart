import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/path_trace_session.dart';
import 'package:meshtrax/widgets/path_trace_sheet.dart';
import 'package:path_graph/path_graph.dart';

// Owner, 2026-11-29: the path trace tool on the map was a card of six
// buttons with no words on them. It is a sheet as line of sight has: what
// to do next in a sentence, the way in names, one Trace button.
Contact _repeater(int a, int b, String name) => Contact(
      publicKey: Uint8List.fromList([a, b, ...List.filled(30, 0x11)]),
      name: name,
      type: advTypeRepeater,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 2,
      lastSeen: DateTime(2026, 11, 29),
    );

void main() {
  final hill = _repeater(0xA2, 0x77, 'Hill Repeater');
  final beef = _repeater(0xBE, 0xEF, 'Beef Ridge');
  final lost = _repeater(0xC0, 0xDE, 'Far Away');

  late PathGraph graph;
  late PathTraceSession session;
  var traced = 0, typed = 0, closed = 0;

  Future<void> pump(WidgetTester tester, {bool pathfinder = true}) async {
    await tester.runAsync(() async {
      graph = PathGraph(NativeDatabase.memory(),
          config: const PathGraphConfig(newCodeConfirmMinutes: 0));
      await graph.init();
      graph.setRadioIdentity('ab' * 32, 2);
      graph.reportSendResult(Uint8List.fromList([0xA2, 0x77]), true);
    });
    addTearDown(() => tester.runAsync(graph.dispose));
    session = PathTraceSession(
      radioWidth: 2,
      graphOf: () => pathfinder ? graph : null,
    );
    traced = typed = closed = 0;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: PathTraceSheet(
          session: session,
          side: true,
          onClose: () => closed++,
          onTrace: () => traced++,
          onTypePath: () => typed++,
          nameOf: (code, width) => code == 'A277' ? 'Hill Repeater' : null,
        ),
      ),
    ));
  }

  testWidgets('it opens saying what to do, with a way to type a path',
      (tester) async {
    await pump(tester);
    expect(find.text('Path Trace'), findsOneWidget);
    expect(find.text('Tap the repeater you want to reach.'), findsOneWidget);
    expect(find.text('Trace'), findsNothing);
    await tester.tap(find.text('Type a path'));
    expect(typed, 1);
    await tester.tap(find.byTooltip('Close'));
    expect(closed, 1);
  });

  testWidgets("one tap: Pathfinder's way in names, and Trace", (tester) async {
    await pump(tester);
    session.tap(hill);
    await tester.pump();
    expect(find.text('Pathfinder picked the way. Tap Trace to test it.'),
        findsOneWidget);
    expect(find.text('To'), findsOneWidget);
    expect(find.text('Hill Repeater A277', findRichText: true), findsOneWidget);
    expect(find.text('You › Hill Repeater A277', findRichText: true), findsOneWidget);
    expect(find.textContaining('no way back is known yet'), findsOneWidget,
        reason: 'the way back is the way out reversed, and it says so');
    await tester.tap(find.text('Trace'));
    expect(traced, 1);
  });

  testWidgets('choosing the way myself: each repeater a row with its own '
      'remove', (tester) async {
    await pump(tester);
    session.tap(hill);
    await tester.pump();
    await tester.tap(find.text('Choose the way myself'));
    await tester.pump();
    session.tap(beef);
    await tester.pump();
    expect(find.text('Tap the next repeater, or tap Trace.'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Beef Ridge BEEF', findRichText: true), findsOneWidget);
    expect(find.text('Hill Repeater A277', findRichText: true), findsOneWidget,
        reason: 'each repeater with its two-byte code');
    expect(find.text('Come back the same way'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await tester.tap(find.byTooltip('Remove').first);
    await tester.pump();
    expect(find.text('Hill Repeater A277', findRichText: true), findsNothing);
    expect(session.picked.single.contact, beef);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(session.backSameWay, isFalse);
  });

  testWidgets('a repeater Pathfinder has no way to: it says so, and the taps '
      'are the way', (tester) async {
    await pump(tester);
    session.tap(lost);
    await tester.pump();
    expect(
        find.text('Pathfinder knows no way to Far Away yet. Tap the '
            'repeaters in order.'),
        findsOneWidget);
    expect(find.text('Far Away C0DE', findRichText: true), findsOneWidget);
    await tester.tap(find.text('Let Pathfinder choose'));
    await tester.pump();
    expect(find.text('Pathfinder knows no way to Far Away yet.'),
        findsOneWidget);
    expect(session.ownWay, isTrue);
  });

  testWidgets('without Pathfinder there is no offer to let it choose',
      (tester) async {
    await pump(tester, pathfinder: false);
    session.tap(hill);
    await tester.pump();
    expect(find.text('Let Pathfinder choose'), findsNothing);
    expect(find.text('Tap the next repeater, or tap Trace.'), findsOneWidget);
    expect(find.text('Trace'), findsOneWidget);
  });
}
