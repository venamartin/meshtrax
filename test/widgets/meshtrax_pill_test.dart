import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/widgets/contact_name.dart';
import 'package:meshtrax/widgets/meshtrax_pill.dart';

// Owner, 2026-11-28: "What if MeshTrax goes to MT when space is limited?"
// The pill after a name says MeshTrax while the whole name fits beside it,
// and MT when the word would cut the name short.
void main() {
  Widget row(String name, double width) => MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: Row(
                children: [
                  Flexible(
                    child: NameWithMeshTraxPill(name: ContactName(name)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  testWidgets('a short name has the word beside it', (tester) async {
    await tester.pumpWidget(row('Redtail', 300));
    expect(tester.getSemantics(find.text('MeshTrax')), isNotNull);
    expect(find.text('MT').hitTestable(), findsNothing);
    expect(find.text('MeshTrax').hitTestable(), findsOneWidget);
  });

  testWidgets('a name the word would cut has MT beside it, whole', (
    tester,
  ) async {
    const name = 'A long radio name here';
    await tester.pumpWidget(row(name, 600));
    final whole = tester.getSize(find.text(name)).width;
    final word = tester.getSize(find.text('MeshTrax')).width;
    final short = tester.getSize(find.text('MT')).width;
    // Just wide enough for the name and MT, not for the name and the word.
    await tester.pumpWidget(row(name, whole + 6 + short + 20));
    expect(whole + 6 + word + 16, greaterThan(whole + 6 + short + 20));
    expect(find.text('MT').hitTestable(), findsOneWidget);
    expect(find.text('MeshTrax').hitTestable(), findsNothing);
    expect(tester.getSize(find.text(name)).width, whole);
  });

  testWidgets('MT is read out as MeshTrax', (tester) async {
    await tester.pumpWidget(row('A long radio name here', 150));
    expect(find.text('MT').hitTestable(), findsOneWidget);
    expect(find.bySemanticsLabel('MeshTrax'), findsOneWidget);
  });

  testWidgets('a name too long even for MT is cut, and keeps MT', (
    tester,
  ) async {
    await tester.pumpWidget(row('A very long radio name that never fits', 150));
    expect(tester.takeException(), isNull);
    expect(find.text('MT').hitTestable(), findsOneWidget);
    final pill = tester.getRect(find.byType(MeshTraxPill).last);
    expect(pill.right, lessThanOrEqualTo(150));
  });

}
