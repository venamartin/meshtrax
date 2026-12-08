import 'package:flutter_test/flutter_test.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/services/companion_cli_service.dart';

// From the 1.14.0 review: the radio dropping between the three gps commands
// made the read throw, and My location's readouts stopped until the sheet
// was opened again.
class _Cli extends CompanionCliService {
  _Cli(super.connector);

  @override
  Future<String> run(String command) async {
    if (command == 'gps fix') throw Exception('Not connected to device');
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a radio that drops mid-read gives no status, and no error', () async {
    expect(await _Radio().readGpsStatus(), isNull);
  });
}
