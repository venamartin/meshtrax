import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/channel_load.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/nearby_repeaters_dialog.dart';
import 'package:meshtrax/widgets/snr_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _english = lookupAppLocalizations(const Locale('en'));

class _Connector extends MeshCoreConnector {
  _Connector(
    this.rows, {
    this.scan = 0,
    this.startedAt,
    this.book = const [],
    this.selfLat,
    this.selfLon,
  });

  final List<DirectRepeater> rows;
  final int scan;
  final DateTime? startedAt;
  final List<Contact> book;
  final double? selfLat;
  final double? selfLon;

  @override
  double? get selfLatitude => selfLat;
  @override
  double? get selfLongitude => selfLon;

  @override
  List<DirectRepeater> get directRepeaters => rows;
  @override
  int get discoverScan => scan;
  @override
  DateTime? get discoverStartedAt => startedAt;
  @override
  List<Contact> get allContacts => book;
  @override
  int? get currentSf => 9;
}

DirectRepeater _repeater(int seed, double snr, {double? up, int? scan}) {
  final key = Uint8List.fromList(List.generate(32, (i) => seed + i));
  final r = DirectRepeater(
    pubkeyPrefix: key.sublist(0, 2),
    publicKey: key,
    name: 'R$seed',
    snr: snr,
  );
  if (up != null && scan != null) r.markAnswered(up, scan);
  return r;
}

Future<void> _open(
  WidgetTester tester,
  MeshCoreConnector c, {
  Locale? locale,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(body: NearbyRepeatersDialog(connector: c)),
    ),
  );
  await tester.pump();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  // Field 2026-11-24: at home the radio hears AA77, which does not hear it.
  group('the top bar names', () {
    test('the repeater that heard this radio best in the latest Discover, '
        'not the one it hears loudest', () {
      final loud = _repeater(0x10, 9.0); // overheard only
      final hearsMe = _repeater(0x30, 2.0, up: 6.5, scan: 2);
      final hearsMeLess = _repeater(0x50, 4.0, up: 1.0, scan: 2);
      final c = _Connector([loud, hearsMeLess, hearsMe], scan: 2);
      expect(
        SNRIndicator.textsFor(c, _english).repeaters,
        startsWith('3: 3031:'),
      );
    });

    test('the one heard loudest when none answered the latest Discover', () {
      final c = _Connector(
        [_repeater(0x10, 9.0), _repeater(0x50, 4.0, up: 8.0, scan: 1)],
        scan: 2,
      );
      expect(
        SNRIndicator.textsFor(c, _english).repeaters,
        startsWith('2: 1011:'),
      );
    });
  });

  testWidgets('only answers to the latest Discover are marked and counted', (
    tester,
  ) async {
    final c = _Connector(
      [
        _repeater(0x10, 9.0), // overheard, loudest
        _repeater(0x30, 2.0, up: 6.5, scan: 2), // answered the latest
        _repeater(0x50, 4.0, up: 1.0, scan: 1), // answered an earlier one
      ],
      scan: 2,
      startedAt: DateTime.now().subtract(const Duration(minutes: 1)),
    );
    await _open(tester, c);

    expect(find.text('1 repeater answered (1m ago)'), findsOneWidget);
    final verified = tester.widgetList<Icon>(find.byIcon(Icons.verified));
    // The latest answer's row is green, the earlier answer's grey.
    expect(verified.where((i) => i.color == Colors.green), hasLength(1));
    expect(verified.where((i) => i.color == Colors.grey), hasLength(1));
    expect(find.text('6.5'), findsOneWidget, reason: 'how it heard me');
    expect(find.text('—'), findsOneWidget, reason: 'never answered');

    // The answering row comes first even though it is heard weakest.
    final names = tester
        .widgetList<Text>(find.textContaining(RegExp(r'^R\d+$')))
        .map((t) => t.data)
        .toList();
    expect(names.first, 'R${0x30}');

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('fits a phone screen without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = _Connector(
      [
        for (var i = 0; i < 9; i++)
          _repeater(0x10 + i * 0x10, -12.5 + i, up: -8.25 + i, scan: 1),
      ],
      scan: 1,
      startedAt: DateTime.now(),
    );
    await _open(tester, c);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a phone on its side scrolls instead of overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(740, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = _Connector(
      [for (var i = 0; i < 6; i++) _repeater(0x10 + i * 0x10, 2.0 + i)],
      startedAt: DateTime.now().subtract(const Duration(minutes: 3)),
      scan: 1,
    );
    await _open(tester, c);
    expect(tester.takeException(), isNull);
    await _open(tester, _Connector([]));
    expect(tester.takeException(), isNull, reason: 'empty state too');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the list reads in the app language', (tester) async {
    final c = _Connector(
      [
        _repeater(0x30, 2.0, up: 6.5, scan: 2),
        _repeater(0x50, 4.0, up: 1.0, scan: 2),
      ],
      scan: 2,
      startedAt: DateTime.now().subtract(const Duration(minutes: 1)),
    );
    await _open(tester, c, locale: const Locale('de'));

    expect(find.text('2 Repeater haben geantwortet (vor 1m)'), findsOneWidget);
    expect(find.text('↑ Auf'), findsOneWidget);
    expect(find.text('↓ Ab'), findsOneWidget);

    await _open(tester, _Connector([]), locale: const Locale('de'));
    expect(
      find.text(
        'Tippen Sie auf Discover, um zu fragen, welche Repeater Sie gerade '
        'hören.',
      ),
      findsOneWidget,
    );
    expect(find.text('Noch keine Repeater gehört.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('before any Discover it says what Discover does', (tester) async {
    await _open(tester, _Connector([_repeater(0x10, 3.0)]));
    expect(find.textContaining('Tap Discover'), findsOneWidget);
    expect(find.byIcon(Icons.hearing), findsOneWidget);
    expect(find.byIcon(Icons.question_mark), findsNothing,
        reason: 'this row is known by its key');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a long name shows whole on a phone', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The test font draws every letter a full em wide: this needs two
    // lines here, where the old layout cut it off after one.
    const name = 'A377 Magnolia Hill Repeater SC';
    final key = Uint8List.fromList(List.generate(32, (i) => 0xA3 + i));
    final c = _Connector(
      [DirectRepeater(pubkeyPrefix: key.sublist(0, 2), publicKey: key, snr: 4)],
      book: [
        Contact(
          publicKey: key,
          name: name,
          type: advTypeRepeater,
          pathLength: -1,
          path: Uint8List(0),
          pathHashSize: 2,
          lastSeen: DateTime(2026, 10, 26),
        ),
      ],
    );
    await _open(tester, c);
    final paragraph = tester.renderObject<RenderParagraph>(find.text(name));
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('twenty rows scroll on a phone', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = _Connector(
      [for (var i = 0; i < 20; i++) _repeater(0x08 + i * 0x0B, 1.0 + i)],
      startedAt: DateTime.now().subtract(const Duration(minutes: 3)),
      scan: 1,
    );
    await _open(tester, c);
    expect(tester.takeException(), isNull);
    // The weakest row sits at the bottom, reached by scrolling.
    await tester.scrollUntilVisible(find.text('R8'), 200);
    expect(find.text('R8'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  group('a short code several contacts share', () {
    Contact repeater(List<int> key, String name, double lat, double lon) =>
        Contact(
          publicKey: Uint8List.fromList([...key, ...List.filled(30, 7)]),
          name: name,
          type: advTypeRepeater,
          pathLength: -1,
          path: Uint8List(0),
          pathHashSize: 1,
          latitude: lat,
          longitude: lon,
          lastSeen: DateTime(2026, 10, 24),
        );
    final near = repeater([0xA2, 0x01], 'Near Hill', 36.95, -121.95);
    final far = repeater([0xA2, 0x02], 'Far Peak', 38.50, -122.80);
    // Heard by its 1-byte code only, e.g. an advert's last hop.
    DirectRepeater heard() =>
        DirectRepeater(pubkeyPrefix: Uint8List.fromList([0xA2]), snr: 4.0);

    testWidgets('names the nearest, in italics, with a "?" on the ear',
        (tester) async {
      await _open(
        tester,
        _Connector(
          [heard()],
          book: [far, near],
          selfLat: 36.96,
          selfLon: -121.96,
        ),
      );
      final name = tester.widget<Text>(find.text('Near Hill'));
      expect(name.style?.fontStyle, FontStyle.italic);
      expect(find.textContaining('possibly'), findsNothing);
      expect(find.textContaining('2 share A2 · nearest '), findsOneWidget);
      expect(find.byIcon(Icons.question_mark), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a tap lists every contact the code could be, nearest first',
        (tester) async {
      await _open(
        tester,
        _Connector(
          [heard()],
          book: [far, near],
          selfLat: 36.96,
          selfLon: -121.96,
        ),
      );
      expect(find.text('Far Peak'), findsNothing);

      await tester.tap(find.text('Near Hill'));
      await tester.pump();
      // The row's name and the list's first line.
      expect(find.text('Near Hill'), findsNWidgets(2));
      expect(find.text('Far Peak'), findsOneWidget);
      final nearLine = tester.getTopLeft(find.text('Near Hill').last).dy;
      expect(nearLine, lessThan(tester.getTopLeft(find.text('Far Peak')).dy));
      expect(find.textContaining(' km'), findsWidgets);

      await tester.tap(find.text('Near Hill').first);
      await tester.pump();
      expect(find.text('Far Peak'), findsNothing, reason: 'closed again');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('without the radio position it guesses nothing',
        (tester) async {
      await _open(tester, _Connector([heard()], book: [far, near]));
      expect(find.text('Far Peak | Near Hill'), findsOneWidget);
      expect(find.textContaining('· nearest'), findsNothing);
      expect(find.text('2 share A2'), findsOneWidget);

      await tester.tap(find.text('Far Peak | Near Hill'));
      await tester.pump();
      // Listed by name, with no distance to give.
      expect(
        tester.getTopLeft(find.text('Far Peak')).dy,
        lessThan(tester.getTopLeft(find.text('Near Hill')).dy),
      );
      expect(find.textContaining(' km'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('channel load', () {
    final tick = find.byKey(const ValueKey('channelLoad.hourTick'));
    ChannelLoadReading reading(int secondsAgo, {int rx = 0, int errors = 0}) =>
        ChannelLoadReading(
          at: DateTime.now().subtract(Duration(seconds: secondsAgo)),
          uptimeSecs: 100000 - secondsAgo,
          txAirSecs: 0,
          rxAirSecs: rx,
          received: rx * 2,
          errors: errors,
        );

    testWidgets('nothing is shown with no radio connected and no figure', (
      tester,
    ) async {
      await _open(tester, _Connector([]));
      expect(find.text('Channel load at this radio'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a window that has not filled is labelled with the time it '
        'covers, and the hour stays out while it says the same', (tester) async {
      final c = _Connector([]);
      c.channelLoad
        ..add(reading(125))
        ..add(reading(65, rx: 6))
        ..add(reading(5, rx: 12, errors: 2));
      await _open(tester, c);
      expect(find.text('Channel load at this radio'), findsOneWidget);
      // 12 s heard plus 2 failed packets of 0.5 s each, over 120 s.
      expect(find.text('11% busy · 8% errors'), findsOneWidget);
      expect(find.text('2 min'), findsOneWidget);
      expect(tick, findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    // 54 minutes of [quiet] seconds heard in each, then 6 of [busy].
    _Connector loaded({int quiet = 3, required int busy}) {
      final c = _Connector([]);
      var rx = 0;
      for (var m = 60; m >= 0; m--) {
        c.channelLoad.add(reading(m * 60 + 5, rx: rx));
        rx += m > 6 ? quiet : busy;
      }
      return c;
    }

    Finder bar(Color color) => find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == color,
        );

    // Where the tick stands on the bar, 0 at its start and 1 at its end
    // (50% busy).
    double tickAt(WidgetTester tester) {
      final track = tester.getRect(
        find.ancestor(of: tick, matching: find.byType(LayoutBuilder)).first,
      );
      final t = tester.getRect(tick);
      return (t.left - track.left) / (track.width - t.width);
    }

    testWidgets('one bar for 5 minutes, from 25% busy orange; the hour is '
        'only a tick on it', (tester) async {
      await _open(tester, loaded(busy: 18));
      expect(find.text('30% busy · 0% errors'), findsOneWidget);
      expect(find.text('5 min'), findsOneWidget);
      expect(find.textContaining('8% busy'), findsNothing);
      expect(find.text('1 hour'), findsNothing);
      expect(bar(Colors.orange), findsOneWidget);
      expect(bar(Colors.green), findsNothing);
      expect(tick, findsOneWidget);
      expect(tickAt(tester), closeTo(8 / 50, 0.01));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('from 40% busy the bar is red', (tester) async {
      await _open(tester, loaded(quiet: 6, busy: 27));
      expect(find.text('45% busy · 0% errors'), findsOneWidget);
      expect(find.textContaining('14% busy'), findsNothing);
      expect(bar(Colors.red), findsOneWidget);
      expect(bar(Colors.green), findsNothing);
      expect(tickAt(tester), closeTo(14 / 50, 0.01));
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('the info button in the title explains the dialog, its icons '
      'and the channel load, and closes with its X', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _open(tester, _Connector([]));
    expect(find.byIcon(Icons.verified), findsNothing);
    await tester.tap(find.byTooltip('About this list'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Asks every repeater in range'), findsOneWidget);
    expect(find.byIcon(Icons.verified), findsNWidgets(2));
    expect(find.byIcon(Icons.hearing), findsNWidgets(2));
    expect(find.byIcon(Icons.question_mark), findsOneWidget);
    expect(find.byIcon(Icons.hexagon_outlined), findsOneWidget);
    expect(
      find.textContaining(
        'Over 40% many messages are lost',
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'The tick across it shows the last hour',
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Asks every repeater'), findsNothing);
    expect(find.text('Nearby Repeaters'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
