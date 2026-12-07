import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// The packets a phone keeps across a restart for one kind of transfer (a
/// photo, a TREX), in one file beside its chats, by radio: the incomplete
/// transfers it received and the ones it sent, for as long as their rest can
/// be asked for ([DtpRules.keepFor]), and the id its next transfer gets.
/// [DtpMesh] fills and reads it.
class DtpKept {
  DtpKept._(this._file, this._radios);

  final File? _file;
  final Map<String, Object?> _radios;

  static final Set<String> _paths = {};

  /// Reads the file [name], or starts empty when there is none, it can't be
  /// read, or the phone gives no folder (a test without one).
  static Future<DtpKept> load(String name) async {
    File? file;
    try {
      final docs = (await getApplicationDocumentsDirectory()).path;
      file = File('$docs/$name');
      _paths.add(file.path);
      if (file.existsSync()) {
        final json = jsonDecode(await file.readAsString());
        if (json case {'radios': final Map<String, Object?> radios}) {
          return DtpKept._(file, radios);
        }
      }
    } on Object catch (_) {}
    return DtpKept._(file, {});
  }

  /// Removes the files tests before this one wrote.
  static void forgetForTest() {
    for (final path in _paths) {
      try {
        File(path).deleteSync();
      } on Object catch (_) {}
    }
  }

  Map<String, Object?> _radio(String radio) =>
      _radios[radio] is Map<String, Object?>
      ? _radios[radio]! as Map<String, Object?>
      : const {};

  /// What [radio] kept: the transfers received, the ones sent, as [save]
  /// was given them, and its next transfer's id.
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

  /// Keeps [radio]'s transfers and its next transfer's id, in place of what
  /// it kept before.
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
