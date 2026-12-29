import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../models/chat_icon.dart';
import '../models/contact.dart';
import '../models/message.dart';
import '../models/trax.dart';
import '../services/app_settings_service.dart';
import '../services/heard_service.dart';
import '../services/notification_service.dart';
import '../services/region_service.dart';
import '../services/trax_service.dart';
import '../services/ui_view_state_service.dart';
import '../utils/dialog_utils.dart';
import '../utils/disconnect_navigation_mixin.dart';
import '../utils/emoji_utils.dart';
import '../utils/platform_info.dart';
import '../utils/route_transitions.dart';
import '../utils/telemetry_dialog.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/gif_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/trex_icon.dart';
import '../widgets/contact_copy_tiles.dart';
import '../widgets/key_clash.dart';
import '../widgets/app_bar.dart';
import '../widgets/battery_sleep_dialog.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/chat_icon_sheet.dart';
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
import '../widgets/thing_sheet.dart';
import '../widgets/unread_badge.dart';
import '../widgets/channel_kind.dart';


import 'channel_chat_screen.dart';
import 'channel_share_screen.dart';
import 'chat_screen.dart';
import 'contact_share_screen.dart';
import 'map_screen.dart';
import 'new_chat_screen.dart';
import 'path_graph_screen.dart';
import 'repeaters_screen.dart';
import 'scanner_screen.dart';
import 'settings_screen.dart';
import 'trex_screen.dart';

class _ChatListItem {
  final String id;
  final String title;
  final String subtitle;

  /// Who wrote [subtitle], shown before it; null in a person's own chat.
  final String? sender;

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

  /// The half-typed message left in this chat, shown in place of the last.
  final String draft;

  _ChatListItem({
    required this.id,
    required this.title,
    required this.subtitle,
    this.sender,
    required this.timestamp,
    required this.sortKeyUs,
    required this.unreadCount,
    this.contact,
    this.channel,
    this.draft = '',
  });

  /// How [AppSettings.pinnedChats] and [AppSettings.chatIcons] name this
  /// chat.
  String get pinKey => channel != null
      ? 'channel:${channel!.idKey}'
      : 'contact:${contact!.publicKeyHex}';
}

/// Up to three pins, as in the most used messaging apps (Martin, 2026-12-02).
const _maxPins = 3;

Color _chatColor(_ChatListItem item) => item.channel != null
    ? Colors.blue
    : item.contact?.type == advTypeRoom
    ? Colors.purple
    : Colors.green;

IconData _chatIcon(_ChatListItem item) => switch (item) {
  _ChatListItem(channel: final c?) => c.kind.icon,
  _ChatListItem(contact: final c?) when c.type == advTypeRoom =>
    Icons.meeting_room,
  _ => Icons.person,
};

/// What the Chats filters narrow to besides Unread (Martin, 2026-12-03).
enum _ChatKind { channels, people, rooms }

bool _isKind(_ChatListItem item, _ChatKind kind) => switch (kind) {
  _ChatKind.channels => item.channel != null,
  _ChatKind.people => item.contact != null && item.contact!.type != advTypeRoom,
  _ChatKind.rooms => item.contact?.type == advTypeRoom,
};

const _filtersHeight = 52.0;

/// A desktop shows the filters all the time: a mouse has no pull down.
bool get _desktop => switch (defaultTargetPlatform) {
  TargetPlatform.linux ||
  TargetPlatform.windows ||
  TargetPlatform.macOS => true,
  _ => false,
};

/// Letting go of a pull down asks to mark read after this share of the list's
/// height: a quarter on Android, a sixth (armed) on iOS.
double get _markReadPull =>
    defaultTargetPlatform == TargetPlatform.iOS ? 1 / 6 : 1 / 4;

/// A pull down past the top of the list moves the list this much of the
/// finger's way, so marking read takes a quarter more pull (Martin,
/// 2026-12-03).
const _topPullWeight = 0.8;

class _HeavyTopPull extends ScrollPhysics {
  const _HeavyTopPull({super.parent});

  @override
  _HeavyTopPull applyTo(ScrollPhysics? ancestor) =>
      _HeavyTopPull(parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    final moved = super.applyPhysicsToUserOffset(position, offset);
    return moved > 0 && position.pixels <= position.minScrollExtent
        ? moved * _topPullWeight
        : moved;
  }
}

class ChatsScreen extends StatefulWidget {
  final bool hideBackButton;

  const ChatsScreen({super.key, this.hideBackButton = false});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen>
    with DisconnectNavigationMixin, SingleTickerProviderStateMixin {
  StreamSubscription<void>? _tableFullSubscription;
  late final VoidCallback _connectorListener;
  bool _versionWarningShown = false;
  // Once per screen: a run of failed adds would stack one dialog each.
  bool _tableFullAsked = false;
  late MeshCoreConnector _connector;
  late UiViewStateService _viewState;
  ModalRoute<Object?>? _tabRoute;

  // The filters (Martin, 2026-12-03): on a phone a pull down brings them in;
  // they stay while one is chosen, and on All slide away after 30 s or a
  // clear all. A desktop shows them.
  bool _unreadOnly = false;
  _ChatKind? _kind;
  // Under Unread, a chat read since stays until the filter changes or Chats
  // is left, so the list doesn't jump while it's worked down.
  final _keptUnread = <String>{};
  late final _filtersShown = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    value: _desktop || _filtering ? 1 : 0,
  );
  late final _filtersSlide = CurvedAnimation(
    parent: _filtersShown,
    curve: Curves.easeOut,
  );
  Timer? _hideFilters;
  // How far the pull down from the top of the list has come.
  double? _pull;
  // A pull that starts with the filters hidden only brings them in, however
  // far it goes; the next pull marks read (Martin, 2026-12-03: one pull did
  // both, and a pull for the filters went on to mark read).
  bool _pullMarksRead = true;

  bool get _filtering => _unreadOnly || _kind != null;

  void _setFilter({required bool unreadOnly, required _ChatKind? kind}) {
    setState(() {
      _unreadOnly = unreadOnly;
      _kind = kind;
      _keptUnread.clear();
    });
    _viewState
      ..chatsUnreadOnly = unreadOnly
      ..chatsKind = kind?.name;
    _showFilters();
  }

  void _showFilters() {
    _filtersShown.forward();
    _hideFilters?.cancel();
    if (_filtering || _desktop) return;
    _hideFilters = Timer(const Duration(seconds: 30), _filtersShown.reverse);
  }

  /// Follows a pull down the way the pull to mark read does, and brings the
  /// filters in after a finger's travel of 80% of Flutter's own mark-read
  /// pull, as it will be with them in.
  bool _onListScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n case ScrollStartNotification(dragDetails: _?)) {
      _pullMarksRead = _filtersShown.isForwardOrCompleted;
    }
    if (_filtering || _desktop) return false;
    final pull = _pull;
    switch (n) {
      case ScrollStartNotification(:final dragDetails, :final metrics):
        _pull = dragDetails != null && metrics.extentBefore == 0 ? 0 : null;
      case ScrollUpdateNotification(dragDetails: _?, :final scrollDelta?)
          when pull != null:
        _pull = pull - scrollDelta;
      case OverscrollNotification(dragDetails: _?, :final overscroll)
          when pull != null:
        _pull = pull - overscroll;
      case ScrollUpdateNotification() ||
          OverscrollNotification() ||
          ScrollEndNotification():
        _pull = null;
    }
    final revealAt =
        0.8 *
        _topPullWeight *
        _markReadPull *
        (n.metrics.viewportDimension - _filtersHeight);
    if (_pull case final p? when p >= revealAt) {
      _pull = null;
      if (!_pullMarksRead) HapticFeedback.lightImpact();
      _showFilters();
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _connector = context.read<MeshCoreConnector>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (HeardService.instance.serverMoved) _showServerMoved();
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
      if (mounted) unawaited(showBatterySleepWarningIfNeeded(context));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The map shown from here takes this tab's place (MapScreen.show).
    if (_tabRoute == null) {
      _viewState = context.read<UiViewStateService>();
      _viewState.chatsTab = _tabRoute = ModalRoute.of(context);
      // The filter chosen before the Map tab took Chats' place.
      _unreadOnly = _viewState.chatsUnreadOnly;
      _kind = _ChatKind.values.asNameMap()[_viewState.chatsKind];
    }
  }

  @override
  void dispose() {
    if (_viewState.chatsTab == _tabRoute) _viewState.chatsTab = null;
    _connector.removeListener(_connectorListener);
    _tableFullSubscription?.cancel();
    _hideFilters?.cancel();
    _filtersSlide.dispose();
    _filtersShown.dispose();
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

  void _showServerMoved() {
    final heard = HeardService.instance;
    unawaited(heard.serverMoveShown());
    final l10n = context.l10n;
    final host = Uri.parse(HeardService.serverMovedTo).host;
    unawaited(showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.appSettings_heardServerMovedTitle),
        content: Text(l10n.appSettings_heardServerMoved(host)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.common_ok),
          ),
        ],
      ),
    ));
  }

  /// With a filter on, [shown] are the chats it shows, and only those are
  /// marked read.
  Future<void> _confirmMarkAllRead(
    MeshCoreConnector connector, [
    List<_ChatListItem>? shown,
  ]) async {
    final l10n = context.l10n;
    final unread = shown?.where((i) => i.unreadCount > 0).toList();
    final count = unread?.length ?? connector.unreadChatCount;
    if (count == 0) {
      showDismissibleSnackBar(context, content: Text(l10n.chats_nothingUnread));
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.chats_markAllRead),
        content: Text(
          unread == null
              ? l10n.chats_markAllReadBody(count)
              : l10n.chats_markShownReadBody(count),
        ),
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
    if (confirmed != true) return;
    if (unread == null) {
      connector.markAllRead();
      // On All a clear all takes the filters away too (Martin, 2026-12-03).
      if (mounted && !_desktop) {
        _hideFilters?.cancel();
        _filtersShown.reverse();
      }
    } else {
      connector.markChatsRead(
        [for (final i in unread) ?i.contact],
        [for (final i in unread) ?i.channel],
      );
    }
  }

  Future<void> _disconnect(BuildContext context) async {
    final connector = context.read<MeshCoreConnector>();
    final disconnected = await showDisconnectDialog(context, connector);
    if (disconnected && context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ScannerScreen()),
        (route) => false,
      );
    }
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

  /// The most of a preview line a sender's name takes.
  static const _senderShare = 0.4;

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
    // The sender comes apart from the text: a message's own "Note: ..."
    // isn't taken for a name (Martin, 2026-12-03).
    if (item.sender case final sender?) {
      final senderStyle = TextStyle(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      );

      // A long name keeps to its share of the line, so some of the message
      // always shows after it (Martin, 2026-12-03).
      return LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * _senderShare,
              ),
              child: Text(
                sender,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textWidthBasis: TextWidthBasis.longestLine,
                style: senderStyle,
              ),
            ),
            Text(': ', style: senderStyle),
            Expanded(
              child: Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis);
  }

  /// The chat's round icon at [size]: the one chosen on this phone, or its
  /// own.
  Widget _avatar(
    _ChatListItem item, {
    required bool isTrip,
    required ChatIcon? chosen,
    required double size,
  }) {
    final color = isTrip ? const Color(Trax.orange) : _chatColor(item);
    final emoji = item.contact != null && item.contact!.type != advTypeRoom
        ? firstEmoji(item.contact!.name)
        : null;
    return ChatAvatar(
      size: size,
      color: color,
      chosen: chosen,
      badge: _chatIcon(item),
      badgeColor: _chatColor(item),
      child: isTrip
          ? TraxIcon(size: size * 0.55, color: color)
          : emoji != null
          ? Text(emoji, style: TextStyle(fontSize: size * 0.48))
          : Icon(_chatIcon(item), color: color, size: size * 0.55),
    );
  }

  /// Who the long-press menu is for, as the row draws it.
  Widget _sheetHeader(BuildContext context, _ChatListItem item, bool isTrip) {
    final l10n = context.l10n;
    final channel = item.channel;
    final isRoom = item.contact?.type == advTypeRoom;
    final chosen = context
        .read<AppSettingsService>()
        .settings
        .chatIcons[item.pinKey];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: SheetHeader(
        avatar: chosen == null
            ? null
            : _avatar(item, isTrip: isTrip, chosen: chosen, size: 40),
        color: isTrip
            ? const Color(Trax.orange)
            : channel != null
            ? Colors.blue
            : isRoom
            ? Colors.purple
            : Colors.green,
        icon: _chatIcon(item),
        name: item.title,
        facts: [
          if (channel == null)
            isRoom ? l10n.map_room : l10n.add_typePerson
          else if (channel.isPublicChannel)
            l10n.channels_publicChannel
          else if (channel.name.startsWith('#'))
            l10n.channels_hashtagChannel
          else
            l10n.channels_privateChannel,
        ],
        warning: switch (item.contact) {
          final contact? => keyClashWarning(context, contact),
          null => null,
        },
      ),
    );
  }

  Widget _pinTile(
    BuildContext context,
    BuildContext sheetContext,
    _ChatListItem item,
    List<String> pins,
  ) {
    final l10n = context.l10n;
    final settings = context.read<AppSettingsService>();
    final pinned = pins.contains(item.pinKey);
    return ListTile(
      leading: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined),
      title: Text(pinned ? l10n.chats_unpin : l10n.chats_pin),
      onTap: () async {
        Navigator.pop(sheetContext);
        if (pinned) {
          await settings.unpinChat(item.pinKey);
        } else if (pins.length >= _maxPins) {
          showDismissibleSnackBar(
            context,
            content: Text(l10n.chats_pinLimit(_maxPins)),
          );
        } else {
          await settings.pinChat(item.pinKey);
        }
      },
    );
  }

  Widget _iconTile(
    BuildContext context,
    BuildContext sheetContext,
    _ChatListItem item,
    bool isTrip,
  ) => ListTile(
    leading: const Icon(Icons.add_photo_alternate_outlined),
    title: Text(context.l10n.chatIcon_change),
    onTap: () {
      Navigator.pop(sheetContext);
      showChatIconSheet(
        context,
        chatKey: item.pinKey,
        name: item.title,
        avatar: (chosen, size) =>
            _avatar(item, isTrip: isTrip, chosen: chosen, size: size),
      );
    },
  );

  /// A deleted chat's icon goes with it.
  void _showChatActions(
    BuildContext context,
    _ChatListItem item,
    MeshCoreConnector connector,
    List<String> pins, {
    required bool isTrip,
  }) {
    final settingsService = context.read<AppSettingsService>();

    if (item.channel != null) {
      final channel = item.channel!;
      final isMuted =
          settingsService.isChannelMuted(channel.idKey) ||
          settingsService.isChannelMuted(channel.name) ||
          settingsService.isChannelMuted(channel.displayName);

      showModalBottomSheet(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              _sheetHeader(context, item, isTrip),
              _pinTile(context, sheetContext, item, pins),
              _iconTile(context, sheetContext, item, isTrip),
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
              const Divider(),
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
                      await connector.deleteChannel(channel.index);
                      connector.clearMessagesForChannel(channel.index);
                      await settingsService.forgetChat(item.pinKey);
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
            ],
          ),
        ),
      );
    } else if (item.contact != null) {
      final contact = item.contact!;

      showModalBottomSheet(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        // A list, not a column: a room's entries are taller than a sheet
        // may be on a phone, and then they scroll.
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              _sheetHeader(context, item, isTrip),
              _pinTile(context, sheetContext, item, pins),
              _iconTile(context, sheetContext, item, isTrip),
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
              const Divider(),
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
                      await settingsService.forgetChat(item.pinKey);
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
        final mutedCountColor = context.select<AppSettingsService, String>(
          (s) => s.settings.mutedCountColor,
        );
        final pinnedChats = context.select<AppSettingsService, List<String>>(
          (s) => s.settings.pinnedChats,
        );
        final chatIcons = context
            .select<AppSettingsService, Map<String, ChatIcon>>(
              (s) => s.settings.chatIcons,
            );
        // The pins whose chat this radio has, newest first. Pins made with
        // another radio can add up, so only the newest few count.
        final here = {
          for (final c in connector.channels) 'channel:${c.idKey}',
          for (final c in connector.chatContacts)
            if (c.type != advTypeRepeater) 'contact:${c.publicKeyHex}',
        };
        final pins = pinnedChats.where(here.contains).take(_maxPins).toList();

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
            // A room relays other members' posts: say who wrote it, like
            // the channel rows do.
            final sender = lastMessage.isOutgoing
                ? 'You'
                : isRoom
                ? _resolveRoomAuthor(connector, lastMessage) ?? 'Unknown'
                : null;
            chatItems.add(
              _ChatListItem(
                id: 'contact_${contact.publicKeyHex}',
                title: contactName,
                subtitle: preview,
                sender: sender,
                timestamp: lastMessage.timestamp,
                sortKeyUs: connector.latestContactArrivalUs(contact),
                unreadCount: connector.getUnreadCountForContact(contact),
                contact: contact,
                draft: drafts[contact.publicKeyHex] ?? '',
              ),
            );
          } else if ((drafts[contact.publicKeyHex]?.isNotEmpty ?? false) ||
              pins.contains('contact:${contact.publicKeyHex}')) {
            // A chat started but nothing sent yet: its draft keeps it on the
            // list, at the top, where a chat just used belongs. A pinned
            // chat stays too, emptied or not.
            chatItems.add(
              _ChatListItem(
                id: 'contact_${contact.publicKeyHex}',
                title: contact.name.isEmpty ? 'Unknown' : contact.name,
                subtitle: '',
                timestamp: DateTime.fromMillisecondsSinceEpoch(0),
                sortKeyUs: DateTime.now().microsecondsSinceEpoch,
                unreadCount: 0,
                contact: contact,
                draft: drafts[contact.publicKeyHex] ?? '',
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
            chatItems.add(
              _ChatListItem(
                id: 'channel_${channel.index}',
                title: channel.name.isEmpty
                    ? context.l10n.channels_channelIndex(channel.index)
                    : channel.name,
                subtitle: preview,
                sender: lastMessage.isOutgoing
                    ? 'You'
                    : lastMessage.senderName.isEmpty
                    ? null
                    : lastMessage.senderName,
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
                    ? context.l10n.channels_channelIndex(channel.index)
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

        // Pinned chats first, newest pin on top (Martin, 2026-12-02). The
        // rest by most recent ARRIVAL, not the claimed send time — the whole
        // point of arrival ordering (v6).
        chatItems.sort((a, b) {
          final pa = pins.indexOf(a.pinKey);
          final pb = pins.indexOf(b.pinKey);
          if (pa != pb) {
            if (pa < 0) return 1;
            if (pb < 0) return -1;
            return pa.compareTo(pb);
          }
          return b.sortKeyUs.compareTo(a.sortKeyUs);
        });

        // In TRAX mode the trip channel leads the list (Martin, 2026-11-26).
        final tripKey = trax != null && trax.isOn
            ? trax.tripChannel?.idKey
            : null;
        final trip = chatItems.indexWhere(
          (i) => tripKey != null && i.channel?.idKey == tripKey,
        );
        if (trip > 0) chatItems.insert(0, chatItems.removeAt(trip));

        // The filters leave the trip channel at the top: it's the safety
        // channel (Martin, 2026-12-03).
        bool isTripItem(_ChatListItem i) =>
            tripKey != null && i.channel?.idKey == tripKey;
        if (_unreadOnly) {
          _keptUnread.addAll([
            for (final i in chatItems)
              if (i.unreadCount > 0) i.id,
          ]);
        }
        final shown = [
          for (final i in chatItems)
            if (isTripItem(i) ||
                ((_kind == null || _isKind(i, _kind!)) &&
                    (!_unreadOnly || _keptUnread.contains(i.id))))
              i,
        ];
        final nothingShown = _filtering && shown.every(isTripItem);
        final markShown = _filtering ? shown : null;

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
                          const Icon(trexIcon),
                          const SizedBox(width: 8),
                          Text(context.l10n.trex_title),
                        ],
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TrexScreen(),
                        ),
                      ),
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
                      onTap: () => _confirmMarkAllRead(connector, markShown),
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
                if (chatItems.isNotEmpty)
                  // Hidden, the filters are out of reach of taps and screen
                  // readers too.
                  ListenableBuilder(
                    listenable: _filtersShown,
                    builder: (context, filters) => Visibility(
                      visible: !_filtersShown.isDismissed,
                      child: SizeTransition(
                        sizeFactor: _filtersSlide,
                        alignment: AlignmentDirectional.bottomStart,
                        child: filters,
                      ),
                    ),
                    child: SizedBox(
                      height: _filtersHeight,
                      child: _ChatFilters(
                        unreadOnly: _unreadOnly,
                        kind: _kind,
                        onChanged: _setFilter,
                      ),
                    ),
                  ),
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
                      // With the filters in, a pull down marks the chats
                      // shown read.
                      : RefreshIndicator(
                          notificationPredicate: (n) =>
                              n.depth == 0 && _pullMarksRead,
                          onRefresh: () =>
                              _confirmMarkAllRead(connector, markShown),
                          child: _ChatList(
                            onScroll: _onListScroll,
                            empty: nothingShown
                                ? _FilterEmpty(
                                    unreadOnly: _unreadOnly,
                                    kind: _kind,
                                    onShowAll: () => _setFilter(
                                      unreadOnly: false,
                                      kind: null,
                                    ),
                                  )
                                : null,
                            itemCount: shown.length,
                            itemBuilder: (context, index) {
                              final item = shown[index];
                              final isTrip =
                                  tripKey != null &&
                                  item.channel?.idKey == tripKey;
                              final isMuted = switch (item) {
                                _ChatListItem(channel: final c?) =>
                                  mutedChannels.contains(c.idKey) ||
                                      mutedChannels.contains(c.name) ||
                                      mutedChannels.contains(c.displayName),
                                _ChatListItem(contact: final c?) =>
                                  mutedContacts.contains(c.publicKeyHex),
                                _ => false,
                              };
                              final isPinned = pins.contains(item.pinKey);
  
                              return GestureDetector(
                                onSecondaryTapUp: PlatformInfo.isDesktop
                                    ? (_) => _showChatActions(
                                        context,
                                        item,
                                        connector,
                                        pins,
                                        isTrip: isTrip,
                                      )
                                    : null,
                                onLongPress: () => _showChatActions(
                                  context,
                                  item,
                                  connector,
                                  pins,
                                  isTrip: isTrip,
                                ),
                                // Spaced like the most used messaging apps,
                                // for more of the last message
                                // (Martin, 2026-12-03).
                                child: Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 3,
                                  ),
                                  shape: isTrip ? _tripOutline : null,
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    horizontalTitleGap: 12,
                                    subtitleTextStyle: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          fontSize: 13,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                    // As big as the most used messaging
                                    // apps draw them (Martin, 2026-12-02).
                                    leading: _avatar(
                                      item,
                                      isTrip: isTrip,
                                      chosen: chatIcons[item.pinKey],
                                      size: 52,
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
                                        if (isPinned) ...[
                                          const SizedBox(width: 8),
                                          Tooltip(
                                            message: context.l10n.chats_pinned,
                                            triggerMode: TooltipTriggerMode.tap,
                                            child: Icon(
                                              Icons.push_pin,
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
                                            mutedColor: mutedCountColor,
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
                                        connector.markChannelRead(
                                          item.channel!.index,
                                        );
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
            bottomNavigationBar: QuickSwitchBar(
              selectedIndex: 0,
              onDestinationSelected: (index) =>
                  _handleQuickSwitch(index, context),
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

/// The chats a filter shows; [empty] follows the rows when it shows none.
class _ChatList extends StatelessWidget {
  final NotificationListenerCallback<ScrollNotification> onScroll;
  final Widget? empty;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  const _ChatList({
    required this.onScroll,
    required this.empty,
    required this.itemCount,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: onScroll,
      child: CustomScrollView(
        physics: const _HeavyTopPull(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverFixedExtentList(
            itemExtent: 80.0,
            delegate: SliverChildBuilderDelegate(
              itemBuilder,
              childCount: itemCount,
            ),
          ),
          if (empty != null)
            SliverFillRemaining(hasScrollBody: false, child: empty),
        ],
      ),
    );
  }
}

/// All or Unread, and at most one kind of chat: a kind tapped again is
/// cleared (Martin, 2026-12-03).
class _ChatFilters extends StatelessWidget {
  final bool unreadOnly;
  final _ChatKind? kind;
  final void Function({required bool unreadOnly, required _ChatKind? kind})
  onChanged;

  const _ChatFilters({
    required this.unreadOnly,
    required this.kind,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Widget chip(String label, bool selected, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Center(
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
          showCheckmark: false,
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          shape: const StadiumBorder(),
          side: BorderSide.none,
          backgroundColor: scheme.surfaceContainerHigh,
          selectedColor: scheme.secondaryContainer,
          labelStyle: TextStyle(
            color: selected
                ? scheme.onSecondaryContainer
                : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
    Widget kindChip(_ChatKind k, String label) => chip(
      label,
      kind == k,
      () => onChanged(unreadOnly: unreadOnly, kind: kind == k ? null : k),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          chip(
            l10n.chats_filterAll,
            !unreadOnly,
            () => onChanged(unreadOnly: false, kind: kind),
          ),
          chip(
            l10n.chats_filterUnread,
            unreadOnly,
            () => onChanged(unreadOnly: true, kind: kind),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: VerticalDivider(width: 1, indent: 16, endIndent: 16),
          ),
          kindChip(_ChatKind.channels, l10n.chats_filterChannels),
          kindChip(_ChatKind.people, l10n.chats_filterPeople),
          kindChip(_ChatKind.rooms, l10n.chats_filterRooms),
        ],
      ),
    );
  }
}

class _FilterEmpty extends StatelessWidget {
  final bool unreadOnly;
  final _ChatKind? kind;
  final VoidCallback onShowAll;

  const _FilterEmpty({
    required this.unreadOnly,
    required this.kind,
    required this.onShowAll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = kind?.name ?? 'other';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              unreadOnly
                  ? l10n.chats_filterEmptyUnread(name)
                  : l10n.chats_filterEmpty(name),
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onShowAll,
              child: Text(l10n.chats_filterShowAll),
            ),
          ],
        ),
      ),
    );
  }
}

/// The trip channel's row in TRAX mode: outlined in the TRAX orange.
const _tripOutline = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
  side: BorderSide(color: Color(Trax.orange), width: 1.5),
);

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
