import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// The photo packets a phone keeps across a restart, in one file beside its
/// chats, by radio: the incomplete photos it received and the photos it
/// sent, for as long as their rest can be asked for ([photoKeepFor]), and
/// the id its next photo gets. [PhotoMesh] fills and reads it.
class PhotoKept {
  PhotoKept._(this._file, this._radios);

  final File? _file;
  final Map<String, Object?> _radios;

  static File? _lastFile;

  /// Reads the file, or starts empty when there is none, it can't be read,
  /// or the phone gives no folder (a test without one).
  static Future<PhotoKept> load() async {
    File? file;
    try {
      final docs = (await getApplicationDocumentsDirectory()).path;
      file = _lastFile = File('$docs/photo_packets.json');
      if (file.existsSync()) {
        final json = jsonDecode(await file.readAsString());
        if (json case {'radios': final Map<String, Object?> radios}) {
          return PhotoKept._(file, radios);
        }
      }
    } on Object catch (_) {}
    return PhotoKept._(file, {});
  }

  /// Removes the file a test before this one wrote.
  static void forgetForTest() {
    try {
      _lastFile?.deleteSync();
    } on Object catch (_) {}
  }

  Map<String, Object?> _radio(String radio) =>
      _radios[radio] is Map<String, Object?>
      ? _radios[radio]! as Map<String, Object?>
      : const {};

  /// What [radio] kept: the photos received, the photos sent, as [save] was
  /// given them, and its next photo's id.
  List<Map<String, Object?>> received(String radio) => _list(radio, 'received');
  List<Map<String, Object?>> sent(String radio) => _list(radio, 'sent');
  int? nextId(String radio) => switch (_radio(radio)['nextId']) {
    final int id => id & 0xFF,
    _ => null,
  };

  List<Map<String, Object?>> _list(String radio, String name) => [
    if (_radio(radio)[name] case final List<Object?> items)
      for (final item in items)
        if (item is Map<String, Object?>) item,
  ];

  /// Keeps [radio]'s photos and its next photo's id, in place of what it
  /// kept before.
  Future<void> save(
    String radio, {
    required List<Map<String, Object?>> received,
    required List<Map<String, Object?>> sent,
    required int? nextId,
  }) async {
    _radios[radio] = {'received': received, 'sent': sent, 'nextId': ?nextId};
    try {
      await _file?.writeAsString(jsonEncode({'radios': _radios}), flush: true);
    } on Object catch (_) {}
  }

  static String bytes(Uint8List data) => base64Encode(data);

  static Uint8List? bytesOf(Object? text) {
    if (text is! String) return null;
    try {
      return base64Decode(text);
    } on FormatException {
      return null;
    }
  }
}
