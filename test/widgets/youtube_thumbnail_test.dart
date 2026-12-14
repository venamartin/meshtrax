import 'dart:async';
import 'dart:io';
import 'dart:math';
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
  Future<void> cache(WidgetTester tester, String url, int w, int h) async {
    final picture = await tester.runAsync(() => _image(w, h));
    imageCache.putIfAbsent(
      NetworkImage(url),
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: picture!)),
      ),
    );
  }

  // A Short's thumbnail (1280x720 unless given) and its first frame, in
  // the Short's shape.
  Future<void> cacheShort(
    WidgetTester tester,
    YouTubeLink short, {
    int frameW = 270,
    int frameH = 480,
    int w = 1280,
    int h = 720,
  }) async {
    await cache(tester, short.pictureUrls.first, w, h);
    await cache(tester, short.shapeUrl, frameW, frameH);
  }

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

  RawImage shown(WidgetTester tester) =>
      tester.widget<RawImage>(find.byType(RawImage));

  Rect box(WidgetTester tester) => tester.getRect(find.byType(AspectRatio));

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

  testWidgets('a 16:9 picture at most 320 wide, the link small below it; '
      'a tap asks to open the link', (tester) async {
    await cache(tester, link.pictureUrls.first, 1280, 720);
    addTearDown(imageCache.clear);

    await tester.pumpWidget(app(link));
    await tester.pump();
    final picture = box(tester);
    expect(picture.width, YouTubeThumbnail.maxWidth);
    expect(picture.height, closeTo(YouTubeThumbnail.maxWidth * 9 / 16, 0.01));
    expect(shown(tester).fit, BoxFit.cover);

    final line = find.text('youtu.be/dQw4w9WgXcQ');
    expect(tester.getTopLeft(line).dy, greaterThan(picture.bottom));
    expect(linkSize(tester, link), textSize * YouTubeThumbnail.linkScale);
    expect(
      tester.getTopLeft(find.byKey(const Key('status'))).dy,
      greaterThan(picture.bottom),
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

  testWidgets('a video uploaded below HD gets its small thumbnail', (
    tester,
  ) async {
    const old = YouTubeLink('jNQXAC9IVRw', 'https://youtu.be/jNQXAC9IVRw');
    await cache(tester, old.thumbnailUrl, 480, 360);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(old));
    await failures(tester, 1);
    expect(shown(tester).image!.width, 480);
    expect(box(tester).width, YouTubeThumbnail.maxWidth);
  });

  testWidgets('the link alone, full size, while it loads and when it fails', (
    tester,
  ) async {
    const other = YouTubeLink('aaaaaaaaaaa', 'https://youtu.be/aaaaaaaaaaa');
    await tester.pumpWidget(app(other));
    expect(find.byType(AspectRatio), findsNothing, reason: 'loading');
    expect(linkSize(tester, other), textSize, reason: 'loading');

    await failures(tester, 2);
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

  testWidgets('a Short: the middle of its thumbnail in a 9:16 box, as wide '
      'as its link, the link below it', (tester) async {
    final short = YouTubeLink.find(
      'https://youtube.com/shorts/R-SBjl6Q-gI?is=yBgM7FZ6xnhoOfOL',
    )!;
    await cacheShort(tester, short);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await tester.pump();
    final picture = box(tester);
    final line = find.text('youtube.com/shorts/R-SBjl6Q-gI');
    expect(tester.getTopLeft(line).dy, greaterThan(picture.bottom));
    // As wide as its link, at least shortWidth, at most maxWidth, and no
    // taller than tallHeight (the test font draws every letter as a wide
    // square).
    expect(
      picture.width,
      closeTo(
        min(
          (tester.getSize(line).width + 4).clamp(
            YouTubeThumbnail.shortWidth,
            YouTubeThumbnail.maxWidth,
          ),
          YouTubeThumbnail.tallHeight * 9 / 16,
        ),
        0.01,
      ),
    );
    expect(picture.height, closeTo(picture.width * 16 / 9, 0.01));
    expect(picture.height, lessThanOrEqualTo(YouTubeThumbnail.tallHeight));
    // The middle 405x720 of the 1280x720 thumbnail fills the box: its
    // blurred sides fall outside it.
    expect(shown(tester).fit, BoxFit.none);
    expect(shown(tester).scale, closeTo(405 / picture.width, 0.001));
  });

  testWidgets('a screen recording keeps its narrower shape', (tester) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/PhTEuA-_vuI')!;
    await cacheShort(tester, short, frameW: 212, frameH: 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await tester.pump();
    final picture = box(tester);
    expect(picture.height, closeTo(picture.width * 480 / 212, 0.01));
    expect(shown(tester).scale, closeTo(720 * 212 / 480 / picture.width, 1e-3));
  });

  testWidgets('no taller than 9:21', (tester) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa1')!;
    await cacheShort(tester, short, frameW: 100, frameH: 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await tester.pump();
    final picture = box(tester);
    expect(picture.height, closeTo(picture.width * 21 / 9, 0.01));
  });

  testWidgets('a square Short gets a square box', (tester) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa3')!;
    await cacheShort(tester, short, frameW: 480, frameH: 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await tester.pump();
    final picture = box(tester);
    expect(picture.height, closeTo(picture.width, 0.01));
  });

  testWidgets('a /shorts/ link to a wide video gets a wide box', (
    tester,
  ) async {
    // youtube.com/shorts/dQw4w9WgXcQ plays the ordinary video, whose first
    // frame is 480x268: cut into a tall box it would lose most of itself.
    final wide = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa4')!;
    await cacheShort(tester, wide, frameW: 480, frameH: 268);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(wide));
    await tester.pump();
    final picture = box(tester);
    expect(picture.width, YouTubeThumbnail.maxWidth);
    expect(picture.height, closeTo(YouTubeThumbnail.maxWidth * 9 / 16, 0.01));
    expect(shown(tester).fit, BoxFit.cover);
  });

  testWidgets('a Short with no first frame gets a 9:16 box', (tester) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa5')!;
    await cache(tester, short.pictureUrls.first, 1280, 720);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    expect(find.byType(AspectRatio), findsNothing, reason: 'shape not here');
    await failures(tester, 1);
    final picture = box(tester);
    expect(picture.height, closeTo(picture.width * 16 / 9, 0.01));
  });

  testWidgets('an older Short with only the small thumbnail gets its middle', (
    tester,
  ) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/xSQ9GscVZRo')!;
    await cache(tester, short.thumbnailUrl, 480, 360);
    await cache(tester, short.shapeUrl, 202, 360);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 1);
    final picture = box(tester);
    expect(shown(tester).image!.width, 480);
    expect(picture.height, closeTo(picture.width * 360 / 202, 0.01));
    expect(shown(tester).scale, closeTo(202 / picture.width, 1e-3));
  });

  testWidgets('a Short\'s shape is remembered: back in view, at once', (
    tester,
  ) async {
    final youTube = answer(429);
    final short = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa6')!;
    await cacheShort(tester, short, frameW: 212, frameH: 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await tester.pump();

    // The first frame is gone from the cache: it isn't needed again.
    imageCache.clear();
    await cache(tester, short.pictureUrls.first, 1280, 720);
    await remount(tester, short);
    final picture = box(tester);
    expect(picture.height, closeTo(picture.width * 480 / 212, 0.01));
    await failures(tester, 1);
    expect(youTube.asked, 0);
  });

  testWidgets('with no internet the link shows alone after one try', (
    tester,
  ) async {
    final offline = _Offline();
    debugNetworkImageHttpClientProvider = () => offline;
    addTearDown(() => debugNetworkImageHttpClientProvider = null);
    final short = YouTubeLink.find('https://youtube.com/shorts/aaaaaaaaaa7')!;
    await tester.pumpWidget(app(short));
    await failures(tester, 3);
    expect(find.byType(AspectRatio), findsNothing);
    expect(linkSize(tester, short), textSize);
    expect(
      offline.asked,
      2,
      reason: 'the thumbnail and the first frame, each once: no internet '
          'is not "YouTube hasn\'t it"',
    );

    // Not remembered: back in view, it asks again.
    await remount(tester, short);
    await failures(tester, 1);
    expect(offline.asked, 4);
  });

  testWidgets('a 404 is remembered: back in view, it isn\'t asked again', (
    tester,
  ) async {
    final youTube = answer(404);
    final short = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb1')!;
    await cache(tester, short.thumbnailUrl, 480, 360);
    await cache(tester, short.shapeUrl, 270, 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 2);
    expect(shown(tester).image!.width, 480);
    expect(youTube.asked, 1, reason: 'maxresdefault');

    await remount(tester, short);
    expect(find.byType(AspectRatio), findsOneWidget, reason: 'at once');
    await failures(tester, 2);
    expect(youTube.asked, 1);
  });

  testWidgets('a rate limit isn\'t remembered', (tester) async {
    final youTube = answer(429);
    final short = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb2')!;
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 3);
    expect(find.byType(AspectRatio), findsNothing);
    expect(youTube.asked, 3, reason: 'each picture and the first frame once');

    // Later YouTube answers again: back in view, the large one is asked for.
    await cacheShort(tester, short);
    await remount(tester, short);
    await tester.pump();
    expect(shown(tester).image!.width, 1280);
  });

  testWidgets('a video with no picture yet is asked again later', (
    tester,
  ) async {
    // Just uploaded: YouTube has made none of its pictures yet.
    final youTube = answer(404);
    final short = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb3')!;
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 3);
    expect(find.byType(AspectRatio), findsNothing);
    expect(youTube.asked, 3);

    // Back in view: the large one YouTube said it hasn't isn't asked
    // again; the small one and the first frame are.
    await remount(tester, short);
    await failures(tester, 2);
    expect(youTube.asked, 5);

    await cache(tester, short.thumbnailUrl, 480, 360);
    await remount(tester, short);
    await failures(tester, 1);
    expect(find.byType(AspectRatio), findsOneWidget);
  });

  testWidgets('the picture that came is the one asked for next time', (
    tester,
  ) async {
    final youTube = answer(429);
    final short = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb4')!;
    await cache(tester, short.thumbnailUrl, 480, 360);
    await cache(tester, short.shapeUrl, 270, 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    await failures(tester, 1);
    expect(shown(tester).image!.width, 480);
    expect(youTube.asked, 1);

    await remount(tester, short);
    expect(find.byType(AspectRatio), findsOneWidget, reason: 'at once');
    await failures(tester, 1);
    expect(youTube.asked, 1, reason: 'the large one isn\'t asked again');
  });

  testWidgets('a row reused for another message shows that one\'s picture', (
    tester,
  ) async {
    final first = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb5')!;
    final second = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb6')!;
    await cacheShort(tester, first);
    await cacheShort(tester, second, w: 640, h: 360);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(first));
    await tester.pump();
    expect(shown(tester).image!.width, 1280);

    await tester.pumpWidget(app(second));
    await tester.pump();
    expect(shown(tester).image!.width, 640);
    expect(find.text(second.label), findsOneWidget);
  });

  testWidgets('a row reused while its first frame is on its way takes the '
      'new one\'s shape', (tester) async {
    answer(429);
    final first = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb7')!;
    final second = YouTubeLink.find('https://youtube.com/shorts/bbbbbbbbbb8')!;
    await cache(tester, first.pictureUrls.first, 1280, 720);
    // The first one's frame, held back until the test lets it come.
    final arrive = Completer<ImageInfo>();
    imageCache.putIfAbsent(
      NetworkImage(first.shapeUrl),
      () => OneFrameImageStreamCompleter(arrive.future),
    );
    await cacheShort(tester, second, frameW: 480, frameH: 480);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(first));
    await tester.pump();
    expect(find.byType(AspectRatio), findsNothing);

    await tester.pumpWidget(app(second));
    await tester.pump();
    final frame = await tester.runAsync(() => _image(212, 480));
    arrive.complete(ImageInfo(image: frame!));
    await failures(tester, 1);
    final picture = box(tester);
    expect(picture.height, closeTo(picture.width, 0.01), reason: 'square');
  });
}

// A picture with something in it: grey and black stripes.
Future<ui.Image> _image(int w, int h) {
  final pixels = Uint8List(w * h * 4);
  for (var i = 0; i < w * h; i++) {
    final shade = (i ~/ w) % 8 < 4 ? 200 : 0;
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
