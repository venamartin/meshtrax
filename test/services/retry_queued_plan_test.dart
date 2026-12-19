import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/message_retry_service.dart';

// Field, 2026-12-10 and 12: DMs typed while the one ahead of them was still
// going kept the route planned when they were typed. Pathfinder's ranking
// had been flipped by a failed try in flight, so they went first on a route
// rated 24%, though the one at 94% had just delivered the DM ahead. A
// queued DM is planned when its turn comes.

PathSelection _route(List<int> bytes, double est) => PathSelection(
  pathBytes: bytes,
  hopCount: bytes.length ~/ 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: est,
);

final _viaA277 = _route(const [0xA2, 0x77], 0.24);
final _viaAa77 = _route(const [0xAA, 0x77, 0xA2, 0x77], 0.94);

final _owner = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x30 + i)),
  name: 'Owner',
  type: 1,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 12),
);

void main() {
  test('a DM queued behind another goes on the route best when its turn '
      'comes, not when it was typed', () {
    fakeAsync((async) {
      var onRadio = '';
      var routes = [_viaA277, _viaAa77];
      final sends = <(String, String)>[];
      final svc = MessageRetryService()
        ..initialize(
          RetryServiceConfig(
            sendMessage: (_, text, attempt, ts) => sends.add((text, onRadio)),
            addMessage: (_, _) {},
            updateMessage: (_) {},
            clearContactPath: (_) => onRadio = 'flood',
            setContactPath: (_, bytes, _, _) => onRadio = bytes
                .map((b) => b.toRadixString(16).padLeft(2, '0'))
                .join(),
            calculateTimeout: (_, _, {contact}) => 9000,
            getSelfPublicKey: () =>
                Uint8List.fromList(List.generate(32, (i) => 0x42 + i)),
            pathHashByteWidth: () => 2,
            graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
          ),
        )
        ..setMaxRetries(3);

      svc.sendMessageWithRetry(contact: _owner, text: 'Ready');
      svc.sendMessageWithRetry(contact: _owner, text: 'Set');
      async.flushMicrotasks();
      expect(sends, [('Ready', 'a277')]);

      // The ranking turns round before Set's turn.
      routes = [_viaAa77, _viaA277];
      async.elapse(const Duration(minutes: 10));
      final set = sends.where((s) => s.$1 == 'Set').toList();
      expect(set, isNotEmpty, reason: 'Ready ran out of tries');
      expect(set.first.$2, 'aa77a277');
    });
  });
}
