import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';
import 'package:traxpoi/traxpoi.dart';

/// Builds files from the schema the way traxmapmaker's build does: run the
/// schema file, fill the tables, index the names, stamp the version.
File buildPoints(Directory dir, String name) {
  final file = File('${dir.path}/$name');
  final db = sqlite3.open(file.path);
  db.execute(File('lib/src/db/points_schema.drift').readAsStringSync());
  db.execute("INSERT INTO meta VALUES ('build', '2026102502')");
  const places = [
    (1, 'historic=mine', 'Camp Bird Mine', 37.9706, -107.7253, 1),
    (2, 'natural=peak', 'Mount Sneffels', 38.0038, -107.7923, 1),
    (3, 'mountain_pass=yes', 'Imogene Pass', 37.9314, -107.7342, 1),
    (4, 'natural=peak', 'Castle Rock', 37.9000, -107.7000, 0),
    (5, 'natural=peak', 'Castle Rock', 39.3722, -104.8561, 0),
    (6, 'waterway=waterfall', 'Bear Creek Falls', 38.0045, -107.6626, 0),
    (7, 'waterway=waterfall', 'Box Cañon Falls', 38.0179, -107.6727, 1),
    (8, 'natural=spring', '', 37.9800, -107.7100, 0),
    (9, 'historic=yes', 'Beaumont Hotel', 38.0222, -107.6712, 2),
  ];
  for (final (id, kind, name, lat, lon, rank) in places) {
    db.execute(
      'INSERT INTO place (id, kind, name, lat, lon, sources, rank) '
      "VALUES (?, ?, ?, ?, ?, 'osm', ?)",
      [id, kind, name, lat, lon, rank],
    );
    db.execute('INSERT INTO place_area VALUES (?, ?, ?, ?, ?)', [
      id,
      lat,
      lat,
      lon,
      lon,
    ]);
  }
  const features = [
    (1, 'place=town', 'Ouray', 38.0228, -107.6714),
    (2, 'waterway=river', 'Uncompahgre River', 38.0300, -107.6750),
    (3, 'natural=valley', 'Yankee Boy Basin', 37.9930, -107.7700),
    (4, 'highway=road', 'Cedar Lane', 38.0260, -107.6690),
    (5, 'highway=road', 'Main Street', 38.0227, -107.6712),
    // Matches "cedar lane ouray" loosely, word by word; far from Ouray.
    (6, 'highway=road', 'Murray Cider Lane', 38.8339, -104.8214),
    // Closer to Bear Creek Falls than Ouray is, but only a hamlet.
    (7, 'place=hamlet', 'Ironton', 38.0050, -107.6630),
    // The only place 16 km from Castle Rock.
    (8, 'place=hamlet', 'Larkspur', 39.2286, -104.8872),
    (9, 'highway=road', 'Highway 550', 38.0150, -107.6700),
    // New Westminster's, across the country from Montreal's.
    (10, 'highway=road', 'Sherbrooke Street', 49.2100, -122.9100),
  ];
  for (final (id, kind, name, lat, lon) in features) {
    db.execute(
      'INSERT INTO feature (id, kind, name, lat, lon) '
      'VALUES (?, ?, ?, ?, ?)',
      [id, kind, name, lat, lon],
    );
  }
  var nameId = 0;
  void addName(int? placeId, int? featureId, String name, String role) =>
      db.execute('INSERT INTO name VALUES (?, ?, ?, ?, ?, ?)', [
        ++nameId,
        placeId,
        featureId,
        name,
        normalizeName(name, NameRules.places),
        role,
      ]);
  for (final p in places) {
    if (p.$3.isNotEmpty) addName(p.$1, null, p.$3, 'main');
  }
  for (final f in features) {
    addName(null, f.$1, f.$3, 'main');
  }
  addName(2, null, 'Mount Sneffels (Colorado)', 'redirect');
  addName(9, null, 'Beaumont Hotel (Ouray, CO)', 'redirect');
  db.execute("INSERT INTO name_search (name_search) VALUES ('rebuild')");
  db.execute(
    "INSERT INTO wiki VALUES (1, 'Camp Bird Mine', 'A gold mine near Ouray.')",
  );
  db.execute('INSERT INTO photo VALUES (1, ?, 219, 320, ?, ?, ?, NULL)', [
    [0x52, 0x49, 0x46, 0x46],
    'Camp_Bird.jpg',
    'A. Photographer',
    'CC BY 3.0',
  ]);
  db.execute('PRAGMA user_version = 1');
  db.close();
  return file;
}

File buildAddresses(Directory dir, [String name = 'addresses.sqlite']) {
  final file = File('${dir.path}/$name');
  final db = sqlite3.open(file.path);
  db.execute(File('lib/src/db/addresses_schema.drift').readAsStringSync());
  for (final (id, name, city, zip) in [
    (1, 'Main Street', 'Ouray', '81427'),
    (2, 'Second Street', 'Ouray', '81427'),
    (3, 'Fifth Street', null, null),
    (4, 'Main Street', 'Telluride', '81435'),
    (5, 'Cider Lane', 'Telluride', '81435'),
    (6, 'Elm Close', 'Ashford', 'TN23 9ZZ'),
    (7, 'Elm Close', 'Bath', 'BA1 2ZZ'),
    (8, 'High Road', 'London', 'SW12 9ZZ'),
    (9, 'Calle Durango', 'Celaya', '38000'),
    (10, 'Avenida 5 de Mayo', 'Celaya', '38000'),
    (11, 'Calle 31', 'Nezahualcóyotl', '57000'),
    (12, 'Rue Sherbrooke Ouest', 'Montréal', 'H3A 1G5'),
    (13, 'Sherbrooke Street West', 'Westmount', 'H3Z 1A1'),
    (14, 'Highway 550', 'Ouray', '81427'),
  ]) {
    db.execute('INSERT INTO street VALUES (?, ?, ?, ?, ?)', [
      id,
      name,
      normalizeName(name, NameRules.addresses),
      city,
      zip,
    ]);
  }
  db.execute('INSERT INTO address VALUES (1, 1, ?, NULL, 38.0227, -107.6712)', [
    '612',
  ]);
  db.execute('INSERT INTO address VALUES (2, 2, ?, NULL, 38.0240, -107.6720)', [
    '320',
  ]);
  db.execute('INSERT INTO address VALUES (3, 3, ?, NULL, 38.0250, -107.6700)', [
    '607',
  ]);
  db.execute('INSERT INTO address VALUES (4, 4, ?, NULL, 37.9375, -107.8123)', [
    '612',
  ]);
  db.execute('INSERT INTO address VALUES (5, 5, ?, NULL, 37.9380, -107.8100)', [
    '14',
  ]);
  db.execute('INSERT INTO address VALUES (6, 6, ?, NULL, 51.1400, 0.8700)', [
    '10',
  ]);
  db.execute('INSERT INTO address VALUES (7, 7, ?, NULL, 51.3800, -2.3600)', [
    '10',
  ]);
  for (final (id, number) in [(8, '137-139'), (9, '2-8'), (10, '20')]) {
    db.execute('INSERT INTO address VALUES (?, 8, ?, NULL, 51.4500, -0.1500)', [
      id,
      number,
    ]);
  }
  for (final (id, street, number, lat, lon) in [
    (11, 9, '235', 20.5230, -100.8150),
    (12, 9, '31', 20.5240, -100.8160),
    (13, 10, '12', 20.5200, -100.8100),
    (14, 10, '5', 20.5210, -100.8110),
    (15, 11, '151', 19.4000, -99.0150),
    (16, 12, '1001', 45.5040, -73.5770),
    (17, 13, '4000', 45.4860, -73.5880),
    (18, 14, '1', 38.0150, -107.6700),
  ]) {
    db.execute('INSERT INTO address VALUES (?, ?, ?, NULL, ?, ?)', [
      id,
      street,
      number,
      lat,
      lon,
    ]);
  }
  db.execute("INSERT INTO street_search (street_search) VALUES ('rebuild')");
  db.execute('PRAGMA user_version = 1');
  db.close();
  return file;
}

void main() {
  // One database per region file is intended.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  late PoiRegion region;
  const ouray = GeoPoint(38.0228, -107.6714);

  setUp(() {
    dir = Directory.systemTemp.createTempSync('traxpoi');
    region = PoiRegion.open(
      points: buildPoints(dir, 'points.sqlite'),
      addresses: buildAddresses(dir),
    );
  });
  tearDown(() async {
    await region.close();
    dir.deleteSync(recursive: true);
  });

  Future<String?> top(String query, {GeoPoint? near}) async =>
      (await region.searchNames(query, near: near)).firstOrNull?.name;

  test('finds places despite typos', () async {
    expect(await top('Camp Brd Mine'), 'Camp Bird Mine');
    expect(await top('mt sneffles'), 'Mount Sneffels');
    expect(await top('imogine pass'), 'Imogene Pass');
  });

  test('accents and abbreviations do not matter', () async {
    expect(await top('box canon falls'), 'Box Cañon Falls');
    expect(await top('Bear Ck Falls'), 'Bear Creek Falls');
  });

  test('a word still being typed matches the start of a name', () async {
    expect(await top('imog'), 'Imogene Pass');
    expect(await top('im'), 'Imogene Pass');
  });

  test('search-only names are found', () async {
    final r = (await region.searchNames('ouray')).first;
    expect(
      (r.name, r.type, r.kind),
      ('Ouray', ResultType.feature, 'place=town'),
    );
    expect(await top('yankee boy'), 'Yankee Boy Basin');
  });

  test('alternate names lead to the place', () async {
    final r = await region.searchNames('sneffels colorado');
    expect(r.first.name, 'Mount Sneffels');
    expect(r.where((x) => x.name == 'Mount Sneffels'), hasLength(1));
  });

  test('the nearer of two equal matches comes first', () async {
    final r = await region.searchNames('castle rock', near: ouray);
    expect(r.first.point.lat, 37.9);
    expect(r[1].point.lat, 39.3722);
    expect(r.first.km, lessThan(20));
  });

  test('nothing for words that match no name', () async {
    expect(await region.searchNames('zzzz qqqq'), isEmpty);
  });

  test('an unnamed place is never a search result', () async {
    final r = await region.searchNames('spring');
    expect(r.where((x) => x.id == 8 && x.type == ResultType.place), isEmpty);
  });

  test(
    'the town typed exactly beats a notable place that mentions it',
    () async {
      final r = await region.searchNames('ouray', near: ouray);
      expect(r.first.name, 'Ouray');
      expect(r.map((x) => x.name), contains('Beaumont Hotel'));
    },
  );

  test('a name typed exactly is found among many that contain it', () async {
    final file = buildPoints(dir, 'many.sqlite');
    final db = sqlite3.open(file.path);
    for (var i = 1; i <= 300; i++) {
      db.execute(
        "INSERT INTO feature VALUES (?, 'highway=road', ?, 38.5, -107.5, NULL)",
        [100 + i, 'Ouray Road $i'],
      );
      db.execute(
        "INSERT INTO name (feature_id, name, norm, role) VALUES (?, ?, ?, 'main')",
        [100 + i, 'Ouray Road $i', 'ouray road $i'],
      );
    }
    db.execute("INSERT INTO name_search (name_search) VALUES ('rebuild')");
    db.close();
    final many = PoiRegion.open(points: file);
    addTearDown(many.close);
    expect((await many.searchNames('ouray', near: ouray)).first.name, 'Ouray');
  });

  test('addresses: a town typed after the street helps, never hides', () async {
    final noTown = await region.searchAddresses('607 fifth st ouray');
    expect(noTown.single.name, '607 Fifth Street');
    final twoTowns = await region.searchAddresses('612 main st telluride');
    expect(
      (twoTowns.first.name, twoTowns.first.town, twoTowns.first.postcode),
      ('612 Main Street', 'Telluride', '81435'),
    );
    expect(twoTowns, hasLength(2));
  });

  test(
    'addresses: a postcode, whole or its first half, names the place',
    () async {
      Future<String?> first(String q) async =>
          (await region.searchAddresses(q)).first.postcode;
      const bath = 'BA1 2ZZ';
      const ashford = 'TN23 9ZZ';
      expect(await first('10 Elm Cl BA1 2ZZ'), bath);
      expect(await first('10 elm close ba1'), bath);
      expect(await first('10 Elm Close TN23 9ZZ'), ashford);
      expect(await first('10 Elm Close Ashford'), ashford);
      // Typed without its space, as a phone keyboard often leaves it.
      expect(await first('10 elm close ba12zz'), bath);
      expect(await first('10 Elm Close TN239ZZ'), ashford);
    },
  );

  test('addresses: a house numbered as a range is found by each number on '
      'its side of the street', () async {
    Future<List<String>> names(String q) async => [
      for (final r in await region.searchAddresses(q)) r.name,
    ];
    expect(await names('137 High Rd London'), ['137-139 High Road']);
    expect(await names('139 High Road SW12 9ZZ'), ['137-139 High Road']);
    expect(await names('138 High Road London'), isEmpty);
    expect(await names('4 High Road London'), ['2-8 High Road']);
    expect(await names('20 High Road London'), ['20 High Road']);
    expect(await names('141 High Road London'), isEmpty);
  });

  test('each result with the town it is in or next to; a town people know '
      'beats a closer hamlet', () async {
    Future<SearchResult> first(String q) async =>
        (await searchRegions([region], q, near: ouray)).first;
    expect((await first('bear creek falls')).town, 'Ouray');
    expect((await first('cedar lane')).town, 'Ouray', reason: 'a street');
    const castleRock = GeoPoint(39.3722, -104.8561);
    expect(await region.townNear(castleRock), 'Larkspur', reason: 'no town');
    const plains = GeoPoint(40.5, -103.0);
    expect(await region.townNear(plains), isNull, reason: 'none near');
    expect((await first('ouray')).town, isNull, reason: 'a town itself');
  });

  test('addresses: exact number, street with typos', () async {
    final r = await region.searchAddresses('612 Main St Ouray', near: ouray);
    expect((r.first.name, r.first.town), ('612 Main Street', 'Ouray'));
    expect(
      (await region.searchAddresses('612 Mian Street', near: ouray)).first.id,
      1,
    );
    expect(await region.searchAddresses('999 Main St'), isEmpty);
    expect(await region.searchAddresses('Main St'), isEmpty);
  });

  test(
    'addresses: with the house not mapped, the street comes first',
    () async {
      final r = await searchRegions(
        [region],
        '14 Cedar Lane Ouray',
        near: ouray,
      );
      expect((r.first.name, r.first.kind), ('Cedar Lane', 'highway=road'));
      // The same number on a look-alike street in another town comes after.
      expect(
        r.map((x) => (x.name, x.town)),
        contains(('14 Cider Lane', 'Telluride')),
      );
    },
  );

  test(
    'addresses: a loose match with the town in does not hide the street',
    () async {
      final r = await searchRegions(
        [region],
        '14 Cedar Lane Ouray',
        near: ouray,
      );
      expect((r.first.name, r.first.kind), ('Cedar Lane', 'highway=road'));
      expect(r.map((x) => x.name), isNot(contains('Murray Cider Lane')));
    },
  );

  // Owner, 2026-12-16: Mexico writes the house number after the street,
  // and Montreal's streets are typed in English or in French.
  test('addresses: the number after the street, as Mexico writes it', () async {
    Future<String?> first(String q) async =>
        (await region.searchAddresses(q)).firstOrNull?.name;
    expect(await first('Calle Durango 235 Celaya'), '235 Calle Durango');
    expect(await first('Calle Durango #235'), '235 Calle Durango');
    expect(await first('Calle Durango No. 235, Celaya'), '235 Calle Durango');
    expect(
      await first('Durango 235 Celaya'),
      '235 Calle Durango',
      reason: 'its "Calle" left out',
    );
    expect(await first('Avenida 5 de Mayo 12'), '12 Avenida 5 de Mayo');
    expect(await first('5 de Mayo 12 Celaya'), '12 Avenida 5 de Mayo');
    expect(await first('Calle 31 151 Nezahualcóyotl'), '151 Calle 31');
    expect(await first('151 Calle 31 Neza'), '151 Calle 31');
  });

  test("addresses: a number in a road's own name is not a house", () async {
    // 1 Highway 550, 31 Calle Durango and 5 Avenida 5 de Mayo exist.
    expect(await region.searchAddresses('Highway 1'), isEmpty);
    expect(await region.searchAddresses('Calle 31'), isEmpty);
    expect(await region.searchAddresses('Calle 5 de Mayo'), isEmpty);
    final r = await searchRegions([region], 'Highway 1', near: ouray);
    expect(r.map((x) => x.name), isNot(contains('Highway 550')));
  });

  test('addresses: with the number after the street and the house not mapped, '
      'the street comes first', () async {
    final r = await searchRegions([region], 'Highway 550 99', near: ouray);
    expect((r.first.name, r.first.kind), ('Highway 550', 'highway=road'));
  });

  test("addresses: Montreal's streets in English or in French", () async {
    const montreal = GeoPoint(45.5019, -73.5674);
    Future<String?> first(String q) async =>
        (await searchRegions([region], q, near: montreal)).firstOrNull?.name;
    expect(
      await first('1001 Sherbrooke Street West Montreal'),
      '1001 Rue Sherbrooke Ouest',
    );
    expect(await first('1001 Sherbrooke St W'), '1001 Rue Sherbrooke Ouest');
    expect(
      await first('4000 rue Sherbrooke Ouest Westmount'),
      '4000 Sherbrooke Street West',
    );
  });

  test('addresses: a short word in the street keeps it among the thousands '
      'that share its longer words', () async {
    final file = File('${dir.path}/many.sqlite');
    final db = sqlite3.open(file.path);
    db.execute(File('lib/src/db/addresses_schema.drift').readAsStringSync());
    var id = 0;
    for (final town in [
      'Red Deer',
      'Lacombe',
      'Ponoka',
      'Olds',
      'Innisfail',
      'Camrose',
      'Wetaskiwin',
      'Stettler',
    ]) {
      for (var n = 10; n < 100; n++) {
        db.execute('INSERT INTO street VALUES (?, ?, ?, ?, NULL)', [
          ++id,
          '$n Street',
          '$n street',
          town,
        ]);
      }
    }
    db.execute(
      "INSERT INTO street VALUES (?, '53 Street', '53 street', 'Elk Point', "
      'NULL)',
      [++id],
    );
    db.execute(
      "INSERT INTO address VALUES (1, ?, '4806', NULL, 53.8930, -110.8970)",
      [id],
    );
    db.execute("INSERT INTO street_search (street_search) VALUES ('rebuild')");
    db.execute('PRAGMA user_version = 1');
    db.close();
    final many = PoiRegion.open(addresses: file);
    addTearDown(many.close);
    final r = await many.searchAddresses('4806 53 Street Elk Point');
    expect(
      (r.firstOrNull?.name, r.firstOrNull?.town),
      ('4806 53 Street', 'Elk Point'),
    );
  });

  test('addresses: an exact address still beats its street', () async {
    final r = await searchRegions([region], '612 Main St Ouray', near: ouray);
    expect((r.first.name, r.first.town), ('612 Main Street', 'Ouray'));
    expect(r.map((x) => x.name), contains('Main Street'));
  });

  test('places in a box, for the map icons', () async {
    final r = await region.placesIn(
      north: 38.1,
      south: 37.75,
      east: -107.45,
      west: -107.95,
    );
    expect(r.map((p) => p.id), containsAll([1, 2, 3, 4, 6, 7, 8, 9]));
    expect(r.firstWhere((p) => p.id == 8).name, '', reason: 'unnamed: an icon');
    expect(r.map((p) => p.id), isNot(contains(5)));
  });

  test('a place with its article and photo', () async {
    final d = (await region.detail(1))!;
    expect(d.place.name, 'Camp Bird Mine');
    expect(d.wiki!.summary, 'A gold mine near Ouray.');
    expect(
      (d.photo!.author, d.photo!.licence),
      ('A. Photographer', 'CC BY 3.0'),
    );
    expect((await region.detail(2))!.photo, isNull);
    expect(await region.meta('build'), '2026102502');
  });

  test('one place in two regions appears once', () async {
    final other = PoiRegion.open(points: buildPoints(dir, 'other.sqlite'));
    addTearDown(other.close);
    final r = await searchRegions([region, other], 'Camp Bird Mine');
    expect(r.where((x) => x.name == 'Camp Bird Mine'), hasLength(1));
  });

  test('one address in two regions appears once', () async {
    final file = buildAddresses(dir, 'other-addresses.sqlite');
    final db = sqlite3.open(file.path);
    db.execute('UPDATE address SET id = id + 100');
    db.close();
    final other = PoiRegion.open(addresses: file);
    addTearDown(other.close);
    final r = await searchRegions([region, other], '612 Main St Ouray');
    expect(r.where((x) => x.name == '612 Main Street'), hasLength(2));
    expect(
      r.where((x) => x.name == '612 Main Street').map((x) => x.town),
      unorderedEquals(['Ouray', 'Telluride']),
    );
  });

  // Owner, 2026-11-29: England's files cover regions now, and a row still
  // names its county ("Winchester, Hampshire"), from its own `area`.
  test("a row's county is its file's area, in files that have one", () async {
    final built = Directory('${dir.path}/area')..createSync();
    final points = buildPoints(built, 'points.sqlite');
    final addresses = buildAddresses(built);
    for (final (file, statements) in [
      (
        points,
        [
          'ALTER TABLE place ADD COLUMN area TEXT',
          'ALTER TABLE feature ADD COLUMN area TEXT',
          "UPDATE place SET area = 'Hampshire' WHERE id = 1",
          "UPDATE feature SET area = 'Wiltshire' WHERE id = 1",
        ],
      ),
      (
        addresses,
        [
          'ALTER TABLE street ADD COLUMN area TEXT',
          "UPDATE street SET area = 'Greater London' WHERE id = 8",
        ],
      ),
    ]) {
      final db = sqlite3.open(file.path);
      statements.forEach(db.execute);
      db.close();
    }
    final counties = PoiRegion.open(points: points, addresses: addresses);
    addTearDown(counties.close);
    Future<String?> areaOf(PoiRegion r, String query) async =>
        (await searchRegions([r], query)).first.area;

    expect(await areaOf(counties, 'Camp Bird Mine'), 'Hampshire');
    expect(await areaOf(counties, 'Ouray'), 'Wiltshire', reason: 'a town');
    expect(await areaOf(counties, '137 High Road'), 'Greater London');
    expect(await areaOf(counties, 'Mount Sneffels'), isNull, reason: 'NULL');
    // A file built before the column.
    expect(await areaOf(region, 'Camp Bird Mine'), isNull);
    expect(await areaOf(region, '137 High Road'), isNull);
  });

  group('kinds', () {
    const names = {
      'amenity=toilets': ['Toilets', 'toilet', 'restroom'],
      'amenity=fuel': ['Fuel', 'gas station', 'gas'],
      'amenity=fire_station': ['Fire station'],
    };

    /// The fixture plus toilets: an unnamed one near Ouray, by a picnic
    /// area and a boulder; a named one 7 km away; one named just "Toilets"
    /// 100 km away; an unnamed one 150 km away, in a park; and a notable
    /// historic place called "Toilets" 200 km away.
    Future<PoiRegion> withToilets() async {
      final file = buildPoints(dir, 'toilets.sqlite');
      final db = sqlite3.open(file.path);
      for (final (id, kind, name, lat, lon, rank) in [
        (20, 'amenity=toilets', '', 38.0240, -107.6700, 0),
        (21, 'amenity=toilets', 'Pit Toilet', 38.0700, -107.7300, 0),
        (22, 'amenity=toilets', 'Toilets', 38.9200, -107.6714, 0),
        (23, 'amenity=toilets', '', 39.3700, -107.6714, 0),
        (24, 'historic=yes', 'Toilets', 39.8200, -107.6714, 2),
        (
          25,
          'tourism=picnic_site',
          'Box Canyon Picnic Area',
          38.0242,
          -107.6700,
          0,
        ),
        (26, 'natural=stone', 'Big Rock', 38.02405, -107.6700, 0),
      ]) {
        db.execute(
          'INSERT INTO place (id, kind, name, lat, lon, sources, rank) '
          "VALUES (?, ?, ?, ?, ?, 'osm', ?)",
          [id, kind, name, lat, lon, rank],
        );
        db.execute('INSERT INTO place_area VALUES (?, ?, ?, ?, ?)', [
          id,
          lat,
          lat,
          lon,
          lon,
        ]);
        if (name.isNotEmpty) {
          db.execute(
            'INSERT INTO name (place_id, name, norm, role) '
            "VALUES (?, ?, ?, 'main')",
            [id, name, normalizeName(name, NameRules.places)],
          );
        }
      }
      db.execute(
        'INSERT INTO feature (id, kind, name, lat, lon) '
        "VALUES (30, 'leisure=park', 'Lakeside Park', 39.3715, -107.6714)",
      );
      db.execute("INSERT INTO name_search (name_search) VALUES ('rebuild')");
      db.close();
      final toilets = PoiRegion.open(points: file);
      addTearDown(toilets.close);
      return toilets;
    }

    test('a search names a kind by its label or another word for it', () {
      expect(kindsNamed('toilet', names).keys, ['amenity=toilets']);
      expect(kindsNamed('restrom', names).keys, ['amenity=toilets']);
      expect(kindsNamed('gas station', names), {'amenity=fuel': 100});
      expect(kindsNamed('mount sneffels', names), isEmpty);
      expect(kindsNamed('to', names), isEmpty, reason: 'under three letters');
    });

    test('the nearest of a kind, named or not, nearest first', () async {
      final toilets = await withToilets();
      final r = await toilets.searchKinds(
        kindsNamed('toilets', names),
        near: ouray,
        limit: 3,
      );
      expect(r.map((x) => x.id), [20, 21, 22]);
      expect(r.first.name, '', reason: 'unnamed: the app shows its kind');
      expect(r.first.km, lessThan(1));
    });

    test('a place named for its kind gets no lift over nearer ones', () async {
      final toilets = await withToilets();
      final r = await searchRegions(
        [toilets],
        'toilets',
        near: ouray,
        kinds: kindsNamed('toilets', names),
      );
      expect(
        r.take(5).map((x) => x.id),
        [20, 21, 22, 23, 24],
        reason:
            'by distance: no lift for a name typed exactly or a notable '
            'place when the search names a kind',
      );
      expect(r.where((x) => x.id == 22), hasLength(1));
    });

    test('an unnamed place says what it is next to', () async {
      final toilets = await withToilets();
      final r = await toilets.searchKinds(
        kindsNamed('toilets', names),
        near: ouray,
      );
      String? near(int id) => r.firstWhere((x) => x.id == id).near;
      expect(
        near(20),
        'Box Canyon Picnic Area',
        reason: 'a picnic area says where you are; the boulder nearer does not',
      );
      expect(near(23), 'Lakeside Park', reason: 'a park, 170 m away');
      expect(near(21), isNull, reason: 'it has a name of its own');
    });

    test('a name search alone still finds no unnamed place', () async {
      final toilets = await withToilets();
      final r = await searchRegions([toilets], 'toilets', near: ouray);
      expect(r.map((x) => x.id), isNot(contains(20)));
    });

    test("a place's type comes with it, by name or by kind", () async {
      final file = buildPoints(dir, 'worship.sqlite');
      final db = sqlite3.open(file.path);
      db.execute(
        'INSERT INTO place (id, kind, name, detail, lat, lon, sources, rank) '
        "VALUES (40, 'amenity=place_of_worship', 'St Elmo Abbey', 'Abbey', "
        "38.0230, -107.6710, 'osm', 1)",
      );
      db.execute(
        'INSERT INTO place_area VALUES (40, 38.0230, 38.0230, -107.6710, '
        '-107.6710)',
      );
      db.execute(
        'INSERT INTO name (place_id, name, norm, role) '
        "VALUES (40, 'St Elmo Abbey', ?, 'main')",
        [normalizeName('St Elmo Abbey', NameRules.places)],
      );
      db.execute("INSERT INTO name_search (name_search) VALUES ('rebuild')");
      db.close();
      final region = PoiRegion.open(points: file);
      addTearDown(region.close);
      final byName = await searchRegions([region], 'st elmo', near: ouray);
      expect(byName.first.detail, 'Abbey');
      final byKind = await region.searchKinds({
        'amenity=place_of_worship': 100,
      }, near: ouray);
      expect(byKind.single.detail, 'Abbey');
      final feature = await searchRegions([region], 'ouray', near: ouray);
      expect(feature.first.detail, isNull, reason: 'a town has no type');
    });
  });

  test('a file from a newer schema is refused', () async {
    final file = buildPoints(dir, 'newer.sqlite');
    final db = sqlite3.open(file.path)..execute('PRAGMA user_version = 2');
    db.close();
    final newer = PoiRegion.open(points: file);
    addTearDown(newer.close);
    expect(newer.searchNames('camp bird'), throwsA(anything));
  });
}
