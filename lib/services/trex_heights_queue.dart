import 'dart:async';

import 'package:traxlos/traxlos.dart' show Geo;

import '../models/trex.dart';
import '../utils/app_logger.dart';
import 'app_settings_service.dart';
import 'line_of_sight.dart';
import 'map_packs_service.dart';
import 'trex_store.dart';

/// Works out each Trex's heights from the installed contours packs, one at
/// a time in a line-of-sight isolate, and again whenever the packs change
/// (docs/technical/trex-plan.md, "Heights from the contours packs"). With
/// no contours pack installed a Trex has no heights, and its sheet offers
/// the download.
class TrexHeightsQueue {
  TrexHeightsQueue({
    required this._store,
    required this._maps,
    required this._settings,
    LosWorker? worker,
  }) : _worker = worker ?? LosWorker();

  final TrexStore _store;
  final MapPacksService? _maps;
  final AppSettingsService _settings;
  final LosWorker _worker;
  var _running = false;
  var _again = false;
  var _disposed = false;

  void start() {
    _store.addListener(_kick);
    _maps?.addListener(_kick);
    _kick();
  }

  void dispose() {
    _disposed = true;
    _store.removeListener(_kick);
    _maps?.removeListener(_kick);
    _worker.dispose();
  }

  void _kick() => unawaited(_run());

  /// Whether [t] is still kept with the line its heights were worked out
  /// for: an edit saved meanwhile is done again on the next pass.
  bool _sameLine(Trex t) {
    final same = identical(_store.byId(t.id)?.line, t.line);
    if (!same && _store.byId(t.id) != null) _again = true;
    return same;
  }

  /// Done when every Trex's heights match the installed packs.
  Future<void> _run() async {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        final maps = _maps;
        if (maps == null || !_store.loaded) return;
        final packs = losPacksFrom(maps, _settings.settings.unitSystem);
        final key = packs.key;
        for (final t in List.of(_store.all)) {
          if (_disposed) return;
          if (packs.isEmpty) {
            if (t.heightsFrom.isNotEmpty) await _store.clearHeights(t.id);
            continue;
          }
          if (t.heightsFrom == key) continue;
          try {
            final h = await _worker.heightsAlong(packs, [
              for (final s in t.line.segments)
                [for (final p in s) Geo(p.lat, p.lon)],
            ]);
            if (_disposed || !_sameLine(t)) continue;
            await _store.setHeights(t.id, h, key);
          } on Object catch (e) {
            appLogger.warn('Trex heights for ${t.id} failed: $e', tag: 'Trex');
            if (_sameLine(t)) await _store.clearHeights(t.id, from: key);
          }
        }
      } while (_again && !_disposed);
    } finally {
      _running = false;
    }
  }
}
