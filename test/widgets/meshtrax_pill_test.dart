import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/widgets/meshtrax_pill.dart';
import 'package:meshtrax/widgets/trax_dialogs.dart';

// Owner, 2026-11-28: "We may run out of room for longer named people. What
// about a footprint pill?" In a list the mark is the boot print; under the
// message box, where it is a button between two words, it stays the word.
void main() {
  testWidgets('the footprint pill shows the boot print, and says MeshTrax '
      'to a screen reader', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: Center(child: MeshTraxPill.footprint())),
    ));
    expect(find.byType(TraxIcon), findsOneWidget);
    expect(find.text('MeshTrax'), findsNothing);
    expect(find.bySemanticsLabel('MeshTrax'), findsOneWidget);
  });

  testWidgets('it is narrower than the word', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Column(children: [MeshTraxPill(), MeshTraxPill.footprint()]),
      ),
    ));
    final word = tester.getSize(find.byType(MeshTraxPill).first);
    final print = tester.getSize(find.byType(MeshTraxPill).last);
    expect(print.width, lessThan(word.width / 2));
    expect(print.height, closeTo(word.height, 1));
  });
}
