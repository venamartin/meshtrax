import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/helpers/youtube_link.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/widgets/youtube_thumbnail.dart';

void main() {
  const link = YouTubeLink('dQw4w9WgXcQ', 'https://youtu.be/dQw4w9WgXcQ');

  Widget app(YouTubeLink link) => MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    // Loose, as in a chat bubble's column.
    home: Scaffold(
      body: Center(child: YouTubeThumbnail(link: link)),
    ),
  );

  double height(WidgetTester tester) =>
      tester.getSize(find.byType(YouTubeThumbnail)).height;

  testWidgets('a 16:9 picture at most 320 wide; a tap asks to open the link', (
    tester,
  ) async {
    // The picture as if it had come from YouTube: tests have no internet.
    final picture = await tester.runAsync(
      () => createTestImage(width: 480, height: 360),
    );
    imageCache.putIfAbsent(
      NetworkImage(link.thumbnailUrl),
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: picture!)),
      ),
    );
    addTearDown(imageCache.clear);

    await tester.pumpWidget(app(link));
    await tester.pump();
    final box = tester.getSize(find.byType(AspectRatio));
    expect(box.width, YouTubeThumbnail.maxWidth);
    expect(box.height, closeTo(YouTubeThumbnail.maxWidth * 9 / 16, 0.01));

    await tester.tap(find.byType(AspectRatio));
    await tester.pumpAndSettle();
    expect(find.text('Open Link?'), findsOneWidget);
    expect(find.text('https://youtu.be/dQw4w9WgXcQ'), findsOneWidget);
  });

  testWidgets('no room taken while it loads, nor when it fails', (
    tester,
  ) async {
    const other = YouTubeLink('aaaaaaaaaaa', 'https://youtu.be/aaaaaaaaaaa');
    await tester.pumpWidget(app(other));
    expect(height(tester), 0, reason: 'loading');

    // Tests have no internet: the request fails.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    expect(height(tester), 0, reason: 'failed');

    // A row that moves on to another message's link, then goes away.
    await tester.pumpWidget(
      app(const YouTubeLink('bbbbbbbbbbb', 'https://youtu.be/bbbbbbbbbbb')),
    );
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
