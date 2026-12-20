import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:path_provider/path_provider.dart';
import 'package:traxmap/traxmap.dart';

import '../storage/app_data_dir.dart';
import '../utils/app_logger.dart';
import '../utils/platform_info.dart';

/// Where "Store maps on" puts offline maps and the photo model.
enum MapStorageChoice { card, phone }

/// What a move of the maps is doing, for Offline maps.
enum MapMoveStage {
  /// Copying; [MapMove.done] of [MapMove.total] bytes so far.
  copying,

  /// Copied: the next start uses the new place and deletes the old copy.
  copied,

  /// Copied, but a map download is queued, running or paused, so the move
  /// finishes at a start with none.
  waiting,

  /// The card is out and the phone was chosen: the next start uses it.
  reopen,

  /// Not enough room: [MapMove.needed] bytes, [MapMove.free] free.
  noRoom,

  /// A copy failed: [MapMove.error].
  failed,
}

@immutable
class MapMove {
  final MapMoveStage stage;
  final bool toCard;
  final int done;
  final int total;
  final int needed;
  final int free;
  final String? error;

  const MapMove(
    this.stage, {
    required this.toCard,
    this.done = 0,
    this.total = 0,
    this.needed = 0,
    this.free = 0,
    this.error,
  });
}

/// Where offline maps (packs, routing, places, water routing) and the photo
/// model are kept. On Android with an SD card in, MeshTrax's own folder on
/// the card is the default, and "Store maps on" picks the card or the phone
/// (owner, 2026-11-29). Elsewhere, and on phones with no card, they stay in
/// the app's own folders: support/maps and Documents/ft8. Neither place is
/// in a backup: Google's leaves out the card, and the XML rules the phone's.
///
/// A move copies everything in the background while the app keeps reading
/// the old place, then finishes at the next start, before anything opens
/// the files: what changed since is copied, the new place is used, and the
/// old copy is deleted. Nothing is downloaded again. The state is kept in
/// `maps-storage.json`, which no backup includes, so a restored phone
/// starts from its own storage.
class MapStorage extends ChangeNotifier {
  /// Null on the web, where there are no map files.
  static MapStorage? instance;

  /// The place that is the phone's own folders.
  static const phone = 'phone';

  /// Room left on the new place beyond the copy itself.
  static const spareBytes = 200 * 1000 * 1000;

  /// A move left for the next start finishes then when at most this much
  /// changed since its copy; more is copied again in the background first.
  static const quickBytes = 64 * 1000 * 1000;

  static const _channel = MethodChannel('meshtrax/storage');

  final Directory _support;
  final Directory _documents;
  final File _stateFile;
  final Future<int?> Function(String path) _freeBytes;
  final Future<bool> Function() _downloadsBusy;
  final Future<String?> Function() _findCard;
  final _MapStorageState _state;

  /// MeshTrax's folder on the SD card, when a card was in at the start.
  final String? card;

  /// Where the files are this run: [phone] or a card's folder.
  final String at;

  /// The files are on a card that isn't in the phone. Maps then open empty,
  /// with the bundled world map only, and downloads wait.
  final bool missing;

  /// The maps' folder for this run.
  final Directory mapsRoot;

  /// The photo model's folder for this run.
  final Directory modelDir;

  /// Where the world map bundled with the app is unpacked: always on the
  /// phone, so a base map stays when the card goes out.
  final Directory worldDir;

  /// The card holding this run's maps went out while the app ran: its maps
  /// are unreadable and downloads wait.
  bool get cardOut => _cardOut;
  var _cardOut = false;

  /// That card came back while the app ran; a restart reads it again.
  bool get cardBack => _cardBack;
  var _cardBack = false;

  /// The maps can't be read or written this run: downloads wait.
  bool get mapsUnavailable => missing || _cardOut;

  /// What a move is doing; null when none is under way.
  MapMove? get move => _move;
  MapMove? _move;

  var _running = Future<void>.value();
  Object? _job;
  final _sinceNotified = Stopwatch();

  MapStorage._({
    required this._support,
    required this._documents,
    required this._stateFile,
    required this._freeBytes,
    required this._downloadsBusy,
    required this._findCard,
    required _MapStorageState state,
    required this.card,
    required this.at,
    required this.missing,
    required this.mapsRoot,
    required this.modelDir,
    required this.worldDir,
    required bool postponed,
  }) : _state = state,
       _move = postponed && state.ready != null
           ? MapMove(MapMoveStage.waiting, toCard: state.ready != phone)
           : null;

  /// Reads where the files are and finishes a move a copy was made for in
  /// the last run, when nothing downloads and little changed since. Call
  /// once at launch, before the maps or the photo model are opened.
  static Future<MapStorage> open({
    Directory? support,
    Directory? documents,
    Directory? cache,
    Future<String?> Function()? cardFolder,
    Future<int?> Function(String path)? freeBytes,
    Future<bool> Function()? downloadsBusy,
  }) async {
    support ??= await getApplicationSupportDirectory();
    documents ??= await AppDataDir.get();
    cache ??= await getApplicationCacheDirectory();
    cardFolder ??= PlatformInfo.isAndroid ? _cardFolder : () async => null;
    freeBytes ??= _freeBytesOf;
    downloadsBusy ??= BackgroundPackDownloader.busy;
    final stateFile = File('${support.path}/maps-storage.json');
    final state = _MapStorageState.read(stateFile);
    final card = await cardFolder();
    bool isIn(String place) => place == phone || place == card;

    var postponed = false;
    if (state.ready case final ready? when ready != state.at) {
      if (!isIn(state.at) || !isIn(ready)) {
        // A card went out: its copy is checked again when it's back.
        state.ready = null;
      } else if (await _busy(downloadsBusy)) {
        // A download writes where it was queued: wait for a start with none.
        postponed = true;
      } else {
        try {
          final mirror = FolderMirror(
            _pairs(support, documents, from: state.at, to: ready),
            skip: isWorldMap,
          );
          await mirror.plan();
          if (mirror.bytesToCopy <= quickBytes) {
            await mirror.run();
            appLogger.info(
              'Maps moved to ${ready == phone ? 'the phone' : 'the SD card'}',
              tag: 'Maps',
            );
            state
              ..old = state.at
              ..at = ready;
          }
        } on FileSystemException catch (e) {
          appLogger.warn('Finishing the maps move failed: $e', tag: 'Maps');
        }
        state.ready = null;
      }
      state.write(stateFile);
    }

    final missing = !isIn(state.at);
    final (maps, model) = missing
        ? (
            Directory('${cache.path}/maps-card-out/maps'),
            Directory('${cache.path}/maps-card-out/ft8'),
          )
        : _dirsOf(state.at, support, documents);
    return MapStorage._(
      support: support,
      documents: documents,
      stateFile: stateFile,
      freeBytes: freeBytes,
      downloadsBusy: downloadsBusy,
      findCard: cardFolder,
      state: state,
      card: card,
      at: state.at,
      missing: missing,
      mapsRoot: maps,
      modelDir: model,
      // On the phone as before; else in the cache, which the app refills.
      worldDir: state.at == phone
          ? maps
          : Directory('${cache.path}/maps-world'),
      postponed: postponed,
    );
  }

  /// Follows the SD card while the app runs: Android's word that a card
  /// came or went, and each return to the app, check it again.
  /// [onChange] runs when the card holding the maps goes out or comes back.
  void watchCard({VoidCallback? onChange}) {
    if (at == phone) return;
    _onCardChange = onChange;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'cardChanged') await recheckCard();
    });
    _lifecycle ??= AppLifecycleListener(
      onResume: () => unawaited(recheckCard()),
    );
  }

  VoidCallback? _onCardChange;
  AppLifecycleListener? _lifecycle;

  /// Checks whether the card holding this run's maps is still in.
  Future<void> recheckCard() async {
    if (at == phone) return;
    final String? now;
    try {
      now = await _findCard();
    } on Object {
      return;
    }
    final out = now != at;
    if (missing) {
      // Out since the start: back in, a reopen reads its maps.
      if (_cardBack == !out) return;
      _cardBack = !out;
      appLogger.info(
        out ? 'The SD card went out again' : 'The SD card came back',
        tag: 'Maps',
      );
      notifyListeners();
      return;
    }
    if (out == _cardOut) return;
    _cardOut = out;
    _cardBack = !out;
    appLogger.info(
      out ? 'The SD card with the maps went out' : 'The SD card came back',
      tag: 'Maps',
    );
    notifyListeners();
    _onCardChange?.call();
  }

  /// Whether Offline maps offers "Store maps on": a card is in, or the maps
  /// are on one.
  bool get offersChoice => card != null || at != phone;

  /// The maps are on the SD card this run.
  bool get onCard => at != phone && !missing;

  /// Where the files should be: the phone when chosen, else the card while
  /// one is in, else where they are.
  String get _wanted =>
      _state.choice == MapStorageChoice.phone.name ? phone : card ?? at;

  /// The choice "Store maps on" shows.
  MapStorageChoice get choice =>
      _wanted == phone ? MapStorageChoice.phone : MapStorageChoice.card;

  /// Bytes free for downloads into this run's maps; null where not known.
  /// With the maps on a card, the phone's free space counts too, whichever
  /// is less: Android's downloader writes each file on the phone first and
  /// moves it to the card when it's done.
  Future<int?> freeForMaps() async {
    final here = await _freeBytes(mapsRoot.path);
    if (at == phone || here == null) return here;
    final onPhone = await _freeBytes(_support.path);
    return onPhone != null && onPhone < here ? onPhone : here;
  }

  /// The bytes free on the card and on the phone; null where not known.
  Future<({int? card, int? phone})> freeSpace() async => (
    card: card == null ? null : await _freeBytes(card!),
    phone: await _freeBytes(_support.path),
  );

  /// Deletes an old copy left by a finished move, then starts the move the
  /// choice asks for, if any. Call once at launch, after the maps open.
  Future<void> follow() => _queue(_follow);

  /// Stores the maps on [choice] from now on: a move starts, or one under
  /// way stops when [choice] is where the files are.
  Future<void> choose(MapStorageChoice choice) {
    _job = null;
    return _queue(() async {
      _state.choice = choice.name;
      if (missing) {
        if (choice == MapStorageChoice.phone) {
          // The card's copy stays on it; the phone starts empty.
          _state
            ..at = phone
            ..ready = null;
          _setMove(const MapMove(MapMoveStage.reopen, toCard: false));
        }
        _state.write(_stateFile);
        return;
      }
      if (_wanted == at) {
        // Back where the files are: a copy made for the other place goes.
        final other = at == phone ? card : phone;
        _state.ready = null;
        _state.write(_stateFile);
        _setMove(null);
        if (other != null) await _delete(other);
        return;
      }
      _state.write(_stateFile);
      await _follow();
    });
  }

  /// Runs [work] after what is queued, one at a time; a failure is logged.
  Future<void> _queue(Future<void> Function() work) =>
      _running = _running.then((_) async {
        try {
          await work();
        } on Object catch (e) {
          appLogger.warn('Map storage: $e', tag: 'Maps');
        }
      });

  Future<void> _follow() async {
    if (_state.old case final old? when old == phone || old == card) {
      await _delete(old);
      _state.old = null;
      _state.write(_stateFile);
    }
    if (missing) return;
    final want = _wanted;
    if (want == at) return;
    if (_state.ready == want) {
      _move ??= MapMove(MapMoveStage.copied, toCard: want != phone);
      notifyListeners();
      return;
    }
    await _copy(want);
  }

  Future<void> _copy(String want) async {
    final job = _job = Object();
    final toCard = want != phone;
    final mirror = FolderMirror(
      _pairs(_support, _documents, from: at, to: want),
      skip: isWorldMap,
    );
    try {
      await mirror.plan();
      final total = mirror.bytesToCopy;
      final free = await _freeBytes(toCard ? want : _support.path);
      if (free != null && free < total + spareBytes) {
        _setMove(
          MapMove(
            MapMoveStage.noRoom,
            toCard: toCard,
            needed: total + spareBytes,
            free: free,
          ),
        );
        return;
      }
      appLogger.info(
        'Moving ${total ~/ 1000000} MB of maps to '
        '${toCard ? 'the SD card' : 'the phone'}',
        tag: 'Maps',
      );
      _setMove(MapMove(MapMoveStage.copying, toCard: toCard, total: total));
      await mirror.run(
        cancelled: () => _job != job,
        onProgress: (done) {
          if (_sinceNotified.isRunning &&
              _sinceNotified.elapsedMilliseconds < 250) {
            return;
          }
          _setMove(
            MapMove(
              MapMoveStage.copying,
              toCard: toCard,
              done: done,
              total: total,
            ),
          );
        },
      );
      _state.ready = want;
      _state.write(_stateFile);
      // A download queued, running or paused holds the switch: say so now.
      final busy = await _busy(_downloadsBusy);
      appLogger.info(
        busy
            ? 'Maps copied; the move finishes at a start with no map '
                  'download queued, running or paused'
            : 'Maps copied; the move finishes at the next start',
        tag: 'Maps',
      );
      _setMove(
        MapMove(
          busy ? MapMoveStage.waiting : MapMoveStage.copied,
          toCard: toCard,
        ),
      );
    } on MirrorCancelled {
      return;
    } on Object catch (e) {
      appLogger.warn('Moving the maps failed: $e', tag: 'Maps');
      _setMove(
        MapMove(
          MapMoveStage.failed,
          toCard: toCard,
          error: e is FileSystemException
              ? e.osError?.message ?? e.message
              : '$e',
        ),
      );
    }
  }

  void _setMove(MapMove? move) {
    _move = move;
    _sinceNotified
      ..reset()
      ..start();
    notifyListeners();
  }

  /// Deletes [place]'s maps and photo model folders; never this run's.
  Future<void> _delete(String place) async {
    if (place == at) return;
    final (maps, model) = _dirsOf(place, _support, _documents);
    for (final dir in [maps, model]) {
      try {
        if (await dir.exists()) await dir.delete(recursive: true);
      } on FileSystemException catch (e) {
        appLogger.warn('Deleting old maps failed: $e', tag: 'Maps');
      }
    }
  }

  /// The bundled world map's copy at the top of the maps folder: it isn't
  /// moved, as it stays on the phone ([worldDir]).
  @visibleForTesting
  static bool isWorldMap(String name) => name.startsWith('world@');

  static (Directory, Directory) _dirsOf(
    String place,
    Directory support,
    Directory documents,
  ) => place == phone
      ? (Directory('${support.path}/maps'), Directory('${documents.path}/ft8'))
      : (Directory('$place/maps'), Directory('$place/ft8'));

  static List<(Directory, Directory)> _pairs(
    Directory support,
    Directory documents, {
    required String from,
    required String to,
  }) {
    final (fromMaps, fromModel) = _dirsOf(from, support, documents);
    final (toMaps, toModel) = _dirsOf(to, support, documents);
    return [(fromMaps, toMaps), (fromModel, toModel)];
  }

  static Future<bool> _busy(Future<bool> Function() downloadsBusy) async {
    try {
      return await downloadsBusy();
    } on Object catch (e) {
      appLogger.warn('Checking map downloads failed: $e', tag: 'Maps');
      return true;
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  static Future<String?> _cardFolder() async {
    try {
      return await _channel.invokeMethod<String>('cardFolder');
    } on Object catch (e) {
      appLogger.warn('Finding the SD card failed: $e', tag: 'Maps');
      return null;
    }
  }

  static Future<int?> _freeBytesOf(String path) async {
    try {
      return await _channel.invokeMethod<int>('freeBytes', path);
    } on Object {
      return null;
    }
  }
}

/// What `maps-storage.json` holds.
class _MapStorageState {
  /// [MapStorageChoice.name]; null: the card while one is in.
  String? choice;

  /// Where the files are: [MapStorage.phone] or a card's folder.
  String at;

  /// Where a finished copy is, for the next start to use.
  String? ready;

  /// A place whose old copy is still to be deleted.
  String? old;

  _MapStorageState({
    this.choice,
    this.at = MapStorage.phone,
    this.ready,
    this.old,
  });

  static _MapStorageState read(File file) {
    try {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      return _MapStorageState(
        choice: json['choice'] as String?,
        at: json['at'] as String? ?? MapStorage.phone,
        ready: json['ready'] as String?,
        old: json['old'] as String?,
      );
    } on Object {
      return _MapStorageState();
    }
  }

  void write(File file) {
    final temp = File('${file.path}.tmp');
    temp.writeAsStringSync(
      jsonEncode({'choice': choice, 'at': at, 'ready': ready, 'old': old}),
    );
    temp.renameSync(file.path);
  }
}

/// Thrown by [FolderMirror.run] when its `cancelled` says so.
class MirrorCancelled implements Exception {
  const MirrorCancelled();
}

/// Copies folders so each destination holds what its source holds: files
/// it lacks, or holds at another length, are copied, and files the source
/// lacks are deleted. Each file goes to a `.moving` file first and is
/// renamed when whole, so a copy cut short leaves no half file under the
/// real name. Downloads not yet installed (`.download`, `.drive`) stay out.
///
/// Large files are compared by length only: they are downloads, replaced
/// under a new name or length, never changed in place. Small ones (the
/// catalogue, hints) are always copied again.
class FolderMirror {
  final List<(Directory, Directory)> pairs;

  /// Files of at most this many bytes are always copied again.
  final int smallBytes;

  final _copies = <(File, File, int)>[];
  final _deletes = <File>[];

  FolderMirror(this.pairs, {this.smallBytes = 1 << 20, this.skip});

  /// Names left out: neither copied nor kept at the destination.
  final bool Function(String name)? skip;

  /// The bytes [run] copies, once [plan] has run.
  int get bytesToCopy => _copies.fold(0, (sum, c) => sum + c.$3);

  /// Works out what [run] copies and deletes.
  Future<void> plan() async {
    _copies.clear();
    _deletes.clear();
    for (final (from, to) in pairs) {
      final want = await _list(from);
      final have = await _list(to);
      if (skip case final skip?) want.removeWhere((name, _) => skip(name));
      for (final MapEntry(key: name, value: bytes) in want.entries) {
        if (_partial(name)) continue;
        if (have[name] == bytes && bytes > smallBytes) continue;
        _copies.add((File(_join(from, name)), File(_join(to, name)), bytes));
      }
      for (final name in have.keys) {
        if (_partial(name) || !want.containsKey(name)) {
          _deletes.add(File(_join(to, name)));
        }
      }
    }
  }

  /// Copies and deletes what [plan] found; [onProgress] gets the bytes
  /// copied so far. Throws [MirrorCancelled] when [cancelled] says so, and a
  /// [FileSystemException] when a place can't be read or written.
  Future<void> run({
    void Function(int done)? onProgress,
    bool Function()? cancelled,
  }) async {
    bool stop() => cancelled?.call() ?? false;
    var done = 0;
    for (final (from, to, _) in _copies) {
      if (stop()) throw const MirrorCancelled();
      await to.parent.create(recursive: true);
      final part = File('${to.path}.moving');
      final RandomAccessFile read;
      try {
        read = await from.open();
      } on PathNotFoundException {
        // Deleted since the plan: nothing to copy.
        continue;
      }
      try {
        final write = await part.open(mode: FileMode.write);
        try {
          while (true) {
            if (stop()) throw const MirrorCancelled();
            final chunk = await read.read(1 << 20);
            if (chunk.isEmpty) break;
            await write.writeFrom(chunk);
            done += chunk.length;
            onProgress?.call(done);
          }
          await write.flush();
        } finally {
          await write.close();
        }
      } finally {
        await read.close();
      }
      await part.rename(to.path);
    }
    for (final file in _deletes) {
      try {
        await file.delete();
      } on PathNotFoundException {
        // Already gone.
      }
    }
  }

  static bool _partial(String name) =>
      name.endsWith('.moving') ||
      name.endsWith('.download') ||
      name.endsWith('.drive');

  static String _join(Directory dir, String name) =>
      '${dir.path}${Platform.pathSeparator}$name';

  static Future<Map<String, int>> _list(Directory dir) async {
    final files = <String, int>{};
    if (!await dir.exists()) return files;
    final prefix = dir.path.length + 1;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        files[entity.path.substring(prefix)] = await entity.length();
      }
    }
    return files;
  }
}
