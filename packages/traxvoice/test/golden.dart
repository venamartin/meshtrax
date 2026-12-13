import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// A golden file in test/golden/ (made by tool/mimi_entropy/golden*.py).
Map<String, dynamic> golden(String name) =>
    jsonDecode(File('test/golden/$name').readAsStringSync())
        as Map<String, dynamic>;

Float32List floats(String base64) {
  final b = base64Decode(base64);
  final d = ByteData.sublistView(b);
  return Float32List.fromList([
    for (var i = 0; i < b.length ~/ 4; i++) d.getFloat32(i * 4, Endian.little),
  ]);
}

Uint8List hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
]);

/// The voice model files, from https://maps.meshtrax.io/models/voice/v1-litert/
/// (see docs/technical/voice-plan.md), in the folder TRAXVOICE_MODELS names.
/// Null when it isn't set: the tests that need them skip.
File? modelFile(String name) {
  final dir = Platform.environment['TRAXVOICE_MODELS'];
  if (dir == null) return null;
  final f = File('$dir/$name');
  return f.existsSync() ? f : null;
}

const needsModels =
    'set TRAXVOICE_MODELS to a folder with the voice model files';
