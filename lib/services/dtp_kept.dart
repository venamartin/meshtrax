import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../storage/app_data_dir.dart';

/// The packets a phone keeps across a restart for one kind of transfer (a
/// photo, a TREX), in one file beside its chats, by radio: the transfers it
/// received, incomplete or whole, and the ones it sent, for as long as their
/// rest can be asked for ([DtpRules.keepFor]), and the id its next transfer
/// gets. [DtpMesh] fills and reads it.
class DtpKept {
  DtpKept._(this._file, this._radios);

  final File? _file;
  final Map<String, Object?> _radios;

  /// The saves in turn: two never write the file at once.
  Future<void> _saving = Future<void>.value();

  static final Set<String> _paths = {};

  /// The save still going to each file: a load waits for it, so it reads
  /// what was last saved.
  static final Map<String, Future<void>> _writing = {};

  /// Reads the file [name], or starts empty when there is none, it can't be
  /// read, or the phone gives no folder (a test without one).
  static Future<DtpKept> load(String name) async {
    File? file;
    try {
      final docs = (await AppDataDir.get()).path;
      file = File('$docs/$name');
      _paths.add(file.path);
      await _writing[file.path];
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
      for (final p in [path, '$path.tmp']) {
        try {
          File(p).deleteSync();
        } on Object catch (_) {}
      }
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
    final file = _file;
    if (file == null) return;
    final text = jsonEncode({'radios': _radios});
    // Written beside the file, then put in its place: an app stopped part
    // way through leaves the last whole save.
    final saving = _saving = _saving.then((_) async {
      try {
        final tmp = File('${file.path}.tmp');
        await tmp.writeAsString(text, flush: true);
        await tmp.rename(file.path);
      } on Object catch (_) {}
    });
    _writing[file.path] = saving;
    unawaited(saving.whenComplete(() {
      if (identical(_writing[file.path], saving)) _writing.remove(file.path);
    }));
    return saving;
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
