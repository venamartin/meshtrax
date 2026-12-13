import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:traxdtp/traxdtp.dart' show senderPrefixFromKey;
import 'package:traxproto/traxproto.dart' show cutUtf8, senderNameMaxBytes;

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart' show advTypeChat;
import '../l10n/app_localizations.dart';
import '../storage/prefs_manager.dart';
import 'notification_service.dart';

/// Who sent a photo or a Trex. Their packets carry only the first 2 bytes of
/// the sender's key, its prefix, and the sender's radio name where there is
/// room for it (traxpix's extrasThatFit, traxtrex's withSenderName). One for
/// photos and Trex alike, held by the connector.
class SenderNames {
  SenderNames(this.connector) {
    _load();
  }

  final MeshCoreConnector connector;

  static const _key = 'sender_names';

  /// The most names [learn] keeps: the most recent.
  static const _most = 500;

  /// The names photos and Trex carried, by prefix, the least recent first.
  final _learned = <int, ({String name, DateTime at})>{};

  /// Changes whenever a prefix's learned name does.
  int get revision => _revision;
  int _revision = 0;

  /// The time, which tests set.
  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  /// [radioName] as a photo or a Trex carries it: as the radio keeps it,
  /// spaces and all, as its adverts and channel texts give it, so a block
  /// made from one of those catches it too. That is cut between characters
  /// to at most [senderNameMaxBytes] of UTF-8, since
  /// [MeshCoreConnector.selfName] can be 31 characters of any length until
  /// the radio's info is read again. Null when blank.
  static String? toSend(String? radioName) {
    final name = cutUtf8(radioName ?? '', senderNameMaxBytes);
    return name.trim().isEmpty ? null : name;
  }

  /// The name a photo or a Trex [carried], as it carried it. Null when there
  /// is none, or it is blank, over [senderNameMaxBytes] of UTF-8 or holds a
  /// control character: no MeshTrax sends one so.
  static String? received(String? carried) {
    if (carried == null ||
        carried.trim().isEmpty ||
        utf8.encode(carried).length > senderNameMaxBytes ||
        carried.runes.any((r) => r < 0x20 || r == 0x7F)) {
      return null;
    }
    return carried;
  }

  /// The name of the chat node whose key starts with [prefix]: a saved
  /// contact first, then one heard advertising but never saved, then the
  /// name a photo or a Trex of theirs carried. Null when none has it. A
  /// repeater, a room server or a sensor sends neither, so one that shares
  /// the prefix doesn't count.
  String? known(int prefix) => _contact(prefix) ?? _learned[prefix]?.name;

  /// The name of the chat node whose key starts with [prefix] that the radio
  /// saved, else one it heard advertising ([known]).
  String? _contact(int prefix) {
    for (final c in [...connector.contacts, ...connector.discoveredContacts]) {
      if (c.type == advTypeChat && senderPrefixFromKey(c.publicKey) == prefix) {
        return c.name;
      }
    }
    return null;
  }

  /// What a photo or a Trex from [prefix] is filed and shown under: the name
  /// it [carried], else the [known] one, else "Node beef".
  String label(int prefix, {String? carried}) =>
      carried ?? known(prefix) ?? _standIn(prefix);

  /// Whether [filedAs] is what a photo or a Trex from [prefix] was filed
  /// under while no name was known: "Node beef" in any of the app's
  /// languages, as it spoke then, or for a Trex from 1.14, "BEEF". Such a
  /// row takes the name once one is.
  bool isStandIn(int prefix, String filedAs) =>
      _standIns(prefix).contains(filedAs);

  /// Whether a photo or a Trex from [prefix], filed and shown under [name],
  /// is blocked: that name is, or the name of the contact with that prefix
  /// ([known]), or the sender was blocked under a stand-in ([isStandIn])
  /// before a name was known. Such a block holds once their photos and Trex
  /// carry another name, or one is learned.
  bool isBlocked(int prefix, String name) => [
    name,
    ?_contact(prefix),
    ..._standIns(prefix),
  ].any(connector.isSenderBlocked);

  /// The app's language, which photos and Trex are filed in.
  static AppLocalizations get _l10n =>
      lookupAppLocalizations(NotificationService().locale);

  /// Every language the app speaks, any of which a photo or a Trex may have
  /// been filed or blocked in.
  static final _languages = [
    for (final locale in AppLocalizations.supportedLocales)
      lookupAppLocalizations(locale),
  ];

  static String _hex(int prefix) => prefix.toRadixString(16).padLeft(4, '0');

  static String _standIn(int prefix) => _l10n.photo_unknownSender(_hex(prefix));

  /// [isStandIn]'s names: "Node beef" in every language, and what 1.14 filed
  /// a Trex from a sender it had no name for under, "BEEF".
  static Set<String> _standIns(int prefix) => {
    for (final l10n in _languages) l10n.photo_unknownSender(_hex(prefix)),
    _hex(prefix).toUpperCase(),
  };

  /// The learned names' [revision], the radio and the contacts at the last
  /// [renameUnknown], and when it ran.
  int? _revisionSeen;
  String? _radioSeen;
  Object? _contactsSeen;
  var _renamedAt = DateTime(0);

  /// Photos and Trex filed under a stand-in ([isStandIn]) take their
  /// sender's name once one is [known]: the sender's advert can come after
  /// their photo (field, 2026-12-04). PhotoMesh and TrexMesh both call this
  /// every few seconds, so it runs wherever either does: at launch, at once
  /// when a name was learned or a radio connected, whose chats these are,
  /// and at most once a minute when only the contacts changed, as they do
  /// with every advert heard. A row whose name is blocked keeps it, so it
  /// stays hidden.
  Future<void> renameUnknown() async {
    final now = clock();
    final radio = connector.selfPublicKeyHex;
    final contacts = connector.contactsStamp;
    if (revision == _revisionSeen &&
        radio == _radioSeen &&
        (contacts == _contactsSeen ||
            now.difference(_renamedAt) < const Duration(minutes: 1))) {
      return;
    }
    _revisionSeen = revision;
    _radioSeen = radio;
    _contactsSeen = contacts;
    _renamedAt = now;
    await connector.renameUnknownSenders(
      {for (final l10n in _languages) l10n.photo_unknownSender('%')},
      (prefix, filedAs) =>
          isStandIn(prefix, filedAs) && !connector.isSenderBlocked(filedAs)
          ? known(prefix)
          : null,
    );
  }

  /// Keeps [name], which a photo or a Trex from [prefix] carried, as that
  /// prefix's newest, across a restart too. Like heard contacts, these are
  /// facts about other nodes, the same whichever radio is connected.
  void learn(int prefix, String name) {
    final before = _learned.remove(prefix)?.name;
    _learned[prefix] = (name: name, at: clock());
    while (_learned.length > _most) {
      _learned.remove(_learned.keys.first);
    }
    if (before != name) _revision++;
    _save();
  }

  /// Forgets every name learned: deleting all discovered contacts does
  /// ([MeshCoreConnector.removeAllDiscoveredContacts]).
  void clear() {
    _learned.clear();
    _revision++;
    _save();
  }

  /// What [_save] wrote, in its order: the least recent first.
  void _load() {
    try {
      final raw = PrefsManager.instance.getString(_key);
      if (raw == null) return;
      for (final MapEntry(:key, :value) in (jsonDecode(raw) as Map).entries) {
        _learned[int.parse(key as String, radix: 16)] = (
          name: value['n'] as String,
          at: DateTime.fromMillisecondsSinceEpoch(value['at'] as int),
        );
      }
    } catch (_) {
      // No prefs (tests), or not what [_save] wrote.
    }
  }

  void _save() {
    try {
      unawaited(
        PrefsManager.instance.setString(
          _key,
          jsonEncode({
            for (final MapEntry(:key, :value) in _learned.entries)
              _hex(key): {
                'n': value.name,
                'at': value.at.millisecondsSinceEpoch,
              },
          }),
        ),
      );
    } catch (_) {
      // No prefs (tests): the names last until the app closes.
    }
  }
}
