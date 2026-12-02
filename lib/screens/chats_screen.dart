import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../models/contact.dart';
import '../models/message.dart';
import '../models/trax.dart';
import '../services/app_settings_service.dart';
import '../services/notification_service.dart';
import '../helpers/terms_gate.dart';
import '../utils/app_logger.dart';
import '../services/region_service.dart';
import '../services/trax_service.dart';
import '../services/ui_view_state_service.dart';
import '../utils/dialog_utils.dart';
import '../utils/disconnect_navigation_mixin.dart';
import '../utils/emoji_utils.dart';
import '../utils/route_transitions.dart';
import '../utils/telemetry_dialog.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/gif_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../widgets/connect_bar.dart';
import '../widgets/contact_copy_tiles.dart';
import '../widgets/app_bar.dart';
import '../widgets/battery_sleep_dialog.dart';
import '../widgets/clear_chat_dialog.dart';
import '../widgets/connection_status_banner.dart';
import '../widgets/contact_name.dart';
import '../widgets/contact_info_dialog.dart';
import '../widgets/trax_button.dart';
import '../widgets/trax_dialogs.dart';
import '../widgets/trax_sheet.dart';
import '../widgets/icon_help.dart';
import '../widgets/my_location_button.dart';
import '../widgets/meshtrax_pill.dart';
import '../widgets/nickname_pill.dart';
import '../widgets/pathfinder_mesh_banner.dart';
import '../widgets/quick_switch_bar.dart';
import '../widgets/region_label.dart';
import '../widgets/shares_position_icon.dart';
import '../widgets/routing_dialog.dart';
import '../widgets/unread_badge.dart';


import 'channel_chat_screen.dart';
import 'channel_share_screen.dart';
import 'chat_screen.dart';
import 'contact_share_screen.dart';
import 'map_screen.dart';
import 'new_chat_screen.dart';
import 'path_graph_screen.dart';
import 'repeaters_screen.dart';
import 'settings_screen.dart';

class _ChatListItem {
  final String id;
  final String title;
  final String subtitle;

  /// The last message's claimed send time — DISPLAY only.
  final DateTime timestamp;

  /// When the last message actually arrived (received_at_us). Tiles sort by
  /// this: sorting by the sender's claimed timestamp would let a chat that
  /// just received a message sink below one whose older message merely
  /// claims a newer time.
  final int sortKeyUs;
  final int unreadCount;
  final Contact? contact;
  final Channel? channel;

  /// The companion's name, for a channel this radio doesn't have.
  final String? onlyOn;

  /// The half-typed message left in this chat, shown in place of the last.
  final String draft;

  _ChatListItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.sortKeyUs,
    required this.unreadCount,
    this.contact,
    this.channel,
    this.onlyOn,
    this.draft = '',
  });
}

class ChatsScreen extends StatefulWidget {
  final bool hideBackButton;

  /// The app opened here, with no radio: this screen does what the scanner
  /// does at launch (the content terms, the notification prompt, connecting
  /// the last companion).
  final bool atLaunch;

  const ChatsScreen({
    super.key,
    this.hideBackButton = false,
    this.atLaunch = false,
  });

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen>
    with DisconnectNavigationMixin {
  StreamSubscription<void>? _tableFullSubscription;
  late final VoidCallback _connectorListener;
  bool _versionWarningShown = false;
  // Once per screen: a run of failed adds would stack one dialog each.
  bool _tableFullAsked = false;
  late MeshCoreConnector _connector;
  late UiViewStateService _viewState;
  ModalRoute<Object?>? _tabRoute;

  StreamSubscription<BluetoothAdapterState>? _adapterSubscription;

  @override
  void initState() {
    super.initState();
    _connector = context.read<MeshCoreConnector>();
    if (widget.atLaunch) _launchChecks();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tableFullSubscription = _connector.contactTableFullEvents.listen((_) {
        // With Overwrite Oldest on, the radio makes room by itself.
        if (!mounted ||
            _tableFullAsked ||
            _connector.autoAddOverwriteOldest == true) {
          return;
        }
        _tableFullAsked = true;
        _showTableFullDialog(context, _connector);
      });

      _connectorListener = () {
        if (!_versionWarningShown && _connector.firmwareVersion != null) {
          _versionWarningShown = true;

          final match = RegExp(r'v?(\d+\.\d+(?:\.\d+)?)')
              .firstMatch(_connector.firmwareVersion!);
          final cleanVersion = match?.group(1) ?? 'Unknown';

          final parts = cleanVersion.split('.');
          if (parts.length >= 2) {
            final major = int.tryParse(parts[0]) ?? 0;
            final minor = int.tryParse(parts[1]) ?? 0;
            if (major < 1 || (major == 1 && minor < 15)) {
              if (mounted) {
                showDismissibleSnackBar(
                  context,
                  content: Text(
                    'Warning: Your companion firmware is out of date ($cleanVersion). MeshTrax requires 1.15 or newer.',
                  ),
                  duration: const Duration(seconds: 10),
                );
              }
            }
          }
        }
      };
      _connector.addListener(_connectorListener);
      if (mounted) unawaited(_showStartupPrompts());
    });
  }

  Future<void> _showStartupPrompts() async {
    await showBatterySleepWarningIfNeeded(context);
    if (mounted &&
        (ModalRoute.of(context)?.isCurrent ?? false) &&
        _connector.isConnected) {
      await LocationButtonNote.showOnce(context);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The map shown from here takes this tab's place (MapScreen.show).
    if (_tabRoute == null) {
      _viewState = context.read<UiViewStateService>();
      _viewState.chatsTab = _tabRoute = ModalRoute.of(context);
    }
  }

  @override
  void dispose() {
    if (_viewState.chatsTab == _tabRoute) _viewState.chatsTab = null;
    _connector.removeListener(_connectorListener);
    _tableFullSubscription?.cancel();
    unawaited(_adapterSubscription?.cancel());
    super.dispose();
  }

  void _showTableFullDialog(BuildContext context, MeshCoreConnector connector) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.l10n.contactsSettings_overwriteOldestTitle),
          content: Text(
            'The device contact list is completely full (max capacity reached). '
            'Would you like to enable "Overwrite Oldest Contacts" in your device settings and try again?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () {
                connector.enableOverwriteOldest();
                Navigator.of(context).pop();
                showDismissibleSnackBar(
                  context,
                  content: const Text('Overwrite Oldest enabled.'),
                );
              },
              child: Text(context.l10n.common_enable),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmMarkAllRead(MeshCoreConnector connector) async {
    final l10n = context.l10n;
    final count = connector.unreadChatCount;
    if (count == 0) {
      showDismissibleSnackBar(context, content: Text(l10n.chats_nothingUnread));
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.chats_markAllRead),
        content: Text(l10n.chats_markAllReadBody(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.chats_markRead),
          ),
        ],
      ),
    );
    if (confirmed == true) connector.markAllRead();
  }

  void _launchChecks() {
    _adapterSubscription = FlutterBluePlus.adapterState.listen(
      (state) {
        if (state == BluetoothAdapterState.on) {
          unawaited(_connector.autoConnectToLastDevice());
        }
      },
      onError: (Object e) =>
          appLogger.warn('Adapter state stream error: $e', tag: 'Chats'),
    );
    unawaited(_connector.autoConnectToLastDevice(includeBluetooth: false));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await TermsGate.ensureAccepted(context);
      await NotificationService().requestPermissions();
    });
  }

  Future<void> _disconnect(BuildContext context) async {
    final connector = context.read<MeshCoreConnector>();
    // The chats stay readable with no radio; the connect bar takes the
    // user to another one.
    await showDisconnectDialog(context, connector);
  }

  void _handleQuickSwitch(int index, BuildContext context) {
    if (index == 0) return;
    if (index == 1) {
      Navigator.pushReplacement(
        context,
        buildQuickSwitchRoute(const MapScreen()),
      );
    }
  }

  String _formatTimestamp(BuildContext context, DateTime timestamp) {
    // A row with no message yet (an empty channel, a chat with only a
    // draft) has no time to show, not 12/31/1969.
    if (timestamp.millisecondsSinceEpoch == 0) return '';
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0 && now.day == timestamp.day) {
      return DateTimeHelper.time(context, timestamp);
    } else if (difference.inDays < 7) {
      return DateTimeHelper.weekday(context, timestamp);
    } else {
      return DateTimeHelper.date(context, timestamp);
    }
  }

  Widget _withMeshTraxPill(
    MeshCoreConnector connector,
    _ChatListItem item,
    Widget name,
  ) {
    final key = item.contact?.publicKeyHex;
    return key != null && connector.runsMeshTrax(key)
        ? NameWithMeshTraxPill(name: name)
        : name;
  }

  Widget _buildSubtitleText(BuildContext context, _ChatListItem item) {
    if (item.draft.isNotEmpty) {
      return Text.rich(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        TextSpan(
          children: [
            TextSpan(
              text: '${context.l10n.chats_draft}: ',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            TextSpan(
              // Not "Sent a GIF": a draft was not sent.
              text: GifHelper.isGifOnly(item.draft.trim())
                  ? context.l10n.tray_gif
                  : NotificationService.formatNotificationText(item.draft),
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      );
    }
    final subtitle = item.subtitle;
    final colonIndex = subtitle.indexOf(': ');

    if (colonIndex > 0) {
      final senderPart = subtitle.substring(0, colonIndex + 2); // includes ': '
      final messagePart = subtitle.substring(colonIndex + 2);

      // Text.rich, not RichText: it takes the theme's font and its emoji
      // fallback.
      return Text.rich(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        TextSpan(
          children: [
            TextSpan(
              text: senderPart,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            TextSpan(
              text: messagePart,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ],
        ),
      );
    }

    return Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis);
  }

  void _showChatActions(
    BuildContext context,
    _ChatListItem item,
    MeshCoreConnector connector,
  ) {
    final settingsService = context.read<AppSettingsService>();
    // Another companion's channel: its slot actions are that radio's.
    if (item.onlyOn != null) return;

    if (item.channel != null) {
      final channel = item.channel!;
      final isMuted =
          settingsService.isChannelMuted(channel.idKey) ||
          settingsService.isChannelMuted(channel.name) ||
          settingsService.isChannelMuted(channel.displayName);

      showModalBottomSheet(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.qr_code_2),
                title: Text(context.l10n.channels_shareChannel),
                onTap: () {
                  Navigator.pop(sheetContext);
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ChannelShareScreen(channel: channel),
                      ),
                    );
                  }
                },
              ),
              ListTile(
                leading: Icon(
                  isMuted
                      ? Icons.notifications_outlined
                      : Icons.notifications_off_outlined,
                ),
                title: Text(
                  isMuted
                      ? context.l10n.channels_unmuteChannel
                      : context.l10n.channels_muteChannel,
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  if (isMuted) {
                    // Remove every legacy spelling too, or the mute lingers.
                    await settingsService.unmuteChannel(channel.idKey);
                    await settingsService.unmuteChannel(channel.name);
                    await settingsService.unmuteChannel(channel.displayName);
                  } else {
                    await settingsService.muteChannel(channel.idKey);
                  }
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.cleaning_services,
                  color: Colors.orange,
                ),
                title: Text(
                  context.l10n.contact_clearChat,
                  style: const TextStyle(color: Colors.orange),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final choice = await ClearChatDialog.show(context);
                  if (choice != null) {
                    connector.clearMessagesForChannel(
                      channel.index,
                      olderThan: choice.olderThan,
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: Text(
                  context.l10n.channels_deleteChannel,
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final confirmed =
                      await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: Text(context.l10n.channels_deleteChannel),
                          content: Text(
                            context.l10n.channels_deleteChannelConfirm(
                              channel.name,
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: Text(context.l10n.common_cancel),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              child: Text(
                                context.l10n.common_delete,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ) ??
                      false;

                  if (confirmed) {
                    try {
                      // deleteChannel decides what happens to its history.
                      await connector.deleteChannel(channel.index);
                      if (context.mounted) {
                        showDismissibleSnackBar(
                          context,
                          content: Text(
                            context.l10n.channels_channelDeleted(channel.name),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        showDismissibleSnackBar(
                          context,
                          content: Text(
                            context.l10n.channels_channelDeleteFailed(
                              channel.name,
                            ),
                          ),
                        );
                      }
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: Text(context.l10n.common_cancel),
                onTap: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        ),
      );
    } else if (item.contact != null) {
      final contact = item.contact!;

      showModalBottomSheet(
        context: context,
        // A list, not a column: a room's entries are taller than a sheet
        // may be on a phone, and then they scroll.
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(context.l10n.contact_info),
                onTap: () {
                  Navigator.pop(sheetContext);
                  ContactInfoDialog.show(context, contact);
                },
              ),
              ListTile(
                leading: Icon(
                  contact.isFavorite ? Icons.star : Icons.star_border,
                  color: Colors.amber[700],
                ),
                title: Text(
                  contact.isFavorite
                      ? context.l10n.listFilter_removeFromFavorites
                      : context.l10n.listFilter_addToFavorites,
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await connector.setContactFlags(
                    contact,
                    isFavorite: !contact.isFavorite,
                  );
                },
              ),
              if (contact.type == advTypeRoom)
                Builder(
                  builder: (context) {
                    final isMuted = settingsService.isContactMuted(
                      contact.publicKeyHex,
                    );
                    return ListTile(
                      leading: Icon(
                        isMuted
                            ? Icons.notifications_outlined
                            : Icons.notifications_off_outlined,
                      ),
                      title: Text(
                        isMuted
                            ? context.l10n.room_unmute
                            : context.l10n.room_mute,
                      ),
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        if (isMuted) {
                          await settingsService.unmuteContact(
                            contact.publicKeyHex,
                          );
                        } else {
                          await settingsService.muteContact(
                            contact.publicKeyHex,
                          );
                        }
                      },
                    );
                  },
                ),
              ListTile(
                leading: const Icon(Icons.security),
                title: Text(context.l10n.contact_telemetry),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showTelemetryPermissionsDialog(context, contact);
                },
              ),
              ListTile(
                leading: const Icon(Icons.qr_code),
                title: Text(context.l10n.share_qrAndLink),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ContactShareScreen(
                        name: contact.name,
                        pubKeyHex: contact.publicKeyHex,
                        type: contact.type,
                      ),
                    ),
                  );
                },
              ),
              ...contactCopyTiles(
                context,
                name: contact.name,
                keyHex: contact.publicKeyHex,
                type: contact.type,
                close: () => Navigator.pop(sheetContext),
              ),
              ListTile(
                leading: const Icon(Icons.connect_without_contact),
                title: Text(context.l10n.contacts_ShareContactZeroHop),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final shared = await connector.shareContactZeroHop(
                    contact.publicKey,
                  );
                  if (!context.mounted) return;
                  showDismissibleSnackBar(
                    context,
                    content: Text(
                      shared
                          ? context.l10n.settings_advertisementSent
                          : context.l10n.contacts_shareByAdvertFailed,
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.cleaning_services,
                  color: Colors.orange,
                ),
                title: Text(
                  context.l10n.contact_clearChat,
                  style: const TextStyle(color: Colors.orange),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final choice = await ClearChatDialog.show(context);
                  if (choice != null) {
                    connector.clearMessagesForContact(
                      contact,
                      olderThan: choice.olderThan,
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(
                  context.l10n.contacts_deleteContact,
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final confirmed =
                      await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: Text(context.l10n.contacts_deleteContact),
                          content: Text(
                            [
                              dialogContext.l10n.contacts_deleteContactConfirm(
                                contact.name,
                              ),
                              if (connector.radioAutoAdds(contact.type))
                                dialogContext.l10n.contacts_deleteComesBack,
                            ].join('\n\n'),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: Text(context.l10n.common_cancel),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              child: Text(
                                dialogContext.l10n.common_delete,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ) ??
                      false;

                  if (confirmed) {
                    try {
                      if (!await connector.removeContact(contact)) {
                        throw StateError('no answer from the radio');
                      }
                      if (context.mounted) {
                        showDismissibleSnackBar(
                          context,
                          content: Text(
                            context.l10n.contacts_contactDeleted(contact.name),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        showDismissibleSnackBar(
                          context,
                          content: Text(
                            context.l10n.contacts_contactDeleteFailed(
                              contact.name,
                            ),
                          ),
                        );
                      }
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: Text(context.l10n.common_cancel),
                onTap: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        ),
      );
    }
  }

  /// Resolves a room post's 4-byte author prefix to a contact name, or the
  /// bare hex when no advert from the author has been heard. The room's own
  /// key is a genuine author too (system posts).
  String? _resolveRoomAuthor(MeshCoreConnector connector, Message message) {
    final key = message.fourByteRoomContactKey;
    if (key.length < 4) return null;
    for (final c in connector.allContactsUnfiltered) {
      if (c.publicKey.length >= 4 &&
          c.publicKey[0] == key[0] &&
          c.publicKey[1] == key[1] &&
          c.publicKey[2] == key[2] &&
          c.publicKey[3] == key[3]) {
        return c.name;
      }
    }
    return pubKeyToHex(key).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final regions = context.watch<RegionService?>();
    final trax = context.watch<TraxService?>();
    return Consumer<MeshCoreConnector>(
      builder: (context, connector, child) {
        final List<_ChatListItem> chatItems = [];
        final formatting = context.select<AppSettingsService, bool>(
          (s) => s.settings.showTextFormatting,
        );
        final drafts = context.select<UiViewStateService, Map<String, String>>(
          (s) => s.drafts,
        );
        final mutedChannels = context.select<AppSettingsService, Set<String>>(
          (s) => s.settings.mutedChannels,
        );
        final mutedContacts = context.select<AppSettingsService, Set<String>>(
          (s) => s.settings.mutedContacts,
        );

        // Add Active Contacts (exclude repeaters) — "latest" comes from the
        // watched SQL query, so ordering can never disagree with the DB.
        for (final contact in connector.chatContacts) {
          if (contact.type == advTypeRepeater) continue;
          final lastMessage = connector.latestContactMessage(contact);
          if (lastMessage != null) {
            final contactName = contact.name.isEmpty ? 'Unknown' : contact.name;
            final isRoom = contact.type == advTypeRoom;
            // Room rows store verbatim wire text; preview a reply's body,
            // not its "@[Name]\n>snippet" header.
            final previewSource = isRoom
                ? (ChannelMessage.parseReply(lastMessage.text)?.actualMessage ??
                      lastMessage.text)
                : lastMessage.text;
            // Reaction/GIF rows preview as their human-readable form, never
            // raw wire text (a parked MC1 reaction would show its hash).
            final preview = NotificationService.formatNotificationText(
              previewSource,
              formatting: formatting,
            );
            final String subtitle;
            if (lastMessage.isOutgoing) {
              subtitle = 'You: $preview';
            } else if (isRoom) {
              // A room relays other members' posts — say who wrote it, like
              // the channel rows do.
              final author = _resolveRoomAuthor(connector, lastMessage);
              subtitle = '${author ?? 'Unknown'}: $preview';
            } else {
              subtitle = preview;
            }
            chatItems.add(
              _ChatListItem(
                id: 'contact_${contact.publicKeyHex}',
                title: contactName,
                subtitle: subtitle,
                timestamp: lastMessage.timestamp,
                sortKeyUs: connector.latestContactArrivalUs(contact),
                unreadCount: connector.getUnreadCountForContact(contact),
                contact: contact,
                draft: drafts[contact.publicKeyHex] ?? '',
              ),
            );
          } else if (drafts[contact.publicKeyHex]?.isNotEmpty ?? false) {
            // A chat started but nothing sent yet: its draft keeps it on the
            // list, at the top, where a chat just used belongs.
            chatItems.add(
              _ChatListItem(
                id: 'contact_${contact.publicKeyHex}',
                title: contact.name.isEmpty ? 'Unknown' : contact.name,
                subtitle: '',
                timestamp: DateTime.fromMillisecondsSinceEpoch(0),
                sortKeyUs: DateTime.now().microsecondsSinceEpoch,
                unreadCount: 0,
                contact: contact,
                draft: drafts[contact.publicKeyHex]!,
              ),
            );
          }
        }

        // Add Active Channels — "latest" comes from the watched SQL query,
        // so ordering can never disagree with the database.
        for (final channel in connector.channels) {
          // While unread, the row shows the newest unread message, the one
          // its badge counts. A post written just before my send arrives
          // after it and stands above it in the chat, so the newest shown is
          // my own, beside a badge that is not mine (Martin, 2026-11-07).
          final lastMessage = connector.newestUnreadChannelMessage(channel) ??
              connector.latestChannelMessage(channel);
          if (lastMessage != null) {
            final preview = NotificationService.formatNotificationText(
              lastMessage.text,
              formatting: formatting,
            );
            final subtitle = lastMessage.isOutgoing
                ? 'You: $preview'
                : '${lastMessage.senderName}: $preview';
            chatItems.add(
              _ChatListItem(
                id: 'channel_${channel.index}',
                title: channel.name.isEmpty
                    ? 'Channel ${channel.index}'
                    : channel.name,
                subtitle: subtitle,
                timestamp: lastMessage.timestamp,
                sortKeyUs: connector.latestChannelSortUs(channel),
                unreadCount: connector.getUnreadCountForChannel(channel),
                channel: channel,
                draft: drafts[channel.idKey] ?? '',
              ),
            );
          } else {
            chatItems.add(
              _ChatListItem(
                id: 'channel_${channel.index}',
                title: channel.name.isEmpty
                    ? 'Channel ${channel.index}'
                    : channel.name,
                subtitle: 'Tap to chat',
                timestamp: DateTime.fromMillisecondsSinceEpoch(0),
                sortKeyUs: 0,
                unreadCount: 0,
                channel: channel,
                draft: drafts[channel.idKey] ?? '',
              ),
            );
          }
        }

        // Channels another companion has and this radio doesn't, when the
        // companions' channels show as one: read only, with whose they are.
        for (final other in connector.otherCompanionChannels) {
          final channel = other.channel;
          final lastMessage = connector.newestUnreadChannelMessage(channel) ??
              connector.latestChannelMessage(channel);
          if (lastMessage == null) continue;
          final preview = NotificationService.formatNotificationText(
            lastMessage.text,
            formatting: formatting,
          );
          chatItems.add(
            _ChatListItem(
              id: 'channel_on_${channel.idKey}',
              title: channel.name.isEmpty ? channel.pskHex.substring(0, 8)
                  : channel.name,
              subtitle: lastMessage.isOutgoing
                  ? 'You: $preview'
                  : '${lastMessage.senderName}: $preview',
              timestamp: lastMessage.timestamp,
              sortKeyUs: connector.latestChannelSortUs(channel),
              unreadCount: connector.getUnreadCountForChannel(channel),
              channel: channel,
              onlyOn: other.companion,
            ),
          );
        }

        // Sort by most recent ARRIVAL, not the claimed send time — the whole
        // point of arrival ordering (v6).
        chatItems.sort((a, b) => b.sortKeyUs.compareTo(a.sortKeyUs));

        // In TRAX mode the trip channel leads the list (Martin, 2026-11-26).
        final tripKey = trax != null && trax.isOn
            ? trax.tripChannel?.idKey
            : null;
        final trip = chatItems.indexWhere(
          (i) => tripKey != null && i.channel?.idKey == tripKey,
        );
        if (trip > 0) chatItems.insert(0, chatItems.removeAt(trip));

        Widget? syncBanner;
        final syncStatus = connector.currentSyncStatus;
        if (syncStatus != null) {
          String statusText = '';
          switch (syncStatus) {
            case SyncStatus.deviceInfo:
              statusText = context.l10n.common_syncing_device_info;
              break;
            case SyncStatus.contacts:
              if (connector.expectedContactsCount > 0) {
                statusText =
                    '${context.l10n.common_syncing_contacts} (${connector.loadedContactsCount}/${connector.expectedContactsCount})';
              } else {
                statusText = context.l10n.common_syncing_contacts;
              }
              break;
            case SyncStatus.channels:
              if (connector.expectedChannelsCount > 0) {
                statusText =
                    '${context.l10n.common_syncing_channels} (${connector.loadedChannelsCount}/${connector.expectedChannelsCount})';
              } else {
                statusText = context.l10n.common_syncing_channels;
              }
              break;
            case SyncStatus.messages:
              if (connector.queuedMessagesRead > 0) {
                statusText =
                    '${context.l10n.common_syncing_messages} (${connector.queuedMessagesRead})';
              } else {
                statusText = context.l10n.common_syncing_messages;
              }
              break;
          }

          syncBanner = ConnectionStatusBanner(text: statusText);
        } else {
          syncBanner =
              ConnectionStatusBanner.ifDisconnected(context, connector) ??
              ConnectionStatusBanner.ifSecondApp(context, connector);
        }

        return PopScope(
          canPop: false,
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              // The radio's name is the title: the bar below says Chats
              // (owner, 2026-10-27, as the Map tab has no title). Smaller
              // than a title, with the readouts as far from the icons as
              // the icons are apart, so a phone has room for the name
              // (owner, 2026-11-18).
              titleSpacing: 0,
              title: Padding(
                padding: const EdgeInsets.only(left: 16, right: 3),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(fontSize: 18),
                  child: AppBarTitle(
                    connector.isConnected && connector.selfName != null
                        ? connector.selfName!
                        : context.l10n.chats_title,
                    subtitle: false,
                  ),
                ),
              ),
              centerTitle: true,
              actions: [
                const TraxButton(),
                const MyLocationButton(),
                PopupMenuButton<void>(
                  style: topBarIconStyle,
                  iconSize: topBarIconSize,
                  itemBuilder: (context) => <PopupMenuEntry<void>>[
                    if (context.read<TraxService?>() case final mode?
                        when connector.isConnected)
                      PopupMenuItem(
                        child: Row(
                          children: [
                            TraxIcon(
                              size: 24,
                              color: mode.isOn
                                  ? const Color(Trax.orange)
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Flexible(child: Text(context.l10n.trax_title)),
                          ],
                        ),
                        onTap: () => showTraxSheet(context),
                      ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.connect_without_contact),
                          const SizedBox(width: 8),
                          Text(context.l10n.chats_advertise),
                        ],
                      ),
                      onTap: () => _showAdvertiseDialog(context, connector),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.logout, color: Colors.red),
                          const SizedBox(width: 8),
                          Text(context.l10n.common_disconnect),
                        ],
                      ),
                      onTap: () => _disconnect(context),
                    ),
                    // The pull-down gesture's twin, for a mouse.
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.done_all),
                          const SizedBox(width: 8),
                          Flexible(child: Text(context.l10n.chats_markAllRead)),
                        ],
                      ),
                      onTap: () => _confirmMarkAllRead(connector),
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.cell_tower),
                          const SizedBox(width: 8),
                          Flexible(child: Text(context.l10n.repeaters_title)),
                        ],
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RepeatersScreen(),
                        ),
                      ),
                    ),
                    if (context
                        .read<AppSettingsService>()
                        .settings
                        .pathGraphEnabled)
                      PopupMenuItem(
                        child: Row(
                          children: [
                            Icon(
                              RoutingIcon.icon,
                              color: RoutingIcon.pathfinderColor(context),
                            ),
                            const SizedBox(width: 8),
                            Text(context.l10n.settings_pathGraph),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PathGraphScreen(),
                          ),
                        ),
                      ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.settings),
                          const SizedBox(width: 8),
                          Text(context.l10n.settings_title),
                        ],
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      ),
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.help_outline),
                          const SizedBox(width: 8),
                          Flexible(child: Text(context.l10n.iconHelp_title)),
                        ],
                      ),
                      onTap: () => showIconHelp(context),
                    ),
                  ],
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
            body: Column(
              children: [
                ?syncBanner,
                const PathfinderMeshBanner(),
                Expanded(
                  child: chatItems.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No active chats yet.',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      // Pull down to mark every chat read.
                      : RefreshIndicator(
                          onRefresh: () => _confirmMarkAllRead(connector),
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemExtent: 80.0,
                            itemCount: chatItems.length,
                            itemBuilder: (context, index) {
                              final item = chatItems[index];
                              final isChannel = item.channel != null;
                              final isRoom = item.contact?.type == advTypeRoom;
                              final isTrip =
                                  tripKey != null &&
                                  item.channel?.idKey == tripKey;
                              final iconColor = isTrip
                                  ? const Color(Trax.orange)
                                  : isChannel
                                  ? Colors.blue
                                  : isRoom
                                  ? Colors.purple
                                  : Colors.green;
                              final bgColor = iconColor.withValues(alpha: 0.2);
                              final isMuted = switch (item) {
                                _ChatListItem(channel: final c?) =>
                                  mutedChannels.contains(c.idKey) ||
                                      mutedChannels.contains(c.name) ||
                                      mutedChannels.contains(c.displayName),
                                _ChatListItem(contact: final c?) =>
                                  mutedContacts.contains(c.publicKeyHex),
                                _ => false,
                              };
                              IconData iconData = Icons.person;
                              String? emojiIcon;
  
                              if (isChannel) {
                                if (item.channel!.isPublicChannel) {
                                  iconData = Icons.public;
                                } else if (item.channel!.name.startsWith('#')) {
                                  iconData = Icons.tag;
                                } else {
                                  iconData = Icons.lock;
                                }
                              } else {
                                if (isRoom) {
                                  iconData = Icons.meeting_room;
                                } else if (item.contact != null) {
                                  emojiIcon = firstEmoji(item.contact!.name);
                                  iconData = Icons.person;
                                }
                              }
  
                              return GestureDetector(
                                onLongPress: () =>
                                    _showChatActions(context, item, connector),
                                child: Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  shape: isTrip ? _tripOutline : null,
                                  // Read only: another companion's channel.
                                  color: item.onlyOn != null
                                      ? Theme.of(
                                          context,
                                        ).colorScheme.surfaceContainerHigh
                                      : null,
                                  elevation: item.onlyOn != null ? 0 : null,
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: bgColor,
                                      child: isTrip
                                          ? const TraxIcon(
                                              size: 24,
                                              color: Color(Trax.orange),
                                            )
                                          : emojiIcon != null
                                          ? Text(
                                              emojiIcon,
                                              style: const TextStyle(
                                                fontSize: 20,
                                              ),
                                            )
                                          : Icon(iconData, color: iconColor),
                                    ),
                                    title: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Flexible(
                                                child: _withMeshTraxPill(
                                                  connector,
                                                  item,
                                                  Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Flexible(
                                                        child: ContactName(
                                                          item.title,
                                                          style:
                                                              const TextStyle(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                      if (item.contact
                                                              ?.publicKeyHex
                                                          case final key?)
                                                        if (connector
                                                                .contactNote(
                                                                    key)
                                                                ?.pillName
                                                            case final pill?) ...[
                                                          const SizedBox(
                                                              width: 6),
                                                          NicknamePill(pill),
                                                        ],
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              if (item.onlyOn
                                                  case final companion?) ...[
                                                const SizedBox(width: 6),
                                                _OnlyOnLabel(companion),
                                              ],
                                              if (isTrip) ...[
                                                const SizedBox(width: 6),
                                                const _TraxLabel(),
                                              ],
                                              if (item.channel?.idKey
                                                  case final idKey?)
                                                if (regions?.regionOf(idKey)
                                                    case final region?) ...[
                                                  const SizedBox(width: 6),
                                                  Flexible(
                                                    child: RegionLabel(region),
                                                  ),
                                                ],
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          _formatTimestamp(
                                            context,
                                            item.timestamp,
                                          ),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.color,
                                            fontWeight: item.unreadCount > 0
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                    subtitle: Row(
                                      children: [
                                        Expanded(
                                          child: _buildSubtitleText(
                                            context,
                                            item,
                                          ),
                                        ),
                                        if (item.contact != null &&
                                            connector.positionVisibleTo(
                                              item.contact!,
                                            )) ...[
                                          const SizedBox(width: 8),
                                          const SharesPositionIcon(),
                                        ],
                                        if (isMuted) ...[
                                          const SizedBox(width: 8),
                                          Tooltip(
                                            message: context.l10n.chats_muted,
                                            triggerMode: TooltipTriggerMode.tap,
                                            child: Icon(
                                              Icons.notifications_off_outlined,
                                              size: 16,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                        if (item.unreadCount > 0) ...[
                                          const SizedBox(width: 8),
                                          UnreadBadge(
                                            count: item.unreadCount,
                                            muted: isMuted,
                                          ),
                                        ],
                                      ],
                                    ),
                                    onTap: () async {
                                      if (item.contact != null) {
                                        final unread = item.unreadCount;
                                        connector.markContactRead(
                                          item.contact!.publicKeyHex,
                                        );
  
                                        final settingsService = context
                                            .read<AppSettingsService>();
                                        if (settingsService
                                                .settings
                                                .autoFavoriteOnChat &&
                                            !item.contact!.isFavorite) {
                                          await connector.setContactFlags(
                                            item.contact!,
                                            isFavorite: true,
                                          );
                                        }
  
                                        await Future.delayed(
                                          const Duration(milliseconds: 50),
                                        );
                                        if (context.mounted) {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => ChatScreen(
                                                contact: item.contact!,
                                                unreadCount: unread,
                                              ),
                                            ),
                                          );
                                        }
                                      } else if (item.channel != null) {
                                        final unread = item.unreadCount;
                                        if (item.onlyOn != null) {
                                          connector
                                              .markOtherCompanionChannelRead(
                                                item.channel!,
                                              );
                                        } else {
                                          connector.markChannelRead(
                                            item.channel!.index,
                                          );
                                        }
                                        await Future.delayed(
                                          const Duration(milliseconds: 50),
                                        );
                                        if (context.mounted) {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  ChannelChatScreen(
                                                    channel: item.channel!,
                                                    unreadCount: unread,
                                                    onlyOn: item.onlyOn,
                                                  ),
                                            ),
                                          );
                                        }
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NewChatScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            ),
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ConnectBar(),
                QuickSwitchBar(
                  selectedIndex: 0,
                  onDestinationSelected: (index) =>
                      _handleQuickSwitch(index, context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The actions behind the Chats bar's Advertise entry: the two adverts, and
/// this radio's contact as a QR code or on the clipboard.
void _showAdvertiseDialog(BuildContext context, MeshCoreConnector connector) {
  final l10n = context.l10n;
  String selfName() =>
      (connector.selfName?.isEmpty ?? true) ? 'Unknown' : connector.selfName!;
  void advert({required bool flood}) {
    connector.sendSelfAdvert(flood: flood);
    showDismissibleSnackBar(
      context,
      content: Text(l10n.settings_advertisementSent),
    );
  }

  showDialog<void>(
    context: context,
    builder: (dialog) => SimpleDialog(
      title: Text(l10n.chats_advertise),
      children: [
        ListTile(
          leading: const Icon(Icons.connect_without_contact),
          title: Text(l10n.contacts_zeroHopAdvert),
          onTap: () {
            Navigator.pop(dialog);
            advert(flood: false);
          },
        ),
        ListTile(
          leading: const Icon(Icons.cell_tower),
          title: Text(l10n.contacts_floodAdvert),
          onTap: () {
            Navigator.pop(dialog);
            advert(flood: true);
          },
        ),
        ListTile(
          leading: const Icon(Icons.qr_code_2),
          title: Text(l10n.contacts_shareMyQrCode),
          onTap: () {
            Navigator.pop(dialog);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ContactShareScreen(
                  name: selfName(),
                  pubKeyHex: connector.selfPublicKeyHex,
                  type: advTypeChat,
                  isSelf: true,
                ),
              ),
            );
          },
        ),
        ...contactCopyTiles(
          context,
          name: selfName(),
          keyHex: connector.selfPublicKeyHex,
          type: advTypeChat,
          close: () => Navigator.pop(dialog),
        ),
      ],
    ),
  );
}

/// The trip channel's row in TRAX mode: outlined in the TRAX orange.
const _tripOutline = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
  side: BorderSide(color: Color(Trax.orange), width: 1.5),
);

/// Beside a channel this radio doesn't have: the companion that has it.
class _OnlyOnLabel extends StatelessWidget {
  const _OnlyOnLabel(this.companion);

  final String companion;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        companion,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
      ),
    );
  }
}

/// "TRAX" after the trip channel's name while TRAX mode is on.
class _TraxLabel extends StatelessWidget {
  const _TraxLabel();

  @override
  Widget build(BuildContext context) {
    const orange = Color(Trax.orange);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: orange.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: orange.withValues(alpha: 0.55), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const TraxIcon(size: 11, color: orange),
          const SizedBox(width: 3),
          Text(
            context.l10n.chats_traxLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              // The logo's orange is too dark to read on a dark row.
              color: dark ? const Color(0xFFFF8A5C) : orange,
            ),
          ),
        ],
      ),
    );
  }
}
