import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/screens/repeater_settings_screen.dart';
import 'package:meshtrax/services/app_debug_log_service.dart';
import 'package:meshtrax/services/storage_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/cli_node_fakes.dart';

// Owner, 2026-12-13: "We need to remove it for rooms with firmware that
// doesn't allow it. Also, check that the guest access is working. It shows
// on default and then I refresh and it is off."

Contact _contact(String name, int type, int seed) => Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => seed + i)),
  name: name,
  type: type,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 12, 13),
);

final _room = _contact('Hilltop Room', advTypeRoom, 0x30);
final _repeater = _contact('Hilltop Repeater', advTypeRepeater, 0x90);

const _v119 = 'v1.19.0 (Build: 07-Dec-2026)';
const _v118 = 'v1.18.0 (Build: 14-Oct-2026)';
const _v117 = 'v1.17.1 (Build: 20-Sep-2026)';

const _adverts = {
  'get advert.interval': '> 120',
  'get flood.advert.interval': '> 12',
};

/// Long enough for every read on open that gets an answer.
const _read = Duration(seconds: 4);

Future<FakeCliNode> _open(
  WidgetTester tester,
  Contact node,
  Map<String, String> answers, {
  AppDebugLogService? log,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Read on open, last; an answer of its own replaces the empty one.
  final radio = FakeCliNode(node.publicKey, {
    'get owner.info': '> ',
    ...answers,
  });
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
        ChangeNotifierProvider.value(value: log ?? AppDebugLogService()),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: RepeaterSettingsScreen(repeater: node, password: 'admin'),
      ),
    ),
  );
  return radio;
}

Finder _row(String title) => find.widgetWithText(SwitchListTile, title);

SwitchListTile _switch(WidgetTester tester, String title) =>
    tester.widget<SwitchListTile>(_row(title));

Switch _advertSwitch(WidgetTester tester, String title) =>
    tester.widget<Switch>(
      find.descendant(
        of: find.widgetWithText(ListTile, title),
        matching: find.byType(Switch),
      ),
    );

List<Slider> _sliders(WidgetTester tester) =>
    tester.widgetList<Slider>(find.byType(Slider)).toList();

bool _spinning(String tooltip) => find
    .descendant(
      of: find.byWidgetPredicate(
        (w) => w is IconButton && w.tooltip == tooltip,
      ),
      matching: find.byType(CircularProgressIndicator),
    )
    .evaluate()
    .isNotEmpty;

Color? _snackBarColor(WidgetTester tester) =>
    tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor;

String _snackBarText(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(of: find.byType(SnackBar), matching: find.byType(Text)),
    )
    .data!;

/// Waits out the snackbars showing and queued.
Future<void> _letSnackBarsGo(WidgetTester tester) async {
  for (var i = 0; i < 30 && find.byType(SnackBar).evaluate().isNotEmpty; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text('Save'));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  testWidgets('a room\'s switches are disabled until read, then show what '
      'it said', (tester) async {
    final radio = await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> on',
      'get allow.read.only': '> off',
      ..._adverts,
    });
    await tester.pump();
    expect(radio.sent, ['ver']);
    expect(_switch(tester, 'Guest Access').onChanged, isNull);
    expect(_spinning('Refresh Guest Access'), isTrue);
    // A room's forwarding row waits for what the room says.
    expect(_row('Packet Forwarding'), findsNothing);

    await tester.pump(_read);
    expect(radio.sent, [
      'ver',
      'get repeat',
      'get allow.read.only',
      'get advert.interval',
      'get flood.advert.interval',
      'get owner.info',
    ]);
    final guest = _switch(tester, 'Guest Access');
    expect(guest.value, isFalse);
    expect(guest.onChanged, isNotNull);
    expect(_spinning('Refresh Guest Access'), isFalse);
    final forwarding = _switch(tester, 'Packet Forwarding');
    expect(forwarding.value, isTrue);
    expect(forwarding.onChanged, isNotNull);
    // Read quietly: only a failure says anything.
    expect(find.byType(SnackBar), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a repeater reads only forwarding, and has no Guest Access row', (
    tester,
  ) async {
    final radio = await _open(tester, _repeater, {
      'get repeat': '> off',
      ..._adverts,
    });
    await tester.pump();
    expect(_switch(tester, 'Packet Forwarding').onChanged, isNull);
    expect(_spinning('Refresh Packet Forwarding'), isTrue);

    await tester.pump(_read);
    expect(radio.sent, [
      'get repeat',
      'get advert.interval',
      'get flood.advert.interval',
      'get owner.info',
    ]);
    final forwarding = _switch(tester, 'Packet Forwarding');
    expect(forwarding.value, isFalse);
    expect(forwarding.onChanged, isNotNull);
    expect(_row('Guest Access'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final version in [_v118, _v119]) {
    testWidgets('a room on ${version.split(' ').first} with forwarding off '
        'has no Packet Forwarding row', (tester) async {
      await _open(tester, _room, {
        'ver': version,
        'get repeat': '> off',
        'get allow.read.only': '> on',
        ..._adverts,
      });
      await tester.pump(_read);
      expect(_row('Packet Forwarding'), findsNothing);
      expect(_switch(tester, 'Guest Access').value, isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a room on 1.17 with forwarding off shows the row, and it can '
      'be turned on', (tester) async {
    final radio = await _open(tester, _room, {
      'ver': _v117,
      'get repeat': '> off',
      'get allow.read.only': '> off',
      ..._adverts,
      'set repeat on': 'OK - repeat is now ON',
    });
    await tester.pump(_read);
    expect(_switch(tester, 'Packet Forwarding').value, isFalse);

    await tester.tap(_row('Packet Forwarding'));
    await tester.pump();
    await _save(tester);
    expect(radio.sent.last, 'set repeat on');
    expect(_snackBarColor(tester), Colors.green);
    expect(find.text('Save'), findsNothing);
    expect(_switch(tester, 'Packet Forwarding').value, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a room on 1.19 still forwarding: a refresh reads forwarding '
      'only, and the row goes once it is saved off', (tester) async {
    final radio = await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> on',
      'get allow.read.only': '> off',
      ..._adverts,
      'set repeat off': 'OK - repeat is now OFF',
    });
    await tester.pump(_read);

    final before = radio.sent.length;
    await tester.tap(find.byTooltip('Refresh Packet Forwarding'));
    await tester.pump(const Duration(seconds: 1));
    // The version is read once.
    expect(radio.sent.sublist(before), ['get repeat']);
    expect(_switch(tester, 'Packet Forwarding').value, isTrue);
    await _letSnackBarsGo(tester);

    await tester.tap(_row('Packet Forwarding'));
    await tester.pump();
    await _save(tester);
    expect(radio.sent.last, 'set repeat off');
    expect(_snackBarText(tester), 'Settings saved successfully');
    expect(_snackBarColor(tester), Colors.green);
    // Off on 1.18 or later: it can't go on again.
    expect(_row('Packet Forwarding'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (what, version, versionReads) in [
    ('could not be read', null, ['ver', 'ver', 'ver']),
    ('read as no version', 'Unknown command', ['ver']),
  ]) {
    testWidgets('a room whose version $what shows its forwarding row while '
        'off, disabled, and its refresh asks again', (tester) async {
      final radio = await _open(tester, _room, {
        'ver': ?version,
        'get repeat': '> off',
        'get allow.read.only': '> off',
        ..._adverts,
      });
      // An unanswered "ver" takes three tries, 14 s.
      await tester.pump(const Duration(seconds: 17));
      expect(radio.sent, [
        ...versionReads,
        'get repeat',
        'get allow.read.only',
        'get advert.interval',
        'get flood.advert.interval',
        'get owner.info',
      ]);
      final forwarding = _switch(tester, 'Packet Forwarding');
      expect(forwarding.value, isFalse);
      expect(forwarding.onChanged, isNull);
      expect(_spinning('Refresh Packet Forwarding'), isFalse);
      // Forwarding itself was read, so nothing failed.
      expect(find.byType(SnackBar), findsNothing);

      radio.answers['ver'] = _v119;
      final before = radio.sent.length;
      await tester.tap(find.byTooltip('Refresh Packet Forwarding'));
      await tester.pump(const Duration(seconds: 2));
      expect(radio.sent.sublist(before), ['ver', 'get repeat']);
      expect(_row('Packet Forwarding'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a switch whose read fails stays disabled, and its refresh '
      'reads it again', (tester) async {
    final radio = await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> off',
      ..._adverts,
    });
    await tester.pump(const Duration(seconds: 17));
    expect(find.text('Error refreshing Guest Access'), findsOneWidget);
    expect(_snackBarColor(tester), Colors.red);
    expect(_switch(tester, 'Guest Access').onChanged, isNull);
    expect(_spinning('Refresh Guest Access'), isFalse);

    radio.answers['get allow.read.only'] = '> on';
    await tester.tap(find.byTooltip('Refresh Guest Access'));
    await tester.pump(const Duration(seconds: 1));
    expect(radio.sent.last, 'get allow.read.only');
    final guest = _switch(tester, 'Guest Access');
    expect(guest.value, isTrue);
    expect(guest.onChanged, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a get answered with no value fails its refresh', (tester) async {
    await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> off',
      'get allow.read.only': '??: allow.read.only',
      ..._adverts,
    });
    await tester.pump(_read);
    expect(find.text('Error refreshing Guest Access'), findsOneWidget);
    expect(_snackBarColor(tester), Colors.red);
    expect(_switch(tester, 'Guest Access').onChanged, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a room that answers ver but not get repeat says forwarding '
      'failed, and shows the row disabled', (tester) async {
    final radio = await _open(tester, _room, {
      'ver': _v119,
      'get allow.read.only': '> off',
      ..._adverts,
    });
    await tester.pump(const Duration(seconds: 17));
    expect(find.text('Error refreshing Packet Forwarding'), findsOneWidget);
    expect(_snackBarColor(tester), Colors.red);
    expect(_switch(tester, 'Packet Forwarding').onChanged, isNull);

    radio.answers['get repeat'] = '> on';
    final before = radio.sent.length;
    await tester.tap(find.byTooltip('Refresh Packet Forwarding'));
    await tester.pump(const Duration(seconds: 1));
    expect(radio.sent.sublist(before), ['get repeat']);
    final forwarding = _switch(tester, 'Packet Forwarding');
    expect(forwarding.value, isTrue);
    expect(forwarding.onChanged, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a room whose forwarding could not be read shows the row, '
      'disabled, to read it again', (tester) async {
    final radio = await _open(tester, _room, {
      'get allow.read.only': '> off',
      ..._adverts,
    });
    // "ver" and "get repeat" get no answer: 14 s each.
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Error refreshing Packet Forwarding'), findsOneWidget);
    expect(_switch(tester, 'Packet Forwarding').onChanged, isNull);

    radio.answers.addAll({'ver': _v119, 'get repeat': '> on'});
    await tester.tap(find.byTooltip('Refresh Packet Forwarding'));
    await tester.pump(const Duration(seconds: 2));
    expect(radio.sent.sublist(radio.sent.length - 2), ['ver', 'get repeat']);
    final forwarding = _switch(tester, 'Packet Forwarding');
    expect(forwarding.value, isTrue);
    expect(forwarding.onChanged, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a room\'s posts and an untokened clock sync reply answer no '
      'read and no save', (tester) async {
    final radio = await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> on',
      'get allow.read.only': '> off',
      ..._adverts,
      'set repeat off': 'OK - repeat is now OFF',
    });
    // Each arrives while its command waits for the reply. Taken for it, the
    // read would say "on" or fail, and the save would fail. The posts carry
    // the command's token, so only their text type keeps them out.
    radio.onSent = (command, token) {
      if (command == 'get allow.read.only') {
        radio.post('$token> on');
        radio.deliver('OK - clock set: 09:30 - 13/12/2026 UTC');
      } else if (command == 'set repeat off') {
        radio.post('${token}Error in the minutes: see you at six');
        radio.deliver('ERR: clock cannot go backwards');
      }
    };
    await tester.pump(_read);
    final guest = _switch(tester, 'Guest Access');
    expect(guest.value, isFalse);
    expect(guest.onChanged, isNotNull);
    expect(find.byType(SnackBar), findsNothing);

    await tester.tap(_row('Packet Forwarding'));
    await tester.pump();
    await _save(tester);
    expect(_snackBarText(tester), 'Settings saved successfully');
    expect(_snackBarColor(tester), Colors.green);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a refresh spins from the tap and waits its turn; a second tap '
      'adds nothing', (tester) async {
    final radio = await _open(tester, _repeater, {
      'get repeat': '> on',
      ..._adverts,
      'get radio': '> 910.525,62.5,7,5',
      'get tx': '> 22',
    });
    await tester.pump();
    await tester.tap(find.byTooltip('Refresh Radio Settings'));
    await tester.pump();
    expect(_spinning('Refresh Radio Settings'), isTrue);
    expect(radio.sent, ['get repeat']);
    await tester.tap(
      find.byTooltip('Refresh Radio Settings'),
      warnIfMissed: false,
    );

    await tester.pump(_read);
    expect(radio.sent, [
      'get repeat',
      'get advert.interval',
      'get flood.advert.interval',
      'get owner.info',
      'get radio',
      'get tx',
    ]);
    expect(_spinning('Refresh Radio Settings'), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the advert values are disabled until read, then show what '
      'was read', (tester) async {
    await _open(tester, _repeater, {
      'get repeat': '> on',
      'get advert.interval': '> 240',
      'get flood.advert.interval': '> 47',
    });
    await tester.pump();
    expect(_spinning('Refresh Advertisement Settings'), isTrue);
    for (final title in [
      'Local Advertisement Interval',
      'Flood Advertisement Interval',
    ]) {
      expect(_advertSwitch(tester, title).onChanged, isNull, reason: title);
    }
    for (final slider in _sliders(tester)) {
      expect(slider.onChanged, isNull);
    }
    expect(find.text('240 minutes'), findsNothing);

    await tester.pump(_read);
    for (final title in [
      'Local Advertisement Interval',
      'Flood Advertisement Interval',
    ]) {
      final on = _advertSwitch(tester, title);
      expect(on.value, isTrue, reason: title);
      expect(on.onChanged, isNotNull, reason: title);
    }
    expect(find.text('240 minutes'), findsOneWidget);
    expect(find.text('47 hours'), findsOneWidget);
    final [local, flood] = _sliders(tester);
    expect(local.value, 240);
    expect(local.onChanged, isNotNull);
    expect(flood.value, 47);
    expect(flood.onChanged, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('advert values never read stay disabled, and no save sends '
      'them', (tester) async {
    final radio = await _open(tester, _repeater, {
      'get repeat': '> on',
      'set name Ridge Repeater': 'OK',
    });
    // Both advert reads get no answer: 14 s each.
    await tester.pump(const Duration(seconds: 30));
    expect(
      find.text('Error refreshing Advertisement Settings'),
      findsOneWidget,
    );
    expect(
      _advertSwitch(tester, 'Local Advertisement Interval').onChanged,
      isNull,
    );
    await _letSnackBarsGo(tester);

    final before = radio.sent.length;
    await tester.enterText(
      find.widgetWithText(TextField, 'Repeater Name'),
      'Ridge Repeater',
    );
    await tester.pump();
    await _save(tester);
    expect(radio.sent.sublist(before), ['set name Ridge Repeater']);
    expect(_snackBarColor(tester), Colors.green);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a fresh node\'s 2-minute advert interval keeps the slider on '
      'its track', (tester) async {
    await _open(tester, _repeater, {
      'get repeat': '> on',
      'get advert.interval': '> 2',
      'get flood.advert.interval': '> 47',
    });
    await tester.pump(_read);
    expect(tester.takeException(), isNull);
    expect(find.text('2 minutes'), findsOneWidget);
    final local = _sliders(tester).first;
    expect(local.value, 60);
    expect(local.onChanged, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the radio dropdowns show what each refresh read', (
    tester,
  ) async {
    final radio = await _open(tester, _repeater, {
      'get repeat': '> on',
      ..._adverts,
      'get radio': '> 910.525,62.5,7,5',
      'get tx': '> 22',
    });
    List<int?> dropdowns() => [
      for (final field in tester.stateList<FormFieldState<int>>(
        find.byType(DropdownButtonFormField<int>),
      ))
        field.value,
    ];
    await tester.pump(_read);

    await tester.tap(find.byTooltip('Refresh Radio Settings'));
    await tester.pump(const Duration(seconds: 2));
    expect(dropdowns(), [62500, 7, 5]);

    radio.answers['get radio'] = '> 869.525,250,11,8';
    await tester.tap(find.byTooltip('Refresh Radio Settings'));
    await tester.pump(const Duration(seconds: 2));
    expect(dropdowns(), [250000, 11, 8]);
    expect(find.text('SF11'), findsOneWidget);
    expect(find.text('4/8'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  // Review, 2026-12-22: Auto login kept the old password after a change.
  testWidgets('a changed admin password is the one Auto login keeps', (
    tester,
  ) async {
    await StorageService().saveRepeaterPassword(_room.publicKeyHex, 'old');
    await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> off',
      'get allow.read.only': '> off',
      ..._adverts,
      'password hunter2': 'OK',
    });
    await tester.pump(_read);
    await tester.enterText(
      find.widgetWithText(TextField, 'Admin Password'),
      'hunter2',
    );
    await tester.pump();
    await _save(tester);
    expect(
      await StorageService().getRepeaterPassword(_room.publicKeyHex),
      'hunter2',
    );
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Admin Password'))
          .controller!
          .text,
      isEmpty,
    );
    await tester.pumpWidget(const SizedBox());
  });

  // Review, 2026-12-22: the four values went split by spaces, which the
  // firmware refuses ("invalid radio params"), so no change ever saved.
  testWidgets('a radio change goes as the firmware reads it: by commas', (
    tester,
  ) async {
    final radio = await _open(tester, _repeater, {
      'get repeat': '> on',
      ..._adverts,
      'get radio': '> 910.525,62.5,7,5',
      'get tx': '> 22',
      'set radio 910.525,62.5,8,5': 'OK',
      'set radio 910.525,62.5,8,6': 'OK',
    });
    bool frequencyOpen() => tester
        .widget<TextField>(find.widgetWithText(TextField, 'Frequency (MHz)'))
        .enabled!;
    await tester.pump(_read);
    await tester.tap(find.byTooltip('Refresh Radio Settings'));
    await tester.pump();
    // Re-check, 2026-12-23: a change made while the radio was read was
    // undone by the read, though Save had confirmed it.
    expect(frequencyOpen(), isFalse);
    await tester.pump(const Duration(seconds: 2));
    expect(frequencyOpen(), isTrue);

    await tester.tap(find.text('SF7'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SF8').last);
    await tester.pumpAndSettle();
    final before = radio.sent.length;
    await _save(tester);
    // It goes in at the repeater's restart, and then only this setting
    // reaches it: asked first; Cancel sends nothing.
    expect(find.text('Change the radio settings?'), findsOneWidget);
    // Audit, 2026-12-23: what it has and what it will have show first.
    expect(find.text('910.525 MHz · 62.5 kHz · SF7 · 4/5'), findsOneWidget);
    expect(find.text('910.525 MHz · 62.5 kHz · SF8 · 4/5'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(radio.sent.sublist(before), isEmpty);

    await _save(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pump();
    // Audit, 2026-12-23: a change made while the save waited went with
    // it, unasked. The radio fields are locked until it ends.
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Frequency (MHz)'))
          .enabled,
      isFalse,
    );
    expect(
      tester
          .widget<DropdownButton<int>>(
            find.descendant(
              of: find.widgetWithText(
                DropdownButtonFormField<int>,
                'Spreading Factor',
              ),
              matching: find.byType(DropdownButton<int>),
            ),
          )
          .onChanged,
      isNull,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(radio.sent.sublist(before), ['set radio 910.525,62.5,8,5']);
    expect(_snackBarColor(tester), Colors.green);
    expect(frequencyOpen(), isTrue, reason: 'open again once it is saved');

    // The next change shows what the repeater has now: what was saved.
    await tester.tap(find.text('4/5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4/6').last);
    await tester.pumpAndSettle();
    await _save(tester);
    expect(find.text('910.525 MHz · 62.5 kHz · SF8 · 4/5'), findsOneWidget);
    expect(find.text('910.525 MHz · 62.5 kHz · SF8 · 4/6'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Re-check, 2026-12-23: Save went on during a radio read, which then
    // undid the change it had confirmed.
    await tester.tap(find.byTooltip('Refresh Radio Settings'));
    await tester.pump();
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Save'))
          .onPressed,
      isNull,
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a password shows in no progress line, snackbar or log line', (
    tester,
  ) async {
    final log = AppDebugLogService()..setEnabled(true);
    final radio = await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> off',
      'get allow.read.only': '> off',
      ..._adverts,
      'password hunter2': 'Error, must differ from guest and ro passwords',
    }, log: log);
    await tester.pump(_read);
    await tester.enterText(
      find.widgetWithText(TextField, 'Admin Password'),
      'hunter2',
    );
    await tester.pump();

    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.textContaining('password'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.textContaining('hunter2'),
      ),
      findsNothing,
    );

    await tester.pump(const Duration(seconds: 1));
    expect(radio.sent.last, 'password hunter2');
    expect(_snackBarColor(tester), Colors.red);
    expect(_snackBarText(tester), contains('password → Error, must differ'));
    expect(_snackBarText(tester), isNot(contains('hunter2')));
    expect(
      log.entries.where((e) => e.message.contains('password →')),
      hasLength(1),
    );
    expect(log.entries.where((e) => e.message.contains('hunter2')), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a save that partly failed says so in the app language', (
    tester,
  ) async {
    final radio = await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> off',
      'get allow.read.only': '> off',
      ..._adverts,
      'password hunter2': 'Error, must differ from guest and ro passwords',
    }, locale: const Locale('de'));
    await tester.pump(_read);
    await tester.enterText(
      find.widgetWithText(TextField, 'Admin-Passwort'),
      'hunter2',
    );
    await tester.pump();

    await tester.tap(find.text('Speichern'));
    await tester.pump(const Duration(seconds: 1));
    expect(radio.sent.last, 'password hunter2');
    expect(
      _snackBarText(tester),
      startsWith(
        'Fehler beim Speichern der Einstellungen: 1 von 1 fehlgeschlagen: '
        'password → Error',
      ),
    );
    await tester.pumpWidget(const SizedBox());
  });

  // A room can log in through RepeaterLoginDialog too (from Nearby
  // repeaters), which honours Clock sync after login.
  for (final (node, helper) in [
    (_room, 'Members log in and post with this password'),
    (_repeater, 'Read-only access password'),
  ]) {
    testWidgets('${node.name}: the Guest Password says "$helper", and there '
        'is Clock sync after login', (tester) async {
      await _open(tester, node, {
        'ver': _v119,
        'get repeat': '> off',
        'get allow.read.only': '> off',
        ..._adverts,
      });
      await tester.pump(_read);
      expect(find.text(helper), findsOneWidget);
      expect(_row('Clock sync after login'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('closing the screen mid-read sends nothing more', (tester) async {
    final radio = await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> on',
      'get allow.read.only': '> off',
      ..._adverts,
    });
    await tester.pump();
    // "ver" is answered at 300 ms, and "get repeat" waits 200 ms more.
    await tester.pump(const Duration(milliseconds: 400));
    expect(radio.sent, ['ver']);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    expect(radio.sent, ['ver']);
  });

  testWidgets('a save tapped while the reads on open run goes after them', (
    tester,
  ) async {
    final radio = await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> off',
      'get allow.read.only': '> off',
      ..._adverts,
      'set name Summit Room': 'OK',
    });
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Repeater Name'),
      'Summit Room',
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(radio.sent, ['ver']);
    expect(find.text('Save'), findsNothing);

    await tester.pump(_read);
    expect(radio.sent, [
      'ver',
      'get repeat',
      'get allow.read.only',
      'get advert.interval',
      'get flood.advert.interval',
      'get owner.info',
      'set name Summit Room',
    ]);
    expect(_snackBarText(tester), 'Settings saved successfully');
    expect(_snackBarColor(tester), Colors.green);
    expect(find.text('Save'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the switches and sliders are fixed while a save runs, so no '
      'edit hides under a row that goes', (tester) async {
    final radio = await _open(tester, _room, {
      'ver': _v119,
      'get repeat': '> on',
      'get allow.read.only': '> off',
      ..._adverts,
      'set repeat off': 'OK - repeat is now OFF',
    });
    await tester.pump(_read);
    await tester.tap(_row('Packet Forwarding'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump();
    // "set repeat off" waits for its reply.
    expect(radio.sent.last, 'set repeat off');
    for (final title in ['Packet Forwarding', 'Guest Access']) {
      expect(_switch(tester, title).onChanged, isNull, reason: title);
    }
    for (final title in [
      'Local Advertisement Interval',
      'Flood Advertisement Interval',
    ]) {
      expect(_advertSwitch(tester, title).onChanged, isNull, reason: title);
    }
    for (final slider in _sliders(tester)) {
      expect(slider.onChanged, isNull);
    }
    // Flipping it back on does nothing.
    await tester.tap(_row('Packet Forwarding'));
    await tester.pump();
    expect(_switch(tester, 'Packet Forwarding').value, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(_snackBarText(tester), 'Settings saved successfully');
    expect(_snackBarColor(tester), Colors.green);
    expect(_row('Packet Forwarding'), findsNothing);
    // Nothing unsaved is left out of sight.
    expect(find.text('Save'), findsNothing);
    expect(radio.sent.where((c) => c.startsWith('set ')), ['set repeat off']);
    expect(_switch(tester, 'Guest Access').onChanged, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a save turns a fresh node\'s 2-minute advert off, as the '
      'firmware does', (tester) async {
    final radio = await _open(tester, _repeater, {
      'get repeat': '> on',
      'get advert.interval': '> 2',
      'get flood.advert.interval': '> 47',
      'set name Ridge Repeater': 'OK',
    });
    await tester.pump(_read);
    const local = 'Local Advertisement Interval';
    expect(_advertSwitch(tester, local).value, isTrue);

    await tester.enterText(
      find.widgetWithText(TextField, 'Repeater Name'),
      'Ridge Repeater',
    );
    await tester.pump();
    await _save(tester);
    expect(radio.sent.last, 'set name Ridge Repeater');
    expect(_snackBarColor(tester), Colors.green);
    expect(_advertSwitch(tester, local).value, isFalse);
    expect(find.text('0 minutes'), findsOneWidget);
    // Off is what the node holds now: no edit.
    expect(find.text('Save'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  group('a save', () {
    for (final (reply, refused) in [
      ('ERR - repeat now deprecated', true),
      ('ERROR: x', true),
      ('Err - bad params', true),
      ('?? x', true),
      ('unknown config: x', true),
      ('OK - repeat is now OFF', false),
      ('OK', false),
    ]) {
      testWidgets('answered "$reply" ${refused ? 'fails' : 'succeeds'}', (
        tester,
      ) async {
        // A room on 1.17 shows the row whichever way it is set. A room
        // refuses only turning it on.
        final wasOn = reply != 'ERR - repeat now deprecated';
        final command = 'set repeat ${wasOn ? 'off' : 'on'}';
        final radio = await _open(tester, _room, {
          'ver': _v117,
          'get repeat': wasOn ? '> on' : '> off',
          'get allow.read.only': '> off',
          ..._adverts,
          command: reply,
        });
        await tester.pump(_read);
        await tester.tap(_row('Packet Forwarding'));
        await tester.pump();

        await _save(tester);
        expect(radio.sent.last, command);
        expect(_snackBarColor(tester), refused ? Colors.red : Colors.green);
        // On 1.17 the row stays, either way.
        expect(_switch(tester, 'Packet Forwarding').value, !wasOn);
        if (refused) {
          // Still changed: the next save sends it again.
          expect(find.text('Save'), findsOneWidget);
          await _save(tester);
          expect(radio.sent.where((c) => c == command), hasLength(2));
        } else {
          expect(find.text('Save'), findsNothing);
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  });

  testWidgets('an edit survives another section\'s refresh and is sent on '
      'save', (tester) async {
    final radio = await _open(tester, _repeater, {
      'get repeat': '> on',
      ..._adverts,
      'get radio': '> 910.525,62.5,7,5',
      'get tx': '> 22',
      'set name Ridge Repeater': 'OK',
    });
    await tester.pump(_read);
    await tester.enterText(
      find.widgetWithText(TextField, 'Repeater Name'),
      'Ridge Repeater',
    );
    await tester.tap(find.byTooltip('Refresh Radio Settings'));
    await tester.pump(const Duration(seconds: 2));
    const reads = [
      'get repeat',
      'get advert.interval',
      'get flood.advert.interval',
      'get owner.info',
      'get radio',
      'get tx',
    ];
    expect(radio.sent, reads);
    // "Radio Settings refreshed" goes first: the save's own snackbar is next.
    await _letSnackBarsGo(tester);

    await _save(tester);
    // The name only: the radio just read is no edit.
    expect(radio.sent, [...reads, 'set name Ridge Repeater']);
    expect(_snackBarText(tester), 'Settings saved successfully');
    expect(_snackBarColor(tester), Colors.green);
    await tester.pumpWidget(const SizedBox());
  });

  TextField ownerInfo(WidgetTester tester) =>
      tester.widget<TextField>(find.widgetWithText(TextField, 'Owner info'));

  // The owner, 2026-12-16: firmware 1.12 keeps a line about the owner.
  testWidgets('owner info is read on open, its line breaks as "|", and a save '
      'sends an edit and a clearing', (tester) async {
    final radio = await _open(tester, _repeater, {
      'get repeat': '> on',
      ..._adverts,
      'get owner.info': '> Ann K6XYZ|ann@example.com',
      'set owner.info Ann K6XYZ|Ch 5': 'OK',
      'set owner.info ': 'OK',
    });
    await tester.pump();
    expect(ownerInfo(tester).enabled, isFalse, reason: 'not read yet');
    await tester.pump(_read);
    expect(ownerInfo(tester).enabled, isTrue);
    expect(ownerInfo(tester).controller!.text, 'Ann K6XYZ\nann@example.com');
    await _letSnackBarsGo(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Owner info'),
      'Ann K6XYZ\nCh 5',
    );
    await tester.pump();
    await _save(tester);
    expect(radio.sent.last, 'set owner.info Ann K6XYZ|Ch 5');
    expect(_snackBarText(tester), 'Settings saved successfully');
    await _letSnackBarsGo(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Owner info'), '');
    await tester.pump();
    await _save(tester);
    expect(radio.sent.last, 'set owner.info ');
    expect(_snackBarText(tester), 'Settings saved successfully');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('firmware before 1.12 has no owner info: the field is off, says '
      'why, and a save leaves it out', (tester) async {
    final radio = await _open(tester, _repeater, {
      'get repeat': '> on',
      ..._adverts,
      'get owner.info': '??: owner.info',
      'set name Ridge Repeater': 'OK',
    });
    await tester.pump(_read);
    expect(ownerInfo(tester).enabled, isFalse);
    expect(find.text('Needs firmware 1.12 or later'), findsOneWidget);
    expect(ownerInfo(tester).controller!.text, isEmpty);
    expect(find.text('Error refreshing Basic Settings'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Repeater Name'),
      'Ridge Repeater',
    );
    await tester.pump();
    await _save(tester);
    expect(radio.sent.where((c) => c.startsWith('set ')), [
      'set name Ridge Repeater',
    ]);
    await tester.pumpWidget(const SizedBox());
  });
}
