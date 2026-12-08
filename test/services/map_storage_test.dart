import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/map_storage.dart';

void main() {
  // watchCard listens on a platform channel and to the app's lifecycle.
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  late Directory support;
  late Directory documents;
  late Directory cache;
  late String card;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('map_storage_test');
    support = Directory('${tmp.path}/support')..createSync();
    documents = Directory('${tmp.path}/documents')..createSync();
    cache = Directory('${tmp.path}/cache')..createSync();
    card = '${tmp.path}/card';
    Directory(card).createSync();
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  void write(String path, int bytes) {
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(List.filled(bytes, 7));
  }

  /// Maps and a model on the phone, as an older MeshTrax left them.
  void phoneFiles() {
    write('${support.path}/maps/world@w1.pmtiles', 1500);
    write('${support.path}/maps/packs/ri@abc.pmtiles', 3000);
    write('${support.path}/maps/routing/ri/graph.bin', 2000);
    write('${support.path}/maps/index.json', 10);
    write('${documents.path}/ft8/model.tflite', 4000);
  }

  Future<MapStorage> open({bool cardIn = true, int? free, bool busy = false}) =>
      MapStorage.open(
        support: support,
        documents: documents,
        cache: cache,
        cardFolder: () async => cardIn ? card : null,
        freeBytes: (_) async => free,
        downloadsBusy: () async => busy,
      );

  group('FolderMirror', () {
    test(
      'copies what is missing or another length, and deletes extras',
      () async {
        final from = Directory('${tmp.path}/from');
        final to = Directory('${tmp.path}/to');
        write('${from.path}/a.pmtiles', 300);
        write('${from.path}/sub/b.pmtiles', 200);
        write('${from.path}/small.json', 5);
        write('${from.path}/c.pmtiles.download', 50);
        write('${to.path}/a.pmtiles', 300);
        write('${to.path}/sub/b.pmtiles', 100);
        write('${to.path}/small.json', 5);
        write('${to.path}/gone.pmtiles', 10);
        write('${to.path}/half.pmtiles.moving', 10);

        final mirror = FolderMirror([(from, to)], smallBytes: 64);
        await mirror.plan();
        // b (another length) and small.json (small) only; a is the same.
        expect(mirror.bytesToCopy, 205);
        await mirror.run();

        expect(File('${to.path}/sub/b.pmtiles').lengthSync(), 200);
        expect(File('${to.path}/small.json').existsSync(), isTrue);
        expect(File('${to.path}/gone.pmtiles').existsSync(), isFalse);
        expect(File('${to.path}/half.pmtiles.moving').existsSync(), isFalse);
        expect(File('${to.path}/c.pmtiles.download').existsSync(), isFalse);
        await mirror.plan();
        expect(mirror.bytesToCopy, 5, reason: 'only the small file again');
      },
    );

    test('a copy cut short leaves no file under the real name', () async {
      final from = Directory('${tmp.path}/from');
      final to = Directory('${tmp.path}/to');
      write('${from.path}/big.pmtiles', 3 << 20);
      final mirror = FolderMirror([(from, to)]);
      await mirror.plan();
      var chunks = 0;
      await expectLater(
        mirror.run(onProgress: (_) => chunks++, cancelled: () => chunks > 0),
        throwsA(isA<MirrorCancelled>()),
      );
      expect(File('${to.path}/big.pmtiles').existsSync(), isFalse);
      // The next run starts that file again.
      await mirror.plan();
      await mirror.run();
      expect(File('${to.path}/big.pmtiles').lengthSync(), 3 << 20);
      expect(File('${to.path}/big.pmtiles.moving').existsSync(), isFalse);
    });
  });

  group('MapStorage', () {
    test(
      'no card: the phone folders, as before, and nothing offered',
      () async {
        phoneFiles();
        final storage = await open(cardIn: false);
        await storage.follow();
        expect(storage.mapsRoot.path, '${support.path}/maps');
        expect(storage.modelDir.path, '${documents.path}/ft8');
        expect(storage.offersChoice, isFalse);
        expect(storage.move, isNull);
        expect(Directory('$card/maps').existsSync(), isFalse);
      },
    );

    test(
      'a card in: the files copy to it, and the next start uses it',
      () async {
        phoneFiles();
        // A world map left on the card by an earlier build.
        write('$card/maps/world@w0.pmtiles', 5);
        final first = await open();
        expect(first.choice, MapStorageChoice.card, reason: 'the default');
        expect(first.mapsRoot.path, '${support.path}/maps');
        expect(first.worldDir.path, first.mapsRoot.path);
        await first.follow();
        expect(first.move?.stage, MapMoveStage.copied);
        expect(File('$card/maps/packs/ri@abc.pmtiles').lengthSync(), 3000);
        expect(File('$card/maps/routing/ri/graph.bin').existsSync(), isTrue);
        expect(File('$card/ft8/model.tflite').lengthSync(), 4000);
        // The world map stays on the phone.
        expect(File('$card/maps/world@w1.pmtiles').existsSync(), isFalse);
        expect(File('$card/maps/world@w0.pmtiles').existsSync(), isFalse);
        // The phone copy stays while this run reads it.
        expect(File('${support.path}/maps/index.json').existsSync(), isTrue);

        // A pack downloaded after the copy, before the restart.
        write('${support.path}/maps/packs/ma@def.pmtiles', 500);
        final next = await open();
        expect(next.onCard, isTrue);
        expect(next.mapsRoot.path, '$card/maps');
        expect(next.modelDir.path, '$card/ft8');
        expect(next.worldDir.path, startsWith(cache.path));
        expect(File('$card/maps/packs/ma@def.pmtiles').lengthSync(), 500);
        await next.follow();
        expect(Directory('${support.path}/maps').existsSync(), isFalse);
        expect(Directory('${documents.path}/ft8').existsSync(), isFalse);
        expect(next.move, isNull);
      },
    );

    test('the card going out while the app runs, and back', () async {
      phoneFiles();
      await (await open()).follow();
      var cardIn = true;
      final storage = await MapStorage.open(
        support: support,
        documents: documents,
        cache: cache,
        cardFolder: () async => cardIn ? card : null,
        freeBytes: (_) async => null,
        downloadsBusy: () async => false,
      );
      expect(storage.onCard, isTrue);
      var changes = 0;
      storage.watchCard(onChange: () => changes++);

      cardIn = false;
      await storage.recheckCard();
      expect(storage.cardOut, isTrue);
      expect(storage.mapsUnavailable, isTrue);
      expect(changes, 1);
      await storage.recheckCard();
      expect(changes, 1, reason: 'no change, no call');

      cardIn = true;
      await storage.recheckCard();
      expect(storage.cardOut, isFalse);
      expect(storage.cardBack, isTrue);
      expect(storage.mapsUnavailable, isFalse);
      expect(changes, 2);
      storage.dispose();
    });

    test('out since the start, the card coming back says so', () async {
      phoneFiles();
      await (await open()).follow();
      await (await open()).follow();
      var cardIn = false;
      final storage = await MapStorage.open(
        support: support,
        documents: documents,
        cache: cache,
        cardFolder: () async => cardIn ? card : null,
        freeBytes: (_) async => null,
        downloadsBusy: () async => false,
      );
      expect(storage.missing, isTrue);
      storage.watchCard();
      cardIn = true;
      await storage.recheckCard();
      expect(storage.cardBack, isTrue);
      expect(storage.mapsUnavailable, isTrue, reason: 'until a reopen');
      cardIn = false;
      await storage.recheckCard();
      expect(storage.cardBack, isFalse);
      storage.dispose();
    });

    test('a download running at the next start: the move waits', () async {
      phoneFiles();
      await (await open()).follow();
      final next = await open(busy: true);
      expect(next.onCard, isFalse);
      expect(next.mapsRoot.path, '${support.path}/maps');
      expect(next.move?.stage, MapMoveStage.waiting);
      final later = await open();
      expect(later.onCard, isTrue);
    });

    test('a download paused when the copy ends: told at once', () async {
      phoneFiles();
      final storage = await open(busy: true);
      await storage.follow();
      expect(storage.move?.stage, MapMoveStage.waiting);
      expect(File('$card/maps/packs/ri@abc.pmtiles').existsSync(), isTrue);
      final next = await open(busy: true);
      expect(next.onCard, isFalse, reason: 'still waiting for it');
      final done = await open();
      expect(done.onCard, isTrue);
    });

    test('room for downloads: on a card, the phone\'s counts too', () async {
      phoneFiles();
      const gb = 1000 * 1000 * 1000;
      var cardFree = 9 * gb;
      const phoneFree = 4 * gb;
      Future<MapStorage> openWithCard() => MapStorage.open(
        support: support,
        documents: documents,
        cache: cache,
        cardFolder: () async => card,
        freeBytes: (path) async => path.startsWith(card) ? cardFree : phoneFree,
        downloadsBusy: () async => false,
      );
      final first = await openWithCard();
      expect(first.onCard, isFalse);
      expect(await first.freeForMaps(), phoneFree);
      await first.follow();

      final next = await openWithCard();
      expect(next.onCard, isTrue);
      expect(await next.freeForMaps(), phoneFree);
      cardFree = gb;
      expect(await next.freeForMaps(), gb);
    });

    test('not enough room on the card: nothing is copied', () async {
      phoneFiles();
      final storage = await open(free: 1000);
      await storage.follow();
      expect(storage.move?.stage, MapMoveStage.noRoom);
      expect(storage.move?.free, 1000);
      expect(Directory('$card/maps').existsSync(), isFalse);
    });

    test('choosing the phone again drops the copy made for the card', () async {
      phoneFiles();
      final storage = await open();
      await storage.follow();
      await storage.choose(MapStorageChoice.phone);
      expect(storage.move, isNull);
      expect(Directory('$card/maps').existsSync(), isFalse);
      final next = await open();
      expect(next.onCard, isFalse);
      expect(next.choice, MapStorageChoice.phone);
      await next.follow();
      expect(Directory('$card/maps').existsSync(), isFalse);
    });

    test(
      'the card out: maps open empty, and the phone can be chosen',
      () async {
        phoneFiles();
        await (await open()).follow();
        await (await open()).follow();
        final out = await open(cardIn: false);
        expect(out.missing, isTrue);
        expect(out.onCard, isFalse);
        expect(out.mapsRoot.path, startsWith(cache.path));
        await out.choose(MapStorageChoice.phone);
        expect(out.move?.stage, MapMoveStage.reopen);
        final next = await open(cardIn: false);
        expect(next.missing, isFalse);
        expect(next.mapsRoot.path, '${support.path}/maps');
        // The card's maps stay on it.
        expect(File('$card/maps/packs/ri@abc.pmtiles').existsSync(), isTrue);
      },
    );
  });
}
