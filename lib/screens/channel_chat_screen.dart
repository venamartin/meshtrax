import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../connector/meshcore_connector.dart';
import '../utils/platform_info.dart';
import '../connector/meshcore_protocol.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/gif_helper.dart';
import '../helpers/reaction_helper.dart';
import '../helpers/report_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/markdown_helper.dart';
import '../helpers/message_facts.dart';
import '../helpers/mention_helper.dart';
import '../helpers/path_helper.dart';
import '../services/photo_mesh.dart';
import '../services/trex_mesh.dart';
import '../services/voice_mesh.dart';
import '../services/voice_settings.dart';
import '../widgets/trex_message_card.dart';
import '../widgets/voice_message_card.dart';
import '../widgets/voice_record_sheet.dart';
import '../services/photo_store.dart';
import '../widgets/photo_message_card.dart';
import '../widgets/photo_receiving_strip.dart';
import '../widgets/photo_report_dialog.dart';
import 'photo_send_screen.dart';
import '../widgets/share_contact_dialog.dart';
import '../widgets/message_text.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../models/chat_icon.dart';
import '../models/contact.dart';
import '../services/app_settings_service.dart';
import '../widgets/chat_avatar.dart';
import '../services/chat_text_scale_service.dart';
import '../services/heard_service.dart';
import '../services/notification_service.dart';
import '../helpers/region_helper.dart';
import '../services/region_service.dart';
import '../services/sos_service.dart';
import '../services/trax_service.dart';
import '../services/ui_view_state_service.dart';
import '../utils/chat_colors.dart';
import '../utils/emoji_utils.dart';
import '../widgets/active_sos_bar.dart';
import '../widgets/byte_count_input.dart';
import '../widgets/chat_zoom_wrapper.dart';
import '../widgets/clear_chat_dialog.dart';
import '../widgets/message_actions.dart';
import '../widgets/thing_sheet.dart';
import '../widgets/connection_status_banner.dart';
import '../widgets/contact_tile.dart';
import '../widgets/reaction_picker_sheet.dart';
import '../widgets/gif_message.dart';
import '../widgets/gif_picker.dart';
import '../widgets/keyboard_swipe_hold.dart';
import '../widgets/mention_composer.dart';
import '../widgets/heard_ear.dart';
import '../widgets/message_status_icon.dart';
import '../widgets/nickname_pill.dart';
import '../widgets/swipe_reply_bubble.dart';
import '../helpers/structured_message.dart';
import '../helpers/weather_alerts.dart';
import '../helpers/trex_icon.dart';
import '../widgets/composer_attach_tray.dart';
import '../widgets/paste_conversion_bar.dart';
import '../widgets/pinned_messages_bar.dart';
import '../widgets/structured_message_card.dart';
import '../widgets/channel_kind.dart';
import '../widgets/structured_message_dialogs.dart';
import '../widgets/reaction_details_sheet.dart';
import '../widgets/region_dialogs.dart';
import '../widgets/region_label.dart';
import '../widgets/wavy_divider.dart';
import '../widgets/wraps_to_bubble.dart';
import '../widgets/youtube_thumbnail.dart';
import 'channel_message_path_screen.dart';
import 'channel_share_screen.dart';
import 'chat_screen.dart';
import 'drawing_compose_screen.dart';

class ChannelChatScreen extends StatefulWidget {
  final Channel channel;
  final int? unreadCount;

  /// When set (mention-notification tap), the list opens anchored on this
  /// message instead of the bottom or the oldest-unread position.
  final String? scrollToMessageId;

  /// Got it goes to the SOS card [scrollToMessageId] as the chat opens: the
  /// SOS notification's Got it button was tapped. With the radio away, the
  /// chat says so instead.
  final bool gotIt;

  const ChannelChatScreen({
    super.key,
    required this.channel,
    this.unreadCount,
    this.scrollToMessageId,
    this.gotIt = false,
  });

  @override
  State<ChannelChatScreen> createState() => _ChannelChatScreenState();
}

class _ChannelChatScreenState extends State<ChannelChatScreen> with RouteAware {
  final MentionTextEditingController _textController = MentionTextEditingController();
  final FocusNode _textFieldFocusNode = FocusNode();
  final _ListScroller _itemScrollController = _ListScroller();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();
  final _listAreaKey = GlobalKey();

  /// The rows as the list was last built with them, newest first: the row
  /// numbers the list reports are numbers in this.
  List<ChannelMessage> _shown = const [];

  /// A finger is dragging the list, or it is coasting or being scrolled to
  /// a row. Asked of the list itself, so nothing here can fall out of step.
  bool get _listScrolling {
    var scrolling = false;
    void visit(Element element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        final position = (element.state as ScrollableState).position;
        scrolling = scrolling || position.isScrollingNotifier.value;
      } else {
        element.visitChildren(visit);
      }
    }

    _listAreaKey.currentContext?.visitChildElements(visit);
    return scrolling;
  }

  /// Rows arrived, or went, below a reader who is not at the newest message.
  /// The list keeps its place by row number, so it is given the new number
  /// of the lowest row on screen, at the height that row stands at. Not
  /// while a finger or a scroll is moving the list: this would stop both.
  void _keepReaderInPlace() {
    final scroller = _itemScrollController;
    if (_atBottom.value ||
        !scroller.isAttached ||
        scroller.moving ||
        _listScrolling) {
      return;
    }
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;
    final lowest = positions.reduce((a, b) => a.index < b.index ? a : b);
    if (lowest.index >= _shown.length) return;
    final id = _shown[lowest.index].messageId;
    final rows = _visibleMessages(context.read<AppSettingsService>());
    final at = rows.lastIndexWhere((m) => m.messageId == id);
    if (at == -1) return;
    final index = rows.length - 1 - at;
    // The list still counts the rows it was last built with.
    if (index == lowest.index || index >= _shown.length) return;
    _anchoredAboveNewest = true;
    scroller.hold(index, lowest.itemLeadingEdge);
  }

  String? _mentionSearchText;
  bool _showMentions = false;
  bool _trayOpen = false;
  List<Contact> _filteredMentionContacts = [];

  List<Contact>? _mentionCandidates;
  Object? _mentionCandidatesStamp;

  ChannelMessage? _replyingToMessage;

  MeshCoreConnector? _connector;

  /// Unread count captured synchronously at screen open: the first database
  /// emission can land after the chat has already been marked read.
  int _unreadAtOpen = 0;

  /// This screen is the connector's active channel: on top, not covered by
  /// another page. A chat under another page isn't being read.
  bool _viewing = false;
  late final AppLifecycleListener _lifecycleListener;

  // DM-from-channel advert watch: armed by the no-match dialog, disarmed on
  // hit, timeout, or screen dispose. Names only — a channel message carries
  // no sender key, so a fresh advert is detected by candidates appearing
  // where there were none (clock-immune: no timestamp comparison).
  String? _awaitedAdvertName;
  Timer? _awaitedAdvertTimer;
  MeshCoreConnector? _advertWatchConnector;

  ChannelMessage? _firstUnreadMessage;
  int _initialScrollIndex = 0;

  /// Whether the newest message is on screen. Not state: the list reports
  /// it on every frame of a scroll, and only the jump-down button shows it.
  final _atBottom = ValueNotifier(true);

  /// The list is anchored on a row above the newest: it opened there, or a
  /// jump went there. The newest row then grows down past the screen edge,
  /// not up, until the list is anchored on it.
  bool _anchoredAboveNewest = false;
  DateTime? _lastChannelSendAt;
  int _previousMessageCount = 0;
  String? _previousNewestId;

  // The list as shown, and the built list and pins with what each was made
  // from (see ChatScreen): a notify that changed none of it reuses them.
  List<ChannelMessage>? _visibleFrom;
  Set<String>? _visibleBlocked;
  bool? _visibleNoPhotos;
  List<ChannelMessage> _visible = const [];
  Object? _listKey;
  Widget? _list;
  Object? _pinsKey;
  Set<String> _pinsDismissed = const {};
  Widget _pins = const SizedBox.shrink();

  /// The watched database query is the screen's only message source
  /// (Phase 3d) — ordering and paging belong to SQL.
  List<ChannelMessage> _messages = const [];
  StreamSubscription<List<ChannelMessage>>? _messagesSub;
  int _watchLimit = 200;
  bool _didInitialAnchor = false;

  // What rows show by the clock (an event's day or end, a notice's expiry,
  // a tracing time a day old) changes with no write and no notify. The
  // soonest such moment among the rows built rebuilds the list.
  Timer? _clockTimer;
  DateTime? _clockAt;
  int _clockTick = 0;
  Timer? _resizeTimer;
  int _positionReports = 0;

  void _rebuildAt(DateTime? at) {
    _catchUpSoon();
    if (at == null || !at.isAfter(DateTime.now())) return;
    final pending = _clockAt;
    if (pending != null && !at.isBefore(pending)) return;
    _clockTimer?.cancel();
    _clockAt = at;
    _clockTimer = Timer(DateTimeHelper.waitFor(at), () {
      _clockAt = null;
      if (mounted) setState(() => _clockTick++);
    });
  }

  /// A moment [_rebuildAt] waits for that has already passed: timers stop
  /// while the device sleeps, so the first build after waking catches up.
  void _catchUpClock() {
    final at = _clockAt;
    if (at == null || DateTime.now().isBefore(at)) return;
    _clockTimer?.cancel();
    _clockAt = null;
    _clockTick++;
  }

  /// [_catchUpClock] from where the list is not being built (a row, the
  /// pins): the screen is built anew after this frame, and its rows then
  /// ask again for what comes next.
  bool _catchUpQueued = false;
  void _catchUpSoon() {
    final at = _clockAt;
    if (_catchUpQueued || at == null || DateTime.now().isBefore(at)) return;
    _catchUpQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _catchUpQueued = false;
      if (mounted) setState(_catchUpClock);
    });
  }

  /// A row grew or shrank (a GIF loaded, the text was zoomed). The list
  /// reports where its rows are only on a scroll or as a new list, and the
  /// jump-down button and following new messages go by that report. Once
  /// sizes settle, a list with no report since is built anew, and a reader
  /// at the bottom of a list anchored above the newest row is brought back
  /// to it.
  bool _onRowResized(SizeChangedLayoutNotification _) {
    final reports = _positionReports;
    _resizeTimer?.cancel();
    _resizeTimer = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      if (_positionReports == reports) {
        setState(() => _listKey = null);
      }
      if (_anchoredAboveNewest &&
          _atBottom.value &&
          _itemScrollController.isAttached) {
        _anchoredAboveNewest = false;
        _itemScrollController.jumpTo(index: 0, alignment: 0.0);
      }
    });
    return false;
  }

  // In-channel search. Matches come from the FULL stored history (the
  // watched window only pages the visible list); jumping to a match
  // outside the window grows _watchLimit until the row is loaded.
  bool _searchActive = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _searchDebounce;
  List<({ChannelMessage message, int fromNewest})> _searchMatches = const [];
  int _searchPos = -1;
  String? _pendingJumpId;
  // The grown list a jump waited for: not a new row to follow.
  bool _jumpArriving = false;

  // The original a tapped quote jumped to, tinted for a moment: when it is
  // already on screen the list barely moves.
  String? _flashedMessageId;
  Timer? _flashTimer;

  int _subscribeGeneration = 0;

  void _subscribeMessages(MeshCoreConnector connector) {
    _messagesSub?.cancel();
    final generation = ++_subscribeGeneration;
    // The NEW MESSAGES divider marks the unread message standing highest in
    // the chat: the count at open says how many are unread (the read mark
    // may already have moved), the shown order where it stands. Looked up
    // before the rows arrive, so the list can open on it.
    final anchor = !_didInitialAnchor && _unreadAtOpen > 0
        ? connector.oldestUnreadChannelMessage(widget.channel, _unreadAtOpen)
        : Future<ChannelMessage?>.value();
    anchor.then((firstUnread) async {
      if (!mounted || generation != _subscribeGeneration) return;
      // The list opens on it only if the window holds it; past the newest
      // 200 rows the chat opened at the bottom (field 2026-11-13, about 150
      // unread). The window grows past it, as _jumpToRow's does.
      if (firstUnread != null) {
        final fromNewest = await connector.channelMessageFromNewest(
          widget.channel,
          firstUnread.messageId,
        );
        if (!mounted || generation != _subscribeGeneration) return;
        if (fromNewest != null) {
          final needed = ((fromNewest + 51) ~/ 200 + 1) * 200;
          if (needed > _watchLimit) _watchLimit = needed;
        }
      }
      _messagesSub = connector
          .watchChannelMessages(widget.channel, limit: _watchLimit)
          .listen((messages) {
        if (!mounted) return;
        // A jump whose target was outside the watched window waits here for
        // the grown window to deliver the row.
        final pendingJump = _pendingJumpId;
        if (pendingJump != null &&
            messages.any((m) => m.messageId == pendingJump)) {
          _pendingJumpId = null;
          _jumpArriving = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _scrollToMessage(pendingJump);
          });
        }
        setState(() {
          _messages = messages;
          if (!_didInitialAnchor) {
            _didInitialAnchor = true;
            _previousMessageCount = messages.length;
            final settings = context.read<AppSettingsService>().settings;
            final mentionTarget = widget.scrollToMessageId;
            final mentionIdx = mentionTarget == null
                ? -1
                : messages.reversed
                      .toList()
                      .indexWhere((m) => m.messageId == mentionTarget);
            if (mentionIdx != -1) {
              _initialScrollIndex = mentionIdx;
              _anchoredAboveNewest = true;
              _atBottom.value = false;
            } else if (firstUnread != null) {
              // The divider always marks the oldest unread; the setting only
              // decides whether the list opens scrolled to it.
              _firstUnreadMessage = firstUnread;
              if (settings.jumpToOldestUnread) {
                final msgIdx = messages.reversed
                    .toList()
                    .indexWhere((m) => m.messageId == firstUnread.messageId);
                if (msgIdx != -1) {
                  _initialScrollIndex = msgIdx;
                  _anchoredAboveNewest = true;
                  _atBottom.value = false;
                }
              }
            }
          }
        });
        if (pendingJump == null) _keepReaderInPlace();
        // Every row of a full window from a blocked sender: there's no list
        // to scroll up, so the next older page comes by itself.
        if (messages.length >= _watchLimit &&
            _visibleMessages(context.read<AppSettingsService>()).isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _loadOlderMessages();
          });
        }
      });
    });
  }

  /// Where the half-typed message waits while the chat is closed.
  late final UiViewStateService _drafts;

  void _keepDraft() =>
      _drafts.setDraft(widget.channel.idKey, _textController.text);

  @override
  void initState() {
    super.initState();
    PhotoStore.instance.addListener(_onNoPhotos);
    _textFieldFocusNode.addListener(_closeTrayOnFocus);
    _textFieldFocusNode.addListener(_onTextFieldFocusChange);
    _itemPositionsListener.itemPositions.addListener(_scrollListener);
    // Before the mentions listener: a restored "@" must not open the list.
    _drafts = context.read<UiViewStateService>();
    _textController.text = _drafts.draft(widget.channel.idKey);
    _textController.addListener(_keepDraft);
    _textController.addListener(_mentionsListener);

    final connector = context.read<MeshCoreConnector>();
    _unreadAtOpen = widget.unreadCount ??
        connector.getUnreadCountForChannelIndex(widget.channel.index);
    _subscribeMessages(connector);
    _lifecycleListener = AppLifecycleListener(onResume: _onAppResumed);

    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _viewing = true;
      connector.setActiveChannel(widget.channel.index);
      _connector = connector;
      final gotIt = widget.scrollToMessageId;
      if (widget.gotIt && gotIt != null && _warnIfDisconnected(connector)) {
        unawaited(context.read<SosService>().gotItFor(widget.channel, gotIt));
      }
    });
  }

  PageRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      NotificationService.routeObserver.subscribe(this, route);
      NotificationService.chatRoutes.add(_route = route);
    }
  }

  @override
  void didPushNext() => _stopViewing();

  @override
  void didPop() => _stopViewing();

  // The page on top still has to clear itself, and may be going with this
  // one (popUntil), so this waits for the pops to finish.
  @override
  void didPopNext() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      _viewing = true;
      _catchUp();
    });
  }

  void _onAppResumed() {
    if (_viewing) _catchUp();
  }

  void _stopViewing() {
    if (!_viewing) return;
    _viewing = false;
    _connector?.setActiveChannel(null);
  }

  /// Back on screen: marks the first message missed, then reads the chat.
  /// Going active zeroes the unread count, so it comes last.
  void _catchUp() {
    final connector = context.read<MeshCoreConnector>();
    final settingsService = context.read<AppSettingsService>();
    final unread = connector.getUnreadCountForChannelIndex(widget.channel.index);
    unawaited(() async {
      final anchor =
          await connector.oldestUnreadChannelMessage(widget.channel, unread);
      if (!mounted) return;
      if (anchor != null) {
        setState(() => _firstUnreadMessage = anchor);
        if (settingsService.settings.jumpToOldestUnread) {
          _atBottom.value = false;
          final fromNewest = await connector.channelMessageFromNewest(
            widget.channel,
            anchor.messageId,
          );
          if (!mounted) return;
          SchedulerBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            fromNewest == null
                ? _scrollToMessage(anchor.messageId)
                : _jumpToRow(anchor.messageId, fromNewest);
          });
        }
      }
      if (_viewing) connector.setActiveChannel(widget.channel.index);
    }());
  }

  void _scrollListener() {
    _positionReports++;
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    int minIndex = positions.first.index;
    int maxIndex = positions.first.index;

    for (final p in positions) {
      if (p.index < minIndex) minIndex = p.index;
      if (p.index > maxIndex) maxIndex = p.index;
    }

    // With reverse:true, index 0 is the newest message at the visual bottom.
    // If item 0 is in the visible positions, the user is at the bottom.
    _atBottom.value = positions.any((p) => p.index == 0);

    final itemCount = _shown.length;
    if (maxIndex >= itemCount - 5) {
      _loadOlderMessages();
    }
  }

  void _onTextFieldFocusChange() {
    if (_textFieldFocusNode.hasFocus && mounted && _atBottom.value && _itemScrollController.isAttached) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted && _itemScrollController.isAttached) {
          _itemScrollController.scrollTo(
            index: 0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  /// Built again only when the posts or the contacts have changed.
  List<Contact> _channelMentionCandidates(MeshCoreConnector connector) {
    final stamp = (_messages, connector.contactsStamp);
    if (_mentionCandidatesStamp != stamp) {
      _mentionCandidates =
          MentionHelper.channelCandidates(_messages, connector.allContacts);
      _mentionCandidatesStamp = stamp;
    }
    return _mentionCandidates!;
  }

  void _mentionsListener() {
    if (!mounted) return;
    final mention = MentionHelper.query(_textController.value);
    if (mention == null) {
      if (_showMentions) setState(() => _showMentions = false);
      return;
    }
    final connector = context.read<MeshCoreConnector>();
    final found = MentionHelper.filter(
      _channelMentionCandidates(connector),
      mention.query,
      connector.contactNote,
    );
    if (_showMentions != found.isNotEmpty ||
        _mentionSearchText != mention.query) {
      setState(() {
        _mentionSearchText = mention.query;
        _showMentions = found.isNotEmpty;
        _filteredMentionContacts = found;
      });
    }
  }

  void _insertMention(Contact contact) {
    final mention = MentionHelper.query(_textController.value);
    if (mention == null) return;
    _textController.value = MentionHelper.insert(
      _textController.value,
      mention.at,
      contact.name,
    );
    setState(() => _showMentions = false);
    _textFieldFocusNode.requestFocus();
  }

  /// Inserts "@[name] " at the cursor (or the end) and focuses the composer.
  /// Used by the message actions sheet and the mention swipe.
  void _insertMentionOf(String senderName) {
    final text = _textController.text;
    final sel = _textController.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final needsSpace =
        start > 0 && text[start - 1] != ' ' && text[start - 1] != '\n';
    final mention = '${needsSpace ? ' ' : ''}@[$senderName] ';
    _textController.value = TextEditingValue(
      text: text.replaceRange(start, end, mention),
      selection: TextSelection.collapsed(offset: start + mention.length),
    );
    _textFieldFocusNode.requestFocus();
  }

  // --- DM from a channel message --------------------------------------------
  // A channel message carries only a self-reported display name, so opening
  // a DM means matching that name against saved + discovered contacts and
  // letting the user verify the key. Every branch keeps the user in charge:
  // no advert is ever sent, and no contact imported, without a tap.

  /// Saved and discovered chat contacts whose name matches [senderName]
  /// (trimmed, case-insensitive — other apps let names be typed by hand).
  /// Deduped by key with the saved entry winning; newest heard first.
  List<({Contact contact, bool saved})> _dmCandidatesFor(
    MeshCoreConnector connector,
    String senderName,
  ) {
    final wanted = senderName.trim().toLowerCase();
    bool matches(Contact c) =>
        c.type == advTypeChat &&
        c.publicKeyHex != connector.selfPublicKeyHex &&
        c.name.trim().toLowerCase() == wanted;

    final byKey = <String, ({Contact contact, bool saved})>{};
    for (final c in connector.contacts) {
      if (matches(c)) byKey[c.publicKeyHex] = (contact: c, saved: true);
    }
    for (final c in connector.discoveredContacts) {
      if (matches(c)) {
        byKey.putIfAbsent(c.publicKeyHex, () => (contact: c, saved: false));
      }
    }
    return byKey.values.toList()
      ..sort((a, b) => b.contact.lastSeen.compareTo(a.contact.lastSeen));
  }

  void _startDmTo(String senderName) {
    final connector = context.read<MeshCoreConnector>();
    final candidates = _dmCandidatesFor(connector, senderName);
    if (candidates.isEmpty) {
      _showDmNoMatch(connector, senderName);
      return;
    }
    // Unambiguous and already in conversation: jump straight in. The
    // identity decision was made when that conversation started; picker
    // and warning would be pure friction.
    if (candidates.length == 1) {
      final only = candidates.single;
      if (only.saved && connector.latestContactArrivalUs(only.contact) > 0) {
        _openDmWith(connector, only.contact, saved: true);
        return;
      }
    }
    _showDmCandidatePicker(connector, senderName, candidates);
  }

  /// Always shown, even for a single match: seeing the key and last-seen
  /// time IS the identity check — names are not unique and can be imitated.
  void _showDmCandidatePicker(
    MeshCoreConnector connector,
    String senderName,
    List<({Contact contact, bool saved})> candidates,
  ) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.dmChannel_pickerTitle(senderName),
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.dmChannel_pickerHint,
                    style: Theme.of(sheetContext).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: candidates.length,
                itemBuilder: (context, index) {
                  final candidate = candidates[index];
                  return ContactTile(
                    contact: candidate.contact,
                    lastSeen: candidate.contact.lastSeen,
                    unreadCount: 0,
                    isFavorite: candidate.contact.isFavorite,
                    isDiscovered: !candidate.saved,
                    realName: connector.realNameFor(
                      candidate.contact.publicKeyHex,
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _openDmWith(
                        connector,
                        candidate.contact,
                        saved: candidate.saved,
                      );
                    },
                    onLongPress: () {},
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One-time informed-consent dialog; "don't show again" persists.
  Future<bool> _confirmDmIdentity() async {
    final settingsService = context.read<AppSettingsService>();
    if (settingsService.settings.dmIdentityWarningDismissed) return true;
    var dontShowAgain = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(dialogContext.l10n.dmChannel_warningTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(dialogContext.l10n.dmChannel_warningBody),
              CheckboxListTile(
                title: Text(dialogContext.l10n.dmChannel_dontShowAgain),
                value: dontShowAgain,
                onChanged: (value) =>
                    setDialogState(() => dontShowAgain = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(dialogContext.l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(dialogContext.l10n.common_continue),
            ),
          ],
        ),
      ),
    );
    if (ok == true && dontShowAgain) {
      await settingsService.dismissDmIdentityWarning();
    }
    return ok == true;
  }

  Future<void> _openDmWith(
    MeshCoreConnector connector,
    Contact contact, {
    required bool saved,
  }) async {
    // An existing conversation is an already-accepted identity — only
    // warn when this DM would be a new link from channel name to contact.
    final hasConversation =
        saved && connector.latestContactArrivalUs(contact) > 0;
    if (!hasConversation && !await _confirmDmIdentity()) return;
    if (!mounted) return;
    if (!saved) {
      final success = await connector.importDiscoveredContact(contact);
      if (!mounted) return;
      if (!success) {
        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.contacts_contactImportFailed),
        );
        return;
      }
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(contact: contact, unreadCount: 0),
      ),
    );
  }

  void _showDmNoMatch(MeshCoreConnector connector, String senderName) {
    // The two actions are both halves of one key exchange — they need OUR
    // advert to reply, we need THEIRS to send — so taking one must not
    // close the door on the other. Sending stays in the dialog (the button
    // flips to a done-state); asking closes it only because it hands off
    // to the composer.
    var advertSent = false;
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(dialogContext.l10n.dmChannel_noMatchTitle(senderName)),
          content: Text(dialogContext.l10n.dmChannel_noMatchBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(dialogContext.l10n.common_close),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _insertAskInChannel(senderName);
                _armAdvertWatch(connector, senderName);
              },
              child: Text(dialogContext.l10n.dmChannel_askInChannel),
            ),
            FilledButton(
              onPressed: advertSent
                  ? null
                  : () {
                      setDialogState(() => advertSent = true);
                      unawaited(connector.sendSelfAdvert(flood: true));
                      _armAdvertWatch(connector, senderName);
                    },
              child: Text(
                advertSent
                    ? dialogContext.l10n.settings_advertisementSent
                    : dialogContext.l10n.dmChannel_sendMyAdvert,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Prefills the composer with a plain-language advert request — the user
  /// sends it themselves. Readable by any app; the @[mention] pings
  /// MeshTrax users.
  void _insertAskInChannel(String senderName) {
    _insertMentionOf(senderName);
    final ask = context.l10n.dmChannel_askText;
    final text = _textController.text;
    final sel = _textController.selection;
    final start = sel.isValid ? sel.start : text.length;
    _textController.value = TextEditingValue(
      text: text.replaceRange(start, start, ask),
      selection: TextSelection.collapsed(offset: start + ask.length),
    );
  }

  void _armAdvertWatch(MeshCoreConnector connector, String senderName) {
    // Taking both dialog actions arms twice for the same name — the watch
    // is already running, keep it (and don't repeat the snackbar).
    if (_awaitedAdvertName == senderName && _awaitedAdvertTimer != null) {
      return;
    }
    _disarmAdvertWatch();
    _awaitedAdvertName = senderName;
    _advertWatchConnector = connector;
    _awaitedAdvertTimer =
        Timer(const Duration(minutes: 15), _disarmAdvertWatch);
    connector.addListener(_checkAwaitedAdvert);
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.dmChannel_watching),
    );
  }

  void _disarmAdvertWatch() {
    _awaitedAdvertTimer?.cancel();
    _awaitedAdvertTimer = null;
    _advertWatchConnector?.removeListener(_checkAwaitedAdvert);
    _advertWatchConnector = null;
    _awaitedAdvertName = null;
  }

  /// Armed only when the name had zero candidates, so any candidate
  /// appearing means their advert arrived.
  void _checkAwaitedAdvert() {
    final name = _awaitedAdvertName;
    final connector = _advertWatchConnector;
    if (name == null || connector == null || !mounted) return;
    final candidates = _dmCandidatesFor(connector, name);
    if (candidates.isEmpty) return;
    _disarmAdvertWatch();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.dmChannel_advertHeard(name)),
        duration: const Duration(seconds: 10),
        action: SnackBarAction(
          label: context.l10n.dmChannel_openDm,
          onPressed: () {
            if (mounted) _showDmCandidatePicker(connector, name, candidates);
          },
        ),
      ),
    );
  }

  /// Paging is a bigger LIMIT on the watched query — SQL does the rest.
  /// Until the bigger window arrives the list is shorter than the limit,
  /// so a scroll that keeps asking starts nothing new.
  void _loadOlderMessages() {
    if (_messages.length < _watchLimit) return;
    _watchLimit += 200;
    _subscribeMessages(context.read<MeshCoreConnector>());
  }

  @override
  void dispose() {
    PhotoStore.instance.removeListener(_onNoPhotos);
    _disarmAdvertWatch();
    _messagesSub?.cancel();
    _searchDebounce?.cancel();
    _flashTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _clockTimer?.cancel();
    _resizeTimer?.cancel();
    _itemPositionsListener.itemPositions.removeListener(_scrollListener);
    _atBottom.dispose();
    _lifecycleListener.dispose();
    NotificationService.routeObserver.unsubscribe(this);
    NotificationService.chatRoutes.remove(_route);
    _stopViewing();
    _textFieldFocusNode.removeListener(_onTextFieldFocusChange);
    _textController.removeListener(_mentionsListener);
    _textController.removeListener(_keepDraft);
    _drafts.flushDrafts();
    _textFieldFocusNode.removeListener(_closeTrayOnFocus);
    _textFieldFocusNode.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _setReplyingTo(ChannelMessage message) {
    setState(() {
      _replyingToMessage = message;
    });
  }

  void _cancelReply() {
    setState(() {
      _replyingToMessage = null;
    });
  }

  void _openSearch() {
    setState(() => _searchActive = true);
    _searchFocusNode.requestFocus();
  }

  void _closeSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _searchActive = false;
      _searchMatches = const [];
      _searchPos = -1;
      _pendingJumpId = null;
    });
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    // The RAW query goes through: a space at either edge means "word
    // boundary" to the store's matcher, so trimming here would erase it.
    _searchDebounce = Timer(
      const Duration(milliseconds: 250),
      () => _runSearch(query),
    );
  }

  Future<void> _runSearch(String query) async {
    if (!mounted) return;
    if (query.trim().isEmpty) {
      setState(() {
        _searchMatches = const [];
        _searchPos = -1;
      });
      return;
    }
    final connector = context.read<MeshCoreConnector>();
    final settingsService = context.read<AppSettingsService>();
    // SQL does the heavy lifting (text + sender names, newest first) —
    // the full history is never loaded here.
    final found = await connector.searchChannelMessages(widget.channel, query);
    if (!mounted || query != _searchController.text) return;
    final matches = <({ChannelMessage message, int fromNewest})>[
      for (final f in found)
        if (f.message.isOutgoing ||
            !settingsService.isSenderBlocked(f.message.senderName))
          f,
    ];
    setState(() {
      _searchMatches = matches;
      _searchPos = matches.isEmpty ? -1 : 0;
    });
    if (matches.isNotEmpty) _jumpToMatch(0);
  }

  /// [delta] +1 steps to an older match, -1 to a newer one. Clamps at the
  /// ends — wrapping around made the arrows feel reversed (UP at the
  /// oldest match visually jumped DOWN to the newest).
  void _searchStep(int delta) {
    final next = _searchPos + delta;
    if (next < 0 || next >= _searchMatches.length) return;
    _jumpToMatch(next);
  }

  bool get _searchHasOlder => _searchPos >= 0 && _searchPos < _searchMatches.length - 1;
  bool get _searchHasNewer => _searchPos > 0;

  void _jumpToMatch(int pos) {
    final match = _searchMatches[pos];
    setState(() => _searchPos = pos);
    _jumpToRow(match.message.messageId, match.fromNewest);
  }

  void _jumpToRow(String messageId, int fromNewest) {
    if (_messages.any((m) => m.messageId == messageId)) {
      _scrollToMessage(messageId);
      return;
    }
    // Outside the watched window: grow it past the target and jump when
    // the subscription delivers the row (see _subscribeMessages).
    final needed = ((fromNewest + 51) ~/ 200 + 1) * 200;
    if (needed > _watchLimit) _watchLimit = needed;
    _pendingJumpId = messageId;
    _subscribeMessages(context.read<MeshCoreConnector>());
  }

  Future<void> _openReplyTarget(ChannelMessage reply) async {
    final target = await context
        .read<MeshCoreConnector>()
        .findChannelReplyTarget(widget.channel, reply);
    if (!mounted) return;
    if (target == null) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_originalMessageNotFound),
        duration: const Duration(seconds: 2),
      );
      return;
    }
    _flashTimer?.cancel();
    setState(() => _flashedMessageId = target.message.messageId);
    _flashTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _flashedMessageId = null);
    });
    _jumpToRow(target.message.messageId, target.fromNewest);
  }

  Future<void> _scrollToMessage(String messageId) async {
    if (!_itemScrollController.isAttached) return;

    // The list's own order: a blocked sender's rows are not in it.
    final reversedMessages =
        _visibleMessages(context.read<AppSettingsService>()).reversed.toList();
    final index = reversedMessages.indexWhere((m) => m.messageId == messageId);
    
    if (index != -1) {
      _anchoredAboveNewest = true;
      await _itemScrollController.scrollTo(
        index: index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: 0.3,
      );
    } else {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_originalMessageNotFound),
        duration: const Duration(seconds: 2),
      );
    }
  }

  IconData get _typeIcon => widget.channel.kind.icon;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_searchActive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeSearch();
      },
      child: Scaffold(
      backgroundColor: ChatColors.isLight(context) ? ChatColors.background : null,
      appBar: AppBar(
        title: _searchActive
            ? TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: _onSearchChanged,
                onSubmitted: (_) {
                  _searchStep(1);
                  _searchFocusNode.requestFocus();
                },
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: context.l10n.chat_searchMessages,
                  border: InputBorder.none,
                ),
              )
            : Row(
          children: [
            if (context.select<AppSettingsService, ChatIcon?>(
              (s) => s.settings.chatIcons['channel:${widget.channel.idKey}'],
            )
                case final chosen?)
              ChatAvatar(
                size: 36,
                color: Colors.blue,
                chosen: chosen,
                badge: _typeIcon,
                badgeColor: Colors.blue,
                child: const SizedBox(),
              )
            else
              Icon(_typeIcon, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.channel.displayNameIn(context.l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18),
                  ),
                  if (context
                          .watch<RegionService?>()
                          ?.regionOf(widget.channel.idKey)
                      case final region?)
                    InkWell(
                      onTap: () =>
                          showChannelRegionSheet(context, widget.channel),
                      child: RegionLabel(region),
                    ),
                ],
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: _searchActive
            ? [
                if (_searchController.text.trim().isNotEmpty)
                  Center(
                    child: Text(
                      _searchMatches.isEmpty
                          ? context.l10n.chat_searchNoMatches
                          : '${_searchPos + 1}/${_searchMatches.length}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_up),
                  onPressed: _searchHasOlder ? () => _searchStep(1) : null,
                ),
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_down),
                  onPressed: _searchHasNewer ? () => _searchStep(-1) : null,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _closeSearch,
                ),
              ]
            : [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: context.l10n.chat_searchMessages,
            onPressed: _openSearch,
          ),
          IconButton(
            icon: const Icon(Icons.qr_code),
            tooltip: context.l10n.channels_shareChannel,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChannelShareScreen(channel: widget.channel),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'region') {
                showChannelRegionSheet(context, widget.channel);
              } else if (value == 'clearChat') {
                final connector = context.read<MeshCoreConnector>();
                ClearChatDialog.show(context).then((choice) {
                  if (choice == null) return;
                  connector.clearMessagesForChannel(
                    widget.channel.index,
                    olderThan: choice.olderThan,
                  );
                });
              }
            },
            itemBuilder: (context) => [
              if (context.read<MeshCoreConnector>().supportsRegions)
                PopupMenuItem(
                  value: 'region',
                  child: Row(
                    children: [
                      const Icon(Icons.hexagon_outlined, size: 20),
                      const SizedBox(width: 12),
                      Text(context.l10n.channelRegion_title),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: 'clearChat',
                child: Row(
                  children: [
                    const Icon(Icons.cleaning_services, size: 20, color: Colors.orange),
                    const SizedBox(width: 12),
                    Text(
                      context.l10n.contact_clearChat,
                      style: const TextStyle(color: Colors.orange),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Consumer<MeshCoreConnector>(
              builder: (context, connector, _) =>
                  ConnectionStatusBanner.ifDisconnected(context, connector) ??
                  ConnectionStatusBanner.ifSecondApp(context, connector) ??
                  const SizedBox.shrink(),
            ),
            _buildActiveSos(),
            Expanded(
              child: Consumer<MeshCoreConnector>(
                builder: (context, connector, child) {
                  final messages =
                      _visibleMessages(context.watch<AppSettingsService>());

                  if (messages.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _typeIcon,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.channel.kind.label(context.l10n),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.chat_noMessages,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.chat_sendMessageToStart,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      _buildPinnedBar(messages),
                      Expanded(
                        child: Stack(
                          children: [
                            _messageList(messages, connector),
                            Positioned(
                              bottom: 16,
                              right: 16,
                              child: ValueListenableBuilder<bool>(
                                valueListenable: _atBottom,
                                builder: (context, atBottom, button) =>
                                    AnimatedScale(
                                  scale: atBottom ? 0.0 : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutBack,
                                  child: button,
                                ),
                                child: FloatingActionButton(
                                  mini: true,
                                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                                  onPressed: () {
                                    if (_itemScrollController.isAttached) {
                                      _itemScrollController.scrollTo(
                                        index: 0,
                                        duration: const Duration(milliseconds: 300),
                                        curve: Curves.easeOut,
                                      );
                                    }
                                  },
                                  child: Icon(
                                    Icons.keyboard_arrow_down,
                                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            PhotoReceivingStrip(channel: widget.channel),
            TrexReceivingStrip(channelIndex: widget.channel.index),
            VoiceReceivingStrip(channelIndex: widget.channel.index),
            if (_showMentions)
              Consumer<MeshCoreConnector>(
                builder: (context, connector, _) => MentionsOverlay(
                  contacts: _filteredMentionContacts,
                  onSelect: _insertMention,
                  nicknameOf: (c) =>
                      connector.contactNote(c.publicKeyHex)?.pillName,
                ),
              ),
            // Keyed: the @ list above is a Consumer too, and without the key
            // its arrival rebuilt the composer and the keyboard went away.
            Consumer<MeshCoreConnector>(
              key: const ValueKey('composer'),
              builder: (context, connector, _) =>
                  _buildMessageComposer(connector),
            ),
          ],
        ),
      ),
      ),
    );
  }

  List<ChannelMessage> _visibleMessages(AppSettingsService settingsService) {
    final blocked = settingsService.settings.blockedSenderNames;
    final noPhotos = PhotoStore.instance.noPhotos;
    if (!identical(_visibleFrom, _messages) ||
        !identical(_visibleBlocked, blocked) ||
        _visibleNoPhotos != noPhotos) {
      _visibleFrom = _messages;
      _visibleBlocked = blocked;
      _visibleNoPhotos = noPhotos;
      _visible = _messages
          .where((m) =>
              m.isOutgoing ||
              !settingsService.isSenderBlocked(m.senderName) &&
                  !(noPhotos && _photoNotShown(m)))
          .toList();
    }
    return _visible;
  }

  /// "No photos" changed: its lines go or come back.
  void _onNoPhotos() {
    if (mounted && _visibleNoPhotos != PhotoStore.instance.noPhotos) {
      setState(() {});
    }
  }

  /// A photo line from before "No photos" that has no picture to show.
  static bool _photoNotShown(ChannelMessage m) =>
      PhotoMesh.isIncompleteLine(m) ||
      PhotoMesh.isPhotoMessage(m) &&
          PhotoStore.instance.imageFor(m.messageId) == null;

  /// The list, built again only when something its rows show has changed.
  /// The rows hear about settings, text size, theme and retries by
  /// themselves.
  Widget _messageList(
    List<ChannelMessage> messages,
    MeshCoreConnector connector,
  ) {
    _catchUpClock();
    final focusedMatchId = _flashedMessageId ??
        (_searchActive && _searchPos >= 0
            ? _searchMatches[_searchPos].message.messageId
            : null);
    final key = (
      messages,
      connector.selfName,
      _firstUnreadMessage,
      focusedMatchId,
      _clockTick,
      DateUtils.dateOnly(DateTime.now()),
      Localizations.localeOf(context),
    );
    if (key != _listKey) {
      _listKey = key;
      _list = _buildMessageList(messages, focusedMatchId);
    }
    return _list!;
  }

  Widget _buildMessageList(
    List<ChannelMessage> messages,
    String? focusedMatchId,
  ) {
    // Reverse messages so newest appear at bottom with reverse: true
    final reversedMessages = messages.reversed.toList();
    _shown = reversedMessages;
    final itemCount = reversedMessages.length;

    // Auto-scroll to bottom if user is already at bottom
    final currentMessageCount = messages.length;
    final newest = messages.last;
    // A row arrived below the old newest. The row count can't tell: a full
    // watched window drops its oldest row for each new one. An old newest
    // that is gone was removed, and what shows now is not new.
    final newRow = newest.messageId != _previousNewestId &&
        messages.any((m) => m.messageId == _previousNewestId);
    // A NEW newest row of ours. Paging in older history grows the list
    // too, and while our own post was the newest that pulled a reader who
    // had scrolled up back down to the bottom.
    final justSent = newest.isOutgoing && newRow;
    final grew = currentMessageCount > _previousMessageCount;
    // Auto-scroll if: the user is already at the bottom, OR they just
    // sent the newest message.
    final jumping = _pendingJumpId != null || _jumpArriving;
    _jumpArriving = false;
    if (!jumping &&
        ((_atBottom.value && (newRow || grew)) || justSent) &&
        _itemScrollController.isAttached) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_itemScrollController.isAttached) return;
        _anchoredAboveNewest = false;
        _itemScrollController.jumpTo(
          index: 0,
          alignment: 0.0,
        );
      });
    }
    _previousMessageCount = currentMessageCount;
    _previousNewestId = newest.messageId;

    return ExcludeSemantics(
      child: ChatZoomWrapper(
        child: NotificationListener<SizeChangedLayoutNotification>(
          key: _listAreaKey,
          onNotification: _onRowResized,
          child: KeyboardSwipeHold(
            builder: (context, physics) => ScrollablePositionedList.builder(
          reverse: true, // List grows from bottom up
          physics: physics,
          itemScrollController: _itemScrollController,
          itemPositionsListener: _itemPositionsListener,
          initialScrollIndex: _initialScrollIndex,
          initialAlignment: _initialScrollIndex > 0 ? 0.05 : 0.0,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            final messageIndex = index;
            final message = reversedMessages[messageIndex];

            final bubble = Builder(
              builder: (context) {
                final textScale = context
                    .select<ChatTextScaleService, double>(
                      (service) => service.scale,
                    );
                return _buildMessageBubble(
                  context,
                  message,
                  textScale,
                );
              },
            );
            bool showDayMarker = false;
            if (messageIndex == reversedMessages.length - 1) {
              showDayMarker = true;
            } else {
              final olderMessage = reversedMessages[messageIndex + 1];
              final currentDate = DateTime(message.timestamp.year, message.timestamp.month, message.timestamp.day);
              final olderDate = DateTime(olderMessage.timestamp.year, olderMessage.timestamp.month, olderMessage.timestamp.day);
              if (currentDate != olderDate) {
                showDayMarker = true;
              }
            }

            Widget currentWidget = bubble;

            if (message.messageId == focusedMatchId) {
              currentWidget = Container(
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: currentWidget,
              );
            }

            if (_firstUnreadMessage != null && message.messageId == _firstUnreadMessage!.messageId) {
              currentWidget = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WavyDivider(
                    label: context.l10n.chat_newMessages,
                    color: Colors.red[400]!,
                    labelStyle: TextStyle(
                      color: Colors.red[400],
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  currentWidget,
                ],
              );
            }

            if (showDayMarker) {
              currentWidget = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WavyDivider(
                    label: DateTimeHelper.dayHeading(context, message.timestamp),
                    color: Colors.grey[600]!,
                    labelStyle: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  currentWidget,
                ],
              );
            }

            return SizeChangedLayoutNotifier(child: currentWidget);
          },
        ),
          ),
        ),
      ),
    );
  }

  /// A row, built with its row's [context]: what it reads (theme, size,
  /// settings, retries) then rebuilds the row, not the screen.
  Widget _buildMessageBubble(
    BuildContext context,
    ChannelMessage message,
    double textScale,
  ) {
    // A stored MeshCore One reaction is one whose target message we don't
    // hold. It stays an ordinary bubble — same sender header, avatar and
    // timestamp as any message — but shows "{emoji}@[{target}]" instead of
    // the raw hash line, with a reaction icon marking what it is. If the
    // target arrives later the connector lands the reaction on it and
    // deletes this row.
    return _buildRegularMessageBubble(
      context,
      message,
      textScale,
      orphanReaction: MessageFacts.of(message.text).reaction,
    );
  }

  Widget _buildRegularMessageBubble(
    BuildContext context,
    ChannelMessage message,
    double textScale, {
    ReactionInfo? orphanReaction,
  }) {
    final settingsService = context.watch<AppSettingsService>();
    final renderGifs =
        context.select<UiViewStateService, bool>((s) => s.renderGifs);
    final enableTracing = settingsService.settings.enableMessageTracing;
    final senderNameColors = settingsService.settings.senderNameColors;
    final nickname =
        context.select<MeshCoreConnector, ({String name, bool guess})?>(
      (connector) => message.isOutgoing
          ? null
          : connector.nicknameForSender(message.senderName),
    );
    final isOutgoing = message.isOutgoing;
    final facts = MessageFacts.of(message.text);
    final isPhoto = PhotoMesh.isPhotoMessage(message);
    _rebuildAt(facts.changesAt(message.timestamp));
    final alert = _alerts(_visible)[message.messageId];
    _rebuildAt(alert?.changesAt(DateTime.now()));
    // With tracing on, a time reads with its date once it is a day old.
    if (enableTracing) {
      _rebuildAt(message.timestamp.add(const Duration(days: 1)));
    }
    final claimedAt = isOutgoing ? null : message.claimedAt;
    if (claimedAt != null) _rebuildAt(DateTimeHelper.nextDay(claimedAt));
    final gifId = facts.gifId;
    final youTube = context.select<UiViewStateService, bool>(
      (s) => s.youTubeThumbnails,
    )
        ? facts.youTube
        : null;
    final structured = facts.structured;
    // A card hides the text around it: the mentions it was sent with go
    // above it. A reply's quote already names who it is for.
    final mentions = structured == null || message.replyToSenderName != null
        ? ''
        : StructuredMessage.leadingMentions(message.text);
    // An unresolved reaction shows what it reacted with and to — never the
    // Crockford hash line, which means nothing to a reader.
    final cleanDisplayText = orphanReaction != null
        ? (orphanReaction.targetSender != null
                ? '@[${orphanReaction.targetSender}]'
                : '') +
            orphanReaction.emoji
        : facts.withoutGif;
    final displayPathString = message.viaPath;

    final isJumboEmoji = facts.emojiOnly;
    // A GIF, a YouTube picture or a photo fills its bubble but for a thin
    // edge; the text around it keeps its own room.
    final framed = gifId != null || youTube != null || isPhoto;
    // A picture's bubble is the picture's width: a long path wraps under
    // it. With GIFs turned off a GIF is a small chip, in a text's bubble.
    Widget pictureWidth(Widget column) =>
        framed && (gifId == null || renderGifs)
        ? IntrinsicWidth(child: column)
        : column;
    final warmLight = ChatColors.isLight(context);
    final displayBubbleColor = isJumboEmoji
        ? Colors.transparent
        : warmLight
            ? (isOutgoing ? ChatColors.outgoingBubble : ChatColors.incomingBubble)
            : (isOutgoing
                ? Theme.of(context).colorScheme.primaryContainer
                : Theme.of(context).colorScheme.surfaceContainerHighest);
    final bodyFontSize = isJumboEmoji ? 48.0 : 14.0;
    // The message without a YouTube link: the link shows under its picture.
    final bodyText = youTube?.otherText ?? cleanDisplayText;
    // What ends the message's last line: under a YouTube picture, the
    // link's line.
    final lineEnd = <Widget>[
      if (orphanReaction != null) ...[
        const SizedBox(width: 5),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          // Anchored to the icon, not the bubble: the bubble's own
          // long-press opens the message actions sheet.
          child: Tooltip(
            message: context.l10n.chat_reactionTargetMissing(
              message.senderName,
            ),
            triggerMode: TooltipTriggerMode.longPress,
            padding: const EdgeInsets.all(8),
            child: Icon(
              Icons.add_reaction_outlined,
              size: 15 * textScale,
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ),
      ],
      if (!enableTracing && isOutgoing) ...[
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: _statusIcon(context, message),
        ),
      ],
    ];

    const maxSwipeOffset = 64.0;
    const replySwipeThreshold = 64.0;
    final messageBody = Column(
      crossAxisAlignment: isOutgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: isOutgoing
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isOutgoing) ...[
              _buildAvatar(context, message.senderName),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: GestureDetector(
                onTap: () => _showMessagePathInfo(message),
                // Desktop: ContextMenuRegion, for a press on the text too.
                onLongPress: PlatformInfo.isDesktop
                    ? null
                    : () => _showMessageActions(message,
                        plainText: gifId == null && structured == null),
                child: Container(
                  padding: structured != null
                      ? const EdgeInsets.fromLTRB(14, 12, 14, 10)
                      : framed
                          ? const EdgeInsets.all(4)
                          : isJumboEmoji
                              ? EdgeInsets.zero
                              : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  constraints: BoxConstraints(
                    // A TREX and an incomplete photo are cards too: as wide;
                    // a table gets a card's room.
                    maxWidth:
                        structured != null ||
                            TrexMesh.isTrexMessage(message) ||
                            VoiceMesh.isVoiceMessage(message) ||
                            PhotoMesh.isIncompleteLine(message) ||
                            (facts.hasTable &&
                                settingsService.settings.showTextFormatting)
                        ? StructuredMessageCard.maxBubbleWidth(context)
                        : MediaQuery.sizeOf(context).width * 0.65,
                  ),
                  decoration: structured != null
                      ? StructuredMessageCard.bubbleDecoration(
                          context,
                          structured,
                          sentAt: message.timestamp,
                          greyed:
                              (alert?.greyAt(DateTime.now()) ?? false) ||
                              (structured is SosMessage &&
                                  message.sosCancelledAt != null),
                        )
                      : BoxDecoration(
                          color: displayBubbleColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                  child: pictureWidth(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isOutgoing) ...[
                        WrapsToBubble(child: Padding(
                          padding: framed || isJumboEmoji
                              ? const EdgeInsets.only(
                                  left: 8,
                                  top: 4,
                                  bottom: 4,
                                )
                              : EdgeInsets.zero,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  message.senderName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: senderNameColors
                                        ? _getColorForName(context, message.senderName)
                                        : Theme.of(context)
                                            .colorScheme
                                            .primary,
                                  ),
                                ),
                              ),
                              if (nickname != null) ...[
                                const SizedBox(width: 6),
                                Flexible(
                                  child: NicknamePill(
                                    nickname.name,
                                    guess: nickname.guess,
                                  ),
                                ),
                              ],
                              // Some copy of this message was heard with
                              // zero hops: our radio heard THEIR radio, no
                              // repeater in between — worth celebrating.
                              // Latched, so the pill survives echo merges
                              // that adopt the longest path for display.
                              if (message.heardDirect) ...[
                                const SizedBox(width: 6),
                                _buildDirectPill(context),
                              ],
                              // The region the sender put on it; "?" when
                              // it's one the app has no name for.
                              if (message.region ??
                                      (message.regionCode == null ? null : '?')
                                  case final region?) ...[
                                const SizedBox(width: 6),
                                Flexible(child: _buildRegionPill(context, region)),
                              ],
                            ],
                          ),
                        )),
                        if (gifId == null) const SizedBox(height: 4),
                      ],
                      if (message.replyToSenderName != null) ...[
                        WrapsToBubble(
                          child: _buildReplyPreview(context, message, textScale),
                        ),
                      ],
                      if (structured != null) ...[
                        if (mentions.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: MessageText(
                              onTap: () => _showMessagePathInfo(message),
                              text: mentions,
                              style: TextStyle(
                                fontSize: bodyFontSize * textScale,
                              ),
                            ),
                          ),
                        StructuredMessageCard(
                          message: structured,
                          textScale: textScale,
                          sentAt: message.timestamp,
                          isOutgoing: isOutgoing,
                          senderName: message.senderName,
                          traxChannel: structured is TraxMessage &&
                                  widget.channel.isPrivate &&
                                  message.messageId == _newestTrax(_messages)
                              ? widget.channel
                              : null,
                          sos: structured is SosMessage
                              ? _sosState(message)
                              : null,
                          alert: alert,
                        ),
                        if (enableTracing ||
                            isOutgoing ||
                            StructuredCardFooter.showsAlways(structured))
                          StructuredCardFooter(
                            message: structured,
                            time: enableTracing
                                ? _formatTime(message.timestamp)
                                : null,
                            path: enableTracing ? displayPathString : null,
                            repeats: enableTracing ? message.repeatCount : 0,
                            extra: [
                              if (enableTracing &&
                                  isOutgoing &&
                                  _isRetrying(context, message))
                                context.l10n.chat_retryingCount(
                                  message.sendRetryCount,
                                  settingsService
                                      .settings
                                      .maxChannelMessageRetries,
                                ),
                            ],
                            status: !isOutgoing
                                ? null
                                : enableTracing
                                    ? _tracingStatusIcon(context, message)
                                    : _statusIcon(context, message),
                          ),
                      ] else if (isPhoto) ...[
                        Stack(
                          children: [
                            PhotoMessageCard(
                              messageId: message.messageId,
                              senderName: message.senderName,
                              photoTime: message.timestamp,
                              size: (MediaQuery.sizeOf(context).width * 0.65 -
                                      8)
                                  .clamp(120.0, 240.0),
                              textInset: 8,
                            ),
                            if (!enableTracing && isOutgoing)
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: displayBubbleColor,
                                    borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(10),
                                      topRight: Radius.circular(8),
                                    ),
                                  ),
                                  child: _statusIcon(context, message),
                                ),
                              ),
                          ],
                        ),
                      ] else if (TrexMesh.isTrexMessage(message)) ...[
                        TrexMessageCard(
                          messageId: message.messageId,
                          senderName: message.senderName,
                          tripChannel:
                              context.read<TraxService?>()?.tripChannel?.index ==
                              widget.channel.index,
                        ),
                        if (!enableTracing && isOutgoing)
                          Align(
                            alignment: Alignment.centerRight,
                            child: _statusIcon(context, message),
                          ),
                      ] else if (VoiceMesh.isVoiceMessage(message)) ...[
                        VoiceMessageCard(
                          messageId: message.messageId,
                          senderName: message.senderName,
                        ),
                        if (!enableTracing && isOutgoing)
                          Align(
                            alignment: Alignment.centerRight,
                            child: _statusIcon(context, message),
                          ),
                      ] else ...[
                        if (PhotoMesh.isIncompleteLine(message))
                          PhotoIncompleteCard(message: message)
                        else if (bodyText.isNotEmpty)
                          WrapsToBubble(child: Padding(
                            // The text above a YouTube picture keeps the room the bubble's
                            // thin edge doesn't give it.
                            padding: youTube != null
                                ? const EdgeInsets.fromLTRB(8, 4, 8, 0)
                                : EdgeInsets.zero,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Flexible(
                                  // Large emoji shrink only when they would
                                  // not fit the bubble.
                                  child: isJumboEmoji
                                      ? FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          child: Text(
                                            bodyText,
                                            style: TextStyle(
                                              fontSize: bodyFontSize * textScale,
                                            ),
                                          ),
                                        )
                                      : MessageText(
                                          onTap: () => _showMessagePathInfo(message),
                                          text: bodyText,
                                          style: TextStyle(
                                            fontSize: bodyFontSize * textScale,
                                          ),
                                        ),
                                ),
                              if (youTube == null) ...lineEnd,
                            ],
                          ),
                          )),
                        if (youTube != null)
                          YouTubeThumbnail(
                            link: youTube,
                            style: TextStyle(
                              fontSize: bodyFontSize * textScale,
                            ),
                            textInset: 8,
                            trailing: lineEnd,
                          ),
                        if (gifId != null) ...[
                          const SizedBox(height: 8),
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: renderGifs ? GifMessage(
                                  url:
                                      'https://media.giphy.com/media/$gifId/giphy.gif',
                                  backgroundColor: Colors.transparent,
                                  fallbackTextColor: isOutgoing
                                      ? Theme.of(context)
                                          .colorScheme
                                          .onPrimaryContainer
                                          .withValues(alpha: 0.7)
                                      : Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.6),
                                ) : Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isOutgoing
                                        ? Theme.of(context).colorScheme.primaryContainer
                                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.gif_box, 
                                        color: isOutgoing
                                            ? Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7)
                                            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        "GIF",
                                        style: TextStyle(
                                          color: isOutgoing
                                              ? Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7)
                                              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (!enableTracing && isOutgoing)
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: isOutgoing
                                          ? Theme.of(context)
                                              .colorScheme
                                              .primaryContainer
                                          : Theme.of(context)
                                              .colorScheme
                                              .surfaceContainerHighest,
                                      borderRadius: const BorderRadius.only(
                                        bottomLeft: Radius.circular(10),
                                        topRight: Radius.circular(8),
                                      ),
                                    ),
                                    child: _statusIcon(context, message),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                      // Held by the radio past a failed read: shown when
                      // it got here, with the time its sender claimed.
                      if (claimedAt != null)
                        WrapsToBubble(child: Padding(
                          padding: EdgeInsets.only(
                            top: 4,
                            left: framed ? 8 : 0,
                            right: framed ? 8 : 0,
                          ),
                          child: Text(
                            context.l10n.chat_sentByItsClock(
                              DateTimeHelper.timeWithDay(context, claimedAt),
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        )),
                      if (enableTracing && structured == null) ...[
                        if (displayPathString.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          WrapsToBubble(child: Padding(
                            padding: framed
                                ? const EdgeInsets.symmetric(horizontal: 8)
                                : EdgeInsets.zero,
                            child: Text(
                              '${context.l10n.chat_via(PathHelper.wrapBetweenHops(displayPathString))}'
                              '\u00A0(${PathHelper.hopsIn(displayPathString)})',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          )),
                        ],
                        const SizedBox(height: 4),
                        Padding(
                          padding: framed
                              ? const EdgeInsets.only(
                                  left: 8,
                                  right: 8,
                                  bottom: 4,
                                )
                              : EdgeInsets.zero,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatTime(message.timestamp),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                              _followPacket(
                                message,
                                whole: _repeatCount(message.repeatCount),
                                packet: (going) => _repeatCount(going.copies),
                              ),
                              if (isOutgoing) ...[
                                const SizedBox(width: 4),
                                if (_isRetrying(context, message)) ...[
                                  Text(
                                    context.l10n.chat_retryingCount(
                                      message.sendRetryCount,
                                      settingsService
                                          .settings
                                          .maxChannelMessageRetries,
                                    ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                _tracingStatusIcon(context, message),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  )),
                ),
              ),
            ),
          ],
        ),
        if (message.reactions.isNotEmpty)
          // Chips ride up over the bubble's bottom edge, as in most
          // messaging apps, instead of floating below it.
          Transform.translate(
            offset: const Offset(0, -kReactionOverlap),
            child: Padding(
              padding: EdgeInsets.only(left: isOutgoing ? 0 : 48),
              child: _buildReactionsDisplay(context, message),
            ),
          ),
      ],
    );

    if (!isOutgoing && !PlatformInfo.isDesktop) {
      return SwipeReplyBubble(
        maxSwipeOffset: maxSwipeOffset,
        replySwipeThreshold: replySwipeThreshold,
        onReplyTriggered: () => _setReplyingTo(message),
        onMentionTriggered: () => _insertMentionOf(message.senderName),
        hintBuilder: ({required mention}) => SwipeHint(mention: mention),
        child: messageBody,
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        // Desktop: a right-click anywhere on the message, text included.
        child: ContextMenuRegion(
          onContextMenu: PlatformInfo.isDesktop
              ? (at) => _showMessageActions(message, at: at)
              : null,
          child: messageBody,
        ),
      );
    }
  }

  /// Selected, not read: the list is no longer rebuilt on every notify,
  /// and a retry can end without the row changing.
  bool _isRetrying(BuildContext context, ChannelMessage message) =>
      message.sendRetryCount > 0 &&
      message.status != ChannelMessageStatus.delivered &&
      context.select<MeshCoreConnector, bool>(
        (c) => c.isChannelMessageRetrying(message.messageId),
      );

  /// Sent, the wait for a repeat is over, and neither a radio nor an
  /// observer repeated it: nothing says anyone got it. Never on a Nearby
  /// only channel, where no repeat is ever expected. A photo sent through
  /// repeaters is unheard while some packet a receiver needs wasn't heard
  /// passed on (it is delivered once all were).
  bool _isUnheard(BuildContext context, ChannelMessage message) =>
      message.isOutgoing &&
      message.status == ChannelMessageStatus.sent &&
      (PhotoMesh.isPhotoMessage(message)
          ? _photoOf(message)?.packetsPassedOn != null
          : message.repeatCount == 0) &&
      _channelRegion(context) != RegionHelper.nearbyOnly &&
      !context.select<MeshCoreConnector, bool>(
        (c) => c.isChannelMessageRetrying(message.messageId),
      );

  static PhotoRecord? _photoOf(ChannelMessage message) =>
      PhotoStore.instance.recordFor(message.messageId);

  String? _channelRegion(BuildContext context) =>
      Provider.of<RegionService?>(context, listen: false)
          ?.regionOf(widget.channel.idKey);

  /// The long-press text of the amber check: for a photo some of whose
  /// packets were passed on, how many; in a region, which one, and that
  /// repeaters that don't know it drop the message.
  String? _unheardHint(BuildContext context, ChannelMessage message) {
    final photo = PhotoMesh.isPhotoMessage(message) ? _photoOf(message) : null;
    final passedOn = photo?.packetsPassedOn ?? 0;
    if (photo != null && passedOn > 0) {
      return context.l10n.photo_passedOnSome(passedOn, photo.packets);
    }
    final region = _channelRegion(context);
    return RegionHelper.isRegionName(region)
        ? context.l10n.chat_channelNoSignRegion(region!)
        : null;
  }

  static bool _observerHeard(ChannelMessage message) =>
      HeardService.instance.heardBy(message.messageId)?.isNotEmpty ?? false;

  Widget _statusIcon(BuildContext context, ChannelMessage message) {
    final unheard = _isUnheard(context, message);
    return _followPacket(
      message,
      packet: (going) => _packetStatus(
        message,
        going,
        MessageStatusIcon(isAcked: true, isDelivered: going.passedOn),
      ),
      whole: _withHeardEar(
        message,
        ListenableBuilder(
          listenable: HeardService.instance,
          builder: (context, _) => MessageStatusIcon(
            isAcked: message.status == ChannelMessageStatus.sent ||
                message.status == ChannelMessageStatus.delivered,
            isDelivered: message.status == ChannelMessageStatus.delivered,
            isFailed: message.status == ChannelMessageStatus.failed,
            isUnheard: unheard && !_observerHeard(message),
            unheardHint: _unheardHint(context, message),
          ),
        ),
      ),
    );
  }

  Widget _tracingStatusIcon(BuildContext context, ChannelMessage message) {
    final unheard = _isUnheard(context, message);
    return _followPacket(
      message,
      packet: (going) => _packetStatus(
        message,
        going,
        Icon(
          going.passedOn ? Icons.done_all : Icons.check,
          size: 14,
          color: Colors.grey[600],
        ),
      ),
      whole: _withHeardEar(
        message,
        ListenableBuilder(
          listenable: HeardService.instance,
          builder: (context, _) {
            final failed = message.status == ChannelMessageStatus.failed;
            if (failed || (unheard && !_observerHeard(message))) {
              return MessageStatusIcon(
                isAcked: true,
                isFailed: failed,
                isUnheard: true,
                unheardHint: _unheardHint(context, message),
              );
            }
            return Icon(
              switch (message.status) {
                ChannelMessageStatus.delivered => Icons.done_all,
                ChannelMessageStatus.sent => Icons.check,
                _ => Icons.schedule,
              },
              size: 14,
              color: Colors.grey[600],
            );
          },
        ),
      ),
    );
  }

  /// A photo, Trex or voice note of mine while its packets go shows the
  /// packet going: its copies, its check and its ear, from each packet
  /// afresh; the whole one's once the last is done (Martin, 2026-12-03: the
  /// row mixed the packets before with the one going; 2026-12-18: a Trex's
  /// too). [whole] otherwise.
  Widget _followPacket(
    ChannelMessage message, {
    required Widget whole,
    required Widget Function(_PacketGoing going) packet,
  }) {
    if (!message.isOutgoing) return whole;
    final id = message.messageId;
    if (PhotoMesh.isPhotoMessage(message)) {
      return ValueListenableBuilder(
        valueListenable: PhotoMesh.sending,
        builder: (context, sending, _) {
          final going = sending[id];
          return going == null || going.packet == 0 || !PhotoMesh.isSending(id)
              ? whole
              : packet((
                  packet: going.packet,
                  copies: going.copies,
                  passedOn: going.passedOn,
                ));
        },
      );
    }
    final dtp = TrexMesh.isTrexMessage(message)
        ? TrexMesh.sending
        : VoiceMesh.isVoiceMessage(message)
        ? VoiceMesh.sending
        : null;
    if (dtp == null) return whole;
    return ValueListenableBuilder(
      valueListenable: dtp,
      builder: (context, sending, _) {
        final going = sending[id];
        return going == null || going.packet == 0 || going.failed
            ? whole
            : packet((
                packet: going.packet,
                copies: going.copies,
                passedOn: going.passedOn,
              ));
      },
    );
  }

  /// The packet going's [check], then the grey ear when observers heard it.
  static Widget _packetStatus(
    ChannelMessage message,
    _PacketGoing going,
    Widget check,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [check, HeardEar(message.messageId, packet: going.packet - 1)],
  );

  /// The repeat mark and the [copies] heard; nothing for none.
  static Widget _repeatCount(int copies) {
    if (copies == 0) return const SizedBox.shrink();
    final grey = Colors.grey[600];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 6),
        Icon(Icons.repeat, size: 12, color: grey),
        const SizedBox(width: 2),
        Text('$copies', style: TextStyle(fontSize: 11, color: grey)),
      ],
    );
  }

  /// The status, then the grey ear when observers heard the message.
  Widget _withHeardEar(ChannelMessage message, Widget status) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [status, HeardEar(message.messageId)],
      );

  Widget _buildReplyPreview(
    BuildContext context,
    ChannelMessage message,
    double textScale,
  ) {
    final connector = context.read<MeshCoreConnector>();
    final renderGifs =
        context.select<UiViewStateService, bool>((s) => s.renderGifs);
    final isOwnNode = message.replyToSenderName == connector.selfName;
    final replyText = message.replyToText ?? '';
    final colorScheme = Theme.of(context).colorScheme;
    final previewTextColor = colorScheme.onSurface.withValues(alpha: 0.7);

    final quoted = MessageFacts.of(replyText);
    final gifId = quoted.gifId;
    final structured = quoted.quoteCard;

    Widget contentPreview;
    if (gifId != null) {
      contentPreview = ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: renderGifs ? GifMessage(
          url: 'https://media.giphy.com/media/$gifId/giphy.gif',
          backgroundColor: colorScheme.surfaceContainerHighest,
          fallbackTextColor: previewTextColor,
          maxSize: 80,
        ) : Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.gif_box, size: 14, color: previewTextColor),
              const SizedBox(width: 4),
              Text(
                "GIF",
                style: TextStyle(fontSize: 12 * textScale, color: previewTextColor),
              ),
            ],
          ),
        ),
      );
    } else if (structured != null) {
      contentPreview = Row(
        children: [
          Icon(
            StructuredMessageCard.iconFor(structured),
            size: 14,
            color: StructuredPalette.of(context, structured).ink,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              MarkdownHelper.toPlainText(
                structured.summary,
                formatting: context.select<AppSettingsService, bool>(
                  (s) => s.settings.showTextFormatting,
                ),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12 * textScale, color: previewTextColor),
            ),
          ),
        ],
      );
    } else {
      // When the original message wasn't found locally, replyToText is the
      // truncated wire snippet with no trailing marker. Append it so the quote
      // doesn't end abruptly. Resolved messages (replyToMessageId != null) show
      // the full text and rely on ellipsis overflow instead.
      final isSnippet = message.replyToMessageId == null;
      final previewText = isSnippet && replyText.isNotEmpty
          ? '$replyText..'
          : replyText;
      contentPreview = Text(
        MarkdownHelper.toPlainText(
          previewText,
          formatting:
              context.read<AppSettingsService>().settings.showTextFormatting,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12 * textScale,
          color: previewTextColor,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    // Always takes its own tap, or it would fall through to the bubble's path
    // screen. The width floor keeps a short quote big enough for a thumb.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openReplyTarget(message),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Container(
        constraints: const BoxConstraints(minWidth: 160),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ChatColors.isLight(context)
              ? ChatColors.quoteBackground
              : colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(8),
          border: Border(
            left: BorderSide(
              color: ChatColors.isLight(context)
                  ? ChatColors.quoteBorder
                  : colorScheme.secondary,
              width: 3,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.chat_replyTo(message.replyToSenderName ?? ''),
              style: TextStyle(
                fontSize: 11 * textScale,
                fontWeight: FontWeight.bold,
                // Quoted sender wears their identity color too; own node
                // keeps the theme accent, like the composer reply banner.
                color: isOwnNode
                    ? Theme.of(context).colorScheme.secondary
                    : (context
                            .read<AppSettingsService>()
                            .settings
                            .senderNameColors
                        ? _getColorForName(context, message.replyToSenderName ?? '')
                        : Theme.of(context).colorScheme.onSecondaryContainer),
              ),
            ),
            const SizedBox(height: 2),
            contentPreview,
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildReactionsDisplay(BuildContext context, ChannelMessage message) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: message.reactions.entries.map((entry) {
        final emoji = entry.key;
        final count = entry.value;

        return GestureDetector(
          onTap: () => showReactionDetails(
            context,
            reactions: message.reactions,
            senders: message.reactionSenders,
            initialEmoji: emoji,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 18)),
                if (count > 1) ...[
                  const SizedBox(width: 4),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _toggleTray() {
    if (!_trayOpen) _textFieldFocusNode.unfocus();
    setState(() => _trayOpen = !_trayOpen);
  }

  void _closeTrayOnFocus() {
    if (_textFieldFocusNode.hasFocus && _trayOpen) {
      setState(() => _trayOpen = false);
    }
  }

  /// Puts [text] in the composer and closes the tray. The keyboard stays
  /// down: a dialog just closed, and asking for the keyboard while Android
  /// is still hiding it leaves a black gap where the keyboard should be.
  void _insertComposerText(String text) {
    final composed = afterMention(_textController.text, text);
    _textController.text = composed;
    _textController.selection = TextSelection.collapsed(
      offset: composed.length,
    );
    setState(() => _trayOpen = false);
  }

  Future<void> _runTile(Future<String?> Function() build) async {
    final wire = await build();
    if (!mounted || wire == null) return;
    _insertComposerText(wire);
  }

  /// An SOS here goes out from its dialog, and on from [SosService] until
  /// cancelled, whichever screen is open. In Public it goes once, and an
  /// SOS active elsewhere carries on.
  Future<void> _startSos(MeshCoreConnector connector) async {
    final sos = context.read<SosService>();
    final traxOnly = context.read<TraxService?>()?.offGrid ?? false;
    if (widget.channel.isPublicChannel) {
      final request = await StructuredMessageDialogs.sosInChannel(
        context,
        connector,
        offerPublic: false,
        repeats: false,
        traxOnly: traxOnly,
      );
      if (!mounted || request == null) return;
      // Not lost with the radio away: it waits in the box, as typed text does.
      if (!_warnIfDisconnected(connector)) {
        _insertComposerText(request.message.toWire());
        return;
      }
      setState(() => _trayOpen = false);
      await sos.sendOnce(widget.channel, request);
      return;
    }
    final active = sos.current;
    final elsewhere = active != null &&
            active.phase != SosPhase.cancelling &&
            active.channelIdKey != widget.channel.idKey
        ? active.channelName
        : null;
    final request = await StructuredMessageDialogs.sosInChannel(
      context,
      connector,
      offerPublic: !sos.activeIn(widget.channel.idKey) &&
          connector.channels.any((c) => c.isPublicChannel),
      replaces: elsewhere,
      traxOnly: traxOnly,
    );
    if (!mounted || request == null) return;
    setState(() => _trayOpen = false);
    await sos.start(widget.channel, request);
  }

  Widget _buildActiveSos() {
    return Consumer2<SosService?, MeshCoreConnector>(
      builder: (context, service, connector, _) {
        final sos = service?.current;
        if (sos == null || sos.channelIdKey != widget.channel.idKey) {
          return const SizedBox.shrink();
        }
        return ActiveSosBar(
          sos: sos,
          connected: connector.isConnected,
          onSendAgain: () => unawaited(service!.resume()),
          onCancel: () async {
            if (await ActiveSosBar.confirmCancel(context, sos.channelName)) {
              await service!.cancel();
            }
          },
        );
      },
    );
  }

  /// Who replied to each row, for the SOS cards, worked out once per list.
  Map<String, List<String>> _repliesTo(List<ChannelMessage> messages) {
    if (!identical(messages, _repliesFor)) {
      _repliesFor = messages;
      _replies = SosService.repliesTo(messages);
    }
    return _replies;
  }

  List<ChannelMessage>? _repliesFor;
  Map<String, List<String>> _replies = const {};

  /// The newest TRAX message from the others, worked out once per list:
  /// only its card offers to switch or leave too, so an older Switch too
  /// can't join a group that has left since (Martin, 2026-11-27).
  String? _newestTrax(List<ChannelMessage> messages) {
    if (!identical(messages, _newestTraxIn)) {
      _newestTraxIn = messages;
      _newestTraxId = null;
      for (final m in messages.reversed) {
        if (!m.isOutgoing &&
            MessageFacts.of(m.text).structured is TraxMessage) {
          _newestTraxId = m.messageId;
          break;
        }
      }
    }
    return _newestTraxId;
  }

  List<ChannelMessage>? _newestTraxIn;
  String? _newestTraxId;

  /// What each alert's and weather report's other copies make of it,
  /// worked out once per list.
  Map<String, AlertState> _alerts(List<ChannelMessage> messages) {
    if (!identical(messages, _alertsFor)) {
      _alertsFor = messages;
      _alertStates = WeatherAlerts.resolve(
        AlertChat.channel,
        messages.map(
          (m) => AlertCopy(
            messageId: m.messageId,
            text: m.text,
            timestamp: m.timestamp,
            isOutgoing: m.isOutgoing,
            senderName: m.senderName,
          ),
        ),
      );
    }
    return _alertStates;
  }

  List<ChannelMessage>? _alertsFor;
  Map<String, AlertState> _alertStates = const {};

  SosCardState _sosState(ChannelMessage message) {
    final cancelled = message.sosCancelledAt;
    return SosCardState(
      updatedAt: message.sosUpdatedAt,
      cancelledAt: cancelled,
      gotIt: _repliesTo(_messages)[message.messageId] ?? const [],
      onGotIt: message.isOutgoing || cancelled != null
          ? null
          : () {
              if (!_warnIfDisconnected(context.read<MeshCoreConnector>())) {
                return;
              }
              unawaited(
                context.read<SosService>().sendGotIt(widget.channel, message),
              );
            },
      onCancel:
          message.isOutgoing &&
              cancelled == null &&
              widget.channel.isPublicChannel
          ? () => unawaited(_cancelPublicSos(message))
          : null,
    );
  }

  /// My SOS in Public went once, with no bar: its card cancels it, once.
  Future<void> _cancelPublicSos(ChannelMessage sos) async {
    final connector = context.read<MeshCoreConnector>();
    final service = context.read<SosService>();
    final chat = widget.channel.displayNameIn(context.l10n);
    if (!await ActiveSosBar.confirmCancel(context, chat)) return;
    if (!mounted || !_warnIfDisconnected(connector)) return;
    await service.cancelOnce(widget.channel, sos);
  }

  /// [maxBytes]: what the message box has left, after any reply's quote.
  Widget _buildAttachTray(MeshCoreConnector connector, int maxBytes) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return ComposerAttachTray(
      tiles: [
        AttachTile(
          icon: Icons.gif_box,
          label: l10n.tray_gif,
          onTap: () {
            setState(() => _trayOpen = false);
            _showGifPicker(context);
          },
        ),
        AttachTile(
          icon: Icons.my_location,
          label: l10n.tray_myLocation,
          onTap: () => _runTile(
            () => StructuredMessageDialogs.myLocation(context, connector),
          ),
        ),
        AttachTile(
          icon: Icons.place,
          label: l10n.tray_pointOnMap,
          onTap: () =>
              _runTile(() => StructuredMessageDialogs.pointOnMap(context)),
        ),
        AttachTile(
          icon: Icons.contact_page,
          label: l10n.tray_contact,
          onTap: () =>
              _runTile(() => showShareContactDialog(context, connector)),
        ),
        AttachTile(
          icon: Icons.warning_rounded,
          label: l10n.tray_sos,
          color: scheme.errorContainer,
          onTap: () => _startSos(connector),
        ),
        AttachTile(
          icon: Icons.event,
          label: l10n.tray_event,
          onTap: () => _runTile(() => StructuredMessageDialogs.event(context)),
        ),
        AttachTile(
          icon: Icons.campaign,
          label: l10n.tray_notice,
          onTap: () => _runTile(() => StructuredMessageDialogs.notice(context)),
        ),
        AttachTile(
          icon: Icons.draw,
          label: l10n.tray_drawing,
          onTap: () => _runTile(
            () => DrawingComposeScreen.open(context, maxBytes: maxBytes),
          ),
        ),
        if (TrexMesh.canShareOn(widget.channel) &&
            context.read<TrexMesh?>() != null)
          AttachTile(
            icon: trexIcon,
            label: l10n.tray_trex,
            onTap: () {
              setState(() => _trayOpen = false);
              unawaited(shareTrexOn(context, widget.channel));
            },
          ),
        // Voice notes record where photos run (LiteRT); the tile also
        // offers the voice model while it isn't on the phone.
        if (photosSupported &&
            VoiceSettings.instance.enabled &&
            context.read<VoiceMesh?>() != null)
          AttachTile(
            icon: Icons.mic,
            label: l10n.tray_voice,
            onTap: () {
              setState(() => _trayOpen = false);
              unawaited(recordVoiceNote(context, widget.channel));
            },
          ),
        if (photosSupported &&
            PhotoStore.instance.photosEnabled &&
            PhotoMesh.of(connector).radioSupportsPhotos)
          AttachTile(
            icon: Icons.photo_camera,
            label: l10n.tray_photo,
            onTap: () {
              setState(() => _trayOpen = false);
              unawaited(PhotoSendScreen.open(context, widget.channel));
            },
          ),
      ],
    );
  }

  /// SOS, events and notices, stacked above the list until dismissed or
  /// over. Only the newest 200 messages are read, and only again when they
  /// or the dismissals change; the bar drops an entry that runs out by
  /// itself.
  Widget _buildPinnedBar(List<ChannelMessage> messages) {
    return Consumer<UiViewStateService>(
      builder: (context, uiState, _) {
        final chatId = widget.channel.idKey;
        final dismissed = uiState.dismissedPins(chatId);
        _catchUpSoon();
        final key = (messages, _clockTick, DateUtils.dateOnly(DateTime.now()));
        if (key == _pinsKey && setEquals(dismissed, _pinsDismissed)) {
          return _pins;
        }
        _pinsKey = key;
        _pinsDismissed = dismissed;
        final total = messages.length;
        final start = total > 200 ? total - 200 : 0;
        final alerts = _alerts(messages);
        final candidates = <PinCandidate>[
          for (var i = start; i < total; i++)
            PinCandidate(
              id: messages[i].messageId,
              text: messages[i].text,
              timestamp: messages[i].timestamp,
              index: total - 1 - i,
              sosUpdatedAt: messages[i].sosUpdatedAt,
              sosCancelled: messages[i].sosCancelledAt != null,
              alert: alerts[messages[i].messageId],
            ),
        ];
        final entries = PinnedMessagesBar.compute(
          candidates: candidates,
          dismissed: dismissed,
          isRoom: false,
        );
        // The bar drops an entry that runs out; the next one in line comes
        // in only when the pins are worked out again.
        _rebuildAt(PinnedMessagesBar.nextChange(entries));
        return _pins = entries.isEmpty
            ? const SizedBox.shrink()
            : PinnedMessagesBar(
                entries: entries,
                onTap: (e) {
                  if (!_itemScrollController.isAttached) return;
                  _itemScrollController.scrollTo(
                    index: e.index,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  );
                },
                onDismiss: (e) => uiState.dismissPin(chatId, e.id),
              );
      },
    );
  }

  void _showGifPicker(BuildContext context) {
    GifPicker.show(
      context,
      onGifSelected: (gifId) {
        _textController.text = afterMention(
          _textController.text,
          GifHelper.encodeGif(
            gifId,
            asLink: context.read<UiViewStateService>().sendGifsAsLinks,
          ),
        );
      },
    );
  }

  Widget _buildAvatar(BuildContext context, String senderName) {
    final initial = _getFirstCharacterOrEmoji(senderName);
    final color = _getColorForName(context, senderName);

    return CircleAvatar(
      radius: 18,
      backgroundColor: color.withValues(alpha: 0.2),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  String _getFirstCharacterOrEmoji(String name) {
    if (name.isEmpty) return '?';

    final emoji = firstEmoji(name);
    if (emoji != null) return emoji;

    final runes = name.runes.toList();
    if (runes.isEmpty) return '?';
    return String.fromCharCode(runes[0]).toUpperCase();
  }

  Color _getColorForName(BuildContext context, String name) {
    // Hue from the name hash — stable across sessions and devices. Shared
    // by the avatar, the sender name, and reply quotes so one person is one
    // color everywhere. Hand-curated, perceptually spaced hues: the
    // Material-swatch version put three near-identical purples and two
    // muddy neutrals in rotation, which read as constant collisions, and
    // its 300-shades were pastel where WhatsApp is vivid. Dark mode gets
    // the saturated tone; light mode re-derives the same hue at reading
    // depth. Two senders in a big channel can still share a hue; accepted.
    const palette = [
      Color(0xFFFF6B6B), // red
      Color(0xFFFF9F45), // orange
      Color(0xFFFFD166), // yellow
      Color(0xFFB5E361), // lime
      Color(0xFF5FD068), // green
      Color(0xFF2ED9C3), // teal
      Color(0xFF4DC9F0), // sky
      Color(0xFF5B9BFF), // blue
      Color(0xFF9D8CFF), // indigo
      Color(0xFFC77DFF), // purple
      Color(0xFFF368E0), // magenta
      // No pink: field-vetoed (2026-08-25) — reads as bubblegum on dark.
    ];
    final base = palette[name.hashCode.abs() % palette.length];
    if (!ChatColors.isLight(context)) return base;
    final hsl = HSLColor.fromColor(base);
    return hsl
        .withLightness((hsl.lightness - 0.28).clamp(0.30, 0.42))
        .toColor();
  }

  /// Tiny "Direct" pill for zero-hop messages — the packet's path is empty,
  /// so the RF we demodulated came straight from the sender's transmitter.
  /// Echo copies heard later merge into repeatCount/pathVariants and never
  /// overwrite the kept copy, so this stays honest alongside the ↻ counter.
  Widget _buildDirectPill(BuildContext context) {
    final green = ChatColors.isLight(context)
        ? Colors.green.shade700
        : Colors.green.shade300;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: green.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: green.withValues(alpha: 0.5), width: 0.8),
      ),
      child: Text(
        context.l10n.chat_direct,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: green,
          height: 1.2,
        ),
      ),
    );
  }

  Widget _buildRegionPill(BuildContext context, String region) {
    final ink = Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ink.withValues(alpha: 0.45), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hexagon_outlined, size: 10, color: ink),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              region,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: ink,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyBanner(BuildContext context, double textScale) {
    final message = _replyingToMessage!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.reply,
            size: 18,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.chat_replyingTo(message.senderName),
                  style: TextStyle(
                    fontSize: 12 * textScale,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                _buildReplyBannerPreviewText(context, message, textScale),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: _cancelReply,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  /// Shows a human-readable preview of the reply target text in the composer
  /// banner, handling GIF tokens and POI messages instead of raw strings.
  Widget _buildReplyBannerPreviewText(
    BuildContext context,
    ChannelMessage message,
    double textScale,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textColor = colorScheme.onPrimaryContainer.withValues(alpha: 0.8);

    final gifId = GifHelper.parseGif(message.text);
    if (gifId != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.gif_box, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            context.l10n.tray_gif,
            style: TextStyle(
              fontSize: 11 * textScale,
              color: textColor,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    final structured = StructuredMessage.parse(message.text);
    if (structured != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(StructuredMessageCard.iconFor(structured), size: 14, color: StructuredPalette.of(context, structured).ink),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              MarkdownHelper.toPlainText(
                structured.summary,
                formatting: context.select<AppSettingsService, bool>(
                  (s) => s.settings.showTextFormatting,
                ),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11 * textScale, color: textColor),
            ),
          ),
        ],
      );
    }

    return Text(
      MarkdownHelper.toPlainText(
        message.text,
        formatting:
            context.read<AppSettingsService>().settings.showTextFormatting,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 11 * textScale, color: textColor),
    );
  }

  Widget _buildMessageComposer(MeshCoreConnector connector) {
    // Reserve room for the reply prefix ("@[Name]\n><snippet>..\n") while a
    // reply is active, so the byte counter and typing limit account for it.
    final baseMaxBytes = connector.channelMessageMaxBytes(widget.channel);
    final reply = _replyingToMessage;
    final replyOverhead = reply == null
        ? 0
        : utf8
              .encode(
                '@[${reply.senderName}]\n>'
                '${ChannelMessage.buildReplySnippet(reply.text, 10)}..\n',
              )
              .length;
    final maxBytes = (baseMaxBytes - replyOverhead).clamp(0, baseMaxBytes);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_replyingToMessage != null)
          Builder(
            builder: (context) {
              final textScale = context.select<ChatTextScaleService, double>(
                (service) => service.scale,
              );
              return _buildReplyBanner(context, textScale);
            },
          ),
        PasteConversionBar(
          controller: _textController,
          onReplace: _insertComposerText,
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _textController,
                  builder: (context, value, child) {
                    final renderGifs = context.read<UiViewStateService>().renderGifs;
                    final gifId = GifHelper.parseGif(value.text);
                    if (gifId != null) {
                      return Focus(
                        autofocus: true,
                        onKeyEvent: (node, event) {
                          if (event is KeyDownEvent &&
                              (event.logicalKey == LogicalKeyboardKey.enter ||
                                  event.logicalKey ==
                                      LogicalKeyboardKey.numpadEnter)) {
                            _sendMessage();
                            return KeyEventResult.handled;
                          }
                          return KeyEventResult.ignored;
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: renderGifs ? GifMessage(
                                  url:
                                      'https://media.giphy.com/media/$gifId/giphy.gif',
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerHighest,
                                  fallbackTextColor: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.6),
                                  maxSize: 160,
                                ) : Container(
                                  height: 60,
                                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.gif_box, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                                      const SizedBox(width: 8),
                                      Text(
                                        "GIF",
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _textController.clear();
                                _textFieldFocusNode.requestFocus();
                              },
                            ),
                          ],
                        ),
                      );
                    }
                    return Focus(
                      onKeyEvent: (node, event) {
                        if (PlatformInfo.isDesktop && event is KeyDownEvent) {
                          if (event.logicalKey == LogicalKeyboardKey.enter ||
                              event.logicalKey == LogicalKeyboardKey.numpadEnter) {
                            if (HardwareKeyboard.instance.isControlPressed ||
                                HardwareKeyboard.instance.isShiftPressed) {
                              final text = _textController.text;
                              final selection = _textController.selection;
                              final start = selection.start;
                              final end = selection.end;
                              if (start >= 0 && end >= 0) {
                                _textController.text = text.replaceRange(start, end, '\n');
                                _textController.selection = TextSelection.collapsed(offset: start + 1);
                              } else {
                                _textController.text += '\n';
                              }
                              return KeyEventResult.handled;
                            } else {
                              _sendMessage();
                              return KeyEventResult.handled;
                            }
                          }
                        }
                        return KeyEventResult.ignored;
                      },
                      child: ByteCountedTextField(
                        maxBytes: maxBytes,
                        controller: _textController,
                        focusNode: _textFieldFocusNode,
                        textInputAction: TextInputAction.newline,
                        onSubmitted: (_) => _sendMessage(),
                        encoder:
                            connector.isChannelSmazEnabled(widget.channel.index)
                            ? (text) => connector.prepareChannelOutboundText(
                                widget.channel.index,
                                text,
                              )
                            : null,
                        decoration: InputDecoration(
                          hintText: context.l10n.chat_typeMessage,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          filled: true,
                          fillColor: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerLow,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              ComposerActionButton(
                controller: _textController,
                trayOpen: _trayOpen,
                onToggleTray: _toggleTray,
                onSend: _sendMessage,
                sendTooltip: context.l10n.chat_sendMessage,
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: _trayOpen
              ? _buildAttachTray(connector, maxBytes)
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }



  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final connector = context.read<MeshCoreConnector>();
    if (!_warnIfDisconnected(connector)) return;

    final now = DateTime.now();
    if (_lastChannelSendAt != null &&
        now.difference(_lastChannelSendAt!) < const Duration(seconds: 1)) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_sendCooldown),
      );
      return;
    }
    _lastChannelSendAt = now;

    final maxBytes = connector.channelMessageMaxBytes(widget.channel);
    final replyTarget = _replyingToMessage;

    bool fits(String candidate) {
      final outbound = connector.prepareChannelOutboundText(
        widget.channel.index,
        candidate,
      );
      return utf8.encode(outbound).length <= maxBytes;
    }

    String messageText;
    if (replyTarget != null) {
      // Build a compatible "@[Name]\n><snippet>..\n<text>" reply, shrinking the
      // snippet to fit the byte budget; fall back to a plain mention if needed.
      final built = ChannelMessage.buildReplyWireText(
        targetName: replyTarget.senderName,
        quoteText: replyTarget.text,
        body: text,
        fits: fits,
      );
      if (built == null) {
        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.chat_messageTooLong(maxBytes)),
        );
        return;
      }
      messageText = built;
    } else {
      messageText = text;
      if (!fits(messageText)) {
        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.chat_messageTooLong(maxBytes)),
        );
        return;
      }
    }

    _textController.clear();
    _cancelReply();
    _textFieldFocusNode.requestFocus();
    connector.sendChannelMessage(
      widget.channel,
      messageText,
      replyTarget: replyTarget,
    );
  }

  String _formatTime(DateTime time) {
    final clock = DateTimeHelper.time(context, time);
    return DateTime.now().difference(time).inDays > 0
        ? '${DateTimeHelper.dayMonth(context, time)} $clock'
        : clock;
  }

  void _showMessagePathInfo(ChannelMessage message) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ChannelMessagePathScreen(message: message, channelMessage: true),
      ),
    );
  }

  /// The message's actions: a sheet after a long-press, a menu at [at]
  /// after a right-click on desktop.
  /// [plainText]: the bubble shows text, not a card or a GIF.
  void _showMessageActions(ChannelMessage message,
      {Offset? at, bool plainText = false}) {
    final l10n = context.l10n;
    final viaPath = message.isOutgoing ? '' : message.viaPath;
    showMessageActions(
      context,
      position: at,
      header: SheetHeader(
        color: _getColorForName(context, message.senderName),
        icon: Icons.chat_bubble_outline,
        name: message.senderName,
        facts: [
          MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay.fromDateTime(message.timestamp),
          ),
        ],
      ),
      [
      MessageAction(Icons.reply, l10n.chat_reply, () => _setReplyingTo(message)),
      if (PlatformInfo.isDesktop)
        MessageAction(
            Icons.route, l10n.chat_path, () => _showMessagePathInfo(message)),
      // Can't react to (or mention) your own messages
      if (!message.isOutgoing) ...[
        MessageAction(Icons.add_reaction_outlined, l10n.chat_addReaction,
            () => _showEmojiPicker(message)),
        MessageAction(Icons.alternate_email, l10n.chat_mention,
            () => _insertMentionOf(message.senderName)),
        // No DM for unparsed senders: 'Unknown' is the parse fallback,
        // not a name anyone chose.
        if (message.senderName != 'Unknown')
          MessageAction(Icons.chat_bubble_outline, l10n.dmChannel_menuLabel,
              () => _startDmTo(message.senderName)),
      ],
      // Keep brackets in clipboard for clarity (especially with emoji names)
      MessageAction(
          Icons.copy, l10n.common_copy, () => _copyMessageText(message.text)),
      if (viaPath.isNotEmpty)
        copyPathAction(context, message.senderName, viaPath),
      // A desktop bubble is selectable itself.
      if (plainText && !PlatformInfo.isDesktop)
        MessageAction(Icons.select_all, l10n.chat_selectText,
            () => showSelectTextDialog(context, message.text)),
      if (message.isOutgoing && PhotoMesh.isSending(message.messageId))
        MessageAction(
          Icons.stop_circle_outlined,
          l10n.photo_stopSending,
          () => PhotoMesh.of(context.read<MeshCoreConnector>())
              .stopSending(message.messageId),
        ),
      if (!message.isOutgoing) ...[
        MessageAction(
          Icons.flag_outlined,
          l10n.photo_report,
          () => PhotoMesh.isPhotoMessage(message)
              ? reportPhoto(
                  context,
                  messageId: message.messageId,
                  sender: message.senderName,
                  photoTime: message.timestamp,
                )
              : ReportHelper.reportMessage(
                  context,
                  sender: message.senderName,
                  text: message.text,
                  timestamp: message.timestamp,
                ),
        ),
        MessageAction(Icons.block, l10n.photo_block(message.senderName),
            () async {
          await context
              .read<AppSettingsService>()
              .blockSender(message.senderName);
          if (mounted) {
            showDismissibleSnackBar(
              context,
              content: Text(l10n.photo_blockedSender(message.senderName)),
            );
          }
        }, risky: Colors.orange),
      ],
      // The risky ones last: orange, then red.
      MessageAction(Icons.delete_outline, l10n.common_delete,
          () => _deleteMessage(message),
          risky: Colors.red),
    ]);
  }

  void _showEmojiPicker(ChannelMessage message) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ReactionPickerSheet(
        onEmojiSelected: (emoji) {
          _sendReaction(message, emoji);
        },
      ),
    );
  }

  /// The connector drops sends silently while disconnected; the user has to
  /// hear about it, and their text has to stay in the box.
  bool _warnIfDisconnected(MeshCoreConnector connector) {
    if (connector.isConnected) return true;
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.chat_notConnected),
    );
    return false;
  }

  void _sendReaction(ChannelMessage message, String emoji) {
    final connector = context.read<MeshCoreConnector>();
    if (!_warnIfDisconnected(connector)) return;
    // MeshCore One dialect: readable on every client, SHA-hashed target,
    // any emoji — no fixed table.
    connector.sendChannelMessage(
      widget.channel,
      MeshCoreConnector.channelReactionText(message, emoji),
    );
  }

  void _copyMessageText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.chat_messageCopied),
    );
  }

  Future<void> _deleteMessage(ChannelMessage message) async {
    await context.read<MeshCoreConnector>().deleteChannelMessage(message);
    if (!mounted) return;
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.chat_messageDeleted),
    );
  }
}

/// The list's controller, noting each move the screen asks of it. The list
/// says where its rows are once a frame has been drawn: until the frame
/// after a move, that is where they were before it.
class _ListScroller extends ItemScrollController {
  int _asked = 0;
  bool moving = false;

  void _note() {
    moving = true;
    final asked = ++_asked;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (asked == _asked) moving = false;
    });
  }

  @override
  void jumpTo({required int index, double alignment = 0}) {
    _note();
    super.jumpTo(index: index, alignment: alignment);
  }

  @override
  Future<void> scrollTo({
    required int index,
    double alignment = 0,
    required Duration duration,
    Curve curve = Curves.linear,
    List<double> opacityAnimationWeights = const [40, 20, 40],
  }) {
    _note();
    return super.scrollTo(
      index: index,
      alignment: alignment,
      duration: duration,
      curve: curve,
      opacityAnimationWeights: opacityAnimationWeights,
    );
  }

  /// Row [index] with its lower edge at [edge] of the list's height, where
  /// it already stands. Not a move: the rows on screen stay on screen.
  void hold(int index, double edge) =>
      super.jumpTo(index: index, alignment: edge);
}

/// The packet of a photo, Trex or voice note of mine going, for its row: its
/// number (from 1), the copies heard so far, and whether a repeater was heard
/// passing it on.
typedef _PacketGoing = ({int packet, int copies, bool passedOn});
