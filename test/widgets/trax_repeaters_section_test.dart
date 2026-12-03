import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/trax_repeater.dart';
import 'package:meshtrax/services/radio_ask_service.dart';
import 'package:meshtrax/services/storage_service.dart';
import 'package:meshtrax/services/trax_beacon_service.dart';
import 'package:meshtrax/services/trax_repeaters.dart';
import 'package:meshtrax/services/trax_service.dart';
import 'package:meshtrax/services/trip_positions.dart';
import 'package:meshtrax/services/trip_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/trax_button.dart';
import 'package:meshtrax/widgets/trax_repeaters_section.dart';
import 'package:meshtrax/widgets/trax_repeaters_settings.dart';

import '../services/trax_repeater_fakes.dart';

// What the TRAX sheet, the Chats banner and the boot print's dot say about
// repeaters taken along.
class _Radio extends MeshCoreConnector {
  _Radio({required this.trax});
  final bool trax;

  @override
  bool get isConnected => true;
  @override
  bool? get clientRepeat => trax;
  @override
  int? get currentFreqHz => trax ? 918000 : 910525;
  @override
  int? get currentBwHz => 62500;
  @override
  int? get currentSf => 7;
  @override
  int? get currentCr => 5;
  @override
  int? get firmwareVerCode => 14;
  @override
  String get selfPublicKeyHex => '11' * 32;
  @override
  List<Contact> get allContacts => repeaters;
  @override
  List<Contact> get contacts => repeaters;
  @override
  Future<List<({int lowerKhz, int upperKhz})>?>
  getAllowedRepeatFrequencies() async => null;
}

/// Says it is on its first try, then never answers.
class _Link implements TraxRepeaterLink {
  Future<T?> _wait<T>(void Function(int)? onAttempt) {
    onAttempt?.call(1);
    return Completer<T?>().future;
  }

  @override
  Future<bool?> login(
    Contact repeater,
    String password, {
    required bool flood,
    required int attempts,
    void Function(int attempt)? onAttempt,
    bool Function()? stop,
  }) => _wait(onAttempt);

  @override
  Future<String?> command(
    Contact repeater,
    String command, {
    required bool flood,
    required int attempts,
    void Function(int attempt)? onAttempt,
    bool Function()? stop,
  }) => _wait(onAttempt);

  @override
  void dispose() {}
}

final far = repeaterContact(0x21, 'Far', pathLength: 2);
final near = repeaterContact(0x22, 'Near');
final repeaters = [far, near];

TraxTakenRepeater _taken(Contact c) => TraxTakenRepeater(
  key: c.publicKeyHex,
  name: c.name,
  home: home910,
  firmware: 'v1.18.0',
);

TraxLoan _loan(
  Contact c,
  TraxLoanState state, {
  TraxStayedWhy? why,
  DateTime? until,
  DateTime? latest,
  DateTime? heardAt,
}) => TraxLoan(
  key: c.publicKeyHex,
  name: c.name,
  radioKey: '11' * 32,
  trax: trax918,
  home: home910,
  state: state,
  why: why,
  until: until,
  latest: latest,
  heardAt: heardAt,
);

void main() {
  final until = DateTime.now().add(const Duration(days: 2));

  Future<TraxRepeaters> pump(
    WidgetTester tester, {
    required bool on,
    required List<TraxLoan> loans,
    List<Contact>? take,
    TraxRepeaterLink? link,
    Widget Function(TraxRepeaters keeper)? body,
  }) async {
    final radio = _Radio(trax: on);
    late TraxService trax;
    late TraxRepeaters keeper;
    late RadioAskService asks;
    late TripPositions positions;
    late TripService trip;
    late TraxBeaconService beacon;
    await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({
        'trax_repeaters': jsonEncode([
          for (final c in take ?? repeaters) _taken(c).toJson(),
        ]),
        'trax_repeater_loans': jsonEncode([for (final l in loans) l.toJson()]),
      });
      PrefsManager.reset();
      await PrefsManager.initialize();
      for (final c in repeaters) {
        await StorageService().saveRepeaterPassword(c.publicKeyHex, 'pw');
      }
      keeper = TraxRepeaters(radio, link: link ?? _Link());
      trax = TraxService(radio, repeaters: keeper);
      asks = RadioAskService(radio);
      positions = TripPositions(radio, trax);
      trip = TripService(radio, trax, asks, positions: positions);
      beacon = TraxBeaconService(radio, trax, trip);
    });
    addTearDown(() {
      beacon.dispose();
      trip.dispose();
      positions.dispose();
      asks.dispose();
      trax.dispose();
      keeper.dispose();
    });
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider<TraxService?>.value(value: trax),
          ChangeNotifierProvider.value(value: trax),
          ChangeNotifierProvider.value(value: asks),
          ChangeNotifierProvider.value(value: trip),
          ChangeNotifierProvider.value(value: positions),
          ChangeNotifierProvider.value(value: beacon),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            appBar: AppBar(actions: const [TraxButton()]),
            body: Column(
              children: [const TraxRepeatersBanner(), ?body?.call(keeper)],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return keeper;
  }

  /// The keeper reads its passwords from storage, outside fake time.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byType(TraxButton));
    await tester.pumpAndSettle();
  }

  bool dot(WidgetTester tester) =>
      tester.widget<Badge>(find.byType(Badge)).isLabelVisible;

  testWidgets('TRAX on: where each one is, Pull now for one left home', (
    tester,
  ) async {
    await pump(
      tester,
      on: true,
      loans: [
        _loan(far, TraxLoanState.withGroup, until: until),
        _loan(near, TraxLoanState.stayedHome, why: TraxStayedWhy.noAnswer),
      ],
    );
    await openSheet(tester);
    expect(find.text('Repeaters'), findsOneWidget);
    expect(find.textContaining('With the group · until'), findsOneWidget);
    expect(find.text('Stayed home · not reached'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Pull now'), findsOneWidget);
    expect(find.byType(TraxRepeatersBanner), findsOneWidget);
    expect(find.textContaining('on their way home'), findsNothing);
    expect(dot(tester), isFalse);
  });

  testWidgets('during a pull: the next ones wait their turn, no Pull now', (
    tester,
  ) async {
    final keeper = await pump(tester, on: true, loans: const []);
    unawaited(keeper.pull(trax: trax918, until: until));
    await settle(tester);
    await openSheet(tester);
    expect(find.text('Moving to TRAX'), findsOneWidget);
    expect(find.text('Waits its turn'), findsOneWidget);
    expect(find.text('Pull now'), findsNothing);
    expect(find.text('Moving Far to TRAX · try 1'), findsOneWidget);
    expect(find.text('Go without it'), findsOneWidget);
  });

  testWidgets('after Leave: banner and dot until each one is heard home', (
    tester,
  ) async {
    final now = DateTime.now();
    await pump(
      tester,
      on: false,
      loans: [
        _loan(far, TraxLoanState.returnsByItself, latest: until),
        _loan(near, TraxLoanState.home, heardAt: now),
      ],
    );
    expect(find.text('Repeaters on their way home: Far'), findsOneWidget);
    expect(dot(tester), isTrue);
    await openSheet(tester);
    expect(find.textContaining('Returns by itself by'), findsOneWidget);
    final done = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Done'),
    );
    expect(done.onPressed, isNull, reason: 'Far is not home yet');
  });

  testWidgets('not heard at home: the banner says so, Check again', (
    tester,
  ) async {
    final ended = DateTime.now().subtract(const Duration(minutes: 20));
    await pump(
      tester,
      on: false,
      loans: [
        _loan(far, TraxLoanState.notHeardHome, latest: ended),
        _loan(near, TraxLoanState.home, heardAt: ended),
      ],
    );
    expect(find.text('Not heard at home: Far'), findsOneWidget);
    await openSheet(tester);
    expect(
      find.textContaining('Not heard at home · loan ended'),
      findsOneWidget,
    );
    expect(find.widgetWithText(TextButton, 'Check again'), findsOneWidget);
  });

  testWidgets('all home: Done clears the list, banner and dot gone', (
    tester,
  ) async {
    final now = DateTime.now();
    await pump(
      tester,
      on: false,
      loans: [
        for (final c in repeaters) _loan(c, TraxLoanState.home, heardAt: now),
      ],
    );
    expect(find.textContaining('on their way home'), findsNothing);
    expect(dot(tester), isFalse);
    await openSheet(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.text('Repeaters'), findsNothing);
    expect(find.text('Takes along Far, Near'), findsOneWidget);
  });

  testWidgets('nothing about repeaters shows until one is added', (
    tester,
  ) async {
    await pump(tester, on: false, loans: const [], take: const []);
    expect(dot(tester), isFalse);
    expect(find.textContaining('on their way home'), findsNothing);
    await openSheet(tester);
    expect(find.text('Repeaters'), findsNothing);
    expect(find.textContaining('Takes along'), findsNothing);
  });

  testWidgets('TRAX settings: the ones added, and Add repeaters offers the '
      'others', (tester) async {
    await pump(
      tester,
      on: false,
      loans: const [],
      take: [far],
      body: (keeper) => TraxRepeatersSettings(repeaters: keeper),
    );
    expect(find.text('Far'), findsOneWidget);
    expect(find.textContaining('v1.18.0'), findsOneWidget);
    expect(find.textContaining('Advanced.'), findsNothing);

    await tester.tap(find.text('Add repeaters'));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.text('Near')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Far')),
      findsNothing,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove'));
    await settle(tester);
    expect(find.text('Far'), findsNothing);
    expect(find.textContaining('Advanced.'), findsOneWidget);
  });
}
