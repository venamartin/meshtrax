import 'dart:io';
import 'dart:math' show max;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:path_provider/path_provider.dart';
import 'package:traxlos/traxlos.dart' show LineHeights;
import 'package:traxtrex/traxtrex.dart';
import 'package:uuid/uuid.dart';

import '../models/trex.dart';
import '../storage/app_database.dart';
import '../storage/prefs_manager.dart';
import '../utils/app_logger.dart';

/// The Trex an import kept, how many it skipped as kept already, and how
/// many photos it brought back to those.
typedef TrexAdded = ({List<Trex> added, int duplicates, int photos});

/// Every Trex on this phone, and which one is followed. Kept in the
/// database (`TrexRows`, `TrexWaypointRows`, `TrexPhotoRows`); all of them
/// are held in memory, as they're small (8 bytes a point). Their photos'
/// pictures are files in [photoFolder] (files/trex_photos/ on Android),
/// which backups leave out (docs/technical/trex-plan.md, R6).
class TrexStore extends ChangeNotifier {
  TrexStore({
    AppDatabase? db,
    DateTime Function()? clock,
    Future<Directory> Function()? photoFolder,
  }) : _dbOverride = db,
       _clock = clock ?? DateTime.now,
       _photoFolder = photoFolder ?? _defaultPhotoFolder;

  final AppDatabase? _dbOverride;
  final DateTime Function() _clock;
  final Future<Directory> Function() _photoFolder;
  Directory? _photos;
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

  /// The transactions of this store that are open, one inside another.
  var _writing = 0;

  /// A change made inside one, which the listeners haven't heard of yet.
  var _untold = false;

  /// Listeners hear of a change only once the database has kept it. Told
  /// inside a transaction, what they do next would run as part of it, and
  /// write to it after it closed: the heights queue lost both parts'
  /// heights after a split that way (2026-12-08).
  @override
  void notifyListeners() {
    if (_writing > 0) {
      _untold = true;
      return;
    }
    super.notifyListeners();
  }

  /// Runs [writes] as one transaction: all of it kept, or none of it. When
  /// none is, what is held in memory is read from the database again, so
  /// the two can't differ.
  Future<T> _transaction<T>(Future<T> Function() writes) async {
    _writing++;
    try {
      return await _db.transaction(writes);
    } on Object {
      try {
        _all = await _read();
        _untold = true;
      } on Object catch (e) {
        appLogger.warn('Could not read the Trex again: $e', tag: 'Trex');
      }
      rethrow;
    } finally {
      if (--_writing == 0 && _untold) {
        _untold = false;
        notifyListeners();
      }
    }
  }

  /// The Trex being followed: drawn bold, kept on the map.
  Trex? get active => _activeId == null ? null : byId(_activeId!);

  /// The followed Trex is followed from its end.
  bool get activeReversed => _activeReversed;

  /// Where the pictures of Trex photos are kept, made the first time and
  /// kept out of iCloud; Android's backup rules leave it out by name.
  static Future<Directory> _defaultPhotoFolder() async {
    final dir = Directory(
      '${(await getApplicationSupportDirectory()).path}/trex_photos',
    );
    await dir.create(recursive: true);
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        await const MethodChannel('meshtrax/storage')
            .invokeMethod<void>('excludeFromBackup', dir.path);
      } on Object catch (e) {
        appLogger.warn('Could not keep Trex photos out of backups: $e');
      }
    }
    return dir;
  }

  Future<Directory> _photoDir() async => _photos ??= await _photoFolder();

  /// [p]'s picture; it may not be on this phone (a restored backup).
  /// Null until [load].
  File? photoFile(TrexPhoto p) {
    final dir = _photos;
    return dir == null ? null : File('${dir.path}/${p.file}');
  }

  /// Every Trex the database has, newest first.
  Future<List<Trex>> _read() async {
    final rows = await (_db.select(
      _db.trexRows,
    )..orderBy([(r) => OrderingTerm.desc(r.createdAtMs)])).get();
    final points = await (_db.select(
      _db.trexWaypointRows,
    )..orderBy([(r) => OrderingTerm.asc(r.alongM)])).get();
    final pictures = await (_db.select(
      _db.trexPhotoRows,
    )..orderBy([(r) => OrderingTerm.asc(r.alongM)])).get();
    final byTrex = <String, List<TrexWaypointRow>>{};
    for (final w in points) {
      (byTrex[w.trexId] ??= []).add(w);
    }
    final photosOf = <String, List<TrexPhotoRow>>{};
    for (final p in pictures) {
      (photosOf[p.trexId] ??= []).add(p);
    }
    return [
      for (final r in rows)
        ?_fromRow(r, byTrex[r.id] ?? const [], photosOf[r.id] ?? const []),
    ];
  }

  Future<void> load() async {
    final all = await _read();
    try {
      await _photoDir();
    } on Object catch (e) {
      appLogger.warn('No folder for Trex photos: $e');
    }
    _all = all;
    try {
      _activeId = PrefsManager.instance.getString(_activeKey);
      _activeReversed = PrefsManager.instance.getBool(_reversedKey) ?? false;
    } on StateError {
      _activeId = null;
    }
    _loaded = true;
    notifyListeners();
  }

  /// Keeps [drafts] as Trex, each in the next colour. One with the same
  /// name and line as one already kept is skipped, but its photos come
  /// back to that one: a backup imported after a restore.
  Future<TrexAdded> addDrafts(
    List<TrexDraft> drafts, {
    required TrexSource source,
  }) async {
    final now = _clock();
    final added = <Trex>[];
    var duplicates = 0, photos = 0;
    // A kept Trex as it is, and as its exported GPX comes back.
    final old = {
      for (final t in _all) ...{
        _sameKey(t.name, t.line): t.id,
        _sameKey(t.name, reimported(t.line)): t.id,
      },
    };
    final kept = {...old.keys};
    var colour = _all.length;
    await _transaction(() async {
      for (final d in drafts) {
        final key = _sameKey(d.name, d.line);
        if (!kept.add(key)) {
          duplicates++;
          if (old[key] case final id?) photos += await _bringBack(id, d.photos);
          continue;
        }
        final pictures = <TrexPhoto>[];
        String? cover;
        for (final p in d.photos) {
          final photo = await _savePicture(
            p.jpeg,
            p.position,
            p.alongM,
            p.offM,
            p.caption,
            at: p.time,
          );
          if (photo == null) continue;
          pictures.add(photo);
          if (p.cover) cover = photo.id;
        }
        final trex = Trex(
          id: const Uuid().v4(),
          name: d.name,
          notes: d.notes ?? '',
          colour: trexColours[colour++ % trexColours.length],
          source: source,
          sourceText: d.sourceText,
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
          photos: pictures,
          coverPhotoId: cover,
        );
        await _insert(trex);
        added.add(trex);
      }
    });
    _all = [...added.reversed, ..._all];
    notifyListeners();
    return (added: added, duplicates: duplicates, photos: photos);
  }

  /// Puts [photos] back on kept Trex [trexId]: the picture of one it has
  /// but this phone doesn't, and any it hasn't got at all. How many. A
  /// photo is the one at the same place, added at the same time when the
  /// backup says.
  Future<int> _bringBack(String trexId, List<TrexDraftPhoto> photos) async {
    var n = 0;
    final matched = <String>{};
    for (final d in photos) {
      final t = byId(trexId)!;
      final here = t.photos.where(
        (p) =>
            !matched.contains(p.id) &&
            (p.position.lat - d.position.lat).abs() < 1e-5 &&
            (p.position.lon - d.position.lon).abs() < 1e-5,
      );
      final same = d.time == null
          ? here.firstOrNull
          : here
                .where(
                  (p) =>
                      p.createdAt.difference(d.time!).abs() <
                      const Duration(seconds: 1),
                )
                .firstOrNull;
      if (same == null) {
        final p = await _savePicture(
          d.jpeg,
          d.position,
          d.alongM,
          d.offM,
          d.caption,
          at: d.time,
        );
        if (p == null) continue;
        matched.add(p.id);
        await _insertPhoto(trexId, p);
        _setPhotos(t, [...t.photos, p]);
        if (d.cover && t.coverPhotoId == null) await setCover(trexId, p.id);
        n++;
        continue;
      }
      matched.add(same.id);
      if (photoFile(same) case final f? when await f.exists()) continue;
      // A new file, so a picture shown as missing loads again.
      final file = await _writePicture(d.jpeg);
      if (file == null) continue;
      await _changePhoto(
        trexId,
        same.id,
        TrexPhotoRowsCompanion(file: Value(file)),
        (p) => p.copyWith(file: file),
      );
      n++;
    }
    return n;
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
            straight: Value(t.line.encodeStraight()),
            coverPhotoId: Value(t.coverPhotoId),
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
    for (final p in t.photos) {
      await _insertPhoto(t.id, p);
    }
  }

  Future<void> _insertPhoto(String trexId, TrexPhoto p) => _db
      .into(_db.trexPhotoRows)
      .insert(
        TrexPhotoRowsCompanion.insert(
          id: p.id,
          trexId: trexId,
          file: p.file,
          caption: Value(p.caption),
          lat: p.position.lat,
          lon: p.position.lon,
          alongM: p.alongM,
          offM: p.offM,
          createdAtMs: p.createdAt.millisecondsSinceEpoch,
        ),
      );

  /// Writes [jpeg] to the photos folder under a new name; null when it
  /// can't be written.
  Future<String?> _writePicture(Uint8List jpeg) async {
    final file = '${const Uuid().v4()}.jpg';
    try {
      await File('${(await _photoDir()).path}/$file').writeAsBytes(jpeg);
    } on Object catch (e) {
      appLogger.warn('Could not keep a Trex photo: $e');
      return null;
    }
    return file;
  }

  /// Writes [jpeg] to the photos folder: the photo, not yet on a Trex; null
  /// when it can't be written.
  Future<TrexPhoto?> _savePicture(
    Uint8List jpeg,
    TrailPoint position,
    double alongM,
    double offM,
    String caption, {
    DateTime? at,
  }) async {
    final file = await _writePicture(jpeg);
    if (file == null) return null;
    return TrexPhoto(
      id: const Uuid().v4(),
      file: file,
      position: position,
      alongM: alongM,
      offM: offM,
      createdAt: at ?? _clock(),
      caption: caption.trim(),
    );
  }

  /// Adds the photo [jpeg] to Trex [trexId], taken at [at]: placed against
  /// its line. Null when it can't be kept.
  Future<TrexPhoto?> addPhoto(
    String trexId,
    Uint8List jpeg,
    TrailPoint at, {
    String caption = '',
  }) async {
    final t = byId(trexId);
    if (t == null) return null;
    final spot = t.line.nearest(at);
    final photo = await _savePicture(jpeg, at, spot.alongM, spot.offM, caption);
    if (photo == null) return null;
    await _insertPhoto(trexId, photo);
    _setPhotos(t, [...t.photos, photo]);
    return photo;
  }

  Future<void> setPhotoCaption(String trexId, String photoId, String caption) =>
      _changePhoto(
        trexId,
        photoId,
        TrexPhotoRowsCompanion(caption: Value(caption.trim())),
        (p) => p.copyWith(caption: caption.trim()),
      );

  /// Moves photo [photoId] to [at], placed against the line again.
  Future<void> movePhoto(String trexId, String photoId, TrailPoint at) async {
    final t = byId(trexId);
    if (t == null) return;
    final spot = t.line.nearest(at);
    await _changePhoto(
      trexId,
      photoId,
      TrexPhotoRowsCompanion(
        lat: Value(at.lat),
        lon: Value(at.lon),
        alongM: Value(spot.alongM),
        offM: Value(spot.offM),
      ),
      (p) => p.copyWith(position: at, alongM: spot.alongM, offM: spot.offM),
    );
  }

  Future<void> _changePhoto(
    String trexId,
    String photoId,
    TrexPhotoRowsCompanion change,
    TrexPhoto Function(TrexPhoto) apply,
  ) async {
    final t = byId(trexId);
    if (t == null) return;
    await (_db.update(
      _db.trexPhotoRows,
    )..where((r) => r.id.equals(photoId))).write(change);
    _setPhotos(t, [for (final p in t.photos) p.id == photoId ? apply(p) : p]);
  }

  /// Takes photo [photoId] off its Trex, and its picture off the phone.
  Future<void> deletePhoto(String trexId, String photoId) async {
    final t = byId(trexId);
    if (t == null) return;
    await (_db.delete(
      _db.trexPhotoRows,
    )..where((r) => r.id.equals(photoId))).go();
    for (final p in t.photos.where((p) => p.id == photoId)) {
      await _deletePicture(p);
    }
    if (t.coverPhotoId == photoId) await setCover(trexId, null);
    final now = byId(trexId)!;
    _setPhotos(now, [
      for (final p in now.photos)
        if (p.id != photoId) p,
    ]);
  }

  Future<void> _deletePicture(TrexPhoto p) async {
    try {
      final f = photoFile(p);
      if (f != null && await f.exists()) await f.delete();
    } on Object catch (e) {
      appLogger.warn('Could not delete a Trex photo: $e');
    }
  }

  /// Shows photo [photoId] on the Trex's card; null for its line again.
  Future<void> setCover(String trexId, String? photoId) => _update(
    trexId,
    TrexRowsCompanion(coverPhotoId: Value(photoId)),
    (t) => _copy(t, coverPhotoId: () => photoId),
  );

  void _setPhotos(Trex t, List<TrexPhoto> photos) {
    photos.sort((a, b) => a.alongM.compareTo(b.alongM));
    _all = [for (final x in _all) x.id == t.id ? _copy(x, photos: photos) : x];
    notifyListeners();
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
        highestM: () => h.highestM,
        lowestM: () => h.lowestM,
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
    final photos = [
      for (final p in t.photos)
        if (line.nearest(p.position) case final spot)
          p.copyWith(alongM: spot.alongM, offM: spot.offM),
    ]..sort((a, b) => a.alongM.compareTo(b.alongM));
    final b = line.bounds;
    await _transaction(() async {
      for (final p in photos) {
        await (_db.update(
          _db.trexPhotoRows,
        )..where((r) => r.id.equals(p.id))).write(
          TrexPhotoRowsCompanion(alongM: Value(p.alongM), offM: Value(p.offM)),
        );
      }
      await (_db.update(_db.trexRows)..where((r) => r.id.equals(id))).write(
        TrexRowsCompanion(
          line: Value(line.encode()),
          straight: Value(line.encodeStraight()),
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
      photos: photos,
      coverPhotoId: t.coverPhotoId,
    );
    _all = [for (final x in _all) x.id == id ? edited : x];
    notifyListeners();
  }

  /// A split: Trex [id] keeps [line] and [waypoints], and [rest] becomes a
  /// Trex of its own named [partName], with the photos nearer it. All of it
  /// kept or none of it, so a half-made split can't lose the rest. The new
  /// Trex; null when [id] is gone.
  Future<Trex?> split(
    String id,
    TrexLine line,
    List<TrexEditWaypoint> waypoints,
    TrexEditState rest,
    String partName,
  ) => _transaction(() async {
    final t = byId(id);
    if (t == null) return null;
    await saveEdit(id, line, waypoints);
    final part = await addLine(
      partName,
      rest.line,
      rest.waypoints,
      source: t.source,
      notes: t.notes,
      sourceText: t.sourceText,
    );
    if (part != null) await splitPhotos(id, part.id);
    return part;
  });

  /// After a split: moves each photo of Trex [fromId] that is nearer the
  /// line of the split-off part [toId] to it, with the cover if it goes.
  Future<void> splitPhotos(String fromId, String toId) async {
    final from = byId(fromId), to = byId(toId);
    if (from == null || to == null) return;
    final moving = <TrexPhoto>[], staying = <TrexPhoto>[];
    for (final p in from.photos) {
      final there = to.line.nearest(p.position);
      if (there.offM < from.line.nearest(p.position).offM) {
        moving.add(p.copyWith(alongM: there.alongM, offM: there.offM));
      } else {
        staying.add(p);
      }
    }
    if (moving.isEmpty) return;
    await _transaction(() async {
      for (final p in moving) {
        await (_db.update(
          _db.trexPhotoRows,
        )..where((r) => r.id.equals(p.id))).write(
          TrexPhotoRowsCompanion(
            trexId: Value(toId),
            alongM: Value(p.alongM),
            offM: Value(p.offM),
          ),
        );
      }
    });
    _setPhotos(from, staying);
    _setPhotos(byId(toId)!, [...to.photos, ...moving]);
    final cover = from.coverPhotoId;
    if (cover != null && moving.any((p) => p.id == cover)) {
      await setCover(fromId, null);
      await setCover(toId, cover);
    }
  }

  /// After a join, saved: copies to Trex [toId] each photo of the joined
  /// Trex [fromId] that is on its line now. The joined one keeps its own,
  /// as it stays a Trex of its own. How many.
  Future<int> copyJoinedPhotos(String fromId, String toId) async {
    final from = byId(fromId);
    if (from == null || byId(toId) == null) return 0;
    var n = 0;
    for (final p in from.photos) {
      final to = byId(toId)!;
      if (to.line.nearest(p.position).offM > max(p.offM, 50)) continue;
      final f = photoFile(p);
      if (f == null || !await f.exists()) continue;
      final file = await _writePicture(await f.readAsBytes());
      if (file == null) continue;
      final spot = to.line.nearest(p.position);
      final placed = TrexPhoto(
        id: const Uuid().v4(),
        file: file,
        position: p.position,
        alongM: spot.alongM,
        offM: spot.offM,
        createdAt: p.createdAt,
        caption: p.caption,
      );
      await _insertPhoto(toId, placed);
      _setPhotos(to, [...to.photos, placed]);
      n++;
    }
    return n;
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
      line: t.line,
      createdAt: t.createdAt,
      heightsFrom: from,
      waypoints: t.waypoints,
      photos: t.photos,
      coverPhotoId: t.coverPhotoId,
    ),
  );

  ({String id, TrailPoint? waypoint})? _show;

  /// Asks the map to show the Trex [id] with its sheet: the Trex list's
  /// Show on map. With [waypoint], that waypoint of it, tapped there.
  void show(String id, {TrailPoint? waypoint}) {
    _show = (id: id, waypoint: waypoint);
    notifyListeners();
  }

  /// The Trex a map was asked to show, once.
  ({String id, TrailPoint? waypoint})? takeShow() {
    final show = _show;
    _show = null;
    return show;
  }

  Future<void> delete(Iterable<String> ids) async {
    final gone = ids.toSet();
    if (gone.isEmpty) return;
    await _transaction(() async {
      await (_db.delete(
        _db.trexWaypointRows,
      )..where((w) => w.trexId.isIn(gone))).go();
      await (_db.delete(
        _db.trexPhotoRows,
      )..where((w) => w.trexId.isIn(gone))).go();
      await (_db.delete(_db.trexRows)..where((r) => r.id.isIn(gone))).go();
    });
    for (final t in _all.where((t) => gone.contains(t.id))) {
      for (final p in t.photos) {
        await _deletePicture(p);
      }
    }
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

  Trex? _fromRow(
    TrexRow r,
    List<TrexWaypointRow> points,
    List<TrexPhotoRow> photos,
  ) {
    final TrexLine line;
    try {
      line = TrexLine.decode(r.line, straight: r.straight);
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
      photos: [
        for (final p in photos)
          TrexPhoto(
            id: p.id,
            file: p.file,
            position: (lat: p.lat, lon: p.lon),
            alongM: p.alongM,
            offM: p.offM,
            createdAt: DateTime.fromMillisecondsSinceEpoch(p.createdAtMs),
            caption: p.caption,
          ),
      ],
      coverPhotoId: r.coverPhotoId,
    );
  }

  static Trex _copy(
    Trex t, {
    String? name,
    int? colour,
    TrexHeights? heights,
    double? climbM,
    double? descentM,
    double? Function()? highestM,
    double? Function()? lowestM,
    double? heightsUnknownM,
    bool? heightsAtLeast,
    String? heightsFrom,
    List<TrexPhoto>? photos,
    String? Function()? coverPhotoId,
  }) => Trex(
    id: t.id,
    name: name ?? t.name,
    notes: t.notes,
    colour: colour ?? t.colour,
    source: t.source,
    sourceText: t.sourceText,
    line: t.line,
    createdAt: t.createdAt,
    heights: heights ?? t.heights,
    climbM: climbM ?? t.climbM,
    descentM: descentM ?? t.descentM,
    highestM: highestM == null ? t.highestM : highestM(),
    lowestM: lowestM == null ? t.lowestM : lowestM(),
    heightsUnknownM: heightsUnknownM ?? t.heightsUnknownM,
    heightsAtLeast: heightsAtLeast ?? t.heightsAtLeast,
    heightsFrom: heightsFrom ?? t.heightsFrom,
    waypoints: t.waypoints,
    photos: photos ?? t.photos,
    coverPhotoId: coverPhotoId == null ? t.coverPhotoId : coverPhotoId(),
  );
}
