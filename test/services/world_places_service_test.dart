import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/trex_places.dart';
import 'package:meshtrax/services/world_places_service.dart';
import 'package:traxmap/core.dart' show LatLng, WorldPlaces;
import 'package:traxtrex/traxtrex.dart';

void main() {
  // The file that comes with the maps.
  WorldPlaces bundled() => WorldPlaces.parse(
    File('packages/traxmap/assets/world/states.bin').readAsBytesSync(),
  );

  test(
    'the places are read when first asked for, and listeners hear',
    () async {
      var reads = 0;
      final service = WorldPlacesService(
        load: () async {
          reads++;
          return bundled();
        },
      );
      var heard = 0;
      service.addListener(() => heard++);
      expect(reads, 0);
      expect(service.places, isNull);
      expect(service.places, isNull);
      await pumpEventQueue();
      expect((reads, heard), (1, 1));
      expect(service.places, isNotNull);
    },
  );

  test('a read that failed is tried again when next asked for', () async {
    var reads = 0;
    final service = WorldPlacesService(
      load: () async {
        if (++reads == 1) throw const FormatException('not a places file');
        return bundled();
      },
    );
    expect(service.places, isNull);
    await pumpEventQueue();
    expect(service.places, isNull, reason: 'asked again: read again');
    await pumpEventQueue();
    expect(reads, 2);
    expect(service.places, isNotNull);
  });

  test('a point is in the state or province its download region is named '
      'for, in the United States, Canada and Mexico only', () async {
    final service = WorldPlacesService(load: () async => bundled());
    expect(service.stateAt(47.6, -122.33), isNull, reason: 'not read yet');
    await pumpEventQueue();
    expect(
      [
        // Seattle, and the city of Washington.
        service.stateAt(47.6, -122.33),
        service.stateAt(38.9, -77.03),
        // The Saskatchewan file's Lloydminster, and the Ontario file's Fort
        // Covington.
        service.stateAt(53.2783, -110.005),
        service.stateAt(44.9892, -74.4947),
        // Mexico City's Zócalo, Nezahualcóyotl, and a reef off Yucatán.
        service.stateAt(19.43, -99.13),
        service.stateAt(19.40, -99.02),
        service.stateAt(22.45, -89.65),
        // Winchester, England, and the Pacific.
        service.stateAt(51.06, -1.31),
        service.stateAt(20, -150),
      ],
      [
        'Washington',
        'District of Columbia',
        'Alberta',
        'New York',
        'Mexico City',
        'State of Mexico',
        null,
        null,
        null,
      ],
    );
  });

  test('a Trex is named by the states it passes through', () {
    final places = bundled();
    String of(List<TrailPoint> points) =>
        trexPlacesText(places, TrexLine([points]));
    expect(
      of(const [(lat: 36.40, lon: -116.80), (lat: 36.60, lon: -117.10)]),
      'California',
    );
    // Death Valley over the state line to Beatty.
    expect(
      of(const [(lat: 36.60, lon: -117.10), (lat: 36.91, lon: -116.76)]),
      'California • Nevada',
    );
    // Where the file has the state line, going east along 36.3° north.
    var west = -117.0, east = -116.0;
    while (east - west > 1e-5) {
      final mid = (west + east) / 2;
      if (places.at(LatLng(36.3, mid))!.name == 'California') {
        west = mid;
      } else {
        east = mid;
      }
    }
    // 300 m over it isn't enough to say Nevada; 3 km is.
    const perKm = 1 / 89.7;
    expect(
      of([(lat: 36.3, lon: west - 0.2), (lat: 36.3, lon: east + 0.3 * perKm)]),
      'California',
    );
    expect(
      of([(lat: 36.3, lon: west - 0.2), (lat: 36.3, lon: east + 3 * perKm)]),
      'California • Nevada',
    );
    expect(of(const [(lat: 20, lon: -150), (lat: 20.1, lon: -150)]), '');
  });

  test('over a border, each state says its country', () {
    expect(
      trexPlacesText(
        bundled(),
        TrexLine([
          const [
            (lat: 32.70, lon: -116.60),
            (lat: 32.60, lon: -116.62),
            (lat: 32.45, lon: -116.60),
          ],
        ]),
      ),
      'California USA • Baja California MX',
    );
  });
}
