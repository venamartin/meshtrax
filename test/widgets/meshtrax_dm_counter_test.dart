import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/helpers/meshtrax_dm.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/widgets/byte_count_input.dart';
import 'package:meshtrax/widgets/meshtrax_dm_counter.dart';
import 'package:meshtrax/widgets/meshtrax_pill.dart';

// Owner, 2026-11-27: in the DM composer, "show where I stand while typing,
// and which way the message will go": bytes left of the packed text, live,
// against 126, with a MeshTrax mark while it fits.
void main() {
  const room = 126;
  late TextEditingController box;

  Future<void> pump(WidgetTester tester) async {
    box = TextEditingController();
    addTearDown(box.dispose);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ByteCountedTextField(
          maxBytes: 150,
          controller: box,
          counterBuilder: (context, text, counter) =>
              MeshTraxDmCounter(text: text, room: room, standard: counter),
        ),
      ),
    ));
  }

  int packed(String text) => MeshTraxDmText.pack(text).bytes.length;

  testWidgets('bytes left of the packed text, with the MeshTrax mark',
      (tester) async {
    await pump(tester);
    expect(find.byType(MeshTraxPill), findsNothing, reason: 'nothing typed');

    const text = 'Are you on the way home? The weather is turning.';
    box.text = text;
    await tester.pump();
    expect(find.byType(MeshTraxPill), findsOneWidget);
    expect(find.text('${room - packed(text)} left'), findsOneWidget);
    expect(room - packed(text), greaterThan(room - utf8.encode(text).length),
        reason: 'packed bytes, not characters or plain bytes');
  });

  testWidgets('text Smaz cannot shrink counts as its UTF-8 bytes',
      (tester) async {
    await pump(tester);
    box.text = 'Здравей';
    await tester.pump();
    expect(find.text('${room - 14} left'), findsOneWidget);
  });

  testWidgets('it follows every change, down and up', (tester) async {
    await pump(tester);
    final seen = <int>[];
    for (final text in ['th', 'the', 'the w', 'the', 'the weather']) {
      box.text = text;
      await tester.pump();
      seen.add(room - packed(text));
      expect(find.text('${seen.last} left'), findsOneWidget);
    }
    expect(seen[3], seen[1], reason: 'deleting gives the bytes back');
  });

  testWidgets('past the line: a standard message, with that way\'s counter',
      (tester) async {
    await pump(tester);
    // Nothing Smaz can shrink.
    final fits = List.generate(room, (i) => 'Q7#Z'[i % 4]).join();
    box.text = fits;
    await tester.pump();
    expect(find.text('0 left'), findsOneWidget);
    expect(find.byType(MeshTraxPill), findsOneWidget);

    box.text = '${fits}Q';
    await tester.pump();
    expect(find.byType(MeshTraxPill), findsNothing);
    expect(find.text('Too long for MeshTrax: goes as a standard message'),
        findsOneWidget);
    expect(find.text('${room + 1} / 150'), findsOneWidget);
  });

  // Owner, 2026-11-28: "they stay there until the user presses a button
  // (we need a small one when typing a message)".
  testWidgets('the mark is the button: tapped, standard messages; tapped '
      'again, MeshTrax', (tester) async {
    var standard = false;
    box = TextEditingController(text: 'On my way');
    addTearDown(box.dispose);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => ByteCountedTextField(
            maxBytes: 150,
            controller: box,
            counterBuilder: (context, text, counter) => MeshTraxDmCounter(
              text: text,
              room: room,
              standard: counter,
              standardByUser: standard,
              onToggle: () => setState(() => standard = !standard),
            ),
          ),
        ),
      ),
    ));
    expect(find.text('MeshTrax'), findsOneWidget);
    expect(find.text('${room - packed('On my way')} left'), findsOneWidget);

    await tester.tap(find.byType(MeshTraxPill));
    await tester.pump();
    expect(standard, isTrue);
    expect(find.text('Standard'), findsOneWidget);
    expect(find.text('MeshTrax'), findsNothing);
    expect(find.text('9 / 150'), findsOneWidget,
        reason: 'the counter a standard message has');

    await tester.tap(find.byType(MeshTraxPill));
    await tester.pump();
    expect(standard, isFalse);
    expect(find.text('MeshTrax'), findsOneWidget);
  });

  // Field, 2026-11-28: "The last message said 39 left but would not let
  // me type anymore." The box stopped at the standard limit on typed bytes
  // while the packed text still had room.
  testWidgets('what may be typed is what fits packed, not the typed bytes',
      (tester) async {
    box = TextEditingController();
    addTearDown(box.dispose);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ByteCountedTextField(
          maxBytes: 40,
          controller: box,
          fits: (text) => packed(text) <= room,
          counterBuilder: (context, text, counter) =>
              MeshTraxDmCounter(text: text, room: room, standard: counter),
        ),
      ),
    ));
    // English packs well: far past 40 typed bytes and still room.
    const long = 'This is a long message that I am typing to see if the '
        'compressor is working correctly. It sure seems to be keeping up.';
    await tester.enterText(find.byType(TextField), long);
    await tester.pump();
    expect(box.text, long);
    expect(utf8.encode(long).length, greaterThan(40));
    expect(find.text('${room - packed(long)} left'), findsOneWidget);

    // Nothing Smaz can shrink, longer than the room: not taken.
    final tooLong = long + List.generate(120, (i) => 'Q7#Z'[i % 4]).join();
    await tester.enterText(find.byType(TextField), tooLong);
    await tester.pump();
    expect(box.text, long, reason: 'the text stays as it was');
    // Shortening is always taken.
    await tester.enterText(find.byType(TextField), 'short');
    expect(box.text, 'short');
  });

  testWidgets('without the builder the field is as it was', (tester) async {
    final plain = TextEditingController(text: 'hello');
    addTearDown(plain.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ByteCountedTextField(maxBytes: 150, controller: plain),
      ),
    ));
    expect(find.text('5 / 150'), findsOneWidget);
  });

  testWidgets('the mark under a sent message names the way it went',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Column(children: [
          SentWayMark(meshTrax: true),
          SentWayMark(meshTrax: false),
        ]),
      ),
    ));
    expect(find.text('MeshTrax'), findsOneWidget);
    expect(find.text('Standard message'), findsOneWidget);
  });
}
