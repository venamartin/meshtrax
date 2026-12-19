import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../models/contact.dart';
import '../utils/app_logger.dart';
import 'app_debug_log_service.dart';

/// The remote bench, a developer's tool: a TCP port on this device that
/// tells a listener everything the radio says and the app sends, with the
/// app's log lines, and takes a few commands (send a DM, an advert, a
/// Discover, a raw frame). It lets a test be read and driven from a desk
/// while the phone is on the road.
///
/// Built in ONLY when the build names a key:
/// `--dart-define=MESHTRAX_REMOTE_KEY=...` (`REMOTE_KEY=... ./buildapk.sh`).
/// Without it nothing here runs and no port is opened; a store build never
/// has it.
///
/// It listens only on the device's Tailscale address (100.64.0.0/10) and
/// on the device itself (127.0.0.1, which a desk reaches over the USB
/// cable with `adb forward tcp:47800 tcp:47800`), so nothing on mobile
/// data or a Wi-Fi network reaches it, and a listener must say the key
/// first. One line of JSON each way:
///
/// ```
/// in   {"key":"KEY","since":MS}       first, once; since is optional
/// in   {"cmd":"state","id":1}         also contacts, dm, advert, discover, raw
/// out  {"t":MS,"n":COUNT,"k":"rx","f":"HEX"}     a frame from the radio
/// out  {"t":MS,"n":COUNT,"k":"tx","f":"HEX"}     a frame to the radio
/// out  {"t":MS,"n":COUNT,"k":"log","l":"info","tag":"..","m":".."}
/// out  {"t":MS,"n":COUNT,"k":"dbg","l":"info","tag":"..","m":".."}  the debug log
/// out  {"t":MS,"n":COUNT,"k":"msg","dm":"KEY12","name":"..","out":false,"text":".."}
///      or "channel":INDEX,"from":"..": a DM or channel message stored
/// out  {"k":"reply","id":1,"ok":true}
/// ```
///
/// What it tells is also kept in a file under the app's documents
/// (`remote-bench/DAY.jsonl`) and in memory, so a listener that lost the
/// network asks for what it missed with `since`.
class DevRemoteService {
  DevRemoteService(
    this.connector, {
    String? key,
    this.port = builtInPort,
    this.bindAddress,
    this.keepFile = true,
  }) : _key = key ?? builtInKey;

  static const builtInKey = String.fromEnvironment('MESHTRAX_REMOTE_KEY');
  static const builtInPort =
      int.fromEnvironment('MESHTRAX_REMOTE_PORT', defaultValue: 47800);

  /// Whether this build has the remote bench at all.
  static bool get builtIn => builtInKey.isNotEmpty;

  final MeshCoreConnector connector;
  final int port;

  /// For a test: the address to listen on in place of the Tailscale one.
  final InternetAddress? bindAddress;
  final bool keepFile;
  final String _key;

  static const _ringSize = 5000;
  static const _fileMaxBytes = 64 * 1024 * 1024;

  ServerSocket? _server;
  // On the device itself, for a desk on the USB cable.
  ServerSocket? _local;
  final _clients = <_Listener>{};
  final _ring = <({int t, String line})>[];
  StreamSubscription<Uint8List>? _rx;
  Timer? _bindTimer;
  IOSink? _file;
  int _fileBytes = 0;
  int _count = 0;
  bool _started = false;

  /// The address and port it listens on now, or null.
  String? get listeningOn => _server == null
      ? null
      : '${_server!.address.address}:${_server!.port}';

  Future<void> start() async {
    if (_key.isEmpty || _started) return;
    _started = true;
    _rx = connector.receivedFrames.listen((f) => _tell({'k': 'rx', 'f': _hex(f)}));
    connector.devFrameTap = (f) => _tell({'k': 'tx', 'f': _hex(f)});
    AppLogger.tap = (level, tag, message) =>
        _tell({'k': 'log', 'l': level, 'tag': tag, 'm': message});
    // The app's debug log too: the DM tries, ACKs and waits live there.
    AppDebugLogService.tap = (level, tag, message) =>
        _tell({'k': 'dbg', 'l': level, 'tag': tag, 'm': message});
    connector.devMessageTap = (m) {
      final key = m['dm'] as String?;
      _tell({
        'k': 'msg',
        ...m,
        if (key != null) 'dm': key.substring(0, 12),
        if (key != null) 'name': _contact(key)?.name,
      });
    };
    if (keepFile) await _openFile();
    await _bind();
    _bindTimer = Timer.periodic(const Duration(seconds: 20), (_) => _bind());
  }

  Future<void> stop() async {
    _started = false;
    _bindTimer?.cancel();
    await _rx?.cancel();
    connector.devFrameTap = null;
    AppLogger.tap = null;
    AppDebugLogService.tap = null;
    connector.devMessageTap = null;
    for (final c in _clients.toList()) {
      c.close();
    }
    await _server?.close();
    _server = null;
    await _local?.close();
    _local = null;
    await _file?.close();
    _file = null;
  }

  Future<void> _openFile() async {
    try {
      final dir = Directory(
          '${(await getApplicationDocumentsDirectory()).path}/remote-bench');
      await dir.create(recursive: true);
      final day = DateTime.now().toIso8601String().substring(0, 10);
      final file = File('${dir.path}/$day.jsonl');
      _fileBytes = await file.exists() ? await file.length() : 0;
      _file = file.openWrite(mode: FileMode.append);
    } catch (e) {
      debugPrint('[RemoteBench] no file: $e');
    }
  }

  /// The device's Tailscale address, when it has one: 100.64.0.0/10.
  static Future<InternetAddress?> tailscaleAddress() async {
    for (final nic in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
      for (final a in nic.addresses) {
        final b = a.rawAddress;
        if (b.length == 4 && b[0] == 100 && (b[1] & 0xC0) == 64) return a;
      }
    }
    return null;
  }

  // Tailscale comes and goes with the network: the port follows it.
  Future<void> _bind() async {
    if (bindAddress == null && _local == null) {
      try {
        _local = await ServerSocket.bind(InternetAddress.loopbackIPv4, port,
            shared: true);
        _local!.listen(_onListener, onError: (_) {});
      } catch (e) {
        debugPrint('[RemoteBench] cannot listen on the device itself: $e');
      }
    }
    try {
      final want = bindAddress ?? await tailscaleAddress();
      final have = _server?.address;
      if (want?.address == have?.address) return;
      await _server?.close();
      _server = null;
      if (want == null) return;
      final server = await ServerSocket.bind(want, port, shared: true);
      _server = server;
      server.listen(_onListener, onError: (_) {});
      debugPrint('[RemoteBench] listening on ${want.address}:${server.port}');
    } catch (e) {
      debugPrint('[RemoteBench] cannot listen: $e');
    }
  }

  void _onListener(Socket socket) {
    final listener = _Listener(socket);
    final deadline = Timer(const Duration(seconds: 10), () {
      if (!listener.allowed) listener.close();
    });
    socket
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
      (line) {
        Map<String, dynamic> said;
        try {
          said = jsonDecode(line) as Map<String, dynamic>;
        } catch (_) {
          listener.close();
          return;
        }
        if (!listener.allowed) {
          if (said['key'] != _key) {
            listener.close();
            return;
          }
          deadline.cancel();
          listener.allowed = true;
          _clients.add(listener);
          listener.send(jsonEncode({'k': 'hello', ..._state()}));
          final since = (said['since'] as num?)?.toInt();
          if (since != null) {
            for (final e in _ring) {
              if (e.t >= since) listener.send(e.line);
            }
          }
          return;
        }
        unawaited(_command(listener, said));
      },
      onDone: () => _drop(listener, deadline),
      onError: (_) => _drop(listener, deadline),
      cancelOnError: true,
    );
  }

  void _drop(_Listener listener, Timer deadline) {
    deadline.cancel();
    _clients.remove(listener);
    listener.close();
  }

  void _tell(Map<String, Object?> what) {
    final t = DateTime.now().millisecondsSinceEpoch;
    final line = jsonEncode({'t': t, 'n': ++_count, ...what});
    _ring.add((t: t, line: line));
    if (_ring.length > _ringSize) _ring.removeAt(0);
    if (_file != null && _fileBytes < _fileMaxBytes) {
      _file!.writeln(line);
      _fileBytes += line.length + 1;
    }
    for (final c in _clients) {
      c.send(line);
    }
  }

  Map<String, Object?> _state() => {
        'connected': connector.isConnected,
        'name': connector.selfName,
        'key': connector.isConnected ? connector.selfPublicKeyHex : null,
        'freq_hz': connector.currentFreqHz,
        'contacts': connector.contacts.length,
        'count': _count,
      };

  Contact? _contact(String to) {
    final want = to.toLowerCase();
    final byKey = [
      for (final c in connector.contacts)
        if (c.publicKeyHex.toLowerCase().startsWith(want)) c,
    ];
    if (byKey.length == 1) return byKey.single;
    final byName = [
      for (final c in connector.contacts)
        if (c.name.toLowerCase() == want) c,
    ];
    return byName.length == 1 ? byName.single : null;
  }

  Future<void> _command(_Listener listener, Map<String, dynamic> said) async {
    final id = said['id'];
    void reply(bool ok, [Map<String, Object?> more = const {}]) =>
        listener.send(jsonEncode({'k': 'reply', 'id': id, 'ok': ok, ...more}));
    try {
      switch (said['cmd']) {
        case 'state':
          reply(true, _state());
        case 'contacts':
          final q = (said['q'] as String? ?? '').toLowerCase();
          reply(true, {
            'list': [
              for (final c in connector.contacts)
                if (q.isEmpty || c.name.toLowerCase().contains(q))
                  {
                    'name': c.name,
                    'key': c.publicKeyHex.substring(0, 12),
                    'type': c.type,
                    'path_len': c.pathLength,
                  },
            ],
          });
        case 'dm':
          // The app's own send, with its tries and Pathfinder's routes: a
          // failed one may end in a flood.
          final contact = _contact(said['to'] as String? ?? '');
          final text = said['text'] as String? ?? '';
          if (contact == null || text.isEmpty || !connector.isConnected) {
            reply(false, {'why': 'no such contact, no text, or not connected'});
          } else {
            await connector.sendMessage(contact, text);
            reply(true, {'to': contact.name});
          }
        case 'advert':
          await connector.sendSelfAdvert(flood: said['flood'] == true);
          reply(connector.isConnected);
        case 'discover':
          await connector.sendRepeaterDiscovery();
          reply(connector.isConnected);
        case 'raw':
          // One frame to the radio, as given: what it does is the caller's.
          final hex = said['f'] as String? ?? '';
          if (hex.isEmpty || hex.length.isOdd || hex.length > 2 * maxFrameSize) {
            reply(false, {'why': 'not a frame'});
          } else {
            await connector.sendFrame(Uint8List.fromList([
              for (var i = 0; i < hex.length; i += 2)
                int.parse(hex.substring(i, i + 2), radix: 16),
            ]));
            reply(true);
          }
        default:
          reply(false, {'why': 'unknown command'});
      }
    } catch (e) {
      reply(false, {'why': '$e'});
    }
  }

  static String _hex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

class _Listener {
  _Listener(this.socket);

  final Socket socket;
  bool allowed = false;
  bool _closed = false;

  void send(String line) {
    if (_closed) return;
    try {
      socket.writeln(line);
    } catch (_) {
      close();
    }
  }

  void close() {
    if (_closed) return;
    _closed = true;
    socket.destroy();
  }
}
