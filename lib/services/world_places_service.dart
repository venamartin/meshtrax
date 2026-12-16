import 'package:flutter/foundation.dart';
import 'package:traxmap/traxmap.dart'
    show LatLng, WorldPlace, WorldPlaces, loadBundledPlaces;

import '../utils/app_logger.dart';

/// The world's states and provinces that come with the maps (traxmap's
/// `assets/world/states.bin`), for any part of the app that wants to say
/// which state or country a point or a line is in. Read when first asked
/// for.
class WorldPlacesService extends ChangeNotifier {
  WorldPlacesService({Future<WorldPlaces> Function()? load})
    : _load = load ?? loadBundledPlaces;

  final Future<WorldPlaces> Function() _load;
  WorldPlaces? _places;
  var _loading = false;

  /// Null until they are read, which listeners hear of. A read that
  /// failed is tried again the next time they are asked for.
  WorldPlaces? get places {
    if (_places == null && !_loading) {
      _loading = true;
      _load().then(
        (places) {
          _places = places;
          notifyListeners();
        },
        onError: (Object e) {
          _loading = false;
          appLogger.warn('The states file could not be read: $e', tag: 'Maps');
        },
      );
    }
    return _places;
  }

  /// The state or province [lat], [lon] is in, by the name of its download
  /// region: in the United States, Canada and Mexico, where a file's area
  /// is a state too (in Britain it is a region or a nation). Null
  /// elsewhere, at sea, between two outlines, and until the places are
  /// read.
  String? stateAt(double lat, double lon) =>
      switch (places?.at(LatLng(lat, lon))) {
        // The file names the two capital districts by their cities, and an
        // island off Yucatán "Mexico" too.
        WorldPlace(countryCode: 'USA', name: 'Washington') when lon > -100 =>
          'District of Columbia',
        WorldPlace(countryCode: 'MX', name: 'Mexico') =>
          lon < -95 ? 'Mexico City' : null,
        WorldPlace(countryCode: 'USA' || 'CA' || 'MX', :final name) => name,
        _ => null,
      };
}
