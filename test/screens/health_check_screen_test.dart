import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/health/health_check.dart';
import 'package:meshtrax/health/health_rules.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/screens/health_check_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

class _Radio extends MeshCoreConnector {
  _Radio(this.connected, {this.answers = true, this.clockAhead = false});
  bool connected;
  final bool answers;
  final bool clockAhead;
  int reads = 0;
  int waits = 0;

  @override
  bool get isConnected => connected;

  @override
  bool get deviceClockStuckAhead => clockAhead;

  @override
  bool get isSynced => true;

  @override
  Future<bool> readRadioSettings({
    Duration syncTimeout = const Duration(seconds: 90),
    Duration replyTimeout = const Duration(seconds: 3),
  }) async {
    reads++;
    return answers;
  }

  @override
  Future<bool> waitForRadio({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    waits++;
    return answers;
  }

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {}
}

final _en = lookupAppLocalizations(const Locale('en'));

HealthRule _rule(
  String id,
  HealthSeverity severity, {
  bool finding = true,
  bool needsRadio = false,
  HealthFix? fix,
  Future<void> Function(HealthContext)? apply,
  HealthDialog? dialog,
  bool canFix = true,
  List<String> details = const [],
}) => HealthRule(
  id: id,
  enabled: true,
  severity: severity,
  title: (_) => 'title $id',
  why: (_) => 'why $id',
  needsRadio: needsRadio,
  check: (_) async => finding,
  fix: fix,
  apply: apply,
  fixDescription: (_) => 'does $id',
  dialog: dialog,
  canFix: (_) => canFix,
  details: (_, _) => details,
);

/// A real rule that always finds something.
HealthRule _real(String id) {
  final rule = healthRules.firstWhere((r) => r.id == id);
  return HealthRule(
    id: rule.id,
    enabled: true,
    severity: rule.severity,
    title: rule.title,
    why: rule.why,
    needsRadio: rule.needsRadio,
    check: (_) async => true,
    fix: rule.fix,
    fixDescription: rule.fixDescription,
    apply: (_) async {},
    details: rule.details,
    linkLabel: rule.linkLabel,
    linkUrl: rule.linkUrl,
  );
}

void main() {
  late AppSettingsService settings;
  late List<HealthDialog> opened;
  late _Radio radio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    settings = AppSettingsService();
    opened = [];
  });

  Future<void> pump(
    WidgetTester tester,
    List<HealthRule> rules, {
    bool connected = true,
    bool answers = true,
    bool clockAhead = false,
    Size size = const Size(360, 640),
    Locale locale = const Locale('en'),
    Future<void> Function(BuildContext, HealthDialog)? openDialog,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    radio = _Radio(connected, answers: answers, clockAhead: clockAhead);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider.value(value: settings),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HealthCheckScreen(
            rules: rules,
            openDialog:
                openDialog ?? (context, dialog) async => opened.add(dialog),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('worst findings come first, then the passed count', (
    tester,
  ) async {
    await pump(tester, [
      _rule('tip', HealthSeverity.tip),
      _rule('ok', HealthSeverity.problem, finding: false),
      _rule('sug', HealthSeverity.suggestion),
      _rule('bad', HealthSeverity.problem),
    ], size: const Size(360, 2000));

    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('Problems'), lessThan(y('title bad')));
    expect(y('title bad'), lessThan(y('Suggestions')));
    expect(y('title sug'), lessThan(y('Tips')));
    expect(y('title tip'), lessThan(y('Checks passed: 1')));
    expect(find.text('title ok'), findsNothing);
    expect(find.text('why bad'), findsOneWidget);
  });

  testWidgets('nothing found says so', (tester) async {
    await pump(tester, [_rule('ok', HealthSeverity.problem, finding: false)]);
    expect(find.text('Everything looks good.'), findsOneWidget);
    expect(find.text('Problems'), findsNothing);
  });

  testWidgets('with no radio, radio rules are skipped and it says so', (
    tester,
  ) async {
    await pump(tester, [
      _rule('radio', HealthSeverity.problem, needsRadio: true),
      _rule('app', HealthSeverity.suggestion),
    ], connected: false);

    expect(find.textContaining('No radio is connected'), findsOneWidget);
    expect(find.text('title radio'), findsNothing);
    expect(find.text('title app'), findsOneWidget);
    expect(find.text('Checks passed: 0'), findsOneWidget);
  });

  testWidgets('Fix asks first, and Cancel changes nothing', (tester) async {
    var applied = 0;
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.suggestion,
        fix: HealthFix.apply,
        apply: (_) async => applied++,
      ),
    ]);

    await tester.tap(find.widgetWithText(FilledButton, 'Fix'));
    await tester.pumpAndSettle();
    expect(find.text('does a'), findsOneWidget);
    expect(applied, 0);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(applied, 0);
  });

  testWidgets('a confirmed Fix applies and the finding clears', (tester) async {
    var fixed = false;
    await pump(tester, [
      HealthRule(
        id: 'a',
        enabled: true,
        severity: HealthSeverity.suggestion,
        title: (_) => 'title a',
        why: (_) => 'why a',
        check: (_) async => !fixed,
        fix: HealthFix.apply,
        fixDescription: (_) => 'does a',
        apply: (_) async => fixed = true,
      ),
    ]);

    await tester.tap(find.widgetWithText(FilledButton, 'Fix'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Fix'));
    await tester.pumpAndSettle();

    expect(fixed, isTrue);
    expect(find.text('title a'), findsNothing);
    expect(find.text('Checks passed: 1'), findsOneWidget);
  });

  testWidgets('a Fix that fails says so and keeps the finding', (tester) async {
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.suggestion,
        fix: HealthFix.apply,
        apply: (_) async => throw Exception('dropped'),
      ),
    ]);

    await tester.tap(find.widgetWithText(FilledButton, 'Fix'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Fix'));
    await tester.pumpAndSettle();

    expect(find.textContaining('did not go through'), findsOneWidget);
    expect(find.text('title a'), findsOneWidget);
  });

  testWidgets('a value the user must supply opens its dialog, no confirm', (
    tester,
  ) async {
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.problem,
        fix: HealthFix.ask,
        dialog: HealthDialog.name,
      ),
    ]);

    await tester.tap(find.widgetWithText(FilledButton, 'Fix'));
    await tester.pumpAndSettle();

    expect(opened, [HealthDialog.name]);
    expect(find.text('does a'), findsNothing);
  });

  testWidgets('no Fix button when the rule cannot fix it, details still show', (
    tester,
  ) async {
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.problem,
        fix: HealthFix.apply,
        apply: (_) async {},
        canFix: false,
        details: const ['cannot wind back'],
      ),
      _rule('b', HealthSeverity.suggestion),
    ]);

    expect(find.widgetWithText(FilledButton, 'Fix'), findsNothing);
    expect(find.text('cannot wind back'), findsOneWidget);
  });

  testWidgets('the real rules fit a phone with every finding showing', (
    tester,
  ) async {
    await pump(tester, [
      for (final rule in healthRules.where((r) => r.enabled))
        HealthRule(
          id: rule.id,
          enabled: true,
          severity: rule.severity,
          title: rule.title,
          why: rule.why,
          check: (_) async => true,
          fix: rule.fix,
          dialog: rule.dialog,
          fixDescription: rule.fixDescription,
          apply: rule.apply,
          linkLabel: rule.linkLabel,
          linkUrl: rule.linkUrl,
        ),
    ], size: const Size(360, 16000));
    expect(tester.takeException(), isNull);
    expect(
      find.text(healthRules.firstWhere((r) => r.enabled).title(_en)),
      findsOneWidget,
    );
    expect(find.textContaining('Checks passed'), findsOneWidget);
    expect(find.text('Problems'), findsOneWidget);
  });

  testWidgets('the findings read in the app language', (tester) async {
    await pump(
      tester,
      [_real('radio_firmware'), _real('app_debug_log')],
      size: const Size(360, 2000),
      locale: const Locale('de'),
    );
    expect(
      find.text('Die Firmware des Funkgeräts ist älter als 1.17.1'),
      findsOneWidget,
    );
    expect(find.text('Firmware-Flasher öffnen'), findsOneWidget);
    expect(find.text('Das App-Debug-Log ist an'), findsOneWidget);
    expect(find.textContaining('20.000 Zeilen'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Beheben'));
    await tester.pumpAndSettle();
    expect(find.text('Das Debug-Log ausschalten.'), findsOneWidget);
  });

  testWidgets('a radio clock ahead of the phone is explained in the app '
      'language', (tester) async {
    await pump(
      tester,
      [_real('radio_clock')],
      clockAhead: true,
      size: const Size(360, 2000),
      locale: const Locale('de'),
    );
    expect(
      find.text('Die Uhr des Funkgeräts geht stark falsch'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Die Uhr des Funkgeräts geht gegenüber diesem Gerät vor. Die Firmware '
        'stellt eine Uhr nicht zurück, daher kann die App das nicht beheben.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a hidden finding stays hidden until shown again', (
    tester,
  ) async {
    await pump(tester, [_rule('a', HealthSeverity.suggestion)]);

    await tester.tap(find.text("Don't show again"));
    await tester.pumpAndSettle();
    expect(find.text('title a'), findsNothing);
    expect(settings.settings.dismissedHealthRules, {'a'});
    expect(find.text('Everything looks good.'), findsOneWidget);
    expect(find.text('Checks passed: 0'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    expect(find.text('title a'), findsNothing);

    await tester.tap(find.text('Show hidden findings: 1'));
    await tester.pumpAndSettle();
    expect(find.text('title a'), findsOneWidget);
    expect(settings.settings.dismissedHealthRules, isEmpty);
  });

  testWidgets('a hidden rule that no longer applies is not counted as hidden', (
    tester,
  ) async {
    await settings.dismissHealthRule('a');
    await pump(tester, [_rule('a', HealthSeverity.tip, finding: false)]);
    expect(find.textContaining('Show hidden'), findsNothing);
    expect(find.text('Checks passed: 1'), findsOneWidget);
  });

  testWidgets('Fix all lists the changes once and applies only those', (
    tester,
  ) async {
    final applied = <String>[];
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.suggestion,
        fix: HealthFix.apply,
        apply: (_) async => applied.add('a'),
      ),
      _rule(
        'b',
        HealthSeverity.tip,
        fix: HealthFix.apply,
        apply: (_) async => applied.add('b'),
      ),
      _rule(
        'typed',
        HealthSeverity.problem,
        fix: HealthFix.ask,
        dialog: HealthDialog.name,
      ),
      _rule(
        'blocked',
        HealthSeverity.problem,
        fix: HealthFix.apply,
        apply: (_) async => applied.add('blocked'),
        canFix: false,
      ),
    ]);

    await tester.tap(find.text('Fix all (2)'));
    await tester.pumpAndSettle();
    expect(find.text('does a'), findsOneWidget);
    expect(find.text('does b'), findsOneWidget);
    expect(find.text('does typed'), findsNothing);
    expect(applied, isEmpty);

    await tester.tap(find.widgetWithText(TextButton, 'Fix all (2)'));
    await tester.pumpAndSettle();
    expect(applied, ['a', 'b']);
    expect(opened, isEmpty);
  });

  testWidgets('Fix all keeps going when one change fails', (tester) async {
    final applied = <String>[];
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.suggestion,
        fix: HealthFix.apply,
        apply: (_) async => throw Exception('dropped'),
      ),
      _rule(
        'b',
        HealthSeverity.suggestion,
        fix: HealthFix.apply,
        apply: (_) async => applied.add('b'),
      ),
    ]);

    await tester.tap(find.text('Fix all (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Fix all (2)'));
    await tester.pumpAndSettle();

    expect(applied, ['b']);
    expect(find.textContaining('did not go through'), findsOneWidget);
  });

  testWidgets('one fixable finding offers no Fix all', (tester) async {
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.suggestion,
        fix: HealthFix.apply,
        apply: (_) async {},
      ),
    ]);
    expect(find.textContaining('Fix all'), findsNothing);
  });

  testWidgets('a rule with a link shows its button', (tester) async {
    await pump(tester, [
      HealthRule(
        id: 'a',
        enabled: true,
        severity: HealthSeverity.suggestion,
        title: (_) => 'title a',
        why: (_) => 'why a',
        check: (_) async => true,
        linkLabel: (_) => 'Open the page',
        linkUrl: 'https://example.com',
      ),
    ]);
    expect(find.text('Open the page'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Fix'), findsNothing);
  });

  testWidgets('a radio that did not answer says so, and claims no all-clear', (
    tester,
  ) async {
    await pump(tester, [
      _rule('a', HealthSeverity.suggestion, finding: false, needsRadio: true),
    ], answers: false);
    expect(find.textContaining('could not be read'), findsOneWidget);
    expect(find.text('Everything looks good.'), findsNothing);
  });

  testWidgets('an app setting needs no radio traffic to check again', (
    tester,
  ) async {
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.suggestion,
        fix: HealthFix.apply,
        apply: (_) async {},
      ),
    ]);
    expect(radio.reads, 1);

    await tester.tap(find.widgetWithText(FilledButton, 'Fix'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Fix'));
    await tester.pumpAndSettle();
    expect(radio.reads, 1);
    expect(radio.waits, 0);
  });

  testWidgets('radio fixes wait for each other, then read the radio again', (
    tester,
  ) async {
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.suggestion,
        needsRadio: true,
        fix: HealthFix.apply,
        apply: (_) async {},
      ),
      _rule(
        'b',
        HealthSeverity.suggestion,
        needsRadio: true,
        fix: HealthFix.apply,
        apply: (_) async {},
      ),
    ]);

    await tester.tap(find.text('Fix all (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Fix all (2)'));
    await tester.pumpAndSettle();
    expect(radio.waits, 2);
    expect(radio.reads, 2);
  });

  testWidgets('a radio that stops answering makes the Fix a failure', (
    tester,
  ) async {
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.suggestion,
        needsRadio: true,
        fix: HealthFix.apply,
        apply: (_) async {},
      ),
    ], answers: false);

    await tester.tap(find.widgetWithText(FilledButton, 'Fix'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Fix'));
    await tester.pumpAndSettle();
    expect(find.textContaining('did not go through'), findsOneWidget);
  });

  testWidgets('coming back from the device settings checks again', (
    tester,
  ) async {
    var blocked = true;
    await pump(tester, [
      HealthRule(
        id: 'a',
        enabled: true,
        severity: HealthSeverity.problem,
        title: (_) => 'title a',
        why: (_) => 'why a',
        check: (_) async => blocked,
      ),
    ]);
    expect(find.text('title a'), findsOneWidget);

    blocked = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('title a'), findsNothing);
    expect(radio.reads, 1, reason: 'no radio traffic for this');
  });

  testWidgets('connecting a radio runs the check again', (tester) async {
    await pump(tester, [
      _rule('a', HealthSeverity.suggestion, needsRadio: true),
    ], connected: false);
    expect(find.textContaining('No radio is connected'), findsOneWidget);
    expect(find.text('title a'), findsNothing);

    radio.connected = true;
    radio.notifyListeners();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.textContaining('No radio is connected'), findsNothing);
    expect(find.text('title a'), findsOneWidget);
    expect(radio.reads, 1);
  });

  testWidgets('a settings page that will not open says so', (tester) async {
    await pump(tester, [
      _rule(
        'a',
        HealthSeverity.problem,
        fix: HealthFix.ask,
        dialog: HealthDialog.notificationSettings,
      ),
    ], openDialog: (context, dialog) async => throw Exception('no such page'));

    await tester.tap(find.widgetWithText(FilledButton, 'Fix'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not open'), findsOneWidget);
    expect(find.text('title a'), findsOneWidget);
  });

  testWidgets('a second tap waits for the first Fix', (tester) async {
    final done = Completer<void>();
    var opens = 0;
    await pump(
      tester,
      [
        _rule(
          'a',
          HealthSeverity.problem,
          fix: HealthFix.ask,
          dialog: HealthDialog.batterySettings,
        ),
      ],
      openDialog: (context, dialog) {
        opens++;
        return done.future;
      },
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Fix'));
    await tester.tap(find.widgetWithText(FilledButton, 'Fix'));
    await tester.pump();
    expect(opens, 1);

    done.complete();
    await tester.pumpAndSettle();
  });

  test('a rule that throws is skipped, the others still run', () async {
    final report = await runHealthCheck(
      HealthContext(_Radio(true), settings),
      rules: [
        HealthRule(
          id: 'boom',
          enabled: true,
          severity: HealthSeverity.problem,
          title: (_) => 't',
          why: (_) => 'w',
          check: (_) async => throw Exception('no plugin'),
        ),
        _rule('a', HealthSeverity.tip),
      ],
    );
    expect(report.findings.map((r) => r.id), ['a']);
    expect(report.passed, 0);
  });

  test('every enabled rule is ready to show and to fix', () {
    for (final rule in healthRules.where((r) => r.enabled)) {
      expect(rule.title(_en), isNotEmpty, reason: rule.id);
      expect(rule.why(_en), isNotEmpty, reason: rule.id);
      if (rule.fix == HealthFix.apply) {
        expect(rule.apply, isNotNull, reason: rule.id);
        expect(rule.fixDescription(_en), isNotEmpty, reason: rule.id);
      }
      if (rule.fix == HealthFix.ask) {
        expect(rule.dialog, isNotNull, reason: rule.id);
      }
    }
  });

  test('rule ids are unique', () {
    final ids = healthRules.map((r) => r.id).toList();
    expect(ids.toSet().length, ids.length);
  });
}
