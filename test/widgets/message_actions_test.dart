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

  testWidgets('a long-press opens the sheet, with its drag handle and no '
      'Cancel row', (tester) async {
    await pump(tester, rightClick: false);
    await tester.longPress(find.text('a message with text'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(tester.widget<BottomSheet>(find.byType(BottomSheet)).showDragHandle,
        isTrue);
    expect(find.text('Cancel'), findsNothing);

    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    expect(picked, ['reply']);
    expect(find.byType(BottomSheet), findsNothing);
  });
  testWidgets('risky actions come last, after a divider, in their colour',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showMessageActions(context, [
              MessageAction(Icons.delete_outline, 'Delete', () {},
                  risky: Colors.red),
              MessageAction(Icons.copy, 'Copy', () {}),
            ]),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final copy = tester.getTopLeft(find.text('Copy')).dy;
    final divider = tester.getTopLeft(find.byType(Divider)).dy;
    final delete = tester.getTopLeft(find.text('Delete')).dy;
    expect(copy < divider && divider < delete, isTrue);
    expect(tester.widget<Text>(find.text('Delete')).style?.color, Colors.red);
  });

  for (final (path, hops, line) in [
    ('A277,BEEF', '2 hops', 'Ann to me, 2 hops:A277,BEEF'),
    ('A277', '1 hop', 'Ann to me, 1 hop:A277'),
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
