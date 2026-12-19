import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' show XFile;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/screens/trex_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/trex_import.dart';
import 'package:meshtrax/services/trex_store.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const twoTracks =
    '<gpx><trk><name>A</name><trkseg><trkpt lat="36.40" lon="-116.80"/>'
    '<trkpt lat="36.41" lon="-116.80"/></trkseg></trk>'
    '<trk><name>B</name><trkseg><trkpt lat="36.50" lon="-116.80"/>'
    '<trkpt lat="36.51" lon="-116.80"/></trkseg></trk></gpx>';

/// A GPX file of one track per name, each in its own place.
Uint8List gpxOf(List<String> names) {
  final tracks = [
    for (final (i, n) in names.indexed)
      '<trk><name>$n</name><trkseg>'
          '<trkpt lat="${36 + i / 100}" lon="-116.80"/>'
          '<trkpt lat="${36.005 + i / 100}" lon="-116.80"/>'
          '</trkseg></trk>',
  ];
  return Uint8List.fromList(utf8.encode('<gpx>${tracks.join()}</gpx>'));
}

void main() {
  late TrexStore store;

  // On real time: database calls don't finish inside a widget test's fake
  // clock.
  setUp(() async {
    AppDatabase.useInMemoryForTesting();
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    store = TrexStore();
    await store.load();
  });

  tearDown(PrefsManager.reset);

  /// Waits until [done], the database's and the reader's real time
  /// included, however long they take.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final clock = Stopwatch()..start();
    while (!done()) {
      if (clock.elapsed > const Duration(seconds: 20)) fail('not done in 20 s');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
  }

  // A review, 2026-12-08: the screen can go while the file picker is open
  // (the radio drops, and the app goes back to its first screen). The
  // import then threw, and the files picked were not imported.
  testWidgets('files picked after the screen has gone are imported', (
    tester,
  ) async {
    final picked = Completer<List<XFile>>();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TrexStore>.value(value: store),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ChangeNotifierProvider(create: (_) => MeshCoreConnector()),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          TrexScreen(pickFiles: () => picked.future),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import').first);
    await tester.pump();

    Navigator.of(tester.element(find.byType(TrexScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(TrexScreen), findsNothing);

    picked.complete([
      XFile.fromData(
        Uint8List.fromList(utf8.encode(twoTracks)),
        name: 'two.gpx',
        path: 'two.gpx',
      ),
    ]);
    await until(tester, () => store.all.length == 2);
    await until(
      tester,
      () => find.text('2 TREX imported').evaluate().isNotEmpty,
    );
    expect(store.all.map((t) => t.name), unorderedEquals(['A', 'B']));
  });

  // The owner, 2026-12-16: a Trex just imported shows at the top of the
  // list, wherever the order puts it.
  testWidgets('a Trex just imported is scrolled to the top of the list', (
    tester,
  ) async {
    await tester.runAsync(
      () => importTrexFiles([
        (
          name: 'trails.gpx',
          bytes: gpxOf([
            for (var i = 1; i <= 30; i++)
              'Trail ${i.toString().padLeft(2, '0')}',
          ]),
        ),
      ], store),
    );
    var picked = <XFile>[];
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TrexStore>.value(value: store),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ChangeNotifierProvider(create: (_) => MeshCoreConnector()),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TrexScreen(pickFiles: () async => picked),
        ),
      ),
    );
    await until(tester, () => find.byType(ListView).evaluate().isNotEmpty);
    await tester.tap(find.byTooltip('Sort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name').last);
    await tester.pumpAndSettle();

    final list = find.byType(ListView);
    Rect card(String name) => tester.getRect(
      find.ancestor(of: find.text(name), matching: find.byType(Card)),
    );

    Future<void> import(String name) async {
      picked = [
        XFile.fromData(gpxOf([name]), name: '$name.gpx'),
      ];
      await tester.tap(find.text('Import'));
      await until(tester, () => find.text(name).evaluate().isNotEmpty);
      await tester.pumpAndSettle();
    }

    // Last by name: the list goes as far down as it can, and it shows.
    await import('Zebra');
    expect(card('Zebra').top, greaterThan(tester.getRect(list).top));
    expect(card('Zebra').bottom, lessThan(tester.getRect(list).bottom));
    // In the middle and first, from down there: at the top.
    for (final name in ['Trail 15b', 'Aardvark']) {
      await import(name);
      expect(
        card(name).top - tester.getRect(list).top,
        inInclusiveRange(0, 16),
        reason: name,
      );
    }
  });
}
