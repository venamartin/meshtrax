import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/widgets/remote_bench_pill.dart';

void main() {
  testWidgets('the corner shows the pill and lets taps through it',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RemoteBenchCorner(child: child!),
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomLeft,
            child: SizedBox(
              width: 200,
              height: 200,
              child: FilledButton(
                onPressed: () => taps++,
                child: const Text('under'),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Remote bench'), findsOneWidget);
    await tester.tap(find.byType(RemoteBenchPill), warnIfMissed: false);
    expect(taps, 1);
  });

  testWidgets('the pill clears the bottom navigation bar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RemoteBenchCorner(child: child!),
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );
    final screen = tester.getSize(find.byType(Scaffold));
    final pill = tester.getRect(find.byType(RemoteBenchPill));
    expect(pill.bottom, lessThanOrEqualTo(screen.height - 60));
  });
}
