// Renders alert, notice, weather and event cards live and expired, dark and
// light, at phone width with real fonts, to look at before an APK. Skipped unless
// asked for:
//
//   flutter test test/tools/expired_cards_renders_test.dart \
//     --dart-define=CARD_RENDERS=/path/to/folder
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/helpers/date_time_helper.dart';
import 'package:meshtrax/helpers/structured_message.dart';
import 'package:meshtrax/helpers/weather_alerts.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/utils/app_theme.dart';
import 'package:meshtrax/widgets/structured_message_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _out = String.fromEnvironment('CARD_RENDERS');

Future<void> _loadFonts() async {
  final exe = Platform.resolvedExecutable.replaceAll(r'\', '/');
  final cache = exe.substring(
    0,
    exe.indexOf('/bin/cache/') + '/bin/cache/'.length,
  );
  final dir = '${cache}artifacts/material_fonts';
  Future<ByteData> font(String name) async =>
      ByteData.sublistView(await File('$dir/$name').readAsBytes());
  final roboto = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'Bold']) {
    roboto.addFont(font('Roboto-$w.ttf'));
  }
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(font('MaterialIcons-Regular.otf'))).load();
}

void main() {
  final key = GlobalKey();
  final sent = DateTime(2026, 12, 10, 17);
  final later = DateTime(2026, 12, 10, 17, 30);
  const texts = {
    'warning':
        'Alert: Wind Warning\nGusts to 60 mph\nexpires=2026-12-10 17:15\n'
        'wx=HW.W\nid=W1',
    'advisory':
        'Notice: Wind Advisory\nGusts to 40 mph\nexpires=2026-12-10 17:15\n'
        'wx=WI.Y\nid=A1',
    'forecast':
        'Weather: TEST forecast\nTest only, please ignore\n'
        '2026-12-10 17:00-17:15\nt=12C|w=SW 20kmh g35|sky=showers|pop=60%\n'
        'expires=2026-12-10 17:15\nid=F1',
    'notice': 'Notice: Road closed\nMain St bridge\nexpires=2026-12-10 17:15',
    'event': 'Event: Net night\n2026-12-10 16:30-17:15\nCommunity hall',
  };

  setUp(() async {
    DateTimeHelper.systemFormats = () => null;
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  for (final brightness in Brightness.values) {
    testWidgets('Cards live and expired, ${brightness.name}', (tester) async {
      await tester.runAsync(_loadFonts);
      Directory(_out).createSync(recursive: true);
      tester.view.physicalSize = const Size(1080, 6200);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);

      var i = 0;
      final states = WeatherAlerts.resolve(AlertChat.direct, [
        for (final t in texts.values)
          AlertCopy(messageId: '${i++}', text: t, timestamp: sent),
      ]);
      final scheme = appTheme(brightness).colorScheme;
      Widget row(String label, int id, DateTime now) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            StructuredMessageCard(
              message: StructuredMessage.parse(texts.values.elementAt(id))!,
              textScale: 1,
              now: now,
              alert: states['$id'],
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: AppSettingsService(),
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: appTheme(brightness).copyWith(
                textTheme: appTheme(
                  brightness,
                ).textTheme.apply(fontFamily: 'Roboto'),
              ),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              home: Scaffold(
                body: ListView(
                  children: [
                    for (final (n, name) in const [
                      (0, 'Warning'),
                      (1, 'Advisory'),
                      (2, 'Forecast'),
                      (3, 'Notice'),
                      (4, 'Event'),
                    ]) ...[
                      row('$name, live (5:00 PM)', n, sent),
                      row('$name, expired (5:30 PM)', n, later),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      Future<void> shot(String name) async {
        await tester.pumpAndSettle();
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2.625);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '$_out/cards-$name-${brightness.name}.png',
          ).writeAsBytes(png!.buffer.asUint8List());
        });
      }

      await shot('folded');
      for (final arrow in find.byIcon(Icons.expand_more).evaluate().toList()) {
        await tester.tap(find.byWidget(arrow.widget), warnIfMissed: false);
        await tester.pump();
      }
      await shot('open');
    }, skip: _out.isEmpty);
  }
}
