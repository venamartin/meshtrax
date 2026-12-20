import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart' show advTypeChat;
import '../models/channel.dart';
import '../models/contact.dart';

/// Whether a GIF or YouTube preview someone sent loads on a tap rather than
/// at once. The user's own, and saved contacts' on private channels and in
/// DMs, load at once. On Public and hashtag channels, and from a sender who
/// isn't a saved contact, a preview loads on a tap.
abstract final class PreviewTrust {
  /// For a post on [channel] by [senderName]. A channel post names its
  /// sender only by handle, so a saved contact is one with that name.
  static bool askFirstOnChannel(
    MeshCoreConnector connector,
    Channel channel, {
    required bool own,
    required String? senderName,
  }) {
    if (own) return false;
    if (!(_private[channel] ??= channel.isPrivate) || senderName == null) {
      return true;
    }
    return !_handles(connector.contacts).contains(_handle(senderName));
  }

  /// For a DM or a room post by [author], null when no contact has its key.
  static bool askFirstInChat(
    MeshCoreConnector connector, {
    required bool own,
    required Contact? author,
  }) =>
      !own &&
      (author == null ||
          !_keys(connector.contacts).contains(author.publicKeyHex));

  // Rows ask on every change the connector makes: each answer is kept as
  // long as its channel, or the radio's list of contacts, stays the same.
  static final _private = Expando<bool>();
  static final _handleSets = Expando<Set<String>>();
  static final _keySets = Expando<Set<String>>();

  static String _handle(String name) => name.trim().toLowerCase();

  static Set<String> _handles(List<Contact> contacts) =>
      _handleSets[contacts] ??= {
        for (final contact in contacts)
          if (contact.type == advTypeChat) _handle(contact.name),
      };

  static Set<String> _keys(List<Contact> contacts) => _keySets[contacts] ??= {
    for (final contact in contacts) contact.publicKeyHex,
  };
}
