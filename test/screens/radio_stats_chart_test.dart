import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/companion_radio_stats.dart';
import 'package:meshtrax/screens/companion_radio_stats_screen.dart';
import 'package:provider/provider.dart';

class _Radio extends MeshCoreConnector {
  @override
  bool get isConnected => true;
  @override
  bool get supportsCompanionRadioStats => true;
  @override
  void acquireRadioStatsPolling() {}
  @override
  void releaseRadioStatsPolling() {}
  @override
  void setPollingInterval(int i) {}
}

void main() {
  // Review, 2026-12-22: past 120 samples the count stayed the same, and the
  // chart stopped redrawing while the readout kept going.
  testWidgets('the noise chart keeps moving past its 120 samples',
      (tester) async {
    final radio = _Radio();
    await tester.pumpWidget(
      ChangeNotifierProvider<MeshCoreConnector>.value(
        value: radio,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CompanionRadioStatsScreen(),
        ),
      ),
    );
    CustomPainter painter() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<CustomPainter>()
        .firstWhere((p) => p.runtimeType.toString() == '_NoiseChartPainter');

    final start = DateTime(2026, 12, 22, 8);
    void sample(int i) => radio.radioStatsNotifier.value = CompanionRadioStats(
      noiseFloorDbm: -110 + i % 7,
      lastRssiDbm: -90,
      lastSnrDb: 5,
      txAirSecs: 0,
      rxAirSecs: 0,
      receivedAt: start.add(Duration(seconds: i)),
    );
    for (var i = 0; i < 121; i++) {
      sample(i);
      await tester.pump();
    }
    final before = painter();
    sample(121);
    await tester.pump();

    expect(painter().shouldRepaint(before), isTrue);
  });
}
