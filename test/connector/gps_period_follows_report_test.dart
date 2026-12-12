import 'package:flutter_test/flutter_test.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/models/radio_gps_status.dart';
import 'package:meshtrax/services/companion_cli_service.dart';

// From the review of the GPS sleep row (2026-12-12): the sleep was read
// once at connect, so one changed elsewhere (the radio's own CLI, another
// app) showed the old value. The radio's GPS report names it each time.
class _Cli extends CompanionCliService {
  _Cli(super.connector);

  final commands = <String>[];
  String period = '> 300';

  @override
  Future<String> run(String command) async {
    commands.add(command);
    if (command == 'gps period') return period;
    if (command.startsWith('gps period ')) return 'OK';
    if (command == 'gps') return '> on, active, 8 sats 1s ago, periodic (60s)';
    return '> on';
  }
}

class _Radio extends MeshCoreConnector {
  late final _Cli cli = _Cli(this);

  @override
  bool get isConnected => true;
  @override
  bool get supportsGpsStatus => true;
  @override
  CompanionCliService get companionCli => cli;
}

RadioGpsStatus _report(String state) =>
    RadioGpsStatus.parse(state: state, fix: 'No fix', diag: '')!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the GPS sleep follows the radio\'s report', () async {
    final radio = _Radio();
    addTearDown(radio.dispose);
    expect(await radio.readGpsPeriod(), const Duration(minutes: 5));

    radio.noteRadioGpsForTest(
      _report('on, waiting, 8 sats 6m ago, periodic (900s)'),
    );
    expect(radio.gpsPeriod, const Duration(minutes: 15));

    radio.noteRadioGpsForTest(_report('on, active, 8 sats 1s ago, continuous'));
    expect(radio.gpsPeriod, Duration.zero);

    radio.noteRadioGpsForTest(_report('off'));
    expect(radio.gpsPeriod, Duration.zero, reason: 'off names no sleep');
  });

  test(
    'a radio that never said its GPS sleep gets none from a report',
    () async {
      final radio = _Radio();
      addTearDown(radio.dispose);
      radio.cli.period = 'Error, unknown command';
      expect(await radio.readGpsPeriod(), isNull);
      radio.noteRadioGpsForTest(
        _report('on, waiting, 8 sats 6m ago, periodic (900s)'),
      );
      expect(radio.gpsPeriod, isNull);
    },
  );

  test('a new GPS sleep reads the report at once', () async {
    final radio = _Radio();
    addTearDown(radio.dispose);
    expect(await radio.setGpsPeriod(const Duration(minutes: 1)), isTrue);
    await pumpEventQueue();
    expect(radio.cli.commands, ['gps period 60', 'gps']);
    expect(radio.gpsPeriod, const Duration(minutes: 1));
  });
}
