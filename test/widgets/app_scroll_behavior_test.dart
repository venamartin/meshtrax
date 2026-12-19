import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/widgets/app_scroll_behavior.dart';
import 'package:meshtrax/widgets/mention_composer.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

// iPhone users, 2026-12: the keyboard did not go when they swiped down. The
// iPhone keyboard has no key that closes it and iOS has no Back gesture.
final _box = FocusNode();

Widget _host(Widget list) => MaterialApp(
  scrollBehavior: const AppScrollBehavior(),
  home: Scaffold(
    body: Column(
      children: [
        Expanded(child: list),
        TextField(focusNode: _box),
      ],
    ),
  ),
);

ListView _rows() => ListView.builder(
  itemCount: 60,
  itemBuilder: (_, i) => ListTile(title: Text('row $i')),
);

Future<bool> _focusedAfterDrag(WidgetTester tester, Finder list) async {
  await tester.showKeyboard(find.byType(TextField));
  expect(tester.testTextInput.isVisible, isTrue);
  await tester.drag(list, const Offset(0, 200));
  await tester.pumpAndSettle();
  return _box.hasFocus;
}

void main() {
  testWidgets('on iOS a drag on a list closes the keyboard', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(_host(_rows()));
    expect(await _focusedAfterDrag(tester, find.byType(ListView)), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the chats\' list closes it too', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(
      _host(
        ScrollablePositionedList.builder(
          reverse: true,
          itemCount: 60,
          itemBuilder: (_, i) => ListTile(title: Text('message $i')),
        ),
      ),
    );
    expect(
      await _focusedAfterDrag(tester, find.byType(ScrollablePositionedList)),
      isFalse,
    );
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('on Android a drag leaves the keyboard up', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(_host(_rows()));
    expect(await _focusedAfterDrag(tester, find.byType(ListView)), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('on iOS a drag on the @ list leaves the keyboard up', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(
      _host(
        Align(
          alignment: Alignment.bottomCenter,
          child: MentionsPanel(
            itemCount: 20,
            itemBuilder: (_, i) => ListTile(title: Text('name $i')),
          ),
        ),
      ),
    );
    expect(await _focusedAfterDrag(tester, find.byType(ListView)), isTrue);
    debugDefaultTargetPlatformOverride = null;
  });
}
