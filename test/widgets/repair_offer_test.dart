import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/repair_settings.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/repair_offer.dart';
import 'package:meshtrax/widgets/repair_settings_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Local repair ("Help others get the rest"): off by default, its switch in
// App settings, and a question put once, the first time an ask comes this
// phone could have answered (docs/technical/local-repair.md).
void main() {
  final settings = RepairSettings.instance;
  late GlobalKey<NavigatorState> navigator;
  late RepairOffers offers;

  /// The pages showing a chat, as the chat screens note them.
  final chats = <Route<dynamic>>{};

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    settings.restartForTest();
    chats.clear();
  });

  /// The app at a phone's width, its text 1.3 times as large, with the
  /// question's host started.
  Future<void> app(WidgetTester tester, {Widget? home}) async {
    tester.view
      ..physicalSize = const Size(360, 690)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    navigator = GlobalKey<NavigatorState>();
    offers = RepairOffers(navigator, chats: chats)..start();
    addTearDown(offers.dispose);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: home ?? const Scaffold(body: Text('Chats')),
      ),
    );
  }

  var answered = 0;

  /// An ask whose turn passes in [within].
  RepairOffer offer({Duration within = const Duration(minutes: 1)}) => (
    channel: 'Trip',
    until: DateTime.now().add(within),
    answer: () => answered++,
  );

  testWidgets('off until turned on: the switch says so, and touching it '
      'counts as asked', (tester) async {
    await app(tester, home: const Scaffold(body: RepairSettingsTile()));
    expect(settings.enabled, isFalse);
    expect(find.text('Help others get the rest'), findsOneWidget);
    expect(
      find.text(
        'When someone is missing part of a photo, voice note or TREX you '
        'got, your phone can send it to them. The phone closest to them '
        'goes first.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(settings.enabled, isTrue);
    expect(settings.asked, isTrue);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    settings.offerFor(offer());
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('asked once: Turn on turns it on and answers the ask', (
    tester,
  ) async {
    answered = 0;
    await app(tester);
    settings.offerFor(offer());
    await tester.pumpAndSettle();
    expect(find.text('Help others get the rest?'), findsOneWidget);
    expect(find.textContaining('Someone on Trip just asked'), findsOneWidget);
    expect(settings.asked, isTrue, reason: 'shown is asked');
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(settings.enabled, isTrue);
    expect(answered, 1);

    settings.offerFor(offer());
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing, reason: 'once only');
  });

  testWidgets('Not now, or a tap outside, leaves it off, and it isn\'t asked '
      'again', (tester) async {
    answered = 0;
    await app(tester);
    settings.offerFor(offer());
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect((settings.enabled, settings.asked, answered), (false, true, 0));

    settings.offerFor(offer());
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('it waits while a dialog or sheet is open, and asks once it '
      'closes', (tester) async {
    await app(tester);
    final context = navigator.currentContext!;
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const SizedBox(height: 200, child: Text('Recording')),
    );
    await tester.pumpAndSettle();
    settings.offerFor(offer());
    await tester.pump(RepairOffers.again * 2);
    expect(find.text('Help others get the rest?'), findsNothing);
    expect(settings.asked, isFalse);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    await tester.pump(RepairOffers.again);
    await tester.pumpAndSettle();
    expect(find.text('Help others get the rest?'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect((settings.enabled, settings.asked), (false, true));
  });

  // Review of 2026-12-15 (B10): it showed over any page, the camera and
  // the photo editor too.
  testWidgets('it waits while a full-screen page is open, and asks over the '
      'main screen or a chat', (tester) async {
    await app(tester);
    unawaited(
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Camera')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    settings.offerFor(offer());
    await tester.pump(RepairOffers.again * 2);
    expect(find.text('Help others get the rest?'), findsNothing);
    expect(settings.asked, isFalse);

    // A chat page is fine.
    navigator.currentState!.pop();
    final chat = MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('Trip')),
    );
    chats.add(chat);
    unawaited(navigator.currentState!.push(chat));
    await tester.pumpAndSettle();
    await tester.pump(RepairOffers.again);
    await tester.pumpAndSettle();
    expect(find.text('Help others get the rest?'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
  });

  // Review of 2026-12-15 (B10): it looked every 2 s while the app was away.
  testWidgets('away, it doesn\'t look; back in front, it asks', (tester) async {
    await app(tester);
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    settings.offerFor(offer());
    await tester.pump(RepairOffers.again * 3);
    expect(offers.looking, isFalse);
    expect(find.text('Help others get the rest?'), findsNothing);

    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Help others get the rest?'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
  });

  // Review of 2026-12-15 (B10): asked hours later, "just asked" was untrue.
  testWidgets('an ask whose turn passed before it could ask isn\'t asked '
      'about: the next one is', (tester) async {
    answered = 0;
    await app(tester);
    showModalBottomSheet<void>(
      context: navigator.currentContext!,
      builder: (_) => const SizedBox(height: 200, child: Text('Recording')),
    );
    await tester.pumpAndSettle();
    settings.offerFor(offer(within: const Duration(milliseconds: 50)));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(RepairOffers.again);
    expect(settings.offer, isNull);
    expect(settings.asked, isFalse);
    expect(offers.looking, isFalse);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('Help others get the rest?'), findsNothing);
    settings.offerFor(offer());
    await tester.pumpAndSettle();
    expect(find.text('Help others get the rest?'), findsOneWidget);
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    expect(answered, 1);
  });

  testWidgets('its words fit a phone in every language', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 690)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              // As in App settings, in a list.
              body: ListView(
                children: [
                  TextButton(
                    onPressed: () => showRepairOffer(context, 'Trip'),
                    child: Text(context.l10n.repair_offerTitle),
                  ),
                  const RepairSettingsTile(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget, reason: '$locale');
      expect(tester.takeException(), isNull, reason: '$locale');
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
    }
  });
}
