import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meshtrax/screens/offline_maps/offline_maps_ui.dart'
    show deleteRegionEverywhere;
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/water_routing_service.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxwater/traxwater.dart'
    show WaterCatalog, WaterRoutingException, WaterRoutingProblem;

import '../../packages/traxmap/test/support/fake_pmtiles.dart';

final _index = jsonDecode(
  File('packages/traxmap/test/support/sample_index.json').readAsStringSync(),
) as Map<String, dynamic>;
const _area = 'test/watsonville-test';
const _build = '2026112401';
final _chart = (_index['packs'] as List).firstWhere(
  (p) => p['id'] == 'watsonville-test-charts',
);

/// Serves [files] by URL path at once, as checked downloads, and remembers
/// what it started. As the real downloader, it leaves alone a download not
/// yet finished. Ids in [held] stay running until [release]d; canceling a
/// running one is reported only at [landCancels], as the plugin reports it
/// later, and canceling one downloaded or being checked does nothing, as
/// the plugin's task has ended. Canceling a failed one is reported once its
/// record is deleted ([forgetting]), unless it was started again meanwhile.
class _FakeDownloader implements PackDownloader {
  _FakeDownloader(this.files, this.dir);

  final Map<String, Uint8List> files;
  final Directory dir;
  final started = <DownloadItem>[];
  final held = <String>{};
  final _canceling = <String>{};

  /// Telling the downloader a file is done fails, as a locked file would.
  bool finishFails = false;

  /// Runs while a download is being finished, before it is.
  Future<void> Function(String id)? finishing;

  /// Runs while a failed download's record is deleted, before it says
  /// canceled.
  Future<void> Function(String id)? forgetting;

  /// Runs once a held download says running, before its start returns, as
  /// the plugin's enqueue takes a while.
  Future<void> Function(String id)? enqueuing;

  /// What each held download's task fetches: what it was started with,
  /// whatever the downloader says about it later.
  final _tasks = <String, DownloadItem>{};
  final _updates = StreamController<PackDownload>.broadcast(sync: true);
  final _latest = <String, PackDownload>{};

  PackDownload? latest(String id) => _latest[id];

  void _emit(PackDownload d) {
    _latest[d.id] = d;
    _updates.add(d);
  }

  @override
  Stream<PackDownload> get updates => _updates.stream;
  @override
  List<PackDownload> get downloads => _latest.values.toList();

  /// Lets a held download finish.
  Future<void> release(String id) async {
    held.remove(id);
    _serve(_tasks.remove(id) ?? _latest[id]!.item);
  }

  /// A held download that failed for good, with [error].
  void fail(String id, {String error = 'HTTP 500'}) => _emit(
    PackDownload(_latest[id]!.item, PackDownloadState.failed, error: error),
  );

  /// [item], downloaded and being checked, as the plugin restores one that
  /// finished while the app was closed; [release] hands it over.
  void checking(DownloadItem item) =>
      _emit(PackDownload(item, PackDownloadState.verifying, progress: 1));

  /// Reports the cancels of running downloads.
  void landCancels() {
    for (final id in _canceling) {
      _emit(PackDownload(_latest[id]!.item, PackDownloadState.canceled));
    }
    _canceling.clear();
  }

  @override
  Future<void> start(DownloadItem item) async {
    final current = _latest[item.id];
    if (current != null && !current.state.isFinal) return;
    started.add(item);
    if (held.contains(item.id)) {
      _tasks[item.id] = item;
      _emit(PackDownload(item, PackDownloadState.running, progress: 0.5));
      final hook = enqueuing;
      if (hook != null) await hook(item.id);
      return;
    }
    _serve(item);
  }

  void _serve(DownloadItem item) {
    final bytes = files[item.url.path.substring(1)];
    if (bytes == null) {
      _emit(PackDownload(item, PackDownloadState.failed, error: 'HTTP 404'));
      return;
    }
    final file = File('${dir.path}/${item.id}')..writeAsBytesSync(bytes);
    _emit(
      PackDownload(
        item,
        PackDownloadState.downloaded,
        progress: 1,
        path: file.path,
      ),
    );
  }

  @override
  Future<void> pause(String id) async {}
  @override
  Future<void> resume(String id) async {}
  @override
  Future<void> cancel(String id) async {
    final d = _latest[id]!;
    switch (d.state) {
      case PackDownloadState.running:
        held.remove(id);
        _tasks.remove(id);
        _canceling.add(id);
      case PackDownloadState.downloaded || PackDownloadState.verifying:
        break;
      // Its record is deleted first; one started again meanwhile keeps its
      // own state.
      case PackDownloadState.failed:
        final hook = forgetting;
        if (hook != null) await hook(id);
        if (identical(_latest[id], d)) {
          _emit(PackDownload(d.item, PackDownloadState.canceled));
        }
      default:
        _emit(PackDownload(d.item, PackDownloadState.canceled));
    }
  }

  @override
  Future<void> finish(String id, {String? error}) async {
    final hook = finishing;
    if (hook != null) await hook(id);
    if (finishFails) throw const FileSystemException('locked');
    _finish(id, error: error);
  }

  void _finish(String id, {String? error}) => _emit(
    PackDownload(
      _latest[id]!.item,
      error == null ? PackDownloadState.installed : PackDownloadState.failed,
      progress: 1,
      error: error,
    ),
  );
}

/// A gzipped bundle of the Monterey fixture's two tiles, as tiles of
/// [build].
Uint8List _bundle([String build = _build]) {
  final tar = BytesBuilder();
  for (final name in ['506_232.wrm', '507_232.wrm']) {
    final data = Uint8List.fromList(
      gzip.decode(
        File('packages/traxwater/test/fixture/monterey/$name.gz')
            .readAsBytesSync(),
      ),
    )..setAll(26, build.padRight(16, '\u0000').codeUnits);
    final size = data.length.toRadixString(8).padLeft(11, '0');
    tar
      ..add(
        Uint8List(512)
          ..setAll(0, ascii.encode(name))
          ..setAll(124, ascii.encode('$size\u0000'))
          ..[156] = 0x30,
      )
      ..add(data)
      ..add(Uint8List((512 - data.length % 512) % 512));
  }
  tar.add(Uint8List(1024));
  return Uint8List.fromList(gzip.encode(tar.takeBytes()));
}

void main() {
  late Directory tmp;
  late Map<String, Uint8List> files;
  late Map<String, Object> catalogue;

  /// Runs while the catalogue is read, before it is answered.
  Future<void> Function()? reading;

  /// Runs while maps checks the room for a download, before it starts any.
  Future<void> Function()? starting;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('water_routing');
    files = {};
    reading = null;
    starting = null;
  });
  tearDown(() => tmp.delete(recursive: true));

  /// The catalogue's water routing, its area built from [chartsSha256].
  Map<String, Object> waterRouting(String chartsSha256) {
    const path = 'water-routing/wrm-2/$_build/test/watsonville-test.tar.gz';
    final bytes = files[path] = _bundle();
    return {
      'wrm-2': {
        'build': _build,
        'regions': {
          _area: {
            'url': path,
            'bytes': bytes.length,
            'unpacked_bytes': 2048,
            'sha256': sha256.convert(bytes).toString(),
            'charts_sha256': chartsSha256,
            'attribution': 'NOAA Office of Coast Survey',
            'notice': 'Not for navigation.',
          },
        },
      },
    };
  }

  /// The catalogue's water routing for [build], with a bundle for each of
  /// [areas] (areas without charts), which the server then holds.
  Map<String, Object> waterBuild(String build, List<String> areas) {
    final entries = <String, Object>{};
    for (final area in areas) {
      final path = 'water-routing/wrm-2/$build/$area.tar.gz';
      final bytes = files[path] = _bundle(build);
      entries[area] = {
        'url': path,
        'bytes': bytes.length,
        'unpacked_bytes': 2048,
        'sha256': sha256.convert(bytes).toString(),
      };
    }
    return {
      'wrm-2': {'build': build, 'regions': entries},
    };
  }

  /// Files the downloader handed over that nobody cleaned up.
  List<FileSystemEntity> leftovers() =>
      Directory('${tmp.path}/downloads').listSync();

  /// [area]'s bundle in the catalogue, as the service asks for it.
  DownloadFile bundleOf(MapPacksService maps, String area) {
    final c = WaterCatalog.fromIndex(maps.catalogue!, maps.indexUrl)!;
    final b = c.regions[area]!;
    return DownloadFile(
      id: WaterRoutingService.downloadId(area),
      name: area,
      region: area,
      url: b.url,
      bytes: b.bytes,
      sha256: b.sha256,
      kind: WaterRoutingService.downloadKind,
      payload: {'build': c.build},
    );
  }

  /// The service, and the downloader behind it, with [water] as the
  /// catalogue's water routing until [catalogue] changes.
  Future<(WaterRoutingService, _FakeDownloader)> services(
    Map<String, Object> water,
  ) async {
    catalogue = water;
    final client = MockClient((request) async {
      final path = request.url.path.substring(1);
      if (path == 'index.json') {
        await reading?.call();
        return http.Response.bytes(
          utf8.encode(jsonEncode({..._index, 'water_routing': catalogue})),
          200,
        );
      }
      final file = files[path];
      return file == null
          ? http.Response('', 404)
          : http.Response.bytes(file, 200);
    });
    final downloader = _FakeDownloader(
      files,
      Directory('${tmp.path}/downloads')..createSync(),
    );
    final maps = MapPacksService(
      manager: PackManager(Directory('${tmp.path}/maps/packs')),
      downloader: downloader,
      cacheDir: Directory('${tmp.path}/maps'),
      indexUrl: Uri.parse('https://maps.example/index.json'),
      client: client,
      freeBytes: () async {
        await starting?.call();
        return null;
      },
    );
    await maps.refresh();
    return (WaterRoutingService.create(maps), downloader);
  }

  test('routing downloads with its chart, installs, and routes', () async {
    final (service, downloader) = await services(
      waterRouting(_chart['sha256'] as String),
    );
    expect(service.rebuilding(_area), isFalse);
    expect(service.chartFor(_area)!.id, _chart['id']);

    await service.download({_area});
    await service.idle;
    expect(downloader.started.map((d) => d.id), [
      _chart['id'],
      WaterRoutingService.downloadId(_area),
    ]);
    expect(service.installedRegions, {_area});
    expect(service.notices, ['Not for navigation.']);
    expect(
      downloader.downloads
          .firstWhere((d) => d.id == WaterRoutingService.downloadId(_area))
          .state,
      PackDownloadState.installed,
    );

    // Monterey to Moss Landing, as the fixture's first trip.
    final trip = await service.route(
      (lat: 36.605, lon: -121.8915),
      (lat: 36.8045, lon: -121.7915),
    );
    expect(trip.endsShort, isNull);
    expect(trip.distanceM, greaterThan(20000));

    // San Francisco Bay, off the tiles on the device.
    await expectLater(
      service.route(
        (lat: 37.8590, lon: -122.4783),
        (lat: 37.7935, lon: -122.2775),
      ),
      throwsA(
        isA<WaterRoutingException>().having(
          (e) => e.problem,
          'problem',
          WaterRoutingProblem.noTiles,
        ),
      ),
    );
  });

  test('routing built from another chart is being rebuilt', () async {
    final (service, downloader) = await services(waterRouting('f' * 64));
    expect(service.rebuilding(_area), isTrue);
    expect(service.chartFor(_area), isNull);
    expect(service.downloadsFor({_area}), isEmpty);
    await service.download({_area});
    expect(downloader.started, isEmpty);
  });

  test('a bundle that will not install is reported', () async {
    final water = waterRouting(_chart['sha256'] as String);
    files['water-routing/wrm-2/$_build/test/watsonville-test.tar.gz'] =
        Uint8List.fromList(utf8.encode('not gzip'));
    final (service, downloader) = await services(water);

    await service.download({_area});
    await service.idle;

    final failed = downloader.downloads.firstWhere(
      (d) => d.id == WaterRoutingService.downloadId(_area),
    );
    expect(failed.state, PackDownloadState.failed);
    expect(failed.error, MapPacksService.fileInstallError);
    expect(service.installedRegions, isEmpty);
  });

  // Review, 2026-12-22: one step that threw stopped every install and
  // remove queued after it, until the app started again.
  test('a step that fails leaves the queue going', () async {
    final (service, downloader) = await services(
      waterRouting(_chart['sha256'] as String),
    );
    downloader.finishFails = true;
    await service.download({_area});
    await service.idle;
    expect(service.installedRegions, {_area});

    downloader.finishFails = false;
    await service.remove(_area);
    expect(service.installedRegions, isEmpty);
  });

  const b1 = '2026120101', b2 = '2026120201', b3 = '2026120301';
  const areas = ['test/a', 'test/b'];
  final b = WaterRoutingService.downloadId('test/b');

  /// The service with [areas] installed at b1, and b2 out: its update has
  /// started, test/a's bundle is in and test/b's on its way.
  Future<(WaterRoutingService, _FakeDownloader)> updating() async {
    final (service, downloader) = await services(waterBuild(b1, areas));
    await service.download(areas.toSet());
    await service.idle;
    catalogue = waterBuild(b2, areas);
    await service.maps.refresh();
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;
    return (service, downloader);
  }

  test(
    'a new build replaces the old one once every bundle of it is in',
    () async {
      final (service, downloader) = await updating();
      expect(service.store.build, b1);
      expect(service.installedRegions, areas.toSet());

      await downloader.release(b);
      await service.idle;
      expect(service.store.build, b2);
      expect(service.installedRegions, areas.toSet());
      expect(leftovers(), isEmpty);
    },
  );

  test('a failed bundle keeps the old build until it is canceled', () async {
    final (service, downloader) = await updating();
    downloader.fail(b);
    await service.idle;
    expect(service.store.build, b1);
    expect(service.installedRegions, areas.toSet());

    await downloader.cancel(b);
    await service.idle;
    expect(service.store.build, b2);
    expect(service.installedRegions, {'test/a'});
  });

  test('a bundle gone from the server while the catalogue still lists it '
      'is tried once', () async {
    final (service, downloader) = await services(waterBuild(b1, ['test/a']));
    files.clear();
    await service.download({'test/a'});
    await service.idle;

    expect(downloader.started, hasLength(1));
    final d = downloader.latest(WaterRoutingService.downloadId('test/a'))!;
    expect((d.state, d.error), (PackDownloadState.failed, 'HTTP 404'));
    expect(service.installedRegions, isEmpty);
  });

  test('a build gone from the server part way through an update: the '
      'update goes on at the new build, with every area', () async {
    final (service, downloader) = await updating();

    // The server moves on to b3 and drops b2's files.
    files.removeWhere((path, _) => path.contains('/$b2/'));
    catalogue = waterBuild(b3, areas);
    await downloader.release(b);
    await service.idle;

    expect(service.store.build, b3);
    expect(service.installedRegions, areas.toSet());
    expect(leftovers(), isEmpty);
  });

  test('an update that comes whole installs, though the catalogue has moved '
      'on meanwhile', () async {
    final (service, downloader) = await updating();

    // b3 comes out while the server still has b2, and the catalogue is read
    // again, as the Offline maps screen does when it opens.
    catalogue = waterBuild(b3, areas);
    await service.maps.refresh();
    final started = downloader.started.length;
    await downloader.release(b);
    await service.idle;

    expect(service.store.build, b2);
    expect(service.installedRegions, areas.toSet());
    expect(downloader.started, hasLength(started));
    expect(leftovers(), isEmpty);
  });

  test('at the next start, a held bundle of a build the catalogue has moved '
      'past is not installed on its own', () async {
    final (service, downloader) = await updating();
    final maps = service.maps;
    service.dispose();

    // The server moves on to b3 and drops b2's files: test/b's bundle
    // fails, and comes at b3 instead.
    files.removeWhere((path, _) => path.contains('/$b2/'));
    catalogue = waterBuild(b3, areas);
    await maps.refresh();
    await downloader.release(b);
    await downloader.start(bundleOf(maps, 'test/b'));

    // Only the downloader knows which bundles are on their way.
    final again = WaterRoutingService.create(maps);
    await again.idle;
    expect(again.store.build, b3);
    expect(again.installedRegions, areas.toSet());
    expect(leftovers(), isEmpty);
    again.dispose();
  });

  group('at the next start, after an update moved to a newer build', () {
    /// The service started again after the last run moved b2's update to
    /// b3 when b2's files went: test/a's bundle of b2 was let go and its
    /// bundle of b3 is in, and test/b's download of b2 ended by [stop]
    /// before its download of b3 was asked for.
    Future<WaterRoutingService> restarted(
      Future<void> Function(_FakeDownloader downloader) stop,
    ) async {
      final (service, downloader) = await updating();
      final maps = service.maps;
      service.dispose();
      files.removeWhere((path, _) => path.contains('/$b2/'));
      catalogue = waterBuild(b3, areas);
      await maps.refresh();
      final a = WaterRoutingService.downloadId('test/a');
      File(downloader.latest(a)!.path!).deleteSync();
      await downloader.finish(a);
      await downloader.start(bundleOf(maps, 'test/a'));
      await stop(downloader);
      downloader.held.remove(b);
      final again = WaterRoutingService.create(maps);
      await again.idle;
      return again;
    }

    test('an area whose download of the older build was canceled comes at '
        'the new build', () async {
      // The cancel lands while the app is closed.
      final again = await restarted((downloader) async {
        await downloader.cancel(b);
        downloader.landCancels();
      });
      expect(again.store.build, b3);
      expect(again.installedRegions, areas.toSet());
      expect(leftovers(), isEmpty);
      again.dispose();
    });

    test('an area whose download of the older build failed comes at the new '
        'build', () async {
      final again = await restarted((downloader) async => downloader.fail(b));
      expect(again.store.build, b3);
      expect(again.installedRegions, areas.toSet());
      expect(leftovers(), isEmpty);
      again.dispose();
    });
  });

  test(
    'a held bundle of a given-up build never installs on its own, and is let '
    'go even when its file cannot be deleted',
    () async {
      final (service, downloader) = await services(waterBuild(b1, areas));
      final maps = service.maps;
      await service.download(areas.toSet());
      await service.idle;

      // b2 comes out: test/a's bundle is in, in a folder it can't be
      // deleted from, and test/b's on its way.
      catalogue = waterBuild(b2, areas);
      await maps.refresh();
      final a = WaterRoutingService.downloadId('test/a');
      downloader.held.addAll([a, b]);
      await service.download(const {});
      final item = downloader.latest(a)!.item;
      final locked = Directory('${tmp.path}/locked')..createSync();
      final held = File('${locked.path}/$a')
        ..writeAsBytesSync(files[item.url.path.substring(1)]!);
      Process.runSync('chmod', ['a-w', locked.path]);
      addTearDown(() => Process.runSync('chmod', ['u+w', locked.path]));
      downloader.held.remove(a);
      downloader._emit(
        PackDownload(
          item,
          PackDownloadState.downloaded,
          progress: 1,
          path: held.path,
        ),
      );
      await service.idle;

      // test/b's bundle is gone from the server, which lists b3 now, and
      // telling the downloader test/a's bundle is done fails too.
      files.removeWhere((path, _) => path.contains('/$b2/'));
      catalogue = waterBuild(b3, areas);
      downloader.finishFails = true;
      await downloader.release(b);
      await service.idle;
      expect(service.store.build, b1);
      expect(service.installedRegions, areas.toSet());

      // At the next start telling the downloader works: test/a's bundle of
      // b2 is let go, though its file stays, and test/a comes at b3.
      downloader.finishFails = false;
      service.dispose();
      final again = WaterRoutingService.create(maps);
      await again.idle;
      expect(again.store.build, b3);
      expect(again.installedRegions, areas.toSet());
      expect(held.existsSync(), isTrue);
      again.dispose();
    },
    skip: Platform.isLinux || Platform.isMacOS ? false : 'needs chmod',
  );

  const three = ['test/a', 'test/b', 'test/c'];

  /// [three] installed at b1, and b2's update moved to b3 when test/b's
  /// bundle was gone from the server: test/a's and test/b's bundles of b3
  /// are in, and test/c's download of b2 is being canceled.
  Future<(WaterRoutingService, _FakeDownloader)> moved() async {
    final (service, downloader) = await services(waterBuild(b1, three));
    await service.download(three.toSet());
    await service.idle;
    catalogue = waterBuild(b2, three);
    await service.maps.refresh();
    downloader.held.addAll([b, WaterRoutingService.downloadId('test/c')]);
    await service.download(const {});
    await service.idle;
    files.removeWhere((path, _) => path.contains('/$b2/'));
    catalogue = waterBuild(b3, three);
    await downloader.release(b);
    await service.idle;
    return (service, downloader);
  }

  test('a bundle still on its way when its build goes from the server is '
      'canceled, and comes at the new build', () async {
    final (service, downloader) = await moved();
    // test/c's cancel has not landed yet: b3 waits for it.
    expect(service.store.build, b1);

    downloader.landCancels();
    await service.idle;
    expect(service.store.build, b3);
    expect(service.installedRegions, three.toSet());
    expect(leftovers(), isEmpty);
  });

  test('an area deleted while its download of a given-up build is being '
      'canceled stays deleted', () async {
    final (service, downloader) = await moved();

    // test/c is deleted, as the Offline maps screen does, before that
    // cancel lands.
    await deleteRegionEverywhere(service.maps, 'test/c', water: service);
    downloader.landCancels();
    await service.idle;

    expect(service.store.build, b3);
    expect(service.installedRegions, {'test/a', 'test/b'});
    expect(
      downloader.latest(WaterRoutingService.downloadId('test/c'))!.state,
      PackDownloadState.canceled,
    );
    expect(leftovers(), isEmpty);
  });

  test('an area deleted while its download of an update is on its way '
      'stays deleted when the update moves to a newer build', () async {
    final (service, downloader) = await services(waterBuild(b1, three));
    final maps = service.maps;
    await maps.start();
    await service.download(three.toSet());
    await service.idle;

    // b2's update: test/a's bundle is in, test/b's and test/c's on their
    // way. test/c is deleted, and its cancel has not landed yet.
    catalogue = waterBuild(b2, three);
    await maps.refresh();
    final c = WaterRoutingService.downloadId('test/c');
    downloader.held.addAll([b, c]);
    await service.download(const {});
    await service.idle;
    await deleteRegionEverywhere(maps, 'test/c', water: service);

    // The update moves to b3 when test/b's bundle is gone from the server.
    files.removeWhere((path, _) => path.contains('/$b2/'));
    catalogue = waterBuild(b3, three);
    await downloader.release(b);
    await service.idle;
    downloader.landCancels();
    await service.idle;

    expect(service.store.build, b3);
    expect(service.installedRegions, {'test/a', 'test/b'});
    expect(downloader.latest(c)!.state, PackDownloadState.canceled);
    expect(leftovers(), isEmpty);
  });

  test('an area deleted after its bundle was gone from the server stays '
      'deleted at the next start', () async {
    final (service, downloader) = await services(waterBuild(b2, areas));
    final maps = service.maps;
    await maps.start();
    await service.download({'test/a'});
    await service.idle;

    // test/b's bundle is gone from the server while the catalogue still
    // lists it, and the user deletes test/b.
    files.remove('water-routing/wrm-2/$b2/test/b.tar.gz');
    await service.download({'test/b'});
    await service.idle;
    await deleteRegionEverywhere(maps, 'test/b', water: service);
    service.dispose();

    // The server moves on to b3 before the next start.
    catalogue = waterBuild(b3, areas);
    final started = downloader.started.length;
    final again = WaterRoutingService.create(maps);
    await again.idle;
    expect(downloader.started, hasLength(started));
    expect(again.store.build, b2);
    expect(again.installedRegions, {'test/a'});
    again.dispose();
  });

  test('an area deleted while the catalogue is read again for another stays '
      'deleted until it is downloaded again', () async {
    final (service, _) = await services(waterBuild(b2, three));
    final maps = service.maps;
    await service.download({'test/a', 'test/c'});
    await service.idle;

    // test/b's bundle is gone from the server, which lists b3 now, and the
    // user deletes test/c while the catalogue is read again.
    files.remove('water-routing/wrm-2/$b2/test/b.tar.gz');
    catalogue = waterBuild(b3, three);
    reading = () async {
      unawaited(deleteRegionEverywhere(maps, 'test/c', water: service));
    };
    await service.download({'test/b'});
    await service.idle;
    expect(service.store.build, b3);
    expect(service.installedRegions, {'test/a', 'test/b'});

    await service.download({'test/c'});
    await service.idle;
    expect(service.installedRegions, three.toSet());
    expect(leftovers(), isEmpty);
  });

  test('an area deleted while its retry from the catalogue gives up the '
      'older build stays deleted', () async {
    final (service, downloader) = await services(waterBuild(b1, areas));
    final maps = service.maps;
    await maps.start();
    final chart = File('${tmp.path}/chart.pmtiles')
      ..writeAsBytesSync(
        fakePmTiles(metadata: {'kind': 'charts', 'region': 'test/b'}),
      );
    await maps.manager.install(chart, id: 'test-b-charts');
    await maps.reloadInstalled();
    await service.download(areas.toSet());
    await service.idle;

    // b2's update: test/a's bundle is in, test/b's on its way.
    catalogue = waterBuild(b2, areas);
    await maps.refresh();
    final a = WaterRoutingService.downloadId('test/a');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;

    // test/b's bundle is gone from the server, which lists b3 now, and the
    // user deletes test/b while test/a's bundle of b2 is let go.
    files.removeWhere((path, _) => path.contains('/$b2/'));
    catalogue = waterBuild(b3, areas);
    late final Future<void> deleting;
    downloader.finishing = (id) async {
      if (id != a) return;
      downloader.finishing = null;
      deleting = deleteRegionEverywhere(maps, 'test/b', water: service);
    };
    await downloader.release(b);
    await service.idle;
    await deleting;
    await maps.reloadInstalled();

    expect(service.store.build, b3);
    expect(service.installedRegions, {'test/a'});
    expect(downloader.latest(b)!.state, PackDownloadState.canceled);
    expect(maps.installed, isEmpty);
    expect(leftovers(), isEmpty);
  });

  test('an area deleted while its retry starts the downloads of the newer '
      'build stays deleted', () async {
    final (service, downloader) = await services(waterBuild(b1, areas));
    final maps = service.maps;
    await maps.start();
    final chart = File('${tmp.path}/chart.pmtiles')
      ..writeAsBytesSync(
        fakePmTiles(metadata: {'kind': 'charts', 'region': 'test/b'}),
      );
    await maps.manager.install(chart, id: 'test-b-charts');
    await maps.reloadInstalled();
    await service.download(areas.toSet());
    await service.idle;

    // b2's update: test/a's bundle is in, test/b's on its way.
    catalogue = waterBuild(b2, areas);
    await maps.refresh();
    final a = WaterRoutingService.downloadId('test/a');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;

    // test/b's bundle is gone from the server, which lists b3 now. The
    // retry asks for both areas at b3, and the user deletes test/b while
    // their downloads start, which takes a while.
    files.removeWhere((path, _) => path.contains('/$b2/'));
    catalogue = waterBuild(b3, areas);
    late final Future<void> deleting;
    starting = () async {
      starting = null;
      downloader.held.addAll([a, b]);
      deleting = deleteRegionEverywhere(maps, 'test/b', water: service);
    };
    await downloader.release(b);
    await service.idle;
    await deleting;
    downloader.landCancels();
    await service.idle;
    // What is still on its way comes in.
    for (final id in [a, b]) {
      if (downloader.latest(id)!.state == PackDownloadState.running) {
        await downloader.release(id);
      }
    }
    await service.idle;
    await maps.reloadInstalled();

    expect(service.store.build, b3);
    expect(service.installedRegions, {'test/a'});
    expect(downloader.latest(b)!.state, PackDownloadState.canceled);
    expect(maps.installed, isEmpty);
    expect(leftovers(), isEmpty);
  });

  test('an area deleted while its downloads start has its chart and its '
      'routing canceled', () async {
    final (service, downloader) = await services(
      waterRouting(_chart['sha256'] as String),
    );
    final maps = service.maps;
    final chart = _chart['id'] as String;
    final routing = WaterRoutingService.downloadId(_area);
    late final Future<void> deleting;
    starting = () async {
      starting = null;
      downloader.held.addAll([chart, routing]);
      deleting = deleteRegionEverywhere(maps, _area, water: service);
    };
    await service.download({_area});
    await deleting;
    downloader.landCancels();
    await service.idle;
    // What is still on its way comes in.
    for (final id in [chart, routing]) {
      if (downloader.latest(id)!.state == PackDownloadState.running) {
        await downloader.release(id);
      }
    }
    await service.idle;

    expect(downloader.latest(chart)!.state, PackDownloadState.canceled);
    expect(downloader.latest(routing)!.state, PackDownloadState.canceled);
    expect(service.installedRegions, isEmpty);
  });

  test('an area deleted while its failed download is still being dropped '
      'when its retry starts the newer build stays deleted', () async {
    final (service, downloader) = await services(waterBuild(b1, areas));
    final maps = service.maps;
    await maps.start();
    final chart = File('${tmp.path}/chart.pmtiles')
      ..writeAsBytesSync(
        fakePmTiles(metadata: {'kind': 'charts', 'region': 'test/b'}),
      );
    await maps.manager.install(chart, id: 'test-b-charts');
    await maps.reloadInstalled();
    await service.download(areas.toSet());
    await service.idle;

    // b2's update: test/a's bundle is in, test/b's on its way.
    catalogue = waterBuild(b2, areas);
    await maps.refresh();
    final a = WaterRoutingService.downloadId('test/a');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;

    // test/b's bundle is gone from the server, which lists b3 now. The user
    // deletes test/b while the retry starts b3's downloads, and dropping
    // test/b's failed download ends while test/b's own start is under way.
    files.removeWhere((path, _) => path.contains('/$b2/'));
    catalogue = waterBuild(b3, areas);
    final dropped = Completer<void>();
    late final Future<void> deleting;
    starting = () async {
      starting = null;
      downloader
        ..held.addAll([a, b])
        ..forgetting = ((_) => dropped.future)
        ..enqueuing = (id) async {
          if (id != b) return;
          downloader.enqueuing = null;
          dropped.complete();
          await pumpEventQueue();
        };
      deleting = deleteRegionEverywhere(maps, 'test/b', water: service);
    };
    await downloader.release(b);
    await service.idle;
    await deleting;
    downloader.landCancels();
    await service.idle;
    // What the plugin still fetches comes in.
    for (final id in [a, b]) {
      if (downloader.held.contains(id)) await downloader.release(id);
    }
    await service.idle;
    await maps.reloadInstalled();

    expect(service.store.build, b3);
    expect(service.installedRegions, {'test/a'});
    expect(downloader.latest(b)!.state, PackDownloadState.canceled);
    expect(maps.installed, isEmpty);
    expect(leftovers(), isEmpty);
  });

  group('an area deleted at the next start, after the catalogue moved past '
      'an update under way, stays deleted', () {
    /// [areas] installed at b1, test/b with its chart, and b2's update under
    /// way when the app closed: test/a's bundle is in, test/b's on its way.
    /// The catalogue lists b3 at the next start.
    Future<(MapPacksService, _FakeDownloader)> closed() async {
      final (service, downloader) = await services(waterBuild(b1, areas));
      final maps = service.maps;
      await maps.start();
      final chart = File('${tmp.path}/chart.pmtiles')
        ..writeAsBytesSync(
          fakePmTiles(metadata: {'kind': 'charts', 'region': 'test/b'}),
        );
      await maps.manager.install(chart, id: 'test-b-charts');
      await maps.reloadInstalled();
      await service.download(areas.toSet());
      await service.idle;
      catalogue = waterBuild(b2, areas);
      await maps.refresh();
      downloader.held.add(b);
      await service.download(const {});
      await service.idle;
      service.dispose();
      catalogue = waterBuild(b3, areas);
      await maps.refresh();
      return (maps, downloader);
    }

    test('when its download of the update failed', () async {
      final (maps, downloader) = await closed();
      downloader.fail(b, error: BackgroundPackDownloader.connectionError);
      final again = WaterRoutingService.create(maps);
      await again.idle;
      final started = downloader.started.length;

      await deleteRegionEverywhere(maps, 'test/b', water: again);
      await again.idle;
      await maps.reloadInstalled();

      // Nothing downloads again: b2 comes without test/b.
      expect([for (final d in downloader.started.skip(started)) d.id], isEmpty);
      expect(again.store.build, b2);
      expect(again.installedRegions, {'test/a'});
      expect(maps.installed, isEmpty);
      expect(leftovers(), isEmpty);
      again.dispose();
    });

    test('when its download of the update is on its way, and its cancel '
        'lands before the delete is done', () async {
      final (maps, downloader) = await closed();
      final again = WaterRoutingService.create(maps);
      await again.idle;
      final started = downloader.started.length;

      final deleting = deleteRegionEverywhere(maps, 'test/b', water: again);
      downloader.landCancels();
      await deleting;
      await again.idle;
      await maps.reloadInstalled();

      expect([for (final d in downloader.started.skip(started)) d.id], isEmpty);
      expect(again.store.build, b2);
      expect(again.installedRegions, {'test/a'});
      expect(maps.installed, isEmpty);
      expect(leftovers(), isEmpty);
      again.dispose();
    });

    test('when its download of the update found the file gone, while the '
        'update starts again at the newer build', () async {
      final (maps, downloader) = await closed();
      downloader.fail(b, error: 'HTTP 404');
      final a = WaterRoutingService.downloadId('test/a');
      late final WaterRoutingService again;
      late final Future<void> deleting;
      starting = () async {
        starting = null;
        downloader.held.addAll([a, b]);
        deleting = deleteRegionEverywhere(maps, 'test/b', water: again);
      };
      again = WaterRoutingService.create(maps);
      await again.idle;
      await deleting;
      downloader.landCancels();
      await again.idle;
      // What is still on its way comes in.
      for (final id in [a, b]) {
        if (downloader.latest(id)!.state == PackDownloadState.running) {
          await downloader.release(id);
        }
      }
      await again.idle;
      await maps.reloadInstalled();

      expect(again.store.build, b3);
      expect(again.installedRegions, {'test/a'});
      expect(downloader.latest(b)!.state, PackDownloadState.canceled);
      expect(maps.installed, isEmpty);
      expect(leftovers(), isEmpty);
      again.dispose();
    });
  });

  group('on a device with no water routing yet, a bundle gone from the '
      'server while the other is being checked', () {
    final a = WaterRoutingService.downloadId('test/a');

    /// A first download of test/a and test/b at b2, both on their way.
    Future<(WaterRoutingService, _FakeDownloader)> downloading() async {
      final (service, downloader) = await services(waterBuild(b2, areas));
      downloader.held.addAll([a, b]);
      await service.download(areas.toSet());
      await service.idle;
      return (service, downloader);
    }

    /// test/a's bundle is in and being checked, and test/b's is gone from
    /// the server, which moves on to b3. test/b's bundle of b3 takes a
    /// while.
    void move(_FakeDownloader downloader) {
      downloader.checking(downloader.latest(a)!.item);
      files.remove('water-routing/wrm-2/$b2/test/b.tar.gz');
      catalogue = waterBuild(b3, areas);
      downloader.fail(b, error: 'HTTP 404');
    }

    test('both come at the new build', () async {
      final (service, downloader) = await downloading();
      move(downloader);
      await service.idle;

      // test/a's check ends: its bundle of b2 is let go for one of b3.
      await downloader.release(a);
      await service.idle;
      expect(downloader.latest(a)!.file!.payload['build'], b3);

      await downloader.release(b);
      await service.idle;
      expect(service.store.build, b3);
      expect(service.installedRegions, areas.toSet());
      expect(leftovers(), isEmpty);
    });

    test('at the next start, both come at the new build', () async {
      final (service, downloader) = await downloading();
      final maps = service.maps;
      service.dispose();
      // While the app is closed. At the start test/a's bundle is checked
      // again, and test/b's comes back failed at once.
      move(downloader);
      final again = WaterRoutingService.create(maps);
      await again.idle;

      await downloader.release(a);
      await again.idle;
      expect(downloader.latest(a)!.file!.payload['build'], b3);

      await downloader.release(b);
      await again.idle;
      expect(again.store.build, b3);
      expect(again.installedRegions, areas.toSet());
      expect(leftovers(), isEmpty);
      again.dispose();
    });
  });

  group('an update bringing a new area, whose bundle is gone from the '
      "server while the installed area's is being checked", () {
    const an = ['test/a', 'test/n'];
    final a = WaterRoutingService.downloadId('test/a');
    final n = WaterRoutingService.downloadId('test/n');

    /// test/a installed at b1, and b2's update bringing test/n under way,
    /// both bundles on their way.
    Future<(WaterRoutingService, _FakeDownloader)> adding() async {
      final (service, downloader) = await services(waterBuild(b1, an));
      await service.download({'test/a'});
      await service.idle;
      catalogue = waterBuild(b2, an);
      await service.maps.refresh();
      downloader.held.addAll([a, n]);
      await service.download({'test/n'});
      await service.idle;
      return (service, downloader);
    }

    /// test/a's bundle is in and being checked, and test/n's is gone from
    /// the server, which moves on to b3.
    void move(_FakeDownloader downloader) {
      downloader.checking(downloader.latest(a)!.item);
      files.remove('water-routing/wrm-2/$b2/test/n.tar.gz');
      catalogue = waterBuild(b3, an);
      downloader.held.remove(n);
      downloader.fail(n, error: 'HTTP 404');
    }

    test('both come at the new build', () async {
      final (service, downloader) = await adding();
      move(downloader);
      await service.idle;
      expect(service.store.build, b1);

      await downloader.release(a);
      await service.idle;
      expect(service.store.build, b3);
      expect(service.installedRegions, an.toSet());
      expect(leftovers(), isEmpty);
    });

    test('at the next start, both come at the new build', () async {
      final (service, downloader) = await adding();
      final maps = service.maps;
      service.dispose();
      move(downloader);
      final again = WaterRoutingService.create(maps);
      await again.idle;
      expect(again.store.build, b1);

      await downloader.release(a);
      await again.idle;
      expect(again.store.build, b3);
      expect(again.installedRegions, an.toSet());
      expect(leftovers(), isEmpty);
      again.dispose();
    });
  });

  test('a bundle gone from the server and canceled while the catalogue is '
      'read again stays canceled', () async {
    final (service, downloader) = await updating();

    // test/b's bundle is gone from the server, which lists b3 now, and the
    // user cancels it while the catalogue is read again.
    files.removeWhere((path, _) => path.contains('/$b2/'));
    catalogue = waterBuild(b3, areas);
    reading = () => downloader.cancel(b);
    final started = downloader.started.length;
    downloader.fail(b, error: 'HTTP 404');
    await service.idle;

    // Canceling it is choosing b2 without test/b.
    expect(downloader.started, hasLength(started));
    expect(downloader.latest(b)!.state, PackDownloadState.canceled);
    expect(service.store.build, b2);
    expect(service.installedRegions, {'test/a'});
    expect(leftovers(), isEmpty);
  });

  test('a bundle of an older build never installs over a newer build '
      'installed meanwhile', () async {
    final (service, downloader) = await services(waterBuild(b2, three));

    // A first download: test/a's bundle installs, test/b's is on its way.
    downloader.held.add(b);
    await service.download({'test/a', 'test/b'});
    await service.idle;
    expect(service.store.build, b2);

    // b3 comes out and test/c is downloaded: b3 installs with test/a.
    catalogue = waterBuild(b3, three);
    await service.maps.refresh();
    await service.download({'test/c'});
    await service.idle;
    expect(service.store.build, b3);
    expect(service.installedRegions, {'test/a', 'test/c'});

    // test/b's bundle of b2 comes: test/b comes at b3 instead.
    await downloader.release(b);
    await service.idle;
    expect(service.store.build, b3);
    expect(service.installedRegions, three.toSet());
    expect(leftovers(), isEmpty);
  });

  test('a bundle handed over while the catalogue is not known installs at '
      'start', () async {
    final (service, downloader) = await services(waterBuild(b1, ['test/a']));
    final maps = service.maps;
    await service.download({'test/a'});
    await service.idle;
    service.dispose();

    // b2's bundle comes while the app is closed.
    catalogue = waterBuild(b2, ['test/a']);
    await maps.refresh();
    await downloader.start(bundleOf(maps, 'test/a'));

    // The next start is offline, with no catalogue kept.
    File('${tmp.path}/maps/index.json').deleteSync();
    final offline = WaterRoutingService.create(
      MapPacksService(
        manager: maps.manager,
        downloader: downloader,
        cacheDir: maps.cacheDir,
        indexUrl: maps.indexUrl,
      ),
    );
    await offline.idle;
    expect(offline.catalog, isNull);
    expect(offline.store.build, b2);
    expect(offline.installedRegions, {'test/a'});
    expect(leftovers(), isEmpty);
    offline.dispose();
  });
}
