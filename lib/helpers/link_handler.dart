import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/l10n.dart';
import 'package:provider/provider.dart';
import '../helpers/snack_bar_builder.dart';
import '../connector/meshcore_connector.dart';
import '../models/channel.dart';
import '../models/map_focus.dart';
import '../screens/channel_chat_screen.dart';
import '../screens/map_screen.dart';
import '../utils/platform_info.dart';
import 'channel_join_helper.dart';
import 'contact_import_helper.dart';
import 'maps_link.dart';

/// What happens when a link, hashtag, coordinate or meshcore:// link in a
/// message is tapped.
class LinkHandler {
  static Future<void> handleHashtagTap(BuildContext context, String hashtag) async {
    final connector = context.read<MeshCoreConnector>();

    final existing = hashtagChannel(connector.channels, hashtag);
    if (existing != null) {
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ChannelChatScreen(channel: existing),
          ),
        );
      }
      return;
    }

    // Joined in lowercase unless the capitals are kept: the key comes from
    // the name as written, so #Test and #test are two channels.
    final lower = hashtag.toLowerCase();
    var keepCapitals = false;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final shown = keepCapitals ? hashtag : lower;
          return AlertDialog(
            title: Text(context.l10n.channels_addChannel),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.channels_addChannelConfirmation,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    shown,
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                if (lower != hashtag)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.channels_keepCapitals),
                    value: keepCapitals,
                    onChanged: (keep) => setState(() => keepCapitals = keep),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(context.l10n.common_cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, shown),
                child: Text(context.l10n.channels_addChannel),
              ),
            ],
          );
        },
      ),
    );

    if (name == null) return;
    if (!context.mounted) return;

    // A full radio says so: no channel it holds is written over.
    final slot = ChannelJoinHelper.nextFreeSlot(connector);
    if (slot == null) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.channels_noAvailableChannelSlots),
        backgroundColor: Colors.red,
      );
      return;
    }
    final psk = Channel.derivePskFromHashtag(name.substring(1));
    connector.setChannel(slot, name, psk);

    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.channels_channelAdded(name)),
    );
  }

  /// The channel a tapped #tag opens: the one named exactly so, else the
  /// lowercase one the tag would join.
  static Channel? hashtagChannel(List<Channel> channels, String hashtag) {
    final lower = hashtag.toLowerCase();
    return channels.where((c) => c.name == hashtag).firstOrNull ??
        channels.where((c) => c.name == lower).firstOrNull;
  }

  /// The point pinned on a map ([MapScreen.show]). [sos]: the point is an
  /// SOS, whose pin opens Route here.
  static void openMapAt(
    BuildContext context,
    LatLng position, {
    String? label,
    bool sos = false,
  }) =>
      MapScreen.show(context, MapFocusPoint(position, label: label, sos: sos));

  /// Hands [position] to the system maps app for directions. Android gets a
  /// `geo:` URI, so the user picks the app (Google Maps, OsmAnd, …).
  static Future<void> openInMapsApp(
    BuildContext context,
    LatLng position, {
    String? label,
  }) async {
    final coords = '${position.latitude},${position.longitude}';
    final String url;
    if (PlatformInfo.isAndroid) {
      final name = label == null || label.isEmpty
          ? ''
          : '(${Uri.encodeComponent(label)})';
      url = 'geo:$coords?q=$coords$name';
    } else if (PlatformInfo.isIOS || PlatformInfo.isMacOS) {
      url = 'https://maps.apple.com/?daddr=$coords';
    } else {
      url = 'https://www.google.com/maps/dir/?api=1&destination=$coords';
    }
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!opened && context.mounted) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_couldNotOpenLink(url)),
        backgroundColor: Colors.red,
      );
    }
  }

  /// `meshcore://channel/add` joins the channel, `meshcore://contact/add`
  /// imports the contact, room or repeater.
  static Future<void> handleMeshCoreLink(BuildContext context, String url) async {
    if (url.startsWith('meshcore://channel/add')) {
      await ChannelJoinHelper.joinFromLink(context, url);
    } else {
      await ContactImportHelper.importFromLink(context, url);
    }
  }

  static Future<void> handleLinkTap(BuildContext context, String url) async {
    // A maps link with coordinates opens our map, not the browser; a contact
    // share link imports the contact.
    final maps = MapsLink.isMapsUrl(url) ? MapsLink.parse(url) : null;
    if (maps != null) {
      openMapAt(context, maps.position, label: maps.name);
      return;
    }
    if (url.contains('?public_key=') || url.contains('&public_key=')) {
      await ContactImportHelper.importFromLink(context, url);
      return;
    }

    // Show confirmation dialog
    final shouldOpen = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.chat_openLink),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.chat_openLinkConfirmation,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                url,
                style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.chat_open),
          ),
        ],
      ),
    );

    if (shouldOpen != true) return;

    // Launch URL
    try {
      final uri = Uri.parse(url);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (context.mounted) {
          showDismissibleSnackBar(
            context,
            content: Text(context.l10n.chat_couldNotOpenLink(url)),
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.chat_invalidLink),
          backgroundColor: Colors.red,
        );
      }
    }
  }
}
