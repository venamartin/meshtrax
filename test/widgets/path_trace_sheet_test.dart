import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/path_trace_run.dart';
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

  final goat = _repeater(0x5C, 0xBB, 'Goat');

  late PathGraph graph;
  late PathTraceSession session;
  var traced = 0, closed = 0, again = 0, own = 0;

  /// [to]: tapped before the sheet shows; [answered]: and traced, the
  /// answer shown.
  Future<void> pump(
    WidgetTester tester, {
    bool pathfinder = true,
    bool threeWays = false,
    Contact? to,
    bool answered = false,
    bool out = false,
  }) async {
    await tester.runAsync(() async {
      graph = PathGraph(NativeDatabase.memory(),
          config: const PathGraphConfig(newCodeConfirmMinutes: 0));
      await graph.init();
      graph.setRadioIdentity('ab' * 32, 2);
      graph.reportSendResult(Uint8List.fromList([0xA2, 0x77]), true);
      if (!threeWays) return;
      // A277, BEEF and D00D each hear me and hear Goat, both ways: three
      // ways to Goat and three back.
      for (final door in [
        [0xA2, 0x77],
        [0xBE, 0xEF],
        [0xD0, 0x0D],
      ]) {
        graph.reportSendResult(Uint8List.fromList(door), true);
        for (final heard in [
          [...door, 0x5C, 0xBB],
          [0x5C, 0xBB, ...door],
        ]) {
          graph.observePath(
            Uint8List.fromList(heard),
            2,
            const ObservationOrigin.anonymous(),
            lastHopHeard: false,
          );
        }
        graph.observePath(
          Uint8List.fromList([0x5C, 0xBB, ...door]),
          2,
          const ObservationOrigin.anonymous(),
        );
      }
    });
    addTearDown(() => tester.runAsync(graph.dispose));
    session = PathTraceSession(
      radioWidth: 2,
      graphOf: () => pathfinder ? graph : null,
    );
    traced = closed = again = own = 0;
    if (to != null) session.tap(to);
    PathTraceRun? run;
    if (answered) {
      final way = session.tries.first;
      run = PathTraceRun.answered(
        PathTraceAnswer(
          way: way,
          hops: way.hops,
          width: 2,
          levels: List.filled(way.hops.length + 1, 6.0),
          tryNumber: 1,
          took: const Duration(seconds: 2),
          late: false,
        ),
      );
      addTearDown(run.dispose);
    }
    if (out) {
      run = PathTraceRun(
        frames: const Stream.empty(),
        send: (_) {},
        ways: session.tries,
      );
      addTearDown(run.dispose);
    }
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
            run: run,
            onTraceAgain: () => again++,
            onChangeWay: () {},
            onChooseOwnWay: () => own++,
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

  // Owner, 2026-12-16: "Pathfinder has three choices on how to get to a
  // repeater, let people choose them in the there and back." And
  // 2026-12-18: with only 1 2 3 it was "hard to tell what is changing", so
  // each way is a row that names it.
  group("Pathfinder's ways", () {
    Finder row(String leg, int n) => find.byKey(Key('pathTrace.$leg.$n'));
    String named(String code) => code == 'A277' ? 'Hill Repeater A277' : code;

    testWidgets('each way a row naming its repeaters, with how likely; the '
        'one tapped is the way', (tester) async {
      await pump(tester, threeWays: true);
      session.tap(goat);
      await tester.pump();
      for (final leg in ['out', 'back']) {
        for (var n = 1; n <= 3; n++) {
          expect(row(leg, n), findsOneWidget, reason: '$leg $n');
        }
      }
      expect(find.textContaining('% likely'), findsNWidgets(6));
      // Each row names the repeater between, and they differ.
      final between = [
        for (final w in session.outWayList) w.between.map(named).join(' › '),
      ];
      expect(between.toSet(), hasLength(3));
      for (var n = 1; n <= 3; n++) {
        expect(
          find.descendant(
            of: row('out', n),
            matching: find.text(between[n - 1], findRichText: true),
          ),
          findsOneWidget,
        );
      }

      await tester.tap(row('out', 2));
      await tester.pump();
      expect(session.outPick, 1);
      expect(session.plan!.outHops.first, session.outWayList[1].between.first);

      await tester.tap(row('back', 3));
      await tester.pump();
      expect(session.backPick, 2);
      expect(session.outPick, 1, reason: 'the way out stays');
      await tester.tap(find.text('Trace'));
      expect(traced, 1);
    });

    testWidgets('one way each: no rows to pick', (tester) async {
      await pump(tester);
      session.tap(hill);
      await tester.pump();
      expect(row('out', 1), findsNothing);
      expect(find.textContaining('% likely'), findsNothing);
    });

    testWidgets('on the answer: which ways it went by, and Other ways', (
      tester,
    ) async {
      await pump(tester, threeWays: true, to: goat, answered: true);
      expect(find.text('Reached'), findsOneWidget);
      expect(row('out', 1), findsNothing, reason: 'picked before a trace');
      expect(
        find.text('Out by way 1 of 3 · Back by way 1 of 3'),
        findsOneWidget,
      );
      expect(find.widgetWithText(OutlinedButton, 'Other ways'), findsOneWidget);
      await tester.tap(find.text('Trace again'));
      expect(again, 1);
    });

    testWidgets('one way each: the answer says nothing of ways', (
      tester,
    ) async {
      await pump(tester, to: hill, answered: true);
      expect(find.textContaining('by way'), findsNothing);
      expect(find.text('Other ways'), findsNothing);
      expect(find.text('Change the way'), findsOneWidget);
    });

    // Owner, 2027-01-02: "Have a button in there that allows me to cancel
    // and set my own path."
    testWidgets("Pathfinder's trace still out: Choose the way myself", (
      tester,
    ) async {
      await pump(tester, to: hill, out: true);
      expect(find.text('Tracing…'), findsOneWidget);
      expect(find.text('Trace again'), findsNothing);
      await tester.tap(
        find.widgetWithText(OutlinedButton, 'Choose the way myself'),
      );
      expect(own, 1);
    });

    testWidgets("Pathfinder's trace answered: Choose the way myself too", (
      tester,
    ) async {
      await pump(tester, to: hill, answered: true);
      expect(
        find.widgetWithText(OutlinedButton, 'Choose the way myself'),
        findsOneWidget,
      );
    });

    testWidgets('my own way traced: no such button', (tester) async {
      await pump(tester, to: hill);
      session.chooseOwnWay();
      final way = session.tries.first;
      final run = PathTraceRun(
        frames: const Stream.empty(),
        send: (_) {},
        ways: [way],
      );
      addTearDown(run.dispose);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: PathTraceSheet(
              session: session,
              side: true,
              onClose: () {},
              onTrace: () {},
              run: run,
              onChooseOwnWay: () {},
              nodes: () => const [],
              nameOf: (code, width) => null,
            ),
          ),
        ),
      );
      expect(find.text('Tracing…'), findsOneWidget);
      expect(find.text('Choose the way myself'), findsNothing);
    });
  });
}
