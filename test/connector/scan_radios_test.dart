import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_uuids.dart';

// Firmware 1.19 lets the user set the radio's Bluetooth name
// (`set ble.name`), and a renamed radio advertises that name with no
// "MeshCore-" before it. It shows only in the scan that lists every device
// (the scanner's filter button; owner, 2026-12-07), after the known names.
ScanResult _heard(String name, {bool service = false, String id = '00'}) =>
    ScanResult(
      device: BluetoothDevice.fromId('AA:BB:CC:DD:EE:$id'),
      advertisementData: AdvertisementData(
        advName: name,
        txPowerLevel: null,
        appearance: null,
        connectable: true,
        manufacturerData: const <int, List<int>>{},
        serviceData: const <Guid, List<int>>{},
        serviceUuids: [
          if (service) Guid(MeshCoreUuids.service),
        ],
      ),
      rssi: -60,
      timeStamp: DateTime(2026, 12, 7),
    );

List<String> _names(Iterable<ScanResult> results) => [
  for (final r in MeshCoreConnector.radiosFirst(results))
    r.advertisementData.advName,
];

void main() {
  test('known names first, then a renamed radio, then the rest', () {
    expect(
      _names([
        _heard('Headphones', id: '01'),
        _heard('Trail radio', service: true, id: '02'),
        _heard('MeshCore-Base', service: true, id: '03'),
        _heard('Bike computer', id: '04'),
        _heard('HT-n5262', id: '05'),
      ]),
      ['MeshCore-Base', 'HT-n5262', 'Trail radio', 'Headphones',
        'Bike computer'],
    );
  });

  test('nothing is left out, and each kind keeps its order', () {
    expect(
      _names([
        _heard('B', id: '01'),
        _heard('A', id: '02'),
        _heard('Whisper-2', id: '03'),
        _heard('Whisper-1', id: '04'),
      ]),
      ['Whisper-2', 'Whisper-1', 'B', 'A'],
    );
  });
}
