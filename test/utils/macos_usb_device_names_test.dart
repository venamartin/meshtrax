import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/utils/macos_usb_device_names.dart';
import 'package:meshtrax/utils/usb_port_labels.dart';

// `ioreg -r -c IOUSBHostDevice -l`, cut to the lines the parser reads.
String _device(
  String indent, {
  required String name,
  required int vid,
  required int pid,
  String? vendor,
  String? serial,
  String? port,
  String inner = '',
}) =>
    '''
$indent+-o $name@01100000  <class IOUSBHostDevice, id 0x100000a01, registered, matched, active, busy 0 (5 ms), retain 30>
$indent  | {
$indent  |   "idProduct" = $pid
$indent  |   "USB Product Name" = "$name"
${vendor == null ? '' : '$indent  |   "USB Vendor Name" = "$vendor"\n'}${serial == null ? '' : '$indent  |   "USB Serial Number" = "$serial"\n'}$indent  |   "idVendor" = $vid
$indent  | }
$indent  |
$inner${port == null ? '' : '''$indent  +-o IOUSBHostInterface@0  <class IOUSBHostInterface, id 0x100000a05, registered, matched, active, busy 0 (2 ms), retain 8>
$indent    +-o AppleUSBACMData  <class AppleUSBACMData, id 0x100000a10, registered, matched, active, busy 0 (0 ms), retain 6>
$indent      +-o IOSerialBSDClient  <class IOSerialBSDClient, id 0x100000a11, registered, matched, active, busy 0 (0 ms), retain 5>
$indent          {
$indent            "IOCalloutDevice" = "$port"
$indent            "idVendor" = 9999
$indent          }
'''}''';

void main() {
  test("a Heltec V4's port gets the ids that restart it, in hex", () {
    final devices = parseIoregUsbDevices(
      _device(
        '',
        name: 'USB JTAG/serial debug unit',
        vendor: 'Espressif',
        vid: 12346,
        pid: 4097,
        serial: '24:58:7C:E2:10:C4',
        port: '/dev/cu.usbmodem1101',
      ),
    );
    final v4 = devices['/dev/cu.usbmodem1101']!;
    expect(v4.name, 'Espressif USB JTAG/serial debug unit');
    expect(v4.hardwareId, 'VID:303A PID:1001 SN:24:58:7C:E2:10:C4');
    expect(MeshCoreConnector.isEsp32OwnUsb(v4.hardwareId), isTrue);
    expect(
      usbHardwareId('/dev/cu.usbmodem1101 - ${v4.name} - ${v4.hardwareId}'),
      v4.hardwareId,
    );
  });

  test('ids below 0x1000 keep four digits, and no serial number adds none', () {
    final devices = parseIoregUsbDevices(
      _device('', name: 'nRF52 DK', vid: 9114, pid: 41, port: '/dev/cu.usbmodem2'),
    );
    expect(devices['/dev/cu.usbmodem2']!.hardwareId, 'VID:239A PID:0029');
  });

  test("a radio behind a hub takes its own ids, not the hub's, and the next "
      'device its own', () {
    final devices = parseIoregUsbDevices(
      _device(
            '',
            name: 'USB2.0 Hub',
            vid: 1507,
            pid: 1544,
            inner: _device(
              '  ',
              name: 'USB JTAG/serial debug unit',
              vid: 12346,
              pid: 4097,
              port: '/dev/cu.usbmodem1101',
            ),
          ) +
          _device(
            '',
            name: 'CP2102 USB to UART Bridge Controller',
            vendor: 'Silicon Labs',
            vid: 4292,
            pid: 60000,
            serial: '0001',
            port: '/dev/cu.usbserial-0001',
          ),
    );
    expect(devices['/dev/cu.usbmodem1101']!.hardwareId, 'VID:303A PID:1001');
    expect(devices['/dev/cu.usbmodem1101']!.name, 'USB JTAG/serial debug unit');
    expect(
      devices['/dev/cu.usbserial-0001']!.hardwareId,
      'VID:10C4 PID:EA60 SN:0001',
    );
    expect(devices, hasLength(2));
  });
}
