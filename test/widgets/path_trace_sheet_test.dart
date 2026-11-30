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
  var traced = 0, closed = 0;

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
    traced = closed = 0;
    final contacts = [hill, beef, lost];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: PathTraceSheet(
            session: session,
            side: true,
            onClose: () => closed++,
            onTrace: () => traced++,
            nodes: () => contacts,
            nameOf: (code, width) => code == 'A277' ? 'Hill Repeater' : null,
          ),
        ),
      ),
    );
  }

  testWidgets('it opens saying what to do, with a way to pick it myself', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Path Trace'), findsOneWidget);
    expect(find.text('Tap the repeater you want to reach.'), findsOneWidget);
    expect(find.text('Trace'), findsNothing);
    expect(find.text('Add by code or name'), findsNothing);
    await tester.tap(find.text('Choose the way myself'));
    await tester.pump();
    expect(find.text('Tap or type the repeaters in order.'), findsOneWidget);
    expect(find.text('Add by code or name'), findsOneWidget);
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
    expect(
      find.text('Tap or type the next repeater, or tap Trace.'),
      findsOneWidget,
    );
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
      find.text(
        'Pathfinder knows no way to Far Away yet. Tap or type '
        'the repeaters in order.',
      ),
      findsOneWidget,
    );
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
    expect(
      find.text('Tap or type the next repeater, or tap Trace.'),
      findsOneWidget,
    );
    expect(find.text('Trace'), findsOneWidget);
  });

  // Owner, 2026-11-30: "think about the user adding and removing repeaters
  // by hand. By clicking on repeaters and also manually entering their
  // prefix. The manual entry should be shown any time the user wants to
  // pick them themselves."
  group('by hand', () {
    Finder field() => find.byType(TextField);

    testWidgets('without Pathfinder the box is there from the start', (
      tester,
    ) async {
      await pump(tester, pathfinder: false);
      expect(find.text('Tap or type the repeaters in order.'), findsOneWidget);
      expect(find.text('Add by code or name'), findsOneWidget);
      expect(find.text('Choose the way myself'), findsNothing);
    });

    testWidgets('a code typed in whole is added, named by the one that has '
        'it, after the ones tapped', (tester) async {
      await pump(tester, pathfinder: false);
      session.tap(hill);
      await tester.pump();
      await tester.enterText(field(), 'beef');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(session.picked.map((p) => p.code), ['A277', 'BEEF']);
      expect(session.picked.last.contact, beef);
      expect(find.text('Beef Ridge BEEF', findRichText: true), findsOneWidget);
      expect(
        tester.widget<TextField>(field()).controller!.text,
        isEmpty,
        reason: 'ready for the next',
      );
      expect(session.ownPath, [0xA2, 0x77, 0xBE, 0xEF]);
    });

    testWidgets('the start of a code offers the nodes it fits, to tap', (
      tester,
    ) async {
      await pump(tester, pathfinder: false);
      await tester.enterText(field(), 'B');
      await tester.pump();
      expect(find.text('Beef Ridge BEEF', findRichText: true), findsOneWidget);
      expect(
        find.textContaining('Hill Repeater', findRichText: true),
        findsNothing,
      );
      await tester.tap(find.text('Beef Ridge BEEF', findRichText: true));
      await tester.pump();
      expect(session.picked.single.contact, beef);
      expect(
        find.byIcon(Icons.add_circle_outline),
        findsNothing,
        reason: 'the box is empty again',
      );
    });

    testWidgets('a code no contact has is added all the same, as its code', (
      tester,
    ) async {
      await pump(tester, pathfinder: false);
      await tester.enterText(field(), '7F2E');
      await tester.pump();
      expect(
        find.text('No contact has 7F2E. + adds it all the same.'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Add'));
      await tester.pump();
      expect(session.picked.single.contact, isNull);
      expect(session.picked.single.code, '7F2E');
      expect(find.text('7F2E', findRichText: true), findsOneWidget);
      expect(session.ready, isTrue);
    });

    testWidgets('a code cut short is added when one node fits it, and '
        'otherwise it says why', (tester) async {
      await pump(tester, pathfinder: false);
      await tester.enterText(field(), 'BEE');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(session.picked.single.contact, beef);

      await tester.enterText(field(), 'A2F');
      await tester.pump();
      expect(
        tester
            .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add))
            .onPressed,
        isNull,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Each code is 4 characters.'), findsOneWidget);
      expect(session.picked, hasLength(1));
    });

    // Owner, 2026-11-30: "Code and name": a repeater with no place on the
    // map can't be tapped, but it can be found by its name.
    testWidgets('a name, or part of one, finds the node', (tester) async {
      await pump(tester, pathfinder: false);
      await tester.enterText(field(), 'ridge');
      await tester.pump();
      expect(find.text('Beef Ridge BEEF', findRichText: true), findsOneWidget);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(session.picked.single.contact, beef);
      expect(session.picked.single.code, 'BEEF');

      await tester.enterText(field(), 'Toro');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('No repeater has that name.'), findsOneWidget);
      expect(session.picked, hasLength(1));
    });

    testWidgets('a code that begins a name too: the code first', (
      tester,
    ) async {
      await pump(tester, pathfinder: false);
      await tester.enterText(field(), 'a');
      await tester.pump();
      final rows = tester
          .widgetList<ListTile>(
            find.ancestor(
              of: find.byIcon(Icons.add_circle_outline),
              matching: find.byType(ListTile),
            ),
          )
          .map((t) => (t.title! as Text).textSpan!.toPlainText().trim())
          .toList();
      expect(rows, [
        'Hill Repeater A277',
        'Far Away C0DE',
      ], reason: 'A277 begins with A; "Far Away" only has an a in it');
    });

    testWidgets('a path pasted in is added hop by hop', (tester) async {
      await pump(tester, pathfinder: false);
      await tester.enterText(field(), 'A277, BEEF C0DE');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(session.picked.map((p) => p.code), ['A277', 'BEEF', 'C0DE']);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets("after Pathfinder's way, choosing my own keeps the box until "
        'Pathfinder is asked again', (tester) async {
      await pump(tester);
      session.tap(hill);
      await tester.pump();
      expect(find.text('Add by code or name'), findsNothing);
      await tester.tap(find.text('Choose the way myself'));
      await tester.pump();
      expect(find.text('Add by code or name'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove'));
      await tester.pump();
      expect(
        find.text('Add by code or name'),
        findsOneWidget,
        reason: 'the way is still mine to pick, with nothing in it yet',
      );
      await tester.tap(find.text('Let Pathfinder choose'));
      await tester.pump();
      expect(find.text('Tap the repeater you want to reach.'), findsOneWidget);
      expect(find.text('Add by code or name'), findsNothing);
    });
  });
}
