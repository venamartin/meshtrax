import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/helpers/youtube_link.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/message_text.dart';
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

  // The size the link's text is drawn at.
  double linkSize(WidgetTester tester, YouTubeLink link) {
    final text = tester.widget<MessageText>(
      find.byWidgetPredicate((w) => w is MessageText && w.text == link.url),
    );
    return text.style.fontSize!;
  }

  testWidgets('a 16:9 picture at most 320 wide, the link small below it; '
      'a tap asks to open the link', (tester) async {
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
    final box = tester.getRect(find.byType(AspectRatio));
    expect(box.width, YouTubeThumbnail.maxWidth);
    expect(box.height, closeTo(YouTubeThumbnail.maxWidth * 9 / 16, 0.01));

    final line = find.textContaining(link.url, findRichText: true);
    expect(tester.getTopLeft(line).dy, greaterThan(box.bottom));
    expect(linkSize(tester, link), textSize * YouTubeThumbnail.linkScale);
    expect(
      tester.getTopLeft(find.byKey(const Key('status'))).dy,
      greaterThan(box.bottom),
      reason: 'the message ends with the link',
    );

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
}
