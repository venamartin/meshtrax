import 'package:flutter/foundation.dart';
import 'package:traxmap/traxmap.dart' show WorldPlaces, loadBundledPlaces;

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
}
