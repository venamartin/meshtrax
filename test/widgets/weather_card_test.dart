import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/helpers/date_time_helper.dart';
import 'package:meshtrax/helpers/structured_message.dart';
import 'package:meshtrax/helpers/weather_alerts.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/app_settings.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/structured_message_card.dart';

// Alert and weather report cards (docs/technical/weather-plan.md, "4.
// Cards"), against a pinned clock.
void main() {
  final systemFormats = DateTimeHelper.systemFormats;
  setUp(() async {
    DateTimeHelper.systemFormats = () => null;
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });
  tearDown(() => DateTimeHelper.systemFormats = systemFormats);

  final sent = DateTime(2026, 11, 18, 16);
  const warning =
      'Alert: Tornado Warning till 4:45 PM\n'
      'Take shelter now. Norman, Moore\n'
      'expires=2026-11-18 16:45\n'
      'wx=TO.W\n'
      'id=K7Q2\n'
      'src=NWS';

  Future<void> show(
    WidgetTester tester,
    String text, {
    DateTime? now,
    AlertState? alert,
    UnitSystem units = UnitSystem.metric,
    bool footer = false,
  }) async {
    final settings = AppSettingsService();
    await tester.runAsync(
      () => settings.updateSettings(
        settings.settings.copyWith(unitSystem: units),
      ),
    );
    final message = StructuredMessage.parse(text)!;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  StructuredMessageCard(
                    message: message,
                    textScale: 1,
                    now: now ?? sent,
                    alert: alert,
                  ),
                  if (footer) StructuredCardFooter(message: message),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Map<String, AlertState> resolve(
    AlertChat chat,
    List<(String, String, DateTime)> copies,
  ) => WeatherAlerts.resolve(chat, [
    for (final (id, text, at) in copies)
      AlertCopy(messageId: id, text: text, timestamp: at, senderName: 'NWSBot'),
  ]);

  bool greyed(WidgetTester tester) =>
      find.byType(ColorFiltered).evaluate().isNotEmpty;

  Finder text(String pattern) => find.textContaining(RegExp(pattern));

  group('colours', () {
    test('a warning is crimson, a watch the repeater orange, the rest the '
        'notice yellow; an alert with no wx= is a warning', () {
      (int, int) accents(String text) {
        final (dark, light) = StructuredPalette.accentsOf(
          StructuredMessage.parse(text)!,
        );
        return (dark.toARGB32(), light.toARGB32());
      }

      expect(accents(warning), (0xFFFF80AB, 0xFFC2185B));
      expect(accents('Notice: Storm\nwx=TO.W'), (
        0xFFFF80AB,
        0xFFC2185B,
      ), reason: 'by the level, never the keyword');
      expect(accents('Notice: Storm\nwx=WS.A'), (0xFFFFB74D, 0xFFEF6C00));
      final notice = accents('Notice: Net');
      expect(accents('Notice: Storm\nwx=SC.Y'), notice);
      expect(accents('Notice: Storm\nwx=SV.S'), notice);
      expect(
        accents('Alert: Boil water'),
        (0xFFFF80AB, 0xFFC2185B),
        reason: 'an alert with no wx= pins with the warnings, in their colour',
      );
    });
  });

  testWidgets('a warning: its event icon, level, until and relayed source', (
    tester,
  ) async {
    await show(tester, warning, footer: true);
    expect(find.byIcon(Icons.tornado), findsOneWidget);
    expect(find.text('WEATHER WARNING'), findsOneWidget);
    expect(find.text('Tornado Warning till 4:45 PM'), findsOneWidget);
    expect(find.text('Take shelter now. Norman, Moore'), findsOneWidget);
    expect(text(r'^Until Wed, Nov 18, 4:45\WPM$'), findsOneWidget);
    expect(find.text('From NWS · relayed'), findsOneWidget);
    expect(greyed(tester), isFalse);
  });

  testWidgets('each level and group has its words and icon', (tester) async {
    for (final (wx, overline, icon) in [
      ('FF.A', 'WEATHER WATCH', Icons.flood),
      ('SC.Y', 'WEATHER ADVISORY', Icons.waves),
      ('GM.S', 'WEATHER STATEMENT', Icons.satellite_alt),
      ('XX.W', 'WEATHER WARNING', Icons.warning_amber_rounded),
    ]) {
      await show(tester, 'Notice: Something\nwx=$wx');
      expect(find.text(overline), findsOneWidget, reason: wx);
      expect(find.byIcon(icon), findsOneWidget, reason: wx);
    }
    await show(tester, 'Alert: Boil water', footer: true);
    expect(find.text('ALERT'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(find.text('Relayed alert'), findsOneWidget);
    expect(
      StructuredCardFooter.showsAlways(StructuredMessage.parse('Notice: x')!),
      isFalse,
    );
  });

  testWidgets('Updated, Cancelled and Test chips', (tester) async {
    final upd = warning.replaceFirst('src=NWS', 'act=upd');
    final can = warning.replaceFirst('src=NWS', 'act=can');
    final test = warning.replaceFirst('id=K7Q2', 'id=T1\nact=test');
    final states = resolve(AlertChat.direct, [
      ('a', warning, sent),
      ('b', upd, sent.add(const Duration(minutes: 20))),
    ]);
    await show(tester, warning, alert: states['a']);
    expect(text(r' · Updated 4:20\WPM$'), findsOneWidget);
    expect(find.textContaining('Until'), findsNothing);
    expect(greyed(tester), isTrue);

    await show(tester, upd, alert: states['b']);
    expect(find.textContaining('Updated'), findsNothing);
    expect(greyed(tester), isFalse);

    final cancelled = resolve(AlertChat.direct, [
      ('a', warning, sent),
      ('c', can, sent.add(const Duration(minutes: 12))),
    ]);
    await show(tester, warning, alert: cancelled['a']);
    expect(text(r' · Cancelled 4:12\WPM$'), findsOneWidget);
    expect(greyed(tester), isTrue);

    final tested = resolve(AlertChat.direct, [('t', test, sent)]);
    await show(tester, test, alert: tested['t']);
    expect(text(r' · Test$'), findsOneWidget);
    expect(greyed(tester), isTrue);
  });

  testWidgets('a channel cancel or weaker update reads "not verified"', (
    tester,
  ) async {
    final can = warning.replaceFirst('src=NWS', 'act=can');
    final states = resolve(AlertChat.channel, [
      ('a', warning, sent),
      ('c', can, sent.add(const Duration(minutes: 12))),
    ]);
    await show(tester, warning, alert: states['a']);
    expect(find.text('Cancel from NWSBot, not verified'), findsOneWidget);
    expect(text(r'^Until '), findsOneWidget, reason: 'still pinned till then');
    expect(greyed(tester), isFalse, reason: 'still in force');

    final sooner = warning
        .replaceFirst('16:45', '16:20')
        .replaceFirst('src=NWS', 'act=upd');
    final weaker = resolve(AlertChat.channel, [
      ('a', warning, sent),
      ('u', sooner, sent.add(const Duration(minutes: 5))),
    ]);
    await show(tester, warning, alert: weaker['a']);
    expect(find.text('Update from NWSBot, not verified'), findsOneWidget);
  });

  testWidgets('an alert greys at its expiry, and at 48 hours whatever it '
      'says', (tester) async {
    await show(tester, warning, now: DateTime(2026, 11, 18, 16, 45));
    expect(find.text('Tornado Warning till 4:45 PM · Expired'), findsOneWidget);
    expect(find.text('Take shelter now. Norman, Moore'), findsNothing);
    expect(greyed(tester), isTrue);
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pump();
    expect(find.text('Expired'), findsOneWidget, reason: 'opened');
    expect(find.text('Take shelter now. Norman, Moore'), findsOneWidget);
    expect(greyed(tester), isTrue);
    await tester.tap(find.byIcon(Icons.expand_less));
    await tester.pump();
    expect(find.text('Take shelter now. Norman, Moore'), findsNothing);

    final long = warning.replaceFirst('2026-11-18 16:45', '2026-11-25 12:00');
    final state = resolve(AlertChat.direct, [('a', long, sent)])['a']!;
    final cap = sent.add(const Duration(hours: 48));
    await show(
      tester,
      long,
      alert: state,
      now: cap.subtract(const Duration(minutes: 1)),
    );
    expect(greyed(tester), isFalse);
    await show(tester, long, alert: state, now: cap);
    expect(text(r' · Expired$'), findsOneWidget);
    expect(greyed(tester), isTrue);
  });

  const report =
      'Weather: KOKC now\n'
      't=14C|fl=12C|rh=82%|w=NW 18kmh g30|p=1012hPa falling\n'
      'sky=heavy tstorm hail|vis=10km|rain=2mm/h|snow=30cm\n'
      'wave=1.5m 8s W|stage=3.2/4.5m|uv=6|dp=14K\n'
      'id=OBS';

  testWidgets('report values in metric', (tester) async {
    await show(tester, report);
    expect(find.text('WEATHER'), findsOneWidget);
    expect(find.text('KOKC now'), findsOneWidget);
    expect(
      find.byIcon(Icons.thunderstorm),
      findsNWidgets(2),
      reason: 'the badge and the sky chip',
    );
    for (final value in [
      '14°C',
      'Feels like 12°C',
      '82%',
      'NW 18 km/h, gusts 30 km/h',
      '1012 hPa falling',
      'Heavy thunderstorm, hail',
      '10 km',
      '2 mm/h',
      '30 cm',
      '1.5 m 8s W',
      '3.2 m / 4.5 m',
      'UV 6',
      'Dew point 14K',
    ]) {
      expect(find.text(value), findsOneWidget, reason: value);
    }
  });

  testWidgets('report values in imperial', (tester) async {
    await show(tester, report, units: UnitSystem.imperial);
    for (final value in [
      '57°F',
      'Feels like 54°F',
      'NW 11 mph, gusts 19 mph',
      '29.88 inHg falling',
      '6.2 mi',
      '0.08 in/h',
      '11.8 in',
      '4.9 ft 8s W',
      '10 ft / 15 ft',
      'Dew point 14K',
    ]) {
      expect(find.text(value), findsOneWidget, reason: value);
    }
  });

  testWidgets('a forecast names its day; a sky word it does not know shows '
      'as sent', (tester) async {
    await show(
      tester,
      'Weather: Tonight\n2026-11-18\nlo=7C|pop=90%|sky=light sharknado',
    );
    expect(find.text('FORECAST · WED, NOV 18'), findsOneWidget);
    expect(find.text('Low 7°C'), findsOneWidget);
    expect(find.text('90%'), findsOneWidget);
    expect(find.text('Light sharknado'), findsOneWidget);
  });

  testWidgets('a moon at night when sun= says so', (tester) async {
    const clear = 'Weather: KOKC now\nsky=clear|sun=07:00-17:00';
    final night = resolve(AlertChat.direct, [
      ('r', clear, DateTime(2026, 11, 18, 22)),
    ])['r']!;
    await show(
      tester,
      clear,
      alert: night,
      now: DateTime(2026, 11, 18, 22, 30),
    );
    expect(find.byIcon(Icons.nightlight_round), findsNWidgets(2));
    await show(tester, clear, now: DateTime(2026, 11, 18, 12));
    expect(find.byIcon(Icons.wb_sunny), findsNWidgets(2));
  });

  testWidgets('a report greys at 3 hours, and when a newer one replaces it', (
    tester,
  ) async {
    const older = 'Weather: KOKC now\nt=14C\nid=OBS';
    const newer = 'Weather: KOKC now\nt=15C\nid=OBS';
    final states = resolve(AlertChat.channel, [
      ('r1', older, sent),
      ('r2', newer, sent.add(const Duration(minutes: 30))),
    ]);
    await show(
      tester,
      newer,
      alert: states['r2'],
      now: sent.add(const Duration(hours: 3)),
    );
    expect(greyed(tester), isFalse);
    await show(
      tester,
      newer,
      alert: states['r2'],
      now: sent.add(const Duration(hours: 3, minutes: 30)),
    );
    expect(greyed(tester), isTrue);

    await show(
      tester,
      older,
      alert: states['r1'],
      now: sent.add(const Duration(minutes: 31)),
    );
    expect(text(r' · Updated 4:30\WPM$'), findsOneWidget);
    expect(greyed(tester), isTrue);
  });
}
