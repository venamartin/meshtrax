import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/widgets/map_controls.dart';
import 'package:traxmap/traxmap.dart';

import '../helpers/map_fakes.dart';

void main() {
  var searches = 0;

  Future<void> pumpControls(WidgetTester tester) {
    searches = 0;
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          floatingActionButton: MapControls(
            controller: OfflineMapController(),
            onLayers: () {},
            onSearch: () => searches++,
          ),
        ),
      ),
    );
  }

  Future<void> hoverOverSearch(
    WidgetTester tester,
    PointerDeviceKind kind,
  ) async {
    final pointer = await tester.createGesture(kind: kind);
    await pointer.addPointer(location: Offset.zero);
    addTearDown(pointer.removePointer);
    await pointer.moveTo(tester.getCenter(mapButton('Search')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('on a phone a held button acts as a tap and shows no label', (
    tester,
  ) async {
    await pumpControls(tester);

    final hold = await tester.startGesture(
      tester.getCenter(mapButton('Search')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Search'), findsNothing);
    await hold.up();
    await tester.pump();

    expect(searches, 1);
    expect(find.text('Search'), findsNothing);
  });

  testWidgets('on a phone a pen held over a button shows no label', (
    tester,
  ) async {
    await pumpControls(tester);

    await hoverOverSearch(tester, PointerDeviceKind.stylus);

    expect(find.text('Search'), findsNothing);
  });

  testWidgets('on a phone a screen reader still gets the buttons\' names', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpControls(tester);

    for (final name in ['Search', 'Map layers']) {
      final button = tester.getSemantics(mapButton(name)).getSemanticsData();
      expect(button.label, name);
      expect(button.hasAction(SemanticsAction.tap), isTrue);
    }
    semantics.dispose();
  });

  testWidgets(
    'on a desktop a mouse over a button still shows its label',
    (tester) async {
      await pumpControls(tester);

      await hoverOverSearch(tester, PointerDeviceKind.mouse);

      expect(find.text('Search'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );
}
