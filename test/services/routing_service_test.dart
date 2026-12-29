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
import 'package:meshtrax/services/routing_service.dart';
import 'package:meshtrax/utils/app_logger.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxroute/traxroute.dart' show RoutingCatalog;

import '../../packages/traxmap/test/support/fake_pmtiles.dart';

final _index = jsonDecode(
  File('packages/traxmap/test/support/sample_index.json').readAsStringSync(),
) as Map<String, dynamic>;

/// Stands in for the background downloader: serves [files] by URL path at
/// once, as checked downloads, and remembers what it started. As the real
/// one, it leaves alone a download not yet finished. Ids in [held] stay
/// running until [release]d; canceling a running one is reported only at
/// [landCancels], as the plugin reports it later, and canceling one
/// downloaded or being checked does nothing, as the plugin's task has ended.
/// Canceling a failed one is reported once its record is deleted
/// ([forgetting]), unless it was started again meanwhile.
class _FakeDownloader implements PackDownloader {
  final Map<String, Uint8List> files;
  final Directory dir;
  final started = <DownloadItem>[];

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

  _FakeDownloader(this.files, this.dir);

  PackDownload? latest(String id) => _latest[id];

  void _emit(PackDownload d) {
    _latest[d.id] = d;
    _updates.add(d);
  }

  @override
  Stream<PackDownload> get updates => _updates.stream;
  @override
  List<PackDownload> get downloads => _latest.values.toList();

  final held = <String>{};
  final _canceling = <String>{};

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

/// A gzipped routing bundle holding one tile, as traxmapmaker writes them.
Uint8List _bundle(String tile) {
  final data = utf8.encode('tile $tile');
  final header = Uint8List(512)
    ..setAll(0, ascii.encode(tile))
    ..setAll(
      124,
      ascii.encode('${data.length.toRadixString(8).padLeft(11, '0')}\u0000'),
    )
    ..[156] = 0x30;
  final padding = Uint8List((512 - data.length % 512) % 512);
  return Uint8List.fromList(
    gzip.encode([...header, ...data, ...padding, ...Uint8List(1024)]),
  );
}

void main() {
  late Directory tmp;
  late Map<String, Object> catalogue;
  late Map<String, Uint8List> files;

  /// Runs while the catalogue is read, before it is answered.
  Future<void> Function()? reading;

  /// Runs while maps checks the room for a download, before it starts any.
  Future<void> Function()? starting;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('routing');
    files = {};
    reading = null;
    starting = null;
  });
  tearDown(() => tmp.delete(recursive: true));

  /// The catalogue's routing entry for [build], with [regions]' bundles,
  /// which the server then holds, and their [credits].
  Map<String, Object> routing(
    String build,
    List<String> regions, {
    Map<String, Map<String, String>> credits = const {},
  }) {
    final entries = <String, Object>{};
    for (final (i, region) in regions.indexed) {
      final path = 'routing/valhalla-3.9/$build/$region.tar.gz';
      final bytes = files[path] = _bundle('2/000/00$i/001.gph');
      entries[region] = {
        'url': path,
        'bytes': bytes.length,
        'unpacked_bytes': 2048,
        'sha256': sha256.convert(bytes).toString(),
        ...?credits[region],
      };
    }
    return {
      'valhalla-3.9': {
        'engine': 'valhalla',
        'engine_version': '3.9.1',
        'build': build,
        'regions': entries,
      },
    };
  }

  Future<(MapPacksService, _FakeDownloader)> mapsService() async {
    final client = MockClient((request) async {
      final path = request.url.path.substring(1);
      if (path == 'index.json') {
        await reading?.call();
        return http.Response.bytes(
          utf8.encode(jsonEncode({..._index, 'routing': catalogue})),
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
    return (maps, downloader);
  }

  Future<(MapPacksService, RoutingService, _FakeDownloader)> services() async {
    final (maps, downloader) = await mapsService();
    return (maps, await RoutingService.create(maps), downloader);
  }

  /// Files the downloader handed over that nobody cleaned up.
  List<FileSystemEntity> leftovers() =>
      Directory('${tmp.path}/downloads').listSync();

  /// [region]'s bundle in the catalogue, as the service asks for it.
  DownloadFile bundleOf(MapPacksService maps, String region) {
    final c = RoutingCatalog.fromIndex(maps.catalogue!, maps.indexUrl)!;
    final b = c.regions[region]!;
    return DownloadFile(
      id: RoutingService.downloadId(region),
      name: region,
      region: region,
      url: b.url,
      bytes: b.bytes,
      sha256: b.sha256,
      kind: RoutingService.downloadKind,
      payload: {'build': c.build},
    );
  }

  test('bundles download through the map downloader and install as they '
      'arrive', () async {
    catalogue = routing('b1', ['test/a']);
    final (_, service, downloader) = await services();

    await service.download({'test/a'});
    final item = downloader.started.single as DownloadFile;
    expect(item.id, RoutingService.downloadId('test/a'));
    expect(item.region, 'test/a');
    expect(item.kind, RoutingService.downloadKind);
    expect(item.payload['build'], 'b1');
    await service.idle;

    expect(service.installedRegions, {'test/a'});
    expect(service.hasRoutingData, isTrue);
    expect(downloader.latest(item.id)!.state, PackDownloadState.installed);
    expect(leftovers(), isEmpty);
  });

  // Review, 2026-12-22: one step that threw stopped every install and
  // remove queued after it, until the app started again.
  test('a step that fails leaves the queue going', () async {
    catalogue = routing('b1', ['test/a']);
    final (_, service, downloader) = await services();
    downloader.finishFails = true;
    await service.download({'test/a'});
    await service.idle;
    expect(service.installedRegions, {'test/a'});

    downloader.finishFails = false;
    await service.remove('test/a');
    expect(service.installedRegions, isEmpty);
  });

  test('a bundle gone from the server: the catalogue is read again and '
      'the current build installed', () async {
    catalogue = routing('b1', ['test/a']);
    final (_, service, downloader) = await services();
    expect(service.catalog!.build, 'b1');

    // The server moves on to b2 and b1's files go, before the download.
    files.clear();
    catalogue = routing('b2', ['test/a']);
    await service.download({'test/a'});
    await service.idle;

    expect(service.store.build, 'b2');
    expect(service.installedRegions, {'test/a'});
    expect(
      downloader.latest(RoutingService.downloadId('test/a'))!.state,
      PackDownloadState.installed,
    );
  });

  test('a bundle gone from the server while the catalogue still lists it '
      'is tried once', () async {
    catalogue = routing('b1', ['test/a']);
    final (_, service, downloader) = await services();
    files.clear();
    await service.download({'test/a'});
    await service.idle;

    expect(downloader.started, hasLength(1));
    final d = downloader.latest(RoutingService.downloadId('test/a'))!;
    expect((d.state, d.error), (PackDownloadState.failed, 'HTTP 404'));
    expect(service.installedRegions, isEmpty);
  });

  test('a catalogue that lists nothing keeps what is installed', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (_, service, _) = await services();
    await service.download({'test/a'});
    await service.idle;
    expect(service.installedRegions, {'test/a'});

    // Mid-publish: b1's files are gone and b2 lists no regions yet.
    files.clear();
    catalogue = routing('b2', []);
    await service.download({'test/b'});
    await service.idle;

    expect(service.store.build, 'b1');
    expect(service.installedRegions, {'test/a'});
    expect(service.hasRoutingData, isTrue);
  });

  test('routing is offered where the catalogue has it, and anywhere once '
      'some is on the device', () async {
    files['picker.geojson'] = File(
      'packages/traxmap/test/support/picker.geojson',
    ).readAsBytesSync();
    catalogue = routing('b1', ['north-america/us/rhode-island']);
    final (_, service, _) = await services();
    const providence = (lat: 41.82, lon: -71.41);
    const watsonville = (lat: 36.91, lon: -121.76);
    expect(service.offeredAt(providence), isTrue);
    expect(service.offeredAt(watsonville), isFalse);

    await service.download({'north-america/us/rhode-island'});
    await service.idle;
    expect(service.offeredAt(watsonville), isTrue);
  });

  test("the installed regions' credits, offline too", () async {
    const osm = '© OpenStreetMap contributors; USGS 3DEP';
    const glo30 =
        'produced using Copernicus WorldDEM-30 © DLR e.V. 2010-2014 and © '
        'Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS by '
        'the European Union and ESA; all rights reserved';
    const notice =
        'The organisations in charge of the Copernicus programme by law or by '
        'delegation do not incur any liability for any use of the Copernicus '
        'WorldDEM-30.';
    catalogue = routing(
      'b1',
      ['test/a', 'test/b'],
      credits: {
        'test/a': {'attribution': osm},
        'test/b': {'attribution': '$osm; $glo30', 'notice': notice},
      },
    );
    final (maps, service, downloader) = await services();
    expect(service.credits, isEmpty);

    await service.download({'test/a', 'test/b'});
    await service.idle;
    expect(service.credits, [
      '© OpenStreetMap contributors',
      'USGS 3DEP',
      glo30,
    ]);
    expect(service.notices, [notice]);

    // The next start without a catalogue: they come from the device.
    File('${tmp.path}/maps/index.json').deleteSync();
    final restarted = MapPacksService(
      manager: maps.manager,
      downloader: downloader,
      cacheDir: maps.cacheDir,
      indexUrl: maps.indexUrl,
    );
    final offline = await RoutingService.create(restarted);
    expect(offline.catalog, isNull);
    expect(offline.credits, service.credits);
    expect(offline.notices, service.notices);

    await service.remove('test/b');
    expect(service.credits, ['© OpenStreetMap contributors', 'USGS 3DEP']);
    expect(service.notices, isEmpty);
  });

  test(
    'a new build replaces the old one once every bundle of it is in',
    () async {
      catalogue = routing('b1', ['test/a', 'test/b']);
      final (maps, service, downloader) = await services();
      await service.download({'test/a', 'test/b'});
      await service.idle;

      // The server moves on to b2. test/a's bundle arrives first; test/b's
      // is still on its way, as over a slow link or waiting for Wi-Fi.
      catalogue = routing('b2', ['test/a', 'test/b']);
      await maps.refresh();
      final b = RoutingService.downloadId('test/b');
      downloader.held.add(b);
      await service.download({'test/a'});
      await service.idle;
      expect(service.store.build, 'b1');
      expect(service.installedRegions, {'test/a', 'test/b'});

      await downloader.release(b);
      await service.idle;
      expect(service.store.build, 'b2');
      expect(service.installedRegions, {'test/a', 'test/b'});
      expect(leftovers(), isEmpty);
    },
  );

  test('a failed bundle keeps the old build until it is canceled', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await service.download({'test/a', 'test/b'});
    await service.idle;

    catalogue = routing('b2', ['test/a', 'test/b']);
    await maps.refresh();
    final b = RoutingService.downloadId('test/b');
    downloader.held.add(b);
    await service.download({'test/a'});
    downloader.fail(b);
    await service.idle;
    expect(service.store.build, 'b1');
    expect(service.installedRegions, {'test/a', 'test/b'});

    // Canceling it is choosing the new build without test/b.
    await downloader.cancel(b);
    await service.idle;
    expect(service.store.build, 'b2');
    expect(service.installedRegions, {'test/a'});
  });

  test('a build gone from the server part way through an update: the '
      'update goes on at the new build, with every region', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await service.download({'test/a', 'test/b'});
    await service.idle;

    // b2 comes out: test/a's bundle is in, test/b's on its way.
    catalogue = routing('b2', ['test/a', 'test/b']);
    await maps.refresh();
    final b = RoutingService.downloadId('test/b');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;

    // The server moves on to b3 and drops b2's files.
    files.removeWhere((path, _) => path.contains('/b2/'));
    catalogue = routing('b3', ['test/a', 'test/b']);
    await downloader.release(b);
    await service.idle;

    expect(service.store.build, 'b3');
    expect(service.installedRegions, {'test/a', 'test/b'});
    expect(leftovers(), isEmpty);
  });

  test('a bundle gone from the server moves the whole update to the new '
      'build at once', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await service.download({'test/a', 'test/b'});
    await service.idle;

    catalogue = routing('b2', ['test/a', 'test/b']);
    await maps.refresh();
    final a = RoutingService.downloadId('test/a');
    final b = RoutingService.downloadId('test/b');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;

    // test/b's bundle is gone from the server, which lists b3 now. The
    // bundles of b3 stay on their way.
    catalogue = routing('b3', ['test/a', 'test/b']);
    downloader.held.add(a);
    downloader.fail(b, error: 'HTTP 404');
    await service.idle;

    expect(leftovers(), isEmpty);
    for (final id in [a, b]) {
      final d = downloader.latest(id)!;
      expect(
        (d.file!.payload['build'], d.state),
        ('b3', PackDownloadState.running),
      );
    }
    expect(service.store.build, 'b1');
  });

  test('an update that comes whole installs, though the catalogue has moved '
      'on meanwhile', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await service.download({'test/a', 'test/b'});
    await service.idle;

    // b2 comes out: test/a's bundle is in, test/b's on its way.
    catalogue = routing('b2', ['test/a', 'test/b']);
    await maps.refresh();
    final b = RoutingService.downloadId('test/b');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;

    // b3 comes out while the server still has b2, and the catalogue is read
    // again, as the Offline maps screen does when it opens.
    catalogue = routing('b3', ['test/a', 'test/b']);
    await maps.refresh();
    final started = downloader.started.length;
    await downloader.release(b);
    await service.idle;

    expect(service.store.build, 'b2');
    expect(service.installedRegions, {'test/a', 'test/b'});
    expect(downloader.started, hasLength(started));
    expect(service.updateAvailable('test/a'), isTrue);
    expect(leftovers(), isEmpty);
  });

  test('a bundle still on its way when its build goes from the server is '
      'canceled, and comes at the new build', () async {
    const regions = ['test/a', 'test/b', 'test/c'];
    catalogue = routing('b1', regions);
    final (maps, service, downloader) = await services();
    await service.download(regions.toSet());
    await service.idle;

    // b2 comes out: test/a's bundle is in, test/b's and test/c's on their
    // way.
    catalogue = routing('b2', regions);
    await maps.refresh();
    final b = RoutingService.downloadId('test/b');
    final c = RoutingService.downloadId('test/c');
    downloader.held.addAll([b, c]);
    await service.download(const {});
    await service.idle;

    // The server moves on to b3 and drops b2's files.
    files.removeWhere((path, _) => path.contains('/b2/'));
    catalogue = routing('b3', regions);
    await downloader.release(b);
    await service.idle;
    // test/c's cancel has not landed yet: b3 waits for it.
    expect(service.store.build, 'b1');

    downloader.landCancels();
    await service.idle;
    expect(service.store.build, 'b3');
    expect(service.installedRegions, regions.toSet());
    expect(leftovers(), isEmpty);
  });

  test('at the next start, a held bundle of a build the catalogue has moved '
      'past is not installed on its own', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await service.download({'test/a', 'test/b'});
    await service.idle;

    // An update to b2: test/a's bundle is in, test/b's on its way, when the
    // app stops.
    catalogue = routing('b2', ['test/a', 'test/b']);
    await maps.refresh();
    final b = RoutingService.downloadId('test/b');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;
    service.dispose();

    // The server moves on to b3 and drops b2's files: test/b's bundle
    // fails, and comes at b3 instead.
    files.removeWhere((path, _) => path.contains('/b2/'));
    catalogue = routing('b3', ['test/a', 'test/b']);
    await maps.refresh();
    await downloader.release(b);
    await downloader.start(bundleOf(maps, 'test/b'));

    // Only the downloader knows which bundles are on their way.
    final again = await RoutingService.create(maps);
    await again.idle;
    expect(again.store.build, 'b3');
    expect(again.installedRegions, {'test/a', 'test/b'});
    expect(leftovers(), isEmpty);
    again.dispose();
  });

  test('at the next start, a bundle of an older build still being checked '
      'keeps the newer build waiting', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await service.download({'test/a', 'test/b'});
    await service.idle;
    service.dispose();

    // The last run left test/a's bundle of b2 being checked, and test/b's
    // of b3 in.
    catalogue = routing('b2', ['test/a', 'test/b']);
    await maps.refresh();
    final a = bundleOf(maps, 'test/a');
    downloader.checking(a);
    catalogue = routing('b3', ['test/a', 'test/b']);
    await maps.refresh();
    await downloader.start(bundleOf(maps, 'test/b'));

    final again = await RoutingService.create(maps);
    await again.idle;
    expect(again.store.build, 'b1');
    expect(again.installedRegions, {'test/a', 'test/b'});

    // test/a's check ends: its bundle of b2 is handed over.
    await downloader.release(a.id);
    await again.idle;
    expect(again.store.build, 'b3');
    expect(again.installedRegions, {'test/a', 'test/b'});
    expect(leftovers(), isEmpty);
    again.dispose();
  });

  group('at the next start, after an update moved to a newer build', () {
    const regions = ['test/a', 'test/b', 'test/c'];
    final c = RoutingService.downloadId('test/c');

    /// b1 installed, and b2's update moved to b3 when test/b's bundle was
    /// gone from the server: test/a's and test/b's bundles of b3 are in,
    /// and test/c's download of b2 is being canceled.
    Future<(MapPacksService, RoutingService, _FakeDownloader)> moved() async {
      catalogue = routing('b1', regions);
      final (maps, service, downloader) = await services();
      await service.download(regions.toSet());
      await service.idle;
      catalogue = routing('b2', regions);
      await maps.refresh();
      final b = RoutingService.downloadId('test/b');
      downloader.held.addAll([b, c]);
      await service.download(const {});
      await service.idle;
      files.removeWhere((path, _) => path.contains('/b2/'));
      catalogue = routing('b3', regions);
      await downloader.release(b);
      await service.idle;
      expect(service.store.build, 'b1');
      return (maps, service, downloader);
    }

    test('a region whose download of the older build was canceled comes at '
        'the new build', () async {
      final (maps, service, downloader) = await moved();
      service.dispose();
      // The cancel lands while the app is closed.
      downloader.landCancels();

      final again = await RoutingService.create(maps);
      await again.idle;
      expect(again.store.build, 'b3');
      expect(again.installedRegions, regions.toSet());
      expect(leftovers(), isEmpty);
      again.dispose();
    });

    test('a region whose download of the older build failed comes at the '
        'new build', () async {
      final (maps, service, downloader) = await moved();
      // It fails before the cancel lands.
      downloader.fail(c, error: BackgroundPackDownloader.connectionError);
      await service.idle;
      service.dispose();

      final again = await RoutingService.create(maps);
      await again.idle;
      expect(again.store.build, 'b3');
      expect(again.installedRegions, regions.toSet());
      expect(leftovers(), isEmpty);
      again.dispose();
    });
  });

  test(
    'a held bundle of a given-up build never installs on its own, and is let '
    'go even when its file cannot be deleted',
    () async {
      catalogue = routing('b1', ['test/a', 'test/b']);
      final (maps, service, downloader) = await services();
      await service.download({'test/a', 'test/b'});
      await service.idle;

      // b2 comes out: test/a's bundle is in, in a folder it can't be
      // deleted from, and test/b's on its way.
      catalogue = routing('b2', ['test/a', 'test/b']);
      await maps.refresh();
      final a = RoutingService.downloadId('test/a');
      final b = RoutingService.downloadId('test/b');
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
      files.removeWhere((path, _) => path.contains('/b2/'));
      catalogue = routing('b3', ['test/a', 'test/b']);
      downloader.finishFails = true;
      await downloader.release(b);
      await service.idle;
      expect(service.store.build, 'b1');
      expect(service.installedRegions, {'test/a', 'test/b'});

      // At the next start telling the downloader works: test/a's bundle of
      // b2 is let go, though its file stays, and test/a comes at b3.
      downloader.finishFails = false;
      service.dispose();
      final again = await RoutingService.create(maps);
      await again.idle;
      expect(again.store.build, 'b3');
      expect(again.installedRegions, {'test/a', 'test/b'});
      expect(held.existsSync(), isTrue);
      again.dispose();
    },
    skip: Platform.isLinux || Platform.isMacOS ? false : 'needs chmod',
  );

  group('on a device with no routing yet, a bundle gone from the server '
      'while the other is being checked', () {
    final a = RoutingService.downloadId('test/a');
    final b = RoutingService.downloadId('test/b');

    /// A first download of test/a and test/b at b2, both on their way.
    Future<(MapPacksService, RoutingService, _FakeDownloader)>
    downloading() async {
      catalogue = routing('b2', ['test/a', 'test/b']);
      final (maps, service, downloader) = await services();
      downloader.held.addAll([a, b]);
      await service.download({'test/a', 'test/b'});
      await service.idle;
      return (maps, service, downloader);
    }

    /// test/a's bundle is in and being checked, and test/b's is gone from
    /// the server, which moves on to b3. test/b's bundle of b3 takes a
    /// while.
    void move(_FakeDownloader downloader) {
      downloader.checking(downloader.latest(a)!.item);
      files.remove('routing/valhalla-3.9/b2/test/b.tar.gz');
      catalogue = routing('b3', ['test/a', 'test/b']);
      downloader.fail(b, error: 'HTTP 404');
    }

    test('both come at the new build', () async {
      final (_, service, downloader) = await downloading();
      move(downloader);
      await service.idle;

      // test/a's check ends: its bundle of b2 is let go for one of b3.
      await downloader.release(a);
      await service.idle;
      expect(downloader.latest(a)!.file!.payload['build'], 'b3');

      await downloader.release(b);
      await service.idle;
      expect(service.store.build, 'b3');
      expect(service.installedRegions, {'test/a', 'test/b'});
      expect(leftovers(), isEmpty);
    });

    test('at the next start, both come at the new build', () async {
      final (maps, service, downloader) = await downloading();
      service.dispose();
      // While the app is closed. At the start test/a's bundle is checked
      // again, and test/b's comes back failed at once.
      move(downloader);
      final again = await RoutingService.create(maps);
      await again.idle;

      await downloader.release(a);
      await again.idle;
      expect(downloader.latest(a)!.file!.payload['build'], 'b3');

      await downloader.release(b);
      await again.idle;
      expect(again.store.build, 'b3');
      expect(again.installedRegions, {'test/a', 'test/b'});
      expect(leftovers(), isEmpty);
      again.dispose();
    });
  });

  group('an update bringing a new region, whose bundle is gone from the '
      "server while the installed region's is being checked", () {
    final a = RoutingService.downloadId('test/a');
    final n = RoutingService.downloadId('test/n');

    /// test/a installed at b1, and b2's update bringing test/n under way,
    /// both bundles on their way.
    Future<(MapPacksService, RoutingService, _FakeDownloader)> adding() async {
      catalogue = routing('b1', ['test/a', 'test/n']);
      final (maps, service, downloader) = await services();
      await service.download({'test/a'});
      await service.idle;
      catalogue = routing('b2', ['test/a', 'test/n']);
      await maps.refresh();
      downloader.held.addAll([a, n]);
      await service.download({'test/n'});
      await service.idle;
      return (maps, service, downloader);
    }

    /// test/a's bundle is in and being checked, and test/n's is gone from
    /// the server, which moves on to b3.
    void move(_FakeDownloader downloader) {
      downloader.checking(downloader.latest(a)!.item);
      files.remove('routing/valhalla-3.9/b2/test/n.tar.gz');
      catalogue = routing('b3', ['test/a', 'test/n']);
      downloader.held.remove(n);
      downloader.fail(n, error: 'HTTP 404');
    }

    test('both come at the new build', () async {
      final (_, service, downloader) = await adding();
      move(downloader);
      await service.idle;
      expect(service.store.build, 'b1');

      await downloader.release(a);
      await service.idle;
      expect(service.store.build, 'b3');
      expect(service.installedRegions, {'test/a', 'test/n'});
      expect(leftovers(), isEmpty);
    });

    test('at the next start, both come at the new build', () async {
      final (maps, service, downloader) = await adding();
      service.dispose();
      move(downloader);
      final again = await RoutingService.create(maps);
      await again.idle;
      expect(again.store.build, 'b1');

      await downloader.release(a);
      await again.idle;
      expect(again.store.build, 'b3');
      expect(again.installedRegions, {'test/a', 'test/n'});
      expect(leftovers(), isEmpty);
      again.dispose();
    });
  });

  test('a region deleted while its download of a given-up build is being '
      'canceled stays deleted', () async {
    const regions = ['test/a', 'test/b', 'test/c'];
    catalogue = routing('b1', regions);
    final (maps, service, downloader) = await services();
    await service.download(regions.toSet());
    await service.idle;

    // b2's update moves to b3 when test/b's bundle is gone from the server,
    // and test/c's download of b2 is canceled.
    catalogue = routing('b2', regions);
    await maps.refresh();
    final b = RoutingService.downloadId('test/b');
    final c = RoutingService.downloadId('test/c');
    downloader.held.addAll([b, c]);
    await service.download(const {});
    await service.idle;
    files.removeWhere((path, _) => path.contains('/b2/'));
    catalogue = routing('b3', regions);
    await downloader.release(b);
    await service.idle;

    // test/c is deleted, as the Offline maps screen does, before that
    // cancel lands.
    await deleteRegionEverywhere(maps, 'test/c', routing: service);
    downloader.landCancels();
    await service.idle;

    expect(service.store.build, 'b3');
    expect(service.installedRegions, {'test/a', 'test/b'});
    expect(downloader.latest(c)!.state, PackDownloadState.canceled);
    expect(leftovers(), isEmpty);
  });

  test('a region deleted while its download of an update is on its way '
      'stays deleted when the update moves to a newer build', () async {
    const regions = ['test/a', 'test/b', 'test/c'];
    catalogue = routing('b1', regions);
    final (maps, service, downloader) = await services();
    await maps.start();
    await service.download(regions.toSet());
    await service.idle;

    // b2's update: test/a's bundle is in, test/b's and test/c's on their
    // way. test/c is deleted, and its cancel has not landed yet.
    catalogue = routing('b2', regions);
    await maps.refresh();
    final b = RoutingService.downloadId('test/b');
    final c = RoutingService.downloadId('test/c');
    downloader.held.addAll([b, c]);
    await service.download(const {});
    await service.idle;
    await deleteRegionEverywhere(maps, 'test/c', routing: service);

    // The update moves to b3 when test/b's bundle is gone from the server.
    files.removeWhere((path, _) => path.contains('/b2/'));
    catalogue = routing('b3', regions);
    await downloader.release(b);
    await service.idle;
    downloader.landCancels();
    await service.idle;

    expect(service.store.build, 'b3');
    expect(service.installedRegions, {'test/a', 'test/b'});
    expect(downloader.latest(c)!.state, PackDownloadState.canceled);
    expect(leftovers(), isEmpty);
  });

  test('a region deleted after its bundle was gone from the server stays '
      'deleted at the next start', () async {
    catalogue = routing('b2', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await maps.start();
    await service.download({'test/a'});
    await service.idle;

    // test/b's bundle is gone from the server while the catalogue still
    // lists it, and the user deletes test/b.
    files.remove('routing/valhalla-3.9/b2/test/b.tar.gz');
    await service.download({'test/b'});
    await service.idle;
    await deleteRegionEverywhere(maps, 'test/b', routing: service);
    service.dispose();

    // The server moves on to b3 before the next start.
    catalogue = routing('b3', ['test/a', 'test/b']);
    final started = downloader.started.length;
    final again = await RoutingService.create(maps);
    await again.idle;
    expect(downloader.started, hasLength(started));
    expect(again.store.build, 'b2');
    expect(again.installedRegions, {'test/a'});
    again.dispose();
  });

  test('a region deleted while the catalogue is read again for another '
      'stays deleted until it is downloaded again', () async {
    const regions = ['test/a', 'test/b', 'test/c'];
    catalogue = routing('b2', regions);
    final (maps, service, _) = await services();
    await service.download({'test/a', 'test/c'});
    await service.idle;

    // test/b's bundle is gone from the server, which lists b3 now, and the
    // user deletes test/c while the catalogue is read again.
    files.remove('routing/valhalla-3.9/b2/test/b.tar.gz');
    catalogue = routing('b3', regions);
    reading = () async {
      unawaited(deleteRegionEverywhere(maps, 'test/c', routing: service));
    };
    await service.download({'test/b'});
    await service.idle;
    expect(service.store.build, 'b3');
    expect(service.installedRegions, {'test/a', 'test/b'});

    await service.download({'test/c'});
    await service.idle;
    expect(service.installedRegions, regions.toSet());
    expect(leftovers(), isEmpty);
  });

  test('a region deleted while its retry from the catalogue gives up the '
      'older build stays deleted', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await maps.start();
    final map = File('${tmp.path}/map.pmtiles')
      ..writeAsBytesSync(
        fakePmTiles(metadata: {'kind': 'osm', 'region': 'test/b'}),
      );
    await maps.manager.install(map, id: 'test-b-osm');
    await maps.reloadInstalled();
    await service.download({'test/a', 'test/b'});
    await service.idle;

    // b2's update: test/a's bundle is in, test/b's on its way.
    catalogue = routing('b2', ['test/a', 'test/b']);
    await maps.refresh();
    final a = RoutingService.downloadId('test/a');
    final b = RoutingService.downloadId('test/b');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;

    // test/b's bundle is gone from the server, which lists b3 now, and the
    // user deletes test/b while test/a's bundle of b2 is let go.
    files.removeWhere((path, _) => path.contains('/b2/'));
    catalogue = routing('b3', ['test/a', 'test/b']);
    late final Future<void> deleting;
    downloader.finishing = (id) async {
      if (id != a) return;
      downloader.finishing = null;
      deleting = deleteRegionEverywhere(maps, 'test/b', routing: service);
    };
    await downloader.release(b);
    await service.idle;
    await deleting;
    await maps.reloadInstalled();

    expect(service.store.build, 'b3');
    expect(service.installedRegions, {'test/a'});
    expect(downloader.latest(b)!.state, PackDownloadState.canceled);
    expect(maps.installed, isEmpty);
    expect(leftovers(), isEmpty);
  });

  test('a region deleted while its retry starts the downloads of the newer '
      'build stays deleted', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await maps.start();
    final map = File('${tmp.path}/map.pmtiles')
      ..writeAsBytesSync(
        fakePmTiles(metadata: {'kind': 'osm', 'region': 'test/b'}),
      );
    await maps.manager.install(map, id: 'test-b-osm');
    await maps.reloadInstalled();
    await service.download({'test/a', 'test/b'});
    await service.idle;

    // b2's update: test/a's bundle is in, test/b's on its way.
    catalogue = routing('b2', ['test/a', 'test/b']);
    await maps.refresh();
    final a = RoutingService.downloadId('test/a');
    final b = RoutingService.downloadId('test/b');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;

    // test/b's bundle is gone from the server, which lists b3 now. The
    // retry asks for both regions at b3, and the user deletes test/b while
    // their downloads start, which takes a while.
    files.removeWhere((path, _) => path.contains('/b2/'));
    catalogue = routing('b3', ['test/a', 'test/b']);
    late final Future<void> deleting;
    starting = () async {
      starting = null;
      downloader.held.addAll([a, b]);
      deleting = deleteRegionEverywhere(maps, 'test/b', routing: service);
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

    expect(service.store.build, 'b3');
    expect(service.installedRegions, {'test/a'});
    expect(downloader.latest(b)!.state, PackDownloadState.canceled);
    expect(maps.installed, isEmpty);
    expect(leftovers(), isEmpty);
  });

  test('a region deleted while its failed download is still being dropped '
      'when its retry starts the newer build stays deleted', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await maps.start();
    final map = File('${tmp.path}/map.pmtiles')
      ..writeAsBytesSync(
        fakePmTiles(metadata: {'kind': 'osm', 'region': 'test/b'}),
      );
    await maps.manager.install(map, id: 'test-b-osm');
    await maps.reloadInstalled();
    await service.download({'test/a', 'test/b'});
    await service.idle;

    // b2's update: test/a's bundle is in, test/b's on its way.
    catalogue = routing('b2', ['test/a', 'test/b']);
    await maps.refresh();
    final a = RoutingService.downloadId('test/a');
    final b = RoutingService.downloadId('test/b');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;

    // test/b's bundle is gone from the server, which lists b3 now. The user
    // deletes test/b while the retry starts b3's downloads, and dropping
    // test/b's failed download ends while test/b's own start is under way.
    files.removeWhere((path, _) => path.contains('/b2/'));
    catalogue = routing('b3', ['test/a', 'test/b']);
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
      deleting = deleteRegionEverywhere(maps, 'test/b', routing: service);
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

    expect(service.store.build, 'b3');
    expect(service.installedRegions, {'test/a'});
    expect(downloader.latest(b)!.state, PackDownloadState.canceled);
    expect(maps.installed, isEmpty);
    expect(leftovers(), isEmpty);
  });

  group('a region deleted at the next start, after the catalogue moved past '
      'an update under way, stays deleted', () {
    final b = RoutingService.downloadId('test/b');

    /// test/a and test/b installed at b1, test/b with its map, and b2's
    /// update under way when the app closed: test/a's bundle is in, test/b's
    /// on its way. The catalogue lists b3 at the next start.
    Future<(MapPacksService, _FakeDownloader)> closed() async {
      catalogue = routing('b1', ['test/a', 'test/b']);
      final (maps, service, downloader) = await services();
      await maps.start();
      final map = File('${tmp.path}/map.pmtiles')
        ..writeAsBytesSync(
          fakePmTiles(metadata: {'kind': 'osm', 'region': 'test/b'}),
        );
      await maps.manager.install(map, id: 'test-b-osm');
      await maps.reloadInstalled();
      await service.download({'test/a', 'test/b'});
      await service.idle;
      catalogue = routing('b2', ['test/a', 'test/b']);
      await maps.refresh();
      downloader.held.add(b);
      await service.download(const {});
      await service.idle;
      service.dispose();
      catalogue = routing('b3', ['test/a', 'test/b']);
      await maps.refresh();
      return (maps, downloader);
    }

    test('when its download of the update failed', () async {
      final (maps, downloader) = await closed();
      downloader.fail(b, error: BackgroundPackDownloader.connectionError);
      final again = await RoutingService.create(maps);
      await again.idle;
      final started = downloader.started.length;

      await deleteRegionEverywhere(maps, 'test/b', routing: again);
      await again.idle;
      await maps.reloadInstalled();

      // Nothing downloads again: b2 comes without test/b.
      expect([for (final d in downloader.started.skip(started)) d.id], isEmpty);
      expect(again.store.build, 'b2');
      expect(again.installedRegions, {'test/a'});
      expect(maps.installed, isEmpty);
      expect(leftovers(), isEmpty);
      again.dispose();
    });

    test('when its download of the update is on its way, and its cancel '
        'lands before the delete is done', () async {
      final (maps, downloader) = await closed();
      final again = await RoutingService.create(maps);
      await again.idle;
      final started = downloader.started.length;

      final deleting = deleteRegionEverywhere(maps, 'test/b', routing: again);
      downloader.landCancels();
      await deleting;
      await again.idle;
      await maps.reloadInstalled();

      expect([for (final d in downloader.started.skip(started)) d.id], isEmpty);
      expect(again.store.build, 'b2');
      expect(again.installedRegions, {'test/a'});
      expect(maps.installed, isEmpty);
      expect(leftovers(), isEmpty);
      again.dispose();
    });

    test('when its download of the update found the file gone, while the '
        'update starts again at the newer build', () async {
      final (maps, downloader) = await closed();
      downloader.fail(b, error: 'HTTP 404');
      final a = RoutingService.downloadId('test/a');
      late final RoutingService again;
      late final Future<void> deleting;
      starting = () async {
        starting = null;
        downloader.held.addAll([a, b]);
        deleting = deleteRegionEverywhere(maps, 'test/b', routing: again);
      };
      again = await RoutingService.create(maps);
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

      expect(again.store.build, 'b3');
      expect(again.installedRegions, {'test/a'});
      expect(downloader.latest(b)!.state, PackDownloadState.canceled);
      expect(maps.installed, isEmpty);
      expect(leftovers(), isEmpty);
      again.dispose();
    });
  });

  test('a bundle gone from the server and canceled while the catalogue is '
      'read again stays canceled', () async {
    catalogue = routing('b1', ['test/a', 'test/b']);
    final (maps, service, downloader) = await services();
    await service.download({'test/a', 'test/b'});
    await service.idle;

    // b2's update: test/a's bundle is in, test/b's on its way.
    catalogue = routing('b2', ['test/a', 'test/b']);
    await maps.refresh();
    final b = RoutingService.downloadId('test/b');
    downloader.held.add(b);
    await service.download(const {});
    await service.idle;

    // test/b's bundle is gone from the server, which lists b3 now, and the
    // user cancels it while the catalogue is read again.
    files.removeWhere((path, _) => path.contains('/b2/'));
    catalogue = routing('b3', ['test/a', 'test/b']);
    reading = () => downloader.cancel(b);
    final started = downloader.started.length;
    downloader.fail(b, error: 'HTTP 404');
    await service.idle;

    // Canceling it is choosing b2 without test/b.
    expect(downloader.started, hasLength(started));
    expect(downloader.latest(b)!.state, PackDownloadState.canceled);
    expect(service.store.build, 'b2');
    expect(service.installedRegions, {'test/a'});
    expect(leftovers(), isEmpty);
  });

  test('a bundle of an older build never installs over a newer build '
      'installed meanwhile', () async {
    const regions = ['test/a', 'test/b', 'test/c'];
    catalogue = routing('b2', regions);
    final (maps, service, downloader) = await services();

    // A first download: test/a's bundle installs, test/b's is on its way.
    final b = RoutingService.downloadId('test/b');
    downloader.held.add(b);
    await service.download({'test/a', 'test/b'});
    await service.idle;
    expect(service.store.build, 'b2');

    // b3 comes out and test/c is downloaded: b3 installs with test/a.
    catalogue = routing('b3', regions);
    await maps.refresh();
    await service.download({'test/c'});
    await service.idle;
    expect(service.store.build, 'b3');
    expect(service.installedRegions, {'test/a', 'test/c'});

    // test/b's bundle of b2 comes: test/b comes at b3 instead.
    await downloader.release(b);
    await service.idle;
    expect(service.store.build, 'b3');
    expect(service.installedRegions, regions.toSet());
    expect(leftovers(), isEmpty);
  });

  test(
    'a region removed while a new build installs waits for the install',
    () async {
      catalogue = routing('b1', ['test/a', 'test/b']);
      final (maps, service, _) = await services();
      await service.download({'test/a', 'test/b'});
      await service.idle;

      // b2 drops test/b. Its install and test/b's removal start together, as
      // when a region is deleted while an update installs.
      catalogue = routing('b2', ['test/a']);
      await maps.refresh();
      final update = service.download({'test/a'});
      final removal = service.remove('test/b');
      await Future.wait([update, removal]);
      await service.idle;

      expect(service.store.build, 'b2');
      expect(service.installedRegions, {'test/a'});
      expect(service.hasRoutingData, isTrue);
    },
  );

  test(
    'a bundle that will not install is reported, and its file removed',
    () async {
      catalogue = routing('b1', ['test/a']);
      // Not a routing tile: the store refuses it.
      files['routing/valhalla-3.9/b1/test/a.tar.gz'] = _bundle(
        '../../evil.gph',
      );
      final (_, service, downloader) = await services();
      final logged = <String>[];
      AppLogger.tap = (level, tag, message) => logged.add(message);
      addTearDown(() => AppLogger.tap = null);

      await service.download({'test/a'});
      await service.idle;

      final failed = downloader.latest(RoutingService.downloadId('test/a'))!;
      expect(failed.state, PackDownloadState.failed);
      expect(failed.error, MapPacksService.fileInstallError);
      expect(logged, contains(contains('Not a routing tile')));
      expect(service.installedRegions, isEmpty);
      expect(leftovers(), isEmpty);
    },
  );

  test(
    'a bundle handed over before the service started installs at start',
    () async {
      catalogue = routing('b1', ['test/a']);
      final (maps, downloader) = await mapsService();
      // Downloaded while the app was closed: the downloader restores it
      // before the routing service exists.
      final item = DownloadFile(
        id: RoutingService.downloadId('test/a'),
        name: 'A',
        region: 'test/a',
        url: Uri.parse(
          'https://maps.example/routing/valhalla-3.9/b1/test/a.tar.gz',
        ),
        bytes: 1,
        sha256: 'x',
        kind: RoutingService.downloadKind,
        payload: {'build': 'b1'},
      );
      await downloader.start(item);
      expect(downloader.latest(item.id)!.state, PackDownloadState.downloaded);

      final service = await RoutingService.create(maps);
      await service.idle;
      expect(service.installedRegions, {'test/a'});
      expect(downloader.latest(item.id)!.state, PackDownloadState.installed);
    },
  );

  test('a bundle handed over while the catalogue is not known installs at '
      'start', () async {
    catalogue = routing('b1', ['test/a']);
    final (maps, service, downloader) = await services();
    await service.download({'test/a'});
    await service.idle;
    service.dispose();

    // b2's bundle comes while the app is closed.
    catalogue = routing('b2', ['test/a']);
    await maps.refresh();
    await downloader.start(bundleOf(maps, 'test/a'));

    // The next start is offline, with no catalogue kept.
    File('${tmp.path}/maps/index.json').deleteSync();
    final offline = await RoutingService.create(
      MapPacksService(
        manager: maps.manager,
        downloader: downloader,
        cacheDir: maps.cacheDir,
        indexUrl: maps.indexUrl,
      ),
    );
    await offline.idle;
    expect(offline.catalog, isNull);
    expect(offline.store.build, 'b2');
    expect(offline.installedRegions, {'test/a'});
    expect(leftovers(), isEmpty);
    offline.dispose();
  });

  test('routing only for a newer engine needs a newer app', () async {
    catalogue = {
      'valhalla-4.0': {'build': 'x', 'regions': {}},
    };
    final (_, service, _) = await services();
    expect(service.catalog, isNull);
    expect(service.needsNewerApp, isTrue);
  });

  group('from a drive', () {
    var sticks = 0;

    /// Uses a stick holding the current catalogue, and every file the
    /// server holds.
    Future<void> useStick(MapPacksService maps) async {
      final stick = Directory('${tmp.path}/stick-${sticks++}')..createSync();
      File('${stick.path}/index.json')
          .writeAsStringSync(jsonEncode({..._index, 'routing': catalogue}));
      for (final MapEntry(:key, :value) in files.entries) {
        File('${stick.path}/$key')
          ..createSync(recursive: true)
          ..writeAsBytesSync(value);
      }
      await maps.useDrive(IoMapDrive(stick));
    }

    test('an older build is never offered', () async {
      catalogue = routing('b2', ['test/a']);
      final (maps, service, _) = await services();
      await service.download({'test/a'});
      await service.idle;

      catalogue = routing('b1', ['test/a', 'test/b']);
      await useStick(maps);
      expect(service.driveBlock, RoutingDriveBlock.older);
      expect(service.downloadsFor({'test/b'}), isEmpty);
      expect(service.updateAvailable('test/a'), isFalse);
    });

    test('a newer build comes only with every region the device has, and '
        'installs from the stick', () async {
      catalogue = routing('b1', ['test/a', 'test/b']);
      final (maps, service, downloader) = await services();
      await service.download({'test/a', 'test/b'});
      await service.idle;
      downloader.started.clear();

      catalogue = routing('b2', ['test/a']);
      await useStick(maps);
      expect(service.driveBlock, RoutingDriveBlock.incomplete);
      expect(service.updateAvailable('test/a'), isFalse);

      catalogue = routing('b2', ['test/a', 'test/b']);
      await useStick(maps);
      expect(service.driveBlock, isNull);
      expect(service.updateAvailable('test/a'), isTrue);

      await service.download({'test/a'});
      for (var i = 0; i < 500 && service.store.build != 'b2'; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(service.store.build, 'b2');
      expect(service.installedRegions, {'test/a', 'test/b'});
      expect(downloader.started, isEmpty);

      await maps.useInternet();
      expect(service.driveBlock, isNull);
    });
  });
}
