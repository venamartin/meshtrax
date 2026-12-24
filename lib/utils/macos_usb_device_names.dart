import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;

/// Queries the macOS IOKit registry via [ioreg] to build a map of serial port
/// callout device paths to USB device names and ids.
///
/// The [flserial] native library uses the deprecated [IOUSBDevice] IOKit class
/// to resolve device names, but macOS 10.15+ renamed it to [IOUSBHostDevice].
/// As a result flserial always returns "n/a" for USB product/vendor info on
/// modern macOS. This utility bypasses that limitation by invoking ioreg
/// directly and parsing its output.
///
/// Returns a Map of e.g. `"/dev/cu.usbmodem1101"` → its name
/// (`"Nordic NRF52 DK"`) and USB ids (`"VID:303A PID:1001 SN:…"`, as Linux
/// and Windows label a port). Devices with neither are not in the map.
Future<Map<String, MacOsUsbDevice>> queryMacOsUsbDevices() async {
  assert(Platform.isMacOS);
  try {
    final result = await Process.run('ioreg', [
      '-r',
      '-c',
      'IOUSBHostDevice',
      '-l',
    ], stdoutEncoding: const SystemEncoding());
    if (result.exitCode != 0) return const <String, MacOsUsbDevice>{};
    return parseIoregUsbDevices(result.stdout as String);
  } catch (_) {
    return const <String, MacOsUsbDevice>{};
  }
}

typedef MacOsUsbDevice = ({String? name, String? hardwareId});

@visibleForTesting
Map<String, MacOsUsbDevice> parseIoregUsbDevices(String output) {
  final result = <String, MacOsUsbDevice>{};

  // A device's block runs from its "+-o … <class IOUSBHostDevice" line to
  // the next node no deeper than it. A device behind a hub is its own block
  // inside the hub's, so it never takes the hub's name or ids.
  final open = <_UsbBlock>[];

  void close(_UsbBlock block) {
    final name = [
      if (block.vendor?.isNotEmpty ?? false) block.vendor!,
      if (block.product?.isNotEmpty ?? false) block.product!,
    ].join(' ');
    final vid = block.vendorId, pid = block.productId;
    final serial = block.serialNumber;
    final ids = vid == null || pid == null
        ? null
        : 'VID:${_hex4(vid)} PID:${_hex4(pid)}'
              '${serial == null || serial.isEmpty ? '' : ' SN:$serial'}';
    if (name.isEmpty && ids == null) return;
    for (final port in block.ports) {
      result[port] = (name: name.isEmpty ? null : name, hardwareId: ids);
    }
  }

  for (final line in output.split('\n')) {
    final node = _kNode.firstMatch(line);
    if (node != null) {
      final depth = node.start;
      while (open.isNotEmpty && open.last.depth >= depth) {
        close(open.removeLast());
      }
      if (line.contains('<class IOUSBHostDevice')) open.add(_UsbBlock(depth));
      continue;
    }
    if (open.isEmpty) continue;
    final block = open.last;
    // First wins: the device's own values come before its interfaces'.
    block.product ??= _kProductName.firstMatch(line)?.group(1)?.trim();
    block.vendor ??= _kVendorName.firstMatch(line)?.group(1)?.trim();
    block.serialNumber ??= _kSerialNumber.firstMatch(line)?.group(1)?.trim();
    block.vendorId ??= int.tryParse(_kVendorId.firstMatch(line)?.group(1) ?? '');
    block.productId ??= int.tryParse(
      _kProductId.firstMatch(line)?.group(1) ?? '',
    );
    // IOCalloutDevice — the /dev/cu.xxx path our app uses
    final port = _kCalloutDevice.firstMatch(line)?.group(1)?.trim();
    if (port != null && port.isNotEmpty) block.ports.add(port);
  }
  open.reversed.forEach(close);
  return result;
}

class _UsbBlock {
  _UsbBlock(this.depth);

  final int depth;
  String? vendor, product, serialNumber;
  int? vendorId, productId;
  final ports = <String>[];
}

// ioreg prints the ids in decimal: 12346 is 303A.
String _hex4(int id) => id.toRadixString(16).toUpperCase().padLeft(4, '0');

final RegExp _kNode = RegExp(r'\+-o ');
final RegExp _kProductName = RegExp(r'"USB Product Name" = "([^"]*)"');
final RegExp _kVendorName = RegExp(r'"USB Vendor Name" = "([^"]*)"');
final RegExp _kSerialNumber = RegExp(r'"USB Serial Number" = "([^"]*)"');
final RegExp _kVendorId = RegExp(r'"idVendor" = (\d+)');
final RegExp _kProductId = RegExp(r'"idProduct" = (\d+)');
final RegExp _kCalloutDevice = RegExp(r'"IOCalloutDevice" = "([^"]*)"');
