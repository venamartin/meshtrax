import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/widgets/map_layers_sheet.dart';

// The test font: every letter is as wide as the text is tall, plus the
// caption's half pixel of spacing. A tile is 72 wide.
void main() {
  Future<void> pumpTile(WidgetTester tester, String label) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MapLayerTile(
                picture: const ColoredBox(color: Colors.grey),
                label: label,
                selected: false,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

  double sizeOf(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style!.fontSize!;

  testWidgets('a word a little wider than the tile is drawn smaller, whole', (
    tester,
  ) async {
    await pumpTile(tester, 'Sixsix areas');

    expect(sizeOf(tester, 'Sixsix areas'), lessThan(12));
    final caption = tester.renderObject<RenderParagraph>(
      find.text('Sixsix areas'),
    );
    final word = caption.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: 6),
    );
    expect({for (final box in word) box.top}, hasLength(1));
  });

  testWidgets('a caption that fits keeps its size', (tester) async {
    await pumpTile(tester, 'Parks');

    expect(sizeOf(tester, 'Parks'), 12);
  });

  testWidgets('a word too long to read once it fits is left as it was', (
    tester,
  ) async {
    await pumpTile(tester, 'Heruntergeladene Gebiete');

    expect(sizeOf(tester, 'Heruntergeladene Gebiete'), 12);
  });
}
