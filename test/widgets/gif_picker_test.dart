import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/widgets/gif_picker.dart';

void main() {
  testWidgets('the Giphy line clears the navigation bar', (tester) async {
    tester.view.padding = const FakeViewPadding(bottom: 144);
    addTearDown(tester.view.resetPadding);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  GifPicker.show(context, onGifSelected: (_) {}),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final ratio = tester.view.devicePixelRatio;
    final screen = tester.view.physicalSize.height / ratio;
    final line = tester.getRect(find.text('Powered by GIPHY'));
    expect(line.bottom, lessThanOrEqualTo(screen - 144 / ratio));
    expect(
      tester.widget<BottomSheet>(find.byType(BottomSheet)).showDragHandle,
      isTrue,
    );
  });

  // Review, 2026-12-22: on a slow link the trending GIFs, answering after a
  // search, took the search's place, and Retry after a failed search showed
  // the trending ones.
  group('Giphy answering slowly', () {
    late List<Uri> asked;
    late Map<String, Completer<http.Response>> replies;

    http.Response gifs(String id) => http.Response(
      jsonEncode({
        'data': [
          {'id': id},
        ],
      }),
      200,
    );

    /// A few frames, as a spinner never settles.
    Future<void> frames(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    /// Runs [body] with the picker open, Giphy's answers held in [replies]
    /// by what was asked: "trending" or the search words.
    Future<void> withPicker(
      WidgetTester tester,
      List<String> picked,
      Future<void> Function() body,
    ) async {
      asked = [];
      replies = {};
      await http.runWithClient(
        () async {
          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () =>
                        GifPicker.show(context, onGifSelected: picked.add),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('open'));
          await frames(tester);
          await body();
        },
        () => MockClient((request) {
          asked.add(request.url);
          final key = request.url.path.endsWith('/trending')
              ? 'trending'
              : request.url.queryParameters['q']!;
          return (replies[key] = Completer()).future;
        }),
      );
    }

    Future<void> search(WidgetTester tester, String words) async {
      await tester.enterText(find.byType(TextField), words);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
    }

    testWidgets('a trending answer after a search is dropped', (tester) async {
      final picked = <String>[];
      await withPicker(tester, picked, () async {
        await search(tester, 'thumbs up');
        replies['thumbs up']!.complete(gifs('thumbs'));
        await frames(tester);
        replies['trending']!.complete(gifs('trending'));
        await frames(tester);

        await tester.tap(find.byIcon(Icons.gif_box).last);
        await tester.pumpAndSettle();
      });
      expect(picked, ['thumbs']);
    });

    testWidgets('Retry after a failed search searches again', (tester) async {
      await withPicker(tester, [], () async {
        replies['trending']!.complete(gifs('trending'));
        await frames(tester);
        await search(tester, 'cats');
        replies['cats']!.complete(http.Response('', 500));
        await frames(tester);

        await tester.tap(find.text('Retry'));
        await tester.pump();
        expect(asked.last.queryParameters['q'], 'cats');
        replies['cats']!.complete(gifs('cat'));
        await frames(tester);
      });
    });
  });
}
