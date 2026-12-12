import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/widgets/message_actions.dart';

void main() {
  late List<String> picked;

  List<MessageAction> actions() => [
        MessageAction(Icons.reply, 'Reply', () => picked.add('reply')),
        MessageAction(Icons.copy, 'Copy', () => picked.add('copy')),
      ];

  Future<void> pump(WidgetTester tester, {required bool rightClick}) async {
    picked = [];
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: Center(
          child: Builder(
            builder: (context) => ContextMenuRegion(
              onContextMenu: rightClick
                  ? (at) => showMessageActions(context, actions(), position: at)
                  : null,
              child: GestureDetector(
                onLongPress: () => showMessageActions(context, actions()),
                // The bubble text: selectable on desktop, where it takes
                // right-clicks itself; plain on phones.
                // As MessageText draws it: no text menu of its own.
                child: rightClick
                    ? const SelectableText(
                        'a message with text',
                        contextMenuBuilder: null,
                      )
                    : const Text('a message with text'),
              ),
            ),
          ),
        ),
      ),
    ));
  }

  testWidgets('a right-click on the text opens the menu at the pointer',
      (tester) async {
    await pump(tester, rightClick: true);
    final at = tester.getCenter(find.byType(SelectableText));
    final mouse = await tester.startGesture(
      at,
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await mouse.up();
    await tester.pumpAndSettle();

    expect(find.byType(PopupMenuItem<MessageAction>), findsNWidgets(2));
    expect(find.text('Select all'), findsNothing, reason: 'one menu, ours');
    final menuTop = tester.getTopLeft(find.text('Reply'));
    expect((menuTop.dy - at.dy).abs(), lessThan(60));

    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(picked, ['copy']);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a left-click opens nothing', (tester) async {
    await pump(tester, rightClick: true);
    final mouse = await tester.startGesture(
      tester.getCenter(find.byType(SelectableText)),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuItem<MessageAction>), findsNothing);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a long-press opens the sheet, with Cancel', (tester) async {
    await pump(tester, rightClick: false);
    await tester.longPress(find.text('a message with text'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    expect(picked, ['reply']);
    expect(find.byType(BottomSheet), findsNothing);
  });
  for (final (path, hops, line) in [
    ('A277,BEEF', '2 hops', 'Ann → me, 2 hops: A277 › BEEF'),
    ('A277', '1 hop', 'Ann → me, 1 hop: A277'),
  ]) {
    testWidgets('Copy path copies one line to send back: $hops', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showMessageActions(context, [
                copyPathAction(context, 'Ann', path),
              ]),
              child: const Text('the message'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('the message'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy path'));
      await tester.pumpAndSettle();
      expect(copied, line);
      expect(find.text('Path copied ($hops)'), findsOneWidget);
    });
  }
}
