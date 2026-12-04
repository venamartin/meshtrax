import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:traxlos/traxlos.dart' show LineHeights;
import 'package:traxtrex/traxtrex.dart';
import 'package:uuid/uuid.dart';

import '../models/trex.dart';
import '../storage/app_database.dart';
import '../storage/prefs_manager.dart';

/// What an import kept.
typedef TrexAdded = ({List<Trex> added, int duplicates});

/// Every Trex on this phone, and which one is followed. Kept in the
/// database (`TrexRows`, `TrexWaypointRows`); all of them are held in
/// memory, as they're small (8 bytes a point).
class TrexStore extends ChangeNotifier {
  TrexStore({AppDatabase? db, DateTime Function()? clock})
    : _dbOverride = db,
      _clock = clock ?? DateTime.now;

  final AppDatabase? _dbOverride;
  final DateTime Function() _clock;
  AppDatabase get _db => _dbOverride ?? AppDatabase.instance;

  static const _activeKey = 'trex_active_id';
  static const _reversedKey = 'trex_active_reversed';

  List<Trex> _all = const [];
  bool _loaded = false;
  String? _activeId;
  var _activeReversed = false;

  /// Newest first.
  List<Trex> get all => _all;
  bool get loaded => _loaded;

  Trex? byId(String id) {
    for (final t in _all) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// The Trex being followed: drawn bold, kept on the map.
  Trex? get active => _activeId == null ? null : byId(_activeId!);

  /// The followed Trex is followed from its end.
  bool get activeReversed => _activeReversed;

  Future<void> load() async {
    final rows = await (_db.select(
      _db.trexRows,
    )..orderBy([(r) => OrderingTerm.desc(r.createdAtMs)])).get();
    final points = await (_db.select(
      _db.trexWaypointRows,
    )..orderBy([(r) => OrderingTerm.asc(r.alongM)])).get();
    final byTrex = <String, List<TrexWaypointRow>>{};
    for (final w in points) {
      (byTrex[w.trexId] ??= []).add(w);
    }
    _all = [for (final r in rows) ?_fromRow(r, byTrex[r.id] ?? const [])];
    try {
      _activeId = PrefsManager.instance.getString(_activeKey);
      _activeReversed = PrefsManager.instance.getBool(_reversedKey) ?? false;
    } on StateError {
      _activeId = null;
    }
    _loaded = true;
    notifyListeners();
  }

  /// Keeps [drafts] as Trex, skipping any with the same name and line as
  /// one already kept, each in the next colour.
  Future<TrexAdded> addDrafts(
    List<TrexDraft> drafts, {
    required TrexSource source,
  }) async {
    final now = _clock();
    final added = <Trex>[];
    var duplicates = 0;
    final kept = {for (final t in _all) _sameKey(t.name, t.line)};
    var colour = _all.length;
    await _db.transaction(() async {
      for (final d in drafts) {
        final key = _sameKey(d.name, d.line);
        if (!kept.add(key)) {
          duplicates++;
          continue;
        }
        final trex = Trex(
          id: const Uuid().v4(),
          name: d.name,
          notes: d.notes ?? '',
          colour: trexColours[colour++ % trexColours.length],
          source: source,
          sourceText: d.sourceText,
          straight: d.straight,
          line: d.line,
          // Drafts of one import keep their file order, a millisecond
          // apart (the database keeps milliseconds).
          createdAt: now.add(Duration(milliseconds: added.length)),
          waypoints: [
            for (final w in d.waypoints)
              TrexWaypoint(
                position: w.position,
                alongM: w.alongM,
                offM: w.offM,
                name: w.name ?? '',
                note: w.note ?? '',
                symbol: w.symbol ?? '',
              ),
          ],
        );
        await _insert(trex);
        added.add(trex);
      }
    });
    _all = [...added.reversed, ..._all];
    notifyListeners();
    return (added: added, duplicates: duplicates);
  }

  Future<void> _insert(Trex t) async {
    final b = t.bounds;
    final ms = t.createdAt.microsecondsSinceEpoch ~/ 1000;
    await _db
        .into(_db.trexRows)
        .insert(
          TrexRowsCompanion.insert(
            id: t.id,
            name: t.name,
            notes: Value(t.notes),
            colour: t.colour,
            source: t.source.name,
            sourceText: Value(t.sourceText),
            straight: Value(t.straight),
            line: t.line.encode(),
            lengthM: t.lengthM,
            minLat: b.minLat,
            minLon: b.minLon,
            maxLat: b.maxLat,
            maxLon: b.maxLon,
            createdAtMs: ms,
            updatedAtMs: ms,
          ),
        );
    for (final w in t.waypoints) {
      await _db
          .into(_db.trexWaypointRows)
          .insert(
            TrexWaypointRowsCompanion.insert(
              trexId: t.id,
              name: Value(w.name),
              note: Value(w.note),
              symbol: Value(w.symbol),
              lat: w.position.lat,
              lon: w.position.lon,
              alongM: w.alongM,
              offM: w.offM,
            ),
          );
    }
  }

  Future<void> rename(String id, String name) => _update(
    id,
    TrexRowsCompanion(name: Value(name.trim())),
    (t) => _copy(t, name: name.trim()),
  );

  Future<void> setColour(String id, int colour) => _update(
    id,
    TrexRowsCompanion(colour: Value(colour)),
    (t) => _copy(t, colour: colour),
  );

  /// Keeps heights worked out from the contours packs named by [from].
  Future<void> setHeights(String id, LineHeights h, String from) {
    final heights = TrexHeights(h.heights, h.stepM, h.lengthM);
    return _update(
      id,
      TrexRowsCompanion(
        heights: Value(heights.encode()),
        heightStepM: Value(h.stepM),
        climbM: Value(h.climbM),
        descentM: Value(h.descentM),
        highestM: Value(h.highestM),
        lowestM: Value(h.lowestM),
        heightsUnknownM: Value(h.unknownM),
        heightsAtLeast: Value(h.atLeast),
        heightsFrom: Value(from),
      ),
      (t) => _copy(
        t,
        heights: heights,
        climbM: h.climbM,
        descentM: h.descentM,
        highestM: h.highestM,
        lowestM: h.lowestM,
        heightsUnknownM: h.unknownM,
        heightsAtLeast: h.atLeast,
        heightsFrom: from,
      ),
    );
  }

  /// Keeps an edited line and its waypoints. The heights go, to be worked
  /// out again for the new line.
  Future<void> saveEdit(
    String id,
    TrexLine line,
    List<TrexEditWaypoint> waypoints,
  ) async {
    final t = byId(id);
    if (t == null || line.isEmpty) return;
    final placed = placeWaypoints(line, waypoints);
    final b = line.bounds;
    await _db.transaction(() async {
      await (_db.update(_db.trexRows)..where((r) => r.id.equals(id))).write(
        TrexRowsCompanion(
          line: Value(line.encode()),
          lengthM: Value(line.lengthM),
          minLat: Value(b.minLat),
          minLon: Value(b.minLon),
          maxLat: Value(b.maxLat),
          maxLon: Value(b.maxLon),
          heights: const Value(null),
          climbM: const Value(null),
          descentM: const Value(null),
          highestM: const Value(null),
          lowestM: const Value(null),
          heightsUnknownM: const Value(null),
          heightsAtLeast: const Value(false),
          heightsFrom: const Value(''),
          updatedAtMs: Value(_clock().millisecondsSinceEpoch),
        ),
      );
      await (_db.delete(
        _db.trexWaypointRows,
      )..where((w) => w.trexId.equals(id))).go();
      for (final w in placed) {
        await _db
            .into(_db.trexWaypointRows)
            .insert(
              TrexWaypointRowsCompanion.insert(
                trexId: id,
                name: Value(w.name ?? ''),
                note: Value(w.note ?? ''),
                symbol: Value(w.symbol ?? ''),
                lat: w.position.lat,
                lon: w.position.lon,
                alongM: w.alongM,
                offM: w.offM,
              ),
            );
      }
    });
    final edited = Trex(
      id: t.id,
      name: t.name,
      notes: t.notes,
      colour: t.colour,
      source: t.source,
      sourceText: t.sourceText,
      straight: t.straight,
      line: line,
      createdAt: t.createdAt,
      waypoints: [
        for (final w in placed)
          TrexWaypoint(
            position: w.position,
            alongM: w.alongM,
            offM: w.offM,
            name: w.name ?? '',
            note: w.note ?? '',
            symbol: w.symbol ?? '',
          ),
      ],
    );
    _all = [for (final x in _all) x.id == id ? edited : x];
    notifyListeners();
  }

  /// A new Trex from [line]: a split-off part, or a saved TRAX track.
  Future<Trex?> addLine(
    String name,
    TrexLine line,
    List<TrexEditWaypoint> waypoints, {
    required TrexSource source,
    String notes = '',
    String sourceText = '',
  }) async {
    if (line.isEmpty) return null;
    final r = await addDrafts([
      TrexDraft(
        name: name,
        notes: notes,
        line: line,
        straight: false,
        sourceText: sourceText,
        waypoints: placeWaypoints(line, waypoints),
      ),
    ], source: source);
    return r.added.isEmpty ? null : r.added.single;
  }

  /// Takes the heights away, as when no contours pack is left. [from]
  /// marks them as tried with those packs, so a sum that failed isn't
  /// tried again until the packs change.
  Future<void> clearHeights(String id, {String from = ''}) => _update(
    id,
    TrexRowsCompanion(
      heights: const Value(null),
      climbM: const Value(null),
      descentM: const Value(null),
      highestM: const Value(null),
      lowestM: const Value(null),
      heightsUnknownM: const Value(null),
      heightsAtLeast: const Value(false),
      heightsFrom: Value(from),
    ),
    (t) => Trex(
      id: t.id,
      name: t.name,
      notes: t.notes,
      colour: t.colour,
      source: t.source,
      sourceText: t.sourceText,
      straight: t.straight,
      line: t.line,
      createdAt: t.createdAt,
      heightsFrom: from,
      waypoints: t.waypoints,
    ),
  );

  String? _showId;

  /// Asks the map to show the Trex [id] with its sheet: the Trex list's
  /// Show on map.
  void show(String id) {
    _showId = id;
    notifyListeners();
  }

  /// The Trex a map was asked to show, once.
  String? takeShow() {
    final id = _showId;
    _showId = null;
    return id;
  }

  Future<void> delete(Iterable<String> ids) async {
    final gone = ids.toSet();
    if (gone.isEmpty) return;
    await _db.transaction(() async {
      await (_db.delete(
        _db.trexWaypointRows,
      )..where((w) => w.trexId.isIn(gone))).go();
      await (_db.delete(_db.trexRows)..where((r) => r.id.isIn(gone))).go();
    });
    _all = [
      for (final t in _all)
        if (!gone.contains(t.id)) t,
    ];
    if (gone.contains(_activeId)) await follow(null);
    notifyListeners();
  }

  /// Follows [id], from its end when [reversed]; stops following with
  /// null.
  Future<void> follow(String? id, {bool reversed = false}) async {
    _activeId = id;
    _activeReversed = id != null && reversed;
    try {
      if (id == null) {
        await PrefsManager.instance.remove(_activeKey);
        await PrefsManager.instance.remove(_reversedKey);
      } else {
        await PrefsManager.instance.setString(_activeKey, id);
        await PrefsManager.instance.setBool(_reversedKey, _activeReversed);
      }
    } on StateError {
      // Preferences not loaded (a test): kept for this run only.
    }
    notifyListeners();
  }

  Future<void> _update(
    String id,
    TrexRowsCompanion change,
    Trex Function(Trex) apply,
  ) async {
    final ms = _clock().millisecondsSinceEpoch;
    await (_db.update(_db.trexRows)..where((r) => r.id.equals(id))).write(
      change.copyWith(updatedAtMs: Value(ms)),
    );
    _all = [for (final t in _all) t.id == id ? apply(t) : t];
    notifyListeners();
  }

  /// Same name and same line: the same Trex imported again.
  /// The kept Trex with this name and line, as a share saved before.
  Trex? findSame(String name, TrexLine line) {
    final key = _sameKey(name, line);
    for (final t in _all) {
      if (_sameKey(t.name, t.line) == key) return t;
    }
    return null;
  }

  static String _sameKey(String name, TrexLine line) =>
      '${name.trim().toLowerCase()}\u0000${String.fromCharCodes(line.encode())}';

  Trex? _fromRow(TrexRow r, List<TrexWaypointRow> points) {
    final TrexLine line;
    try {
      line = TrexLine.decode(r.line);
    } on FormatException {
      return null;
    }
    if (line.isEmpty) return null;
    return Trex(
      id: r.id,
      name: r.name,
      notes: r.notes,
      colour: r.colour,
      source: TrexSource.values.asNameMap()[r.source] ?? TrexSource.gpx,
      sourceText: r.sourceText,
      straight: r.straight,
      line: line,
      createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAtMs),
      heights: r.heights == null
          ? null
          : TrexHeights.decode(r.heights!, r.heightStepM, line.lengthM),
      climbM: r.climbM,
      descentM: r.descentM,
      highestM: r.highestM,
      lowestM: r.lowestM,
      heightsUnknownM: r.heightsUnknownM,
      heightsAtLeast: r.heightsAtLeast,
      heightsFrom: r.heightsFrom,
      waypoints: [
        for (final w in points)
          TrexWaypoint(
            position: (lat: w.lat, lon: w.lon),
            alongM: w.alongM,
            offM: w.offM,
            name: w.name,
            note: w.note,
            symbol: w.symbol,
          ),
      ],
    );
  }

  static Trex _copy(
    Trex t, {
    String? name,
    int? colour,
    TrexHeights? heights,
    double? climbM,
    double? descentM,
    double? highestM,
    double? lowestM,
    double? heightsUnknownM,
    bool? heightsAtLeast,
    String? heightsFrom,
  }) => Trex(
    id: t.id,
    name: name ?? t.name,
    notes: t.notes,
    colour: colour ?? t.colour,
    source: t.source,
    sourceText: t.sourceText,
    straight: t.straight,
    line: t.line,
    createdAt: t.createdAt,
    heights: heights ?? t.heights,
    climbM: climbM ?? t.climbM,
    descentM: descentM ?? t.descentM,
    highestM: highestM ?? t.highestM,
    lowestM: lowestM ?? t.lowestM,
    heightsUnknownM: heightsUnknownM ?? t.heightsUnknownM,
    heightsAtLeast: heightsAtLeast ?? t.heightsAtLeast,
    heightsFrom: heightsFrom ?? t.heightsFrom,
    waypoints: t.waypoints,
  );
}
