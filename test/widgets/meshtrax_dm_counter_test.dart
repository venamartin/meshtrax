import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/helpers/meshtrax_dm.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/widgets/byte_count_input.dart';
import 'package:meshtrax/widgets/meshtrax_dm_counter.dart';
import 'package:meshtrax/widgets/meshtrax_pill.dart';

// Owner, 2026-11-27: in the DM composer, "show where I stand while typing,
// and which way the message will go": about how many more characters fit
// in the 126 packed bytes, live, with a MeshTrax mark while it fits.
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

  /// What the counter shows for [text]: about how many more characters fit.
  int shown(String text) => MeshTraxDmCounter.charactersLeft(text,
      packed: packed(text), bytesLeft: room - packed(text));

  // Owner, 2026-12-01: "Why so few characters in MeshTrax mode? It was a
  // ton more before." The packed bytes left read as characters, and a
  // MeshTrax DM holds about two thirds more characters than that.
  testWidgets('about how many more characters fit, with the MeshTrax mark',
      (tester) async {
    await pump(tester);
    expect(find.byType(MeshTraxPill), findsNothing, reason: 'nothing typed');

    const text = 'Are you on the way home? The weather is turning.';
    box.text = text;
    await tester.pump();
    expect(find.byType(MeshTraxPill), findsOneWidget);
    expect(find.text('${shown(text)} left'), findsOneWidget);
    expect(shown(text), greaterThan(room - packed(text)),
        reason: 'characters, not packed bytes');
  });

  test('the estimate: what ordinary English holds, near the truth', () {
    expect(MeshTraxDmCounter.charactersLeft('', packed: 0, bytesLeft: 114),
        190, reason: 'two repeaters away, nothing typed');
    // Typed out, this text runs out of room at its real length.
    const long = 'Meet at the trailhead at 7:30 tomorrow morning. Bring '
        'water, a jacket and the radio. Weather looks good but it might be '
        'windy up top so dress warm and bring snacks for the kids as well. '
        'We will drive back after lunch and stop at the store on the way.';
    var fits = 0;
    for (var i = 1; i <= long.length; i++) {
      if (packed(long.substring(0, i)) <= room) fits = i;
    }
    expect(fits, lessThan(long.length), reason: 'the text outruns the room');
    final half = long.substring(0, fits ~/ 2);
    final guess = half.length + shown(half);
    expect((guess - fits).abs(), lessThan(fits * 0.15),
        reason: 'half way, near what really fits ($fits)');
    expect(shown(long.substring(0, fits)), lessThan(10),
        reason: 'it runs down as the room does');
    expect(MeshTraxDmCounter.charactersLeft('x', packed: 1, bytesLeft: 0), 0);
  });

  // 1.13.0 review: started from English alone, one Cyrillic letter read as
  // about 173 characters left where some 55 fit, and Chinese worse.
  test('the estimate starts from what the typed characters take', () {
    for (final (letter, name) in [('ж', 'Cyrillic'), ('中', 'Chinese')]) {
      var fits = 0;
      for (var i = 1; i <= 200; i++) {
        if (packed(letter * i) <= room) fits = i;
      }
      final guess = 1 + shown(letter);
      expect((guess - fits).abs(), lessThanOrEqualTo(fits * 0.15 + 2),
          reason: '$name: one typed, near what fits ($fits), not $guess');
    }
  });

  testWidgets('text Smaz cannot shrink: its characters take more room',
      (tester) async {
    await pump(tester);
    box.text = 'Здравей';
    await tester.pump();
    expect(packed('Здравей'), 14);
    expect(find.text('${shown('Здравей')} left'), findsOneWidget);
    expect(shown('Здравей'), lessThan(shown('Hello there')));
  });

  testWidgets('it follows every change, down and up', (tester) async {
    await pump(tester);
    final seen = <int>[];
    for (final text in ['th', 'the', 'the w', 'the', 'the weather']) {
      box.text = text;
      await tester.pump();
      seen.add(shown(text));
      expect(find.text('${seen.last} left'), findsOneWidget);
    }
    expect(seen[3], seen[1], reason: 'deleting gives the room back');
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
    expect(find.text('${shown('On my way')} left'), findsOneWidget);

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
    expect(find.text('${shown(long)} left'), findsOneWidget);

    // Nothing Smaz can shrink, longer than the room: cut to what fits, as
    // the standard box cuts a paste (first audit: it was all or nothing).
    final tooLong = long + List.generate(120, (i) => 'Q7#Z'[i % 4]).join();
    await tester.enterText(find.byType(TextField), tooLong);
    await tester.pump();
    expect(box.text, startsWith(long));
    expect(box.text.length, lessThan(tooLong.length));
    expect(packed(box.text), lessThanOrEqualTo(room));
    expect(packed(tooLong.substring(0, box.text.length + 1)),
        greaterThan(room),
        reason: 'not one letter more would fit');
    // Shortening is always taken.
    await tester.enterText(find.byType(TextField), 'short');
    expect(box.text, 'short');
  });

  // First audit, 2026-11-28: the limiter put the old text back under the
  // word a keyboard was composing, the bug of #115 again.
  testWidgets('the word being composed is left alone, and cut once it ends',
      (tester) async {
    box = TextEditingController();
    addTearDown(box.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ByteCountedTextField(
          maxBytes: 11,
          controller: box,
          fits: (text) => text.length <= 10,
        ),
      ),
    ));
    await tester.enterText(find.byType(TextField), '123456789');
    tester.testTextInput.updateEditingValue(const TextEditingValue(
      text: '123456789abc',
      selection: TextSelection.collapsed(offset: 12),
      composing: TextRange(start: 9, end: 12),
    ));
    await tester.pump();
    expect(box.text, '123456789abc');
    expect(box.value.composing, const TextRange(start: 9, end: 12));
    tester.testTextInput.updateEditingValue(const TextEditingValue(
      text: '123456789abcd',
      selection: TextSelection.collapsed(offset: 13),
    ));
    await tester.pump();
    // Past both limits (10 as MeshTrax, 11 bytes as standard): cut to the
    // longest start either takes.
    expect(box.text, '123456789ab');
  });

  // Third review, 2026-11-29: two cases a composing keyboard (the usual
  // one on Android) reaches and typing by test does not.
  testWidgets('a word composed past the room is cut when composing ends '
      'with nothing more typed', (tester) async {
    box = TextEditingController();
    addTearDown(box.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ByteCountedTextField(
          maxBytes: 11,
          controller: box,
          fits: (text) => text.length <= 10,
        ),
      ),
    ));
    await tester.enterText(find.byType(TextField), '123456789');
    tester.testTextInput.updateEditingValue(const TextEditingValue(
      text: '123456789abc',
      selection: TextSelection.collapsed(offset: 12),
      composing: TextRange(start: 9, end: 12),
    ));
    await tester.pump();
    // The keyboard ends the word (a tap elsewhere): the same text.
    tester.testTextInput.updateEditingValue(const TextEditingValue(
      text: '123456789abc',
      selection: TextSelection.collapsed(offset: 12),
    ));
    await tester.pump();
    expect(box.text, '123456789ab');
  });

  testWidgets('a text already past the room keeps the standard limit when '
      'a word is composed onto it', (tester) async {
    box = TextEditingController(text: '123456789012345');
    addTearDown(box.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ByteCountedTextField(
          maxBytes: 40,
          controller: box,
          fits: (text) => text.length <= 10,
        ),
      ),
    ));
    await tester.showKeyboard(find.byType(TextField));
    tester.testTextInput.updateEditingValue(const TextEditingValue(
      text: '123456789012345abc',
      selection: TextSelection.collapsed(offset: 18),
      composing: TextRange(start: 15, end: 18),
    ));
    await tester.pump();
    tester.testTextInput.updateEditingValue(const TextEditingValue(
      text: '123456789012345abc ',
      selection: TextSelection.collapsed(offset: 19),
    ));
    await tester.pump();
    expect(box.text, '123456789012345abc ',
        reason: 'not cut down to the room: it goes as a standard message');
  });

  // Owner, 2026-11-29: "Either limit, one rule". A text is taken while it
  // fits a MeshTrax DM or a standard one.
  testWidgets('a text that no longer fits a MeshTrax DM is taken up to the '
      'standard limit, and cut there', (tester) async {
    box = TextEditingController();
    addTearDown(box.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ByteCountedTextField(
          maxBytes: 20,
          controller: box,
          fits: (text) => text.length <= 10,
        ),
      ),
    ));
    await tester.enterText(find.byType(TextField), '123456789012345');
    expect(box.text, '123456789012345',
        reason: 'past the MeshTrax limit, within the standard one');
    await tester.enterText(
        find.byType(TextField), '1234567890123456789012345');
    expect(box.text, '12345678901234567890');
    // A text replaced by one no longer but of more bytes is cut too.
    await tester.enterText(find.byType(TextField), 'ЖЖЖЖЖЖЖЖЖЖЖЖ');
    expect(box.text, 'ЖЖЖЖЖЖЖЖЖЖ', reason: '10 letters, 20 bytes');
  });

  // Second audit: a text longer than a MeshTrax DM holds, typed while the
  // contact was on Standard, and the way changed back: every letter was
  // refused, though it goes as a standard message with room left.
  testWidgets('a text already past the room has the standard limit',
      (tester) async {
    box = TextEditingController(text: '123456789012345');
    addTearDown(box.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ByteCountedTextField(
          maxBytes: 20,
          controller: box,
          fits: (text) => text.length <= 10,
        ),
      ),
    ));
    await tester.enterText(find.byType(TextField), '1234567890123456');
    expect(box.text, '1234567890123456', reason: 'still typing');
    await tester.enterText(
        find.byType(TextField), '1234567890123456789012345');
    expect(box.text, '12345678901234567890', reason: 'the standard limit');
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
