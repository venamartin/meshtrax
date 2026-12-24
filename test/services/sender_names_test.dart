import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart'
    show advTypeChat, advTypeRepeater, advTypeRoom, advTypeSensor;
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/notification_service.dart';
import 'package:meshtrax/services/sender_names.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

Contact node(String name, List<int> keyStart, {int type = advTypeChat}) =>
    Contact(
      publicKey: Uint8List.fromList([...keyStart, ...List.filled(30, 0)]),
      name: name,
      type: type,
      pathLength: 0,
      path: Uint8List(0),
      pathHashSize: 1,
      lastSeen: DateTime(2026, 12, 1),
    );

/// A radio whose saved and heard contacts, blocked names, contacts' stamp
/// and own key the test sets, and which keeps each rename asked of its
/// chats.
class _Radio extends MeshCoreConnector {
  List<Contact> saved = [];
  List<Contact> heard = [];
  final blocked = <String>{};
  Object stamp = 0;
  String key = '';

  /// What each rename does with a row: its new name, or null to leave it.
  final renames = <String? Function(int prefix, String filedAs)>[];

  /// The names each rename looks at rows filed under, as SQL LIKE patterns.
  final likes = <Iterable<String>>[];

  @override
  List<Contact> get contacts => saved;

  @override
  List<Contact> get discoveredContacts => heard;

  @override
  bool isSenderBlocked(String senderName) => blocked.contains(senderName);

  @override
  Object get contactsStamp => stamp;

  @override
  String get selfPublicKeyHex => key;

  @override
  Future<int> renameUnknownSenders(
    Iterable<String> likes,
    String? Function(int prefix, String filedAs) rename,
  ) async {
    this.likes.add(likes);
    renames.add(rename);
    return 0;
  }
}

/// The app in German until the test ends.
void german() {
  NotificationService().setLocale(const Locale('de'));
  addTearDown(() => NotificationService().setLocale(const Locale('en')));
}

/// What the names learned are kept as.
Map<String, dynamic> kept() =>
    jsonDecode(PrefsManager.instance.getString('sender_names')!)
        as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Radio radio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    radio = _Radio();
  });

  group('the name a photo or a Trex carries', () {
    // Adverts and channel texts give the name as the radio keeps it, so a
    // block made from a text, "Bob ", catches their photos and Trex too.
    test('goes as the radio keeps it, spaces and all, and not at all when '
        'blank', () {
      expect(SenderNames.toSend('Bob '), 'Bob ');
      expect(SenderNames.toSend('  Base camp  '), '  Base camp  ');
      expect(SenderNames.toSend('   '), isNull);
      expect(SenderNames.toSend(''), isNull);
      expect(SenderNames.toSend(null), isNull);
    });

    // The app holds a name as it was typed until the radio's info is read
    // again: 31 characters, of any length in bytes. The radio keeps 31
    // bytes of it.
    test('is cut between characters to 31 bytes', () {
      expect(SenderNames.toSend('${'a' * 27}🌲'), '${'a' * 27}🌲');
      expect(SenderNames.toSend('${'a' * 28}🌲'), 'a' * 28);
      expect(SenderNames.toSend('🌲' * 8), '🌲' * 7);
      expect(SenderNames.toSend('é' * 31), 'é' * 15);
      expect(SenderNames.toSend('${' ' * 31}Bob'), isNull, reason: 'blank');
    });

    test('is taken as it came, unless blank, too long or holding a control '
        'character', () {
      expect(SenderNames.received(' Ann '), ' Ann ');
      expect(SenderNames.received('Bob '), 'Bob ');
      expect(SenderNames.received('${'🌲' * 7}abc'), '${'🌲' * 7}abc');
      for (final bad in [
        null,
        '',
        '  ',
        '🌲' * 8,
        'An\nn',
        'Ann\u0000x',
        'A\u007Fnn',
        '\u001B[31mAnn',
      ]) {
        expect(SenderNames.received(bad), isNull, reason: '$bad');
      }
    });
  });

  group("a sender's name", () {
    // A photo or a Trex carries the first 2 bytes of its sender's key.
    test('comes from a node heard advertising but never saved', () {
      radio
        ..saved = [
          node('Scar 🦁', [0x12, 0x34]),
        ]
        ..heard = [
          node('Gus∆🍓', [0xec, 0xed]),
        ];
      expect(SenderNames(radio).known(0xeced), 'Gus∆🍓');
    });

    test('prefers a saved contact when both share the prefix', () {
      radio
        ..saved = [
          node('Saved', [0xec, 0xed, 1]),
        ]
        ..heard = [
          node('Heard', [0xec, 0xed, 2]),
        ];
      expect(SenderNames(radio).known(0xeced), 'Saved');
    });

    test('is unknown when no node has the prefix', () {
      radio.saved = [
        node('Scar 🦁', [0x12, 0x34]),
      ];
      expect(SenderNames(radio).known(0xeced), isNull);
    });

    // Only a chat node sends a photo or a Trex.
    test("is never a repeater's, a room server's or a sensor's", () {
      final names = SenderNames(radio)..learn(0xbeef, 'Learned');
      radio
        ..saved = [
          node('Repeater', [0xbe, 0xef], type: advTypeRepeater),
        ]
        ..heard = [
          node('Room', [0xbe, 0xef], type: advTypeRoom),
          node('Sensor', [0xbe, 0xef], type: advTypeSensor),
        ];
      expect(names.known(0xbeef), 'Learned');
    });

    test('is the one carried, else a saved contact, a heard one, a learned '
        'one, else "Node beef"', () {
      final names = SenderNames(radio);
      expect(names.label(0xbeef), 'Node beef');
      expect(names.label(0x0a1b), 'Node 0a1b');
      names.learn(0xbeef, 'Learned');
      expect(names.label(0xbeef), 'Learned');
      radio.heard = [
        node('Heard', [0xbe, 0xef]),
      ];
      expect(names.label(0xbeef), 'Heard');
      radio.saved = [
        node('Saved', [0xbe, 0xef]),
      ];
      expect(names.label(0xbeef), 'Saved');
      expect(names.label(0xbeef, carried: 'Carried'), 'Carried');
    });

    test('"Node beef", or for a Trex from 1.14 "BEEF", stands in for it '
        'until one is known', () {
      final names = SenderNames(radio);
      expect(names.isStandIn(0xbeef, 'Node beef'), isTrue);
      expect(names.isStandIn(0xbeef, 'BEEF'), isTrue);
      expect(names.isStandIn(0xbeef, 'Node 1234'), isFalse);
      expect(names.isStandIn(0xbeef, '1234'), isFalse);
      expect(names.isStandIn(0xbeef, 'beef'), isFalse);
      expect(names.isStandIn(0xbeef, 'Bob'), isFalse);
    });

    // A sender blocked before any name of theirs was known was blocked
    // under a stand-in.
    test('is blocked when a stand-in for it is', () {
      final names = SenderNames(radio);
      expect(names.isBlocked(0xbeef, 'Bob'), isFalse);
      for (final standIn in ['Node beef', 'BEEF']) {
        radio.blocked
          ..clear()
          ..add(standIn);
        expect(names.isBlocked(0xbeef, 'Bob'), isTrue, reason: standIn);
        expect(names.isBlocked(0x1234, 'Ann'), isFalse, reason: standIn);
      }
      radio.blocked
        ..clear()
        ..add('Bob');
      expect(names.isBlocked(0xbeef, 'Bob'), isTrue);
      expect(names.isBlocked(0xbeef, 'Node beef'), isFalse);
    });

    // A block made from a contact, or from a text of theirs, holds whatever
    // name their photos and Trex carry.
    test('is blocked when the contact of its key is', () {
      final names = SenderNames(radio);
      radio
        ..saved = [
          node('Bob', [0xbe, 0xef]),
        ]
        ..blocked.add('Bob');
      expect(names.isBlocked(0xbeef, 'Robert'), isTrue);
      expect(names.isBlocked(0x1234, 'Robert'), isFalse);
      radio.saved = [
        node('Bob', [0xbe, 0xef], type: advTypeRepeater),
      ];
      expect(names.isBlocked(0xbeef, 'Robert'), isFalse, reason: 'a repeater');
    });

    // The app's language can change after a block on "Node beef".
    test('is blocked under a stand-in in any language', () {
      final names = SenderNames(radio);
      radio.blocked.add('Node beef');
      german();
      expect(names.label(0xbeef), 'Knoten beef');
      expect(names.isStandIn(0xbeef, 'Node beef'), isTrue);
      expect(names.isBlocked(0xbeef, 'Bob'), isTrue);
      expect(names.isBlocked(0xbeef, 'Knoten beef'), isTrue);
    });
  });

  group('a row filed under a stand-in', () {
    test('takes the name known, unless its own is blocked', () async {
      final names = SenderNames(radio)..learn(0xbeef, 'Bob');
      await names.renameUnknown();
      final rename = radio.renames.single;
      expect(rename(0xbeef, 'Node beef'), 'Bob');
      expect(rename(0xbeef, 'BEEF'), 'Bob');
      expect(rename(0xbeef, 'Ann'), isNull, reason: 'not a stand-in');
      expect(rename(0x1234, 'Node 1234'), isNull, reason: 'no name known');
      radio.blocked.add('BEEF');
      expect(rename(0xbeef, 'BEEF'), isNull, reason: 'hidden, it stays so');
      expect(rename(0xbeef, 'Node beef'), 'Bob');
    });

    // Filed while the app spoke German, renamed once it speaks English.
    test('in any language takes the name known', () async {
      final names = SenderNames(radio)..learn(0xbeef, 'Bob');
      await names.renameUnknown();
      expect(radio.likes.single, containsAll(['Node %', 'Knoten %', '节点 %']));
      final rename = radio.renames.single;
      expect(rename(0xbeef, 'Knoten beef'), 'Bob');
      expect(rename(0xbeef, 'Nœud beef'), 'Bob');
      expect(rename(0xbeef, 'Knoten 1234'), isNull, reason: 'another prefix');
    });

    // Every advert heard changes the contacts.
    test('is looked at at launch, at once when a name is learned, and at '
        'most once a minute when only the contacts changed', () async {
      var now = DateTime(2026, 12, 13, 9);
      final names = SenderNames(radio)..clock = () => now;
      await names.renameUnknown();
      expect(radio.renames, hasLength(1), reason: 'at launch');
      await names.renameUnknown();
      expect(radio.renames, hasLength(1), reason: 'nothing changed');

      radio.stamp = 1;
      now = now.add(const Duration(seconds: 59));
      await names.renameUnknown();
      expect(radio.renames, hasLength(1), reason: 'within the minute');
      names.learn(0xbeef, 'Bob');
      await names.renameUnknown();
      expect(radio.renames, hasLength(2), reason: 'a name learned');

      radio.stamp = 2;
      now = now.add(const Duration(seconds: 59));
      await names.renameUnknown();
      expect(radio.renames, hasLength(2), reason: 'within the minute');
      now = now.add(const Duration(seconds: 1));
      await names.renameUnknown();
      expect(radio.renames, hasLength(3), reason: 'a minute after the last');
      await names.renameUnknown();
      expect(radio.renames, hasLength(3), reason: 'nothing changed');
      now = now.add(const Duration(minutes: 2));
      await names.renameUnknown();
      expect(radio.renames, hasLength(3), reason: 'still nothing changed');
    });

    // Its chats are the connected radio's, and its contacts load as it
    // connects: they need no minute's wait.
    test('is looked at at once when a radio connects', () async {
      var now = DateTime(2026, 12, 13, 9);
      final names = SenderNames(radio)..clock = () => now;
      await names.renameUnknown();
      expect(radio.renames, hasLength(1), reason: 'at launch');

      radio
        ..key = 'ab' * 32
        ..stamp = 1;
      now = now.add(const Duration(seconds: 5));
      await names.renameUnknown();
      expect(radio.renames, hasLength(2), reason: 'a radio connected');
      radio.stamp = 2;
      now = now.add(const Duration(seconds: 5));
      await names.renameUnknown();
      expect(radio.renames, hasLength(2), reason: 'only its contacts changed');

      radio
        ..key = 'cd' * 32
        ..stamp = 3;
      now = now.add(const Duration(seconds: 5));
      await names.renameUnknown();
      expect(radio.renames, hasLength(3), reason: 'another radio connected');
      await names.renameUnknown();
      expect(radio.renames, hasLength(3), reason: 'nothing changed');
    });
  });

  group('a name learned', () {
    test('changes the revision only when a prefix\'s name does', () {
      final names = SenderNames(radio);
      final start = names.revision;
      names.learn(0xbeef, 'Bob');
      expect(names.revision, start + 1);
      names.learn(0xbeef, 'Bob');
      expect(names.revision, start + 1, reason: 'the same name again');
      names.learn(0xbeef, 'Bobby');
      expect(names.revision, start + 2);
      names.learn(0x1234, 'Ann');
      expect(names.revision, start + 3);
    });

    test('is kept across a restart, under its prefix in hex', () {
      SenderNames(radio)
        ..learn(0xbeef, 'Bob')
        ..learn(0x0a1b, 'Ann');
      expect(kept().keys, ['beef', '0a1b']);
      expect(kept()['beef']['n'], 'Bob');
      expect(kept()['beef']['at'], isA<int>());
      final again = SenderNames(radio);
      expect(again.known(0xbeef), 'Bob');
      expect(again.known(0x0a1b), 'Ann');
    });

    test('is read from what an earlier run kept', () async {
      SharedPreferences.setMockInitialValues({
        'sender_names': jsonEncode({
          'beef': {'n': 'Bob', 'at': 1765600000000},
        }),
      });
      PrefsManager.reset();
      await PrefsManager.initialize();
      expect(SenderNames(radio).known(0xbeef), 'Bob');
    });

    test('is one of the 500 most recent, or gone', () {
      final names = SenderNames(radio);
      for (var prefix = 0; prefix < 500; prefix++) {
        names.learn(prefix, 'Node number $prefix');
      }
      // Learned again, it is the most recent.
      names.learn(0, 'Node number 0');
      names.learn(500, 'Node number 500');
      expect(names.known(0), 'Node number 0');
      expect(names.known(1), isNull, reason: 'the least recent went');
      expect(names.known(500), 'Node number 500');
      expect(kept(), hasLength(500));

      final again = SenderNames(radio)..learn(501, 'Node number 501');
      expect(again.known(2), isNull, reason: 'the least recent went');
      expect(again.known(3), 'Node number 3');
      expect(again.known(0), 'Node number 0');
      expect(kept(), hasLength(500));
    });

    test('is forgotten with all discovered contacts', () {
      final names = radio.senderNames..learn(0xbeef, 'Bob');
      final learned = names.revision;
      radio.removeAllDiscoveredContacts();
      expect(names.known(0xbeef), isNull);
      expect(names.revision, learned + 1);
      expect(kept(), isEmpty);
      expect(SenderNames(radio).known(0xbeef), isNull, reason: 'kept so');
    });

    test('without prefs, lasts until the app closes', () {
      PrefsManager.reset();
      final names = SenderNames(radio)..learn(0xbeef, 'Bob');
      expect(names.known(0xbeef), 'Bob');
    });
  });
}
