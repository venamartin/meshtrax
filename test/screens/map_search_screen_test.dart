import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/app_settings.dart';
import 'package:meshtrax/helpers/poi_kinds.dart';
import 'package:meshtrax/screens/map_search_screen.dart';
import 'package:meshtrax/services/world_places_service.dart';
import 'package:meshtrax/widgets/place_sheet.dart';
import 'package:traxcoords/traxcoords.dart';
import 'package:traxmap/core.dart' show WorldPlaces;
import 'package:traxpoi/traxpoi.dart';

const _here = GeoPoint(38.0228, -107.6714);

/// A places file the way the build makes one, around Ouray: an unnamed
/// toilet about 0.1 mi north-east of [_here] by a picnic area, and a named
/// one 7 mi west. With [pitToiletArea], the file has the `area` column and
/// the named toilet's row has it.
Future<PoiRegion> _region(Directory dir, {String? pitToiletArea}) async {
  final file = File('${dir.path}/points-of-interest.sqlite');
  final build = PointsDatabase(
    NativeDatabase(
      file,
      setup: (db) {
        db.execute(
          File('packages/traxpoi/lib/src/db/points_schema.drift')
              .readAsStringSync(),
        );
        for (final (id, kind, name, lat, lon) in [
          (1, 'amenity=toilets', '', 38.0240, -107.6700),
          (2, 'amenity=toilets', 'Pit Toilet', 38.0228, -107.8030),
          (3, 'tourism=picnic_site', 'Cascade Picnic Area', 38.0242, -107.6700),
          (4, 'natural=spring', 'Cold Spring', 38.0300, -107.6714),
        ]) {
          db.execute(
            'INSERT INTO place (id, kind, name, lat, lon, sources) '
            "VALUES (?, ?, ?, ?, ?, 'osm')",
            [id, kind, name, lat, lon],
          );
          db.execute('INSERT INTO place_area VALUES (?, ?, ?, ?, ?)', [
            id,
            lat,
            lat,
            lon,
            lon,
          ]);
        }
        db.execute(
          'INSERT INTO feature (id, kind, name, lat, lon) '
          "VALUES (1, 'place=town', 'Ouray', 38.0228, -107.6714)",
        );
        db.execute(
          "INSERT INTO name (place_id, name, norm, role) "
          "VALUES (2, 'Pit Toilet', 'pit toilet', 'main')",
        );
        db.execute(
          "INSERT INTO name (place_id, name, norm, role) "
          "VALUES (4, 'Cold Spring', 'cold spring', 'main')",
        );
        if (pitToiletArea != null) {
          db.execute('ALTER TABLE place ADD COLUMN area TEXT');
          db.execute('UPDATE place SET area = ? WHERE id = 2', [pitToiletArea]);
        }
        db.execute("INSERT INTO name_search (name_search) VALUES ('rebuild')");
        db.execute('PRAGMA user_version = 1');
      },
    ),
  );
  await build.metaValue('build').get();
  await build.close();
  return PoiRegion.open(points: file);
}

/// A places file with only the search-only names of [towns], each a kind,
/// a name and a point.
Future<PoiRegion> _towns(
  Directory dir,
  List<(String, String, double, double)> towns,
) async {
  final file = File('${dir.path}/points-of-interest.sqlite');
  final build = PointsDatabase(
    NativeDatabase(
      file,
      setup: (db) {
        db.execute(
          File('packages/traxpoi/lib/src/db/points_schema.drift')
              .readAsStringSync(),
        );
        for (final (i, (kind, name, lat, lon)) in towns.indexed) {
          db.execute(
            'INSERT INTO feature (id, kind, name, lat, lon) '
            'VALUES (?, ?, ?, ?, ?)',
            [i + 1, kind, name, lat, lon],
          );
          db.execute(
            'INSERT INTO name (feature_id, name, norm, role) '
            "VALUES (?, ?, ?, 'main')",
            [i + 1, name, name.toLowerCase()],
          );
        }
        db.execute("INSERT INTO name_search (name_search) VALUES ('rebuild')");
        db.execute('PRAGMA user_version = 1');
      },
    ),
  );
  await build.metaValue('build').get();
  await build.close();
  return PoiRegion.open(points: file);
}

void main() {
  testWidgets('"toilet" lists the nearest toilets, named or not, with the '
      'town and state, the distance and direction from you, and what an '
      'unnamed one is near', (tester) async {
    final dir = Directory.systemTemp.createTempSync('map_search');
    final region = (await tester.runAsync(() => _region(dir)))!;
    addTearDown(() async {
      await tester.runAsync(region.close);
      dir.deleteSync(recursive: true);
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MapSearchScreen(
          regions: [region],
          near: _here,
          units: UnitSystem.imperial,
          areaOf: (_) => 'Colorado',
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'toilet');
    await tester.pump(const Duration(milliseconds: 200));
    for (
      var i = 0;
      i < 200 && find.byType(ListTile).evaluate().length < 2;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }

    final rows = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    String text(Widget? w) {
      final t = w! as Text;
      return t.data ?? t.textSpan!.toPlainText();
    }

    expect(
      [for (final r in rows) (text(r.title), text(r.subtitle))],
      [
        ('Toilets', 'Ouray, Colorado\nnear Cascade Picnic Area · 0.1 mi NE'),
        ('Pit Toilet', 'Ouray, Colorado\nToilets · 7.2 mi W'),
      ],
    );
  });

  // Owner, 2026-11-29: England's files cover regions now, and a row still
  // names its county ("Winchester, Hampshire").
  testWidgets("a row's own county goes after its town, else the file's area", (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('map_search');
    final region = (await tester.runAsync(
      () => _region(dir, pitToiletArea: 'Hampshire'),
    ))!;
    addTearDown(() async {
      await tester.runAsync(region.close);
      dir.deleteSync(recursive: true);
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MapSearchScreen(
          regions: [region],
          near: _here,
          units: UnitSystem.imperial,
          areaOf: (_) => 'South East',
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'toilet');
    await tester.pump(const Duration(milliseconds: 200));
    for (
      var i = 0;
      i < 200 && find.byType(ListTile).evaluate().length < 2;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }

    final rows = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    String text(Widget? w) {
      final t = w! as Text;
      return t.data ?? t.textSpan!.toPlainText();
    }

    expect(
      [for (final r in rows) text(r.subtitle).split('\n').first],
      ['Ouray, South East', 'Ouray, Hampshire'],
    );
  });

  // Staging check 2026-11-30: with an old county file and its region both
  // installed, a row read "Winchester" with no county.
  testWidgets('a place in two files is shown from the one that names its '
      'area', (tester) async {
    final oldDir = Directory.systemTemp.createTempSync('map_search_old');
    final newDir = Directory.systemTemp.createTempSync('map_search_new');
    final county = (await tester.runAsync(() => _region(oldDir)))!;
    final region = (await tester.runAsync(
      () => _region(newDir, pitToiletArea: 'Hampshire'),
    ))!;
    addTearDown(() async {
      await tester.runAsync(county.close);
      await tester.runAsync(region.close);
      oldDir.deleteSync(recursive: true);
      newDir.deleteSync(recursive: true);
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MapSearchScreen(
          regions: [county, region],
          near: _here,
          units: UnitSystem.imperial,
          areaOf: (r) => identical(r, region) ? 'South East' : null,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Pit Toilet');
    await tester.pump(const Duration(milliseconds: 200));
    for (var i = 0; i < 200 && find.byType(ListTile).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }

    final rows = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    final subtitles = [
      for (final r in rows)
        if ((r.title! as Text).data == 'Pit Toilet')
          ((r.subtitle! as Text).data ??
                  (r.subtitle! as Text).textSpan!.toPlainText())
              .split('\n')
              .first,
    ];
    expect(subtitles, ['Ouray, Hampshire']);
  });

  // Places check 2026-12-16: a town on a border, in both provinces' files,
  // was listed twice, each time with its file's province ("Churchill,
  // Nunavut").
  testWidgets('a town on a border is shown once, in the state or province '
      'its point is in', (tester) async {
    // Real points from the Canada files.
    final files = {
      'Alberta': [('place=city', 'Lloydminster', 53.279995, -110.00885)],
      'Saskatchewan': [
        ('place=city', 'Lloydminster', 53.2783333, -110.005),
        ('place=town', 'Creighton', 54.7449167, -101.9088396),
      ],
      // Its Churchill is on the shore, where the states file has sea.
      'Manitoba': [
        ('place=town', 'Churchill', 58.769268, -94.1729517),
        ('place=town', 'Creighton', 54.7536111, -101.8986111),
      ],
      'Nunavut': [('place=town', 'Churchill', 58.7722512, -94.1647277)],
      'Ontario': [('place=town', 'Fort Covington', 44.9891667, -74.4947222)],
    };
    final dirs = <Directory>[];
    final regions = <PoiRegion, String>{};
    for (final MapEntry(key: area, value: towns) in files.entries) {
      final dir = Directory.systemTemp.createTempSync('map_search');
      dirs.add(dir);
      regions[(await tester.runAsync(() => _towns(dir, towns)))!] = area;
    }
    addTearDown(() async {
      for (final r in regions.keys) {
        await tester.runAsync(r.close);
      }
      for (final d in dirs) {
        d.deleteSync(recursive: true);
      }
    });
    final states = WorldPlacesService(
      load: () async => WorldPlaces.parse(
        File('packages/traxmap/assets/world/states.bin').readAsBytesSync(),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MapSearchScreen(
          regions: regions.keys.toList(),
          near: _here,
          units: UnitSystem.imperial,
          areaOf: (r) => regions[r],
          states: states,
        ),
      ),
    );

    Future<List<String>> where(String text) async {
      await tester.enterText(find.byType(TextField), '');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 200));
      for (
        var i = 0;
        i < 200 && find.byType(ListTile).evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }
      return [
        for (final r in tester.widgetList<ListTile>(find.byType(ListTile)))
          if ((r.title! as Text).data == text)
            (r.subtitle! as Text).textSpan!.toPlainText().split('\n').first,
      ]..sort();
    }

    expect(await where('Lloydminster'), ['Alberta']);
    expect(await where('Churchill'), ['Manitoba']);
    expect(await where('Fort Covington'), ['New York']);
    // Each of the two points is in its own file's province: two rows that
    // say which.
    expect(await where('Creighton'), ['Manitoba', 'Saskatchewan']);
  });

  testWidgets('a spring says it may be dry or unsafe, in the list and on '
      'its sheet', (tester) async {
    final dir = Directory.systemTemp.createTempSync('map_search');
    final region = (await tester.runAsync(() => _region(dir)))!;
    addTearDown(() async {
      await tester.runAsync(region.close);
      dir.deleteSync(recursive: true);
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MapSearchScreen(
          regions: [region],
          near: _here,
          units: UnitSystem.imperial,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'cold spring');
    await tester.pump(const Duration(milliseconds: 200));
    for (var i = 0; i < 200 && find.byType(ListTile).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }
    const caveat = 'May be dry or unsafe';
    final row = tester.widget<ListTile>(find.byType(ListTile).first);
    expect(
      (row.subtitle! as Text).textSpan!.toPlainText(),
      'Ouray\nSpring · 0.5 mi N\n$caveat',
    );

    final detail = (await tester.runAsync(() => region.detail(4)))!;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PlaceSheet(
            detail: detail,
            format: CoordFormat.decimalDegrees,
            units: UnitSystem.imperial,
            onRoute: null,
          ),
        ),
      ),
    );
    expect(find.text(caveat), findsOneWidget);
  });

  testWidgets('a place, scrolled to the end, clears the navigation bar', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(bottom: 144);
    tester.view.physicalSize = const Size(1200, 600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PlaceSheet(
            detail: const PlaceDetail(
              PlaceData(
                id: 1,
                kind: 'natural=spring',
                name: 'Cold Spring',
                lat: 38.02,
                lon: -107.67,
                sources: 'osm',
                rank: 0,
              ),
              null,
              null,
            ),
            format: CoordFormat.decimalDegrees,
            units: UnitSystem.imperial,
            onRoute: () {},
          ),
        ),
      ),
    );
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(scroll.position.maxScrollExtent, greaterThan(0));
    scroll.position.jumpTo(scroll.position.maxScrollExtent);
    await tester.pump();
    final ratio = tester.view.devicePixelRatio;
    final screen = tester.view.physicalSize.height / ratio;
    final last = tester.getRect(find.text('Route here'));
    expect(last.bottom, lessThanOrEqualTo(screen - 144 / ratio));
  });

  testWidgets('a drinking-water tap may be turned off; a hot spring and '
      'other kinds carry nothing', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            l10n = context.l10n;
            return const SizedBox();
          },
        ),
      ),
    );
    const tap = 'May be turned off';
    expect(poiKindCaveat(l10n, 'amenity=drinking_water'), tap);
    expect(poiKindCaveat(l10n, 'amenity=water_point'), tap);
    expect(poiKindCaveat(l10n, 'natural=hot_spring'), isNull);
    expect(poiKindCaveat(l10n, 'amenity=toilets'), isNull);
  });
}
