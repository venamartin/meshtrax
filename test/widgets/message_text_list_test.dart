import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/message_text.dart';

// Bulleted lists hang (owner, 2026-11-18): a bullet's wrapped lines line up
// under its text, not under the bullet. A message with no list is drawn as
// it always was.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  Future<void> pump(WidgetTester tester, String text) => tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AppSettingsService(),
      child: MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: MessageText(
                text: text,
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('a bullet that wraps lines up under its text', (tester) async {
    await pump(
      tester,
      'Packing list:\n- Radio and a spare battery pack for the trip\n- Water',
    );
    expect(find.text('•'), findsNWidgets(2));
    final left = tester.getTopLeft(find.byType(MessageText)).dx;
    final item = find.textContaining('Radio and a spare');
    // 1.25 em of bullet at 10 px.
    expect(tester.getTopLeft(item).dx, closeTo(left + 12.5, 0.01));
    expect(tester.getSize(item).height, greaterThan(15), reason: 'it wraps');
    expect(tester.getTopLeft(find.textContaining('Packing list:')).dx, left);
    expect(
      tester.getTopLeft(find.textContaining('Water')).dy,
      greaterThan(tester.getBottomLeft(item).dy - 0.01),
    );
  });

  testWidgets('a message with no list is one text, as before', (tester) async {
    await pump(tester, 'a - dash, *italic* and\n-5 degrees');
    expect(find.text('•'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(MessageText),
        matching: find.byType(Column),
      ),
      findsNothing,
    );
  });

  testWidgets('a table: rows line up, numbers on the right, a smaller header', (
    tester,
  ) async {
    await pump(
      tester,
      'Forecast:\n|Day|Hi|Lo\n|Mon|72|51\n|Tue|68|49\n|Wed|101|7\nDry.',
    );
    expect(find.byType(Table), findsOneWidget);
    final day = tester.getTopLeft(find.text('Day')).dx;
    expect(tester.getTopLeft(find.text('Mon')).dx, day);
    expect(
      tester.getTopLeft(find.text('Mon')).dy,
      greaterThan(tester.getBottomLeft(find.text('Day')).dy - 0.01),
    );
    expect(find.textContaining('Forecast:'), findsOneWidget);
    // A column of numbers lines up on the right; text on the left.
    expect(
      tester.getTopRight(find.text('72')).dx,
      closeTo(tester.getTopRight(find.text('68')).dx, 0.01),
    );
    expect(
      tester.getTopRight(find.text('Hi')).dx,
      closeTo(tester.getTopRight(find.text('72')).dx, 0.01),
    );
    // The header is smaller than the rows.
    expect(
      tester.getSize(find.text('Day')).height,
      lessThan(tester.getSize(find.text('Mon')).height),
    );
    expect(
      tester.getTopLeft(find.textContaining('Dry.')).dy,
      greaterThan(tester.getBottomLeft(find.text('Wed')).dy),
    );
  });

  testWidgets('a table wider than the bubble is drawn smaller to fit', (
    tester,
  ) async {
    await pump(
      tester,
      '|Repeater|Frequency|Last heard\n|Ridge top north|910.525 MHz|2 minutes ago',
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(FittedBox)).width,
      lessThanOrEqualTo(200),
    );
  });
}
