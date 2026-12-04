import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/message_actions.dart';
import 'package:meshtrax/widgets/message_text.dart';

// A message on a computer works as on a phone (owner, 2026-12-02): a click
// is a tap (the path), a long press opens the menu, and so does a
// right-click, or on a Mac a Control-click. Dragging over the text still
// selects it.
void main() {
  late List<String> log;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    log = [];
  });

  // As the chats draw a bubble on desktop.
  Future<void> pump(WidgetTester tester, String text) => tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AppSettingsService(),
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: ContextMenuRegion(
              onContextMenu: (_) => log.add('menu'),
              child: GestureDetector(
                onTap: () => log.add('path'),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.blue,
                  child: MessageText(
                    text: text,
                    style: const TextStyle(fontSize: 14),
                    onTap: () => log.add('path'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Offset onText(WidgetTester tester) =>
      tester.getTopLeft(find.byType(MessageText)) + const Offset(8, 6);

  Future<void> click(WidgetTester tester, Offset at) async {
    await tester.tapAt(at, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
  }

  Future<void> hold(
    WidgetTester tester,
    Offset at, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    final pointer = await tester.startGesture(at, kind: kind);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await pointer.up();
    await tester.pumpAndSettle();
  }

  testWidgets('a click on the text, or around it, is a tap', (tester) async {
    await pump(tester, 'on my way to the hut');
    await click(tester, onText(tester));
    await click(tester, tester.getTopLeft(find.byType(Container)) + const Offset(4, 4));
    expect(log, ['path', 'path']);
  });

  testWidgets('a click in a message with a list is a tap', (tester) async {
    await pump(tester, '- water\n- map');
    await click(tester, onText(tester) + const Offset(20, 0));
    expect(log, ['path']);
  });

  testWidgets('a long press opens the menu, and its release is no click',
      (tester) async {
    await pump(tester, 'on my way to the hut');
    await hold(tester, onText(tester));
    expect(log, ['menu']);
  });

  // 1.13.0 review: on a desktop touchscreen, or with a pen, a long press
  // reached nothing once the bubble's own long press was left to the region.
  // On the text itself a finger's long press selects, as selectable text
  // does on a touchscreen; around it, and with a pen anywhere, the menu.
  testWidgets('a long press with a finger around the text opens the menu',
      (tester) async {
    await pump(tester, 'on my way to the hut');
    await hold(
      tester,
      tester.getTopLeft(find.byType(Container)) + const Offset(4, 4),
      kind: PointerDeviceKind.touch,
    );
    expect(log, ['menu']);
  });

  testWidgets('a long press with a pen opens the menu, on the text too',
      (tester) async {
    await pump(tester, 'on my way to the hut');
    await hold(tester, onText(tester), kind: PointerDeviceKind.stylus);
    expect(log, ['menu']);
  });

  testWidgets('a tap with a finger is still a tap', (tester) async {
    await pump(tester, 'on my way to the hut');
    await tester.tapAt(onText(tester), kind: PointerDeviceKind.touch);
    await tester.pumpAndSettle();
    expect(log, ['path']);
  });

  testWidgets('a long press in a message with a list opens the menu',
      (tester) async {
    await pump(tester, '- water\n- map');
    await hold(tester, onText(tester) + const Offset(20, 0));
    expect(log, ['menu']);
  });

  testWidgets('a right-click opens the menu', (tester) async {
    await pump(tester, 'on my way to the hut');
    final mouse = await tester.startGesture(
      onText(tester),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await mouse.up();
    await tester.pumpAndSettle();
    expect(log, ['menu']);
  });

  testWidgets('a Control-click on a Mac opens the menu, and is no click',
      (tester) async {
    await pump(tester, 'on my way to the hut');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await click(tester, onText(tester));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await click(tester, onText(tester));
    expect(log, ['menu', 'path']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a drag selects text: no tap, no menu', (tester) async {
    await pump(tester, 'on my way to the hut');
    final mouse = await tester.startGesture(
      onText(tester),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(80, 0));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(log, isEmpty);
  });

  testWidgets('a click on a spoiler reveals it, and is no tap',
      (tester) async {
    await pump(tester, '||secret||');
    await click(tester, onText(tester));
    expect(log, isEmpty);
  });
}
