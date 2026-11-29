import 'package:flutter_test/flutter_test.dart';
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
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => GifPicker(onGifSelected: (_) {}),
              ),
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
  });
}
