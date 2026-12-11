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
  }) async {
    final picture = await tester.runAsync(
      () => createTestImage(width: w, height: h),
    );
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
      short.tallThumbnailUrl,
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

  testWidgets('a Short with no cover gets a tall frame from it', (
    tester,
  ) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/gzCvOvZ6IHM')!;
    await cache(
      tester,
      short.tallFrameUrl,
      576,
      1024,
      decodeWidth: (YouTubeThumbnail.maxWidth * tester.view.devicePixelRatio)
          .round(),
    );
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    // Tests have no internet: the cover fails.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump();
    final box = tester.getRect(find.byType(AspectRatio));
    expect(box.height, closeTo(box.width * 4 / 3, 0.01));
  });

  testWidgets('a Short with no tall picture gets the wide one', (tester) async {
    final short = YouTubeLink.find('https://youtube.com/shorts/$_noTall')!;
    await cache(tester, short.thumbnailUrl, 480, 360);
    addTearDown(imageCache.clear);
    await tester.pumpWidget(app(short));
    // Tests have no internet: the cover fails, then the frame.
    for (var i = 0; i < 2; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }
    await tester.pump();
    final box = tester.getRect(find.byType(AspectRatio));
    expect(box.width, YouTubeThumbnail.maxWidth);
    expect(find.text('youtube.com/shorts/$_noTall'), findsOneWidget);
  });
}

const _noTall = 'cccccccccc1';
