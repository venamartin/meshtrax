import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/helpers/youtube_link.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/youtube_thumbnail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const link = YouTubeLink('dQw4w9WgXcQ', 'https://youtu.be/dQw4w9WgXcQ');
  const textSize = 14.0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  Widget app(YouTubeLink link) => ChangeNotifierProvider(
    create: (_) => AppSettingsService(),
    child: MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Loose, as in a chat bubble's column.
      home: Scaffold(
        body: Center(
          child: YouTubeThumbnail(
            link: link,
            style: const TextStyle(fontSize: textSize),
            trailing: const [Icon(Icons.done_all, key: Key('status'))],
          ),
        ),
      ),
    ),
  );

  // The size the short link under the picture is drawn at.
  double linkSize(WidgetTester tester, YouTubeLink link) =>
      tester.widget<Text>(find.text(link.label)).style!.fontSize!;

  // A picture as if it had come from YouTube: tests have no internet.
  // A Short's picture is decoded at the width it shows: its key says so.
  Future<void> cache(
    WidgetTester tester,
    String url,
    int w,
    int h, {
    int? decodeWidth,
    bool blank = false,
  }) async {
    final picture = await tester.runAsync(() => _image(w, h, blank: blank));
    final key = decodeWidth == null
        ? NetworkImage(url)
        : await tester.runAsync(
            () => ResizeImage(
              NetworkImage(url),
              width: decodeWidth,
            ).obtainKey(ImageConfiguration.empty),
          );
    imageCache.putIfAbsent(
      key!,
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: picture!)),
      ),
    );
  }

  testWidgets('a 16:9 picture at most 320 wide, the link small below it; '
      'a tap asks to open the link', (tester) async {
    await cache(tester, link.thumbnailUrl, 480, 360);
    addTearDown(imageCache.clear);

    await tester.pumpWidget(app(link));
    await tester.pump();
    final box = tester.getRect(find.byType(AspectRatio));
    expect(box.width, YouTubeThumbnail.maxWidth);
    expect(box.height, closeTo(YouTubeThumbnail.maxWidth * 9 / 16, 0.01));

    final line = find.text('youtu.be/dQw4w9WgXcQ');
    expect(tester.getTopLeft(line).dy, greaterThan(box.bottom));
    expect(linkSize(tester, link), textSize * YouTubeThumbnail.linkScale);
    expect(
      tester.getTopLeft(find.byKey(const Key('status'))).dy,
      greaterThan(box.bottom),
      reason: 'the message ends with the link',
    );

    await tester.tap(line);
    await tester.pumpAndSettle();
    expect(find.text('Open Link?'), findsOneWidget, reason: 'the link too');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AspectRatio));
    await tester.pumpAndSettle();
    expect(find.text('Open Link?'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('https://youtu.be/dQw4w9WgXcQ'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the link alone, full size, while it loads and when it fails', (
    tester,
  ) async {
    const other = YouTubeLink('aaaaaaaaaaa', 'https://youtu.be/aaaaaaaaaaa');
    await tester.pumpWidget(app(other));
    expect(find.byType(AspectRatio), findsNothing, reason: 'loading');
    expect(linkSize(tester, other), textSize, reason: 'loading');

    // Tests have no internet: the request fails.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    expect(find.byType(AspectRatio), findsNothing, reason: 'failed');
    expect(linkSize(tester, other), textSize, reason: 'failed');
    expect(find.byKey(const Key('status')), findsOneWidget);

    // A row that moves on to another message's link, then goes away.
    await tester.pumpWidget(
      app(const YouTubeLink('bbbbbbbbbbb', 'https://youtu.be/bbbbbbbbbbb')),
    );
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('a Short: a tall 3:4 picture, its short link below it', (
    tester,
  ) async {
    final short = YouTubeLink.find(
      'https://youtube.com/shorts/R-SBjl6Q-gI?is=yBgM7FZ6xnhoOfOL',
    )!;
    await cache(
      tester,
      short.pictureUrls[0],
      576,
      1024,
      decodeWidth: (YouTubeThumbnail.maxWidth * tester.view.devicePixelRatio)
          .round(),
    );
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await tester.pump();
    final box = tester.getRect(find.byType(AspectRatio));
    final line = find.text('youtube.com/shorts/R-SBjl6Q-gI');
    expect(tester.getTopLeft(line).dy, greaterThan(box.bottom));
    // As wide as its link, at least shortWidth, at most maxWidth (the
    // test font draws every letter as a wide square).
    expect(
      box.width,
      closeTo(
        (tester.getSize(line).width + 4).clamp(
          YouTubeThumbnail.shortWidth,
          YouTubeThumbnail.maxWidth,
        ),
        0.01,
      ),
    );
    expect(box.height, closeTo(box.width * 4 / 3, 0.01));
  });

  // A tall still as if it had come from YouTube, under the key the widget
  // asks for it by.
  Future<void> cacheTall(
    WidgetTester tester,
    String url,
    int w,
    int h, {
    bool blank = false,
  }) => cache(
    tester,
    url,
    w,
    h,
    decodeWidth: (YouTubeThumbnail.maxWidth * tester.view.devicePixelRatio)
        .round(),
    blank: blank,
  );

  // Tests have no internet: each request YouTube would answer fails with
  // 400, which counts as "it hasn't that picture".
  Future<void> failures(WidgetTester tester, int count) async {
    for (var i = 0; i < count; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }
    await tester.pump();
  }

  // The pixel width of the picture on screen.
  int shownWidth(WidgetTester tester) =>
      tester.widget<RawImage>(find.byType(RawImage)).image!.width;

  testWidgets('a Short with no cover gets a tall frame from it', (
    tester,
  ) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/gzCvOvZ6IHM')!;
    await cacheTall(tester, short.pictureUrls[1], 576, 1024);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 1);
    final box = tester.getRect(find.byType(AspectRatio));
    expect(box.height, closeTo(box.width * 4 / 3, 0.01));
  });

  testWidgets('an older Short with neither gets its small first frame', (
    tester,
  ) async {
    // xSQ9GscVZRo (2021): oardefault and oar2 are 404, frame0 202x360.
    final short = YouTubeLink.find('https://youtube.com/shorts/xSQ9GscVZRo')!;
    await cacheTall(tester, short.pictureUrls[2], 202, 360);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    // Two failures, then the frame is looked at.
    await failures(tester, 3);
    final box = tester.getRect(find.byType(AspectRatio));
    expect(box.height, closeTo(box.width * 4 / 3, 0.01));
    expect(shownWidth(tester), 202);
  });

  testWidgets('the cover wins over the frames when YouTube has them all', (
    tester,
  ) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa2')!;
    await cacheTall(tester, short.pictureUrls[0], 540, 960);
    await cacheTall(tester, short.pictureUrls[1], 360, 640);
    await cacheTall(tester, short.pictureUrls[2], 270, 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await tester.pump();
    expect(shownWidth(tester), 540);
  });

  testWidgets('a square still stays tall', (tester) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa3')!;
    await cacheTall(tester, short.pictureUrls[0], 480, 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await tester.pump();
    final box = tester.getRect(find.byType(AspectRatio));
    expect(box.height, closeTo(box.width * 4 / 3, 0.01));
  });

  testWidgets('a /shorts/ link to a wide video gets a wide box', (
    tester,
  ) async {
    // youtube.com/shorts/dQw4w9WgXcQ plays the ordinary video, whose oar2
    // is 1920x1080: cropped into a tall box it would lose most of itself.
    final wide = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa4')!;
    await cacheTall(tester, wide.pictureUrls[1], 960, 540);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(wide));
    await failures(tester, 1);
    final box = tester.getRect(find.byType(AspectRatio));
    expect(box.width, YouTubeThumbnail.maxWidth);
    expect(box.height, closeTo(YouTubeThumbnail.maxWidth * 9 / 16, 0.01));
  });

  testWidgets('back in view, a row starts at the picture YouTube had', (
    tester,
  ) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa5')!;
    await cacheTall(tester, short.pictureUrls[1], 576, 1024);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 1);
    expect(find.byType(AspectRatio), findsOneWidget);

    // Scrolled away and back: the cover isn't asked for again, so the
    // picture is there in the first frame instead of after a failure.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(short));
    expect(find.byType(AspectRatio), findsOneWidget);
  });

  testWidgets('with no internet the link shows alone after one try', (
    tester,
  ) async {
    final offline = _Offline();
    debugNetworkImageHttpClientProvider = () => offline;
    addTearDown(() => debugNetworkImageHttpClientProvider = null);
    final short = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa6')!;
    await tester.pumpWidget(app(short));
    await failures(tester, 3);
    expect(find.byType(AspectRatio), findsNothing);
    expect(linkSize(tester, short), textSize);
    expect(offline.asked, 1, reason: 'no internet is not "YouTube hasn\'t it"');

    // Not remembered: back in view, it asks again.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(short));
    await failures(tester, 1);
    expect(offline.asked, 2);
  });

  // YouTube answering every request with [status], counting what it was
  // asked for. Pictures planted in the cache are never asked for.
  _Answers answer(int status) {
    final youTube = _Answers(status);
    debugNetworkImageHttpClientProvider = () => youTube;
    addTearDown(() => debugNetworkImageHttpClientProvider = null);
    return youTube;
  }

  Future<void> remount(WidgetTester tester, YouTubeLink link) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app(link));
  }

  testWidgets('a 404 is remembered: back in view, it isn\'t asked again', (
    tester,
  ) async {
    final youTube = answer(404);
    final short = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb1')!;
    await cacheTall(tester, short.pictureUrls[2], 270, 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 3);
    expect(shownWidth(tester), 270);
    expect(youTube.asked, 2, reason: 'oardefault and oar2');

    await remount(tester, short);
    expect(find.byType(AspectRatio), findsOneWidget, reason: 'at once');
    await failures(tester, 2);
    expect(youTube.asked, 2);
  });

  testWidgets('a blank first frame gives way to the wide picture', (
    tester,
  ) async {
    // -giKKkCoct8 (2021): no cover, no oar2, and a black first frame.
    final youTube = answer(404);
    final short = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb7')!;
    await cacheTall(tester, short.pictureUrls[2], 270, 480, blank: true);
    await cache(tester, short.thumbnailUrl, 480, 360);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 3);
    expect(shownWidth(tester), 480);
    final box = tester.getRect(find.byType(AspectRatio));
    expect(box.height, closeTo(YouTubeThumbnail.maxWidth * 9 / 16, 0.01));
    expect(youTube.asked, 2, reason: 'oardefault and oar2');

    // Back in view: the wide picture at once, nothing asked or looked at.
    await remount(tester, short);
    expect(shownWidth(tester), 480);
    await failures(tester, 2);
    expect(youTube.asked, 2);
  });

  testWidgets('a first frame with something in it shows at once next time', (
    tester,
  ) async {
    answer(404);
    final short = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb8')!;
    await cacheTall(tester, short.pictureUrls[2], 270, 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 3);
    expect(shownWidth(tester), 270);

    await remount(tester, short);
    expect(shownWidth(tester), 270, reason: 'not looked at again');
  });

  testWidgets('a row reused before its frame is looked at shows the new one', (
    tester,
  ) async {
    answer(404);
    final first = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb9')!;
    final second = YouTubeLink.find('https://youtube.com/shorts/cccccccccc2')!;
    // The first one's frame, held back until the test lets it come.
    final arrive = Completer<ImageInfo>();
    final frameKey = await tester.runAsync(
      () => ResizeImage(
        NetworkImage(first.pictureUrls[2]),
        width: (YouTubeThumbnail.maxWidth * tester.view.devicePixelRatio)
            .round(),
      ).obtainKey(ImageConfiguration.empty),
    );
    imageCache.putIfAbsent(
      frameKey!,
      () => OneFrameImageStreamCompleter(arrive.future),
    );
    await cacheTall(tester, second.pictureUrls[0], 360, 640);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(first));
    await failures(tester, 2);

    // The frame comes, and the row moves on while it is being looked at.
    final frame = await tester.runAsync(() => _image(270, 480));
    arrive.complete(ImageInfo(image: frame!));
    await tester.pump();
    await tester.pumpWidget(app(second));
    expect(shownWidth(tester), 360);
    await failures(tester, 2);
    expect(shownWidth(tester), 360);
  });

  testWidgets('a rate limit isn\'t remembered', (tester) async {
    final youTube = answer(429);
    final short = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb2')!;
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 4);
    expect(find.byType(AspectRatio), findsNothing);
    expect(youTube.asked, 4, reason: 'each picture once');

    // Later YouTube answers again: back in view, the cover is asked for.
    await cacheTall(tester, short.pictureUrls[0], 540, 960);
    await remount(tester, short);
    await tester.pump();
    expect(shownWidth(tester), 540);
  });

  testWidgets('a video with no picture yet is asked again later', (
    tester,
  ) async {
    // Just uploaded: YouTube has made none of its pictures yet.
    final youTube = answer(404);
    final short = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb3')!;
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 4);
    expect(find.byType(AspectRatio), findsNothing);
    expect(youTube.asked, 4);

    // Back in view: the three tall ones YouTube said it hasn't aren't
    // asked again, the wide one is.
    await remount(tester, short);
    await failures(tester, 1);
    expect(youTube.asked, 5);

    await cache(tester, short.thumbnailUrl, 480, 360);
    await remount(tester, short);
    await tester.pump();
    expect(find.byType(AspectRatio), findsOneWidget);
  });

  testWidgets('the picture that came is the one asked for next time', (
    tester,
  ) async {
    final youTube = answer(429);
    final short = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb4')!;
    await cacheTall(tester, short.pictureUrls[1], 576, 1024);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 1);
    expect(shownWidth(tester), 576);
    expect(youTube.asked, 1);

    await remount(tester, short);
    expect(find.byType(AspectRatio), findsOneWidget, reason: 'at once');
    await failures(tester, 1);
    expect(youTube.asked, 1, reason: 'the cover isn\'t asked again');
  });

  testWidgets('a row reused for another message shows that one\'s picture', (
    tester,
  ) async {
    final first = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb5')!;
    final second = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb6')!;
    await cacheTall(tester, first.pictureUrls[0], 540, 960);
    await cacheTall(tester, second.pictureUrls[0], 360, 640);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(first));
    await tester.pump();
    expect(shownWidth(tester), 540);

    await tester.pumpWidget(app(second));
    await tester.pump();
    expect(shownWidth(tester), 360);
    expect(find.text(second.label), findsOneWidget);
  });

  testWidgets('a Short with no tall picture gets the wide one', (tester) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/$_noTall')!;
    await cache(tester, short.thumbnailUrl, 480, 360);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 3);
    final box = tester.getRect(find.byType(AspectRatio));
    expect(box.width, YouTubeThumbnail.maxWidth);
    expect(find.text('youtube.com/shorts/$_noTall'), findsOneWidget);
  });

  group('a blank picture', () {
    // A picture 100 wide and 60 high: 25 x 15 = 375 spots are looked at.
    ByteData picture(List<int> Function(int x, int y) colour) {
      final data = ByteData(100 * 60 * 4);
      for (var y = 0; y < 60; y++) {
        for (var x = 0; x < 100; x++) {
          final c = colour(x, y);
          for (var k = 0; k < 3; k++) {
            data.setUint8((y * 100 + x) * 4 + k, c[k]);
          }
          data.setUint8((y * 100 + x) * 4 + 3, 255);
        }
      }
      return data;
    }

    bool blank(List<int> Function(int x, int y) colour) =>
        YouTubeThumbnail.isBlank(picture(colour), 100);

    test('one colour, black or not', () {
      expect(blank((_, _) => [0, 0, 0]), isTrue);
      expect(blank((_, _) => [64, 224, 232]), isTrue);
    });

    test('a JPEG\'s small wobbles are still one colour', () {
      expect(blank((x, _) => [100, 100, x % 8 < 4 ? 100 : 124]), isTrue);
      expect(blank((x, _) => [100, 100, x % 8 < 4 ? 100 : 125]), isFalse);
    });

    test('a spot under 1 in 100 is blank, over it is a picture', () {
      // Spots fall on every fourth pixel: x < 12 on the top row is 3 of
      // 375, x < 16 is 4.
      List<int> Function(int, int) spot(int width) =>
          (x, y) => x < width && y < 4 ? [255, 255, 255] : [0, 0, 0];
      expect(blank(spot(12)), isTrue);
      expect(blank(spot(16)), isFalse);
    });

    test('a dark scene is a picture', () {
      expect(blank((_, y) => y < 30 ? [10, 10, 20] : [40, 40, 60]), isFalse);
    });

    test('it looks at every fourth pixel along each row', () {
      // 102 wide: white everywhere but the looked-at columns.
      final data = ByteData(102 * 60 * 4);
      for (var i = 0; i < 102 * 60; i++) {
        final shade = (i % 102) % 4 == 0 ? 0 : 255;
        for (var k = 0; k < 3; k++) {
          data.setUint8(i * 4 + k, shade);
        }
      }
      expect(YouTubeThumbnail.isBlank(data, 102), isTrue);
    });
  });
}

// A picture with something in it (grey and black stripes), or a blank one
// (all black), as YouTube's might be.
Future<ui.Image> _image(int w, int h, {bool blank = false}) {
  final pixels = Uint8List(w * h * 4);
  for (var i = 0; i < w * h; i++) {
    final shade = !blank && (i ~/ w) % 8 < 4 ? 200 : 0;
    pixels.setAll(i * 4, [shade, shade, shade, 255]);
  }
  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    pixels,
    w,
    h,
    ui.PixelFormat.rgba8888,
    done.complete,
  );
  return done.future;
}

/// A phone with no internet: every request fails before YouTube answers.
class _Offline implements HttpClient {
  int asked = 0;

  @override
  Future<HttpClientRequest> getUrl(Uri url) {
    asked++;
    return Future.error(const SocketException('offline'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _noTall = 'cccccccccc1';

/// YouTube answering every request with one status.
class _Answers implements HttpClient {
  _Answers(this.status);

  final int status;
  int asked = 0;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    asked++;
    return _Request(_Response(status));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Request implements HttpClientRequest {
  _Request(this.response);

  final HttpClientResponse response;

  @override
  Future<HttpClientResponse> close() async => response;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Response implements HttpClientResponse {
  _Response(this.statusCode);

  @override
  final int statusCode;

  @override
  Future<E> drain<E>([E? futureValue]) async => futureValue as E;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
