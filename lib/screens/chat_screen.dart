import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:provider/provider.dart';

import '../utils/platform_info.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../helpers/meshtrax_dm.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/link_handler.dart';
import '../helpers/mention_helper.dart';
import '../helpers/message_facts.dart';
import '../widgets/meshtrax_dm_counter.dart';
import '../widgets/share_contact_dialog.dart';
import '../widgets/message_status_icon.dart';
import '../helpers/gif_helper.dart';
import '../helpers/path_helper.dart';
import '../helpers/markdown_helper.dart';
import '../widgets/message_text.dart';
import '../models/channel_message.dart';
import '../models/chat_icon.dart';
import '../models/contact.dart';
import '../models/message.dart';
import '../models/path_selection.dart';
import '../services/app_settings_service.dart';
import '../widgets/chat_avatar.dart';
import '../services/message_retry_service.dart';
import '../services/notification_service.dart';
import '../services/path_graph/path_graph_service.dart';
import '../services/chat_text_scale_service.dart';
import '../services/server_login_service.dart';
import '../services/storage_service.dart';
import '../services/ui_view_state_service.dart';
import '../widgets/chat_zoom_wrapper.dart';
import '../widgets/connection_status_banner.dart';
import '../widgets/contact_info_dialog.dart';
import '../widgets/routing_dialog.dart';
import '../widgets/byte_count_input.dart';
import 'channel_message_path_screen.dart';
import 'companion_cli_screen.dart';
import 'contact_share_screen.dart';
import 'repeater_hub_screen.dart';
import '../utils/chat_colors.dart';
import '../utils/emoji_utils.dart';
import '../utils/telemetry_dialog.dart';
import '../widgets/radio_ask_sheet.dart';
import '../widgets/reaction_picker_sheet.dart';
import '../widgets/gif_message.dart';
import '../widgets/gif_picker.dart';
import '../widgets/keyboard_swipe_hold.dart';
import '../widgets/mention_composer.dart';
import '../widgets/clear_chat_dialog.dart';
import '../widgets/message_actions.dart';
import '../widgets/thing_sheet.dart';
import '../widgets/room_login_dialog.dart';
import '../widgets/composer_attach_tray.dart';
import '../widgets/paste_conversion_bar.dart';
import '../widgets/pinned_messages_bar.dart';
import '../widgets/room_announcement_dialog.dart';
import '../widgets/structured_message_card.dart';
import '../widgets/structured_message_dialogs.dart';
import 'drawing_compose_screen.dart';
import '../widgets/swipe_reply_bubble.dart';
import '../l10n/l10n.dart';
import '../helpers/report_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/structured_message.dart';
import '../helpers/weather_alerts.dart';
import '../widgets/reaction_details_sheet.dart';
import '../widgets/wavy_divider.dart';
import '../widgets/wraps_to_bubble.dart';
import '../widgets/youtube_thumbnail.dart';
import 'telemetry_screen.dart';

class ChatScreen extends StatefulWidget {
  final Contact contact;
  final int? unreadCount;

  const ChatScreen({super.key, required this.contact, this.unreadCount});

  /// Opens the chat with [contact]. A room with no remembered password asks
  /// for one first: its posts only arrive once logged in, and the screen
  /// logs in by itself only with a password that worked before.
  static Future<void> open(BuildContext context, Contact contact) async {
    // Already in it, e.g. a room's own link tapped inside the room: a second
    // copy of the screen would clear the active chat when it closed.
    final here = context.findAncestorWidgetOfExactType<ChatScreen>();
    if (here != null &&
        here.contact.publicKeyHex.toLowerCase() ==
            contact.publicKeyHex.toLowerCase()) {
      return;
    }
    final navigator = Navigator.of(context);
    void push() => navigator.push(
          MaterialPageRoute(builder: (_) => ChatScreen(contact: contact)),
        );
    if (contact.type != advTypeRoom ||
        await StorageService().getRepeaterPassword(contact.publicKeyHex) !=
            null) {
      push();
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => RoomLoginDialog(
        room: contact,
        onLogin: (password, isAdmin) => push(),
      ),
    );
  }

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with RouteAware {
  final _textController = MentionTextEditingController();
  final _textFieldFocusNode = FocusNode();
  final _ListScroller _itemScrollController = _ListScroller();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();
  final _listAreaKey = GlobalKey();

  /// The rows as the list was last built with them, newest first: the row
  /// numbers the list reports are numbers in this.
  List<Message> _shown = const [];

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
    final rows = _visibleMessages(
      context.read<AppSettingsService>().isContactBlocked(
            widget.contact.publicKeyHex,
          ),
    );
    final at = rows.lastIndexWhere((m) => m.messageId == id);
    if (at == -1) return;
    final index = rows.length - 1 - at;
    // The list still counts the rows it was last built with.
    if (index == lowest.index || index >= _shown.length) return;
    _anchoredAboveNewest = true;
    scroller.hold(index, lowest.itemLeadingEdge);
  }

  // Reply/mention state — rooms only; a 1-on-1 DM has no one to address.
  Message? _replyingToMessage;
  bool _showMentions = false;
  bool _trayOpen = false;
  String? _mentionSearchText;
  List<Contact> _filteredMentionContacts = [];
  // The @ list's room authors, built again when the posts or contacts change.
  List<Contact>? _roomAuthors;
  Object? _roomAuthorsStamp;

  /// Reply row id → index of the quoted post in the displayed (reversed)
  /// list, -1 when it isn't loaded. Rebuilt when the message list, the
  /// contacts (a quoted author's advert) or our name change.
  final Map<String, int> _replyTargetCache = {};
  Object? _replyTargetCacheKey;

  // A reply whose original is not loaded yet, waiting for an older page.
  String? _pendingReplyId;
  bool _olderPageInFlight = false;

  /// The rows last come were a page of older ones: none of them is new, and
  /// none moves the reader.
  bool _olderPage = false;
  bool _addingContactBack = false;

  /// Failed DMs being sent again: a second tap before the bubble goes sends
  /// nothing more.
  final _retrying = <String>{};
  // The original a tapped quote jumped to, tinted for a moment: when it is
  // already on screen the list barely moves.
  String? _flashedMessageId;
  Timer? _flashTimer;

  bool get _isRoom => widget.contact.type == advTypeRoom;

  /// Last persisted ACL permissions byte for this room — a restart hint
  /// until a live login event replaces it.
  int? _storedRoomPerms;
  bool _clockBannerDismissed = false;

  MeshCoreConnector? _connector;
  Message? _firstUnreadMessage;

  /// Unread count captured synchronously at screen open. The first database
  /// emission can land after setActiveContact has already marked the chat
  /// read, so asking the connector then would always see zero — the race
  /// that kept the NEW MESSAGES divider from arming on entry paths that
  /// don't pass an unread count (room login flow, open-chat-with-author).
  int _unreadAtOpen = 0;

  /// This screen is the connector's active contact: on top, not covered by
  /// another page. A chat under another page isn't being read.
  bool _viewing = false;
  late final AppLifecycleListener _lifecycleListener;
  int _initialScrollIndex = 0;

  /// Whether the newest message is on screen. Not state: the list reports
  /// it on every frame of a scroll, and only the jump-down button shows it.
  final _atBottom = ValueNotifier(true);

  /// The list is anchored on a row above the newest: it opened there, or a
  /// jump went there. The newest row then grows down past the screen edge,
  /// not up, until the list is anchored on it.
  bool _anchoredAboveNewest = false;
  DateTime? _lastTextSendAt;
  int _previousMessageCount = 0;
  String? _previousNewestId;

  // The list as shown, and the built list and pins with what each was made
  // from. Most connector notifies change none of it; building every row
  // again on each one was much of what a scroll stuttered on (owner,
  // 2026-10-26).
  List<Message>? _visibleFrom;
  bool _visibleBlocked = false;
  List<Message> _visible = const [];
  Object? _listKey;
  Contact? _listContact;
  Widget? _list;
  Object? _pinsKey;
  Set<String> _pinsDismissed = const {};
  Widget _pins = const SizedBox.shrink();

  /// The watched database query is the screen's only message source
  /// (Phase 3d) — ordering and paging belong to SQL.
  List<Message> _messages = const [];
  StreamSubscription<List<Message>>? _messagesSub;
  int _watchLimit = 200;
  bool _didInitialAnchor = false;

  // What rows show by the clock (an event's day or end, a notice's expiry)
  // changes with no write and no notify. The soonest such moment among the
  // rows built rebuilds the list.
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
    // A second late, so the moment has surely passed; at most a day, since
    // a web timer past ~24.8 days fires at once.
    var wait = at.difference(DateTime.now()) + const Duration(seconds: 1);
    if (wait > const Duration(days: 1)) wait = const Duration(days: 1);
    _clockTimer = Timer(wait, () {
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

  void _subscribeMessages(MeshCoreConnector connector) {
    _messagesSub?.cancel();
    _messagesSub = connector
        .watchConversation(widget.contact, limit: _watchLimit)
        .listen((messages) {
      if (!mounted) return;
      _olderPage = _olderPageInFlight;
      _olderPageInFlight = false;
      if (_pendingReplyId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _retryPendingReply();
        });
      }
      setState(() {
        _messages = messages;
        if (!_didInitialAnchor) {
          _didInitialAnchor = true;
          _previousMessageCount = messages.length;
          final settings = context.read<AppSettingsService>().settings;
          final unread = _unreadAtOpen;
          if (unread > 0) {
            // The NEW MESSAGES divider always marks the oldest unread; the
            // setting only decides whether the list opens scrolled to it.
            _firstUnreadMessage = _findOldestUnreadAnchor(messages, unread);
            if (settings.jumpToOldestUnread && _firstUnreadMessage != null) {
              // A row number in the list, which leaves hidden rows out.
              final idx = _visibleMessages(
                context.read<AppSettingsService>().isContactBlocked(
                  widget.contact.publicKeyHex,
                ),
              ).reversed.toList().indexOf(_firstUnreadMessage!);
              if (idx != -1) {
                _initialScrollIndex = idx;
                _anchoredAboveNewest = true;
                _atBottom.value = false;
              }
            }
          }
        }
      });
      if (_pendingReplyId == null && !_olderPage) _keepReaderInPlace();
    });
  }

  /// Where the half-typed message waits while the chat is closed.
  late final UiViewStateService _drafts;

  void _keepDraft() =>
      _drafts.setDraft(widget.contact.publicKeyHex, _textController.text);

  @override
  void initState() {
    super.initState();
    _textFieldFocusNode.addListener(_closeTrayOnFocus);
    _textFieldFocusNode.addListener(_onTextFieldFocusChange);
    _itemPositionsListener.itemPositions.addListener(_scrollListener);

    _drafts = context.read<UiViewStateService>();
    _textController.text = _drafts.draft(widget.contact.publicKeyHex);
    _textController.addListener(_keepDraft);

    final connector = context.read<MeshCoreConnector>();
    _unreadAtOpen = widget.unreadCount ??
        connector.getUnreadCountForContactKey(widget.contact.publicKeyHex);
    _subscribeMessages(connector);
    _lifecycleListener = AppLifecycleListener(onResume: _onAppResumed);

    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _viewing = true;
      connector.setActiveContact(widget.contact.publicKeyHex);
      _connector = connector;
    });

    if (widget.contact.type == advTypeRoom) {
      _textController.addListener(_mentionsListener);
      _restoreRoomAdminSession(connector);
      StorageService().getRoomPermissions(widget.contact.publicKeyHex).then(
        (perms) {
          if (mounted && perms != null) {
            setState(() => _storedRoomPerms = perms);
          }
        },
      );
      _autoLoginRoom(connector);
    }
  }

  static const _roomLoginFreshFor = Duration(minutes: 10);

  /// The stock app logs in each time a room is opened; so do we, silently,
  /// with the password that last worked. A login is also how the radio
  /// learns a route to a room (a flooded login is answered with a PATH), so
  /// this is what brings a room back from "Flood (auto)" after a lost route.
  Future<void> _autoLoginRoom(MeshCoreConnector connector) async {
    final keyHex = widget.contact.publicKeyHex;
    final last = connector.lastRoomLoginEvent(keyHex);
    if (last != null &&
        last.success &&
        DateTime.now().difference(last.at) < _roomLoginFreshFor) {
      return;
    }
    final password = await StorageService().getRepeaterPassword(keyHex);
    if (password == null || !mounted) return;
    if (!connector.isConnected || connector.hasSendsInFlight) return;
    final room = _resolveContact(connector);
    final login = ServerLoginService(connector);
    final outcome = await login.login(
      room,
      password,
      maxAttempts: 2,
      tag: 'RoomAutoLogin',
    );
    if (outcome.success == true) {
      await login.rememberRoomLogin(room, password, outcome);
    }
  }

  /// Role in this room (0 guest, 1 read-only, 2 member, 3 admin), from the
  /// live login event when there is one, else the persisted hint.
  int? _roomRole(MeshCoreConnector connector) {
    if (!_isRoom) return null;
    final live =
        connector.lastMeasuredRoomLogin(widget.contact.publicKeyHex)?.role;
    return live ?? (_storedRoomPerms == null ? null : _storedRoomPerms! & 0x3);
  }

  String? _roomRoleLabel(int? role) {
    switch (role) {
      case 3:
        return context.l10n.room_roleAdmin;
      case 2:
        return context.l10n.room_roleMember;
      case 1:
      case 0:
        return context.l10n.room_roleReadOnly;
      default:
        return null;
    }
  }

  /// The room's ACL keeps admin clients across restarts, but the in-memory
  /// admin session dies with the app. If the last saved-password login was as
  /// admin, restore the session so the manage entry reappears.
  Future<void> _restoreRoomAdminSession(MeshCoreConnector connector) async {
    final keyHex = widget.contact.publicKeyHex;
    if (connector.roomAdminPassword(keyHex) != null) return;
    final storage = StorageService();
    if (!await storage.isRoomAdmin(keyHex)) return;
    final password = await storage.getRepeaterPassword(keyHex);
    if (password == null) return;
    connector.recordRoomLogin(keyHex, password, true);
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
    _connector?.setActiveContact(null);
  }

  /// Back on screen: marks the first message missed, then reads the chat.
  /// Going active zeroes the unread count, so it comes last.
  void _catchUp() {
    final connector = context.read<MeshCoreConnector>();
    final settingsService = context.read<AppSettingsService>();
    final key = widget.contact.publicKeyHex;
    final messages = _visibleMessages(settingsService.isContactBlocked(key));
    final anchor = _findOldestUnreadAnchor(
      messages,
      connector.getUnreadCountForContactKey(key),
    );
    if (anchor != null) {
      setState(() => _firstUnreadMessage = anchor);
      if (settingsService.settings.jumpToOldestUnread) {
        _atBottom.value = false;
        final index = messages.reversed.toList().indexOf(anchor);
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (mounted && index != -1) _scrollToIndex(index);
        });
      }
    }
    connector.setActiveContact(key);
  }

  Message? _findOldestUnreadAnchor(List<Message> messages, int unreadCount) {
    if (unreadCount <= 0 || messages.isEmpty) return null;
    var n = 0;
    Message? oldest;
    for (final m in messages.reversed) {
      if (m.isOutgoing || m.isCli) continue;
      n++;
      oldest = m;
      if (n >= unreadCount) break;
    }
    return oldest;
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

    // The rows the list shows: hidden ones (a blocked contact's) never
    // reach the end the list reports.
    if (maxIndex >= _shown.length - 5) {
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

  void _setReplyingTo(Message message) {
    setState(() {
      _replyingToMessage = message;
    });
  }

  void _cancelReply() {
    setState(() {
      _replyingToMessage = null;
    });
  }

  /// The `@[name]` a reply or mention of [message] goes on the wire with.
  /// An unresolved author falls back to the bare hex prefix — "Unknown [..]"
  /// contains a bracket and would break the wire syntax.
  String _replyTargetName(Message message, MeshCoreConnector connector) {
    if (message.isOutgoing) return connector.selfName ?? context.l10n.chat_me;
    final author =
        _resolveContactFrom4Bytes(connector, message.fourByteRoomContactKey);
    if (author != null) return author.name;
    return message.fourByteRoomContactKey.isNotEmpty
        ? pubKeyToHex(message.fourByteRoomContactKey).toUpperCase()
        : '00000000';
  }

  /// Index in [reversed] of the post that [reply] (shown at [index]) quotes,
  /// or -1. Rooms store wire text, so the original is resolved at display
  /// time by sender name + snippet prefix, the same match the connector makes
  /// for channel replies. Only posts already loaded on screen can be found.
  int _findReplyTargetIndex(
    List<Message> reversed,
    int index,
    ReplyInfo reply,
    MeshCoreConnector connector,
  ) {
    final cacheKey = (
      _messages,
      reversed.length,
      connector.contactsStamp,
      connector.selfName,
    );
    if (cacheKey != _replyTargetCacheKey) {
      _replyTargetCache.clear();
      _replyTargetCacheKey = cacheKey;
    }
    final cached = _replyTargetCache[reversed[index].messageId];
    if (cached != null) return cached;

    var found = -1;
    for (var j = index + 1; j < reversed.length; j++) {
      final m = reversed[j];
      final body = MessageFacts.of(m.text).reply?.actualMessage ?? m.text;
      if (!ChannelMessage.snippetMatches(body, reply.snippet, wireText: m.text)) {
        continue;
      }
      if (_replyTargetName(m, connector) == reply.mentionedNode ||
          (_isOwnPost(m, connector) &&
              reply.mentionedNode == connector.selfName)) {
        found = j;
        break;
      }
    }
    _replyTargetCache[reversed[index].messageId] = found;
    return found;
  }

  /// Our own post as it comes back from a history reload: an incoming row
  /// under our key prefix. Self is never in contacts, so [_replyTargetName]
  /// alone would only ever see the hex.
  bool _isOwnPost(Message message, MeshCoreConnector connector) {
    if (message.isOutgoing) return true;
    final key = message.fourByteRoomContactKey;
    if (key.length < 4 || connector.selfPublicKey == null) return false;
    return connector.selfPublicKeyHex
        .toLowerCase()
        .startsWith(pubKeyToHex(key).toLowerCase());
  }

  void _openReplyTarget(int index, String messageId) {
    // A search still running for another quote ends here, with its window.
    _pendingReplyId = null;
    _replySearchFrom = null;
    // Off the newest: a page that lands now must not follow the newest
    // row back down and cancel this jump.
    _atBottom.value = false;
    _flashTimer?.cancel();
    setState(() => _flashedMessageId = messageId);
    _flashTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _flashedMessageId = null);
    });
    _scrollToIndex(index);
  }

  /// How far back a quote's original is looked for: five pages. One that
  /// is not there at all (from before this phone joined, or a chat cleared)
  /// paged through the whole history.
  static const _replySearchRows = 1000;

  /// The window before a quote's search paged back: put back when the
  /// original is not found.
  int? _replySearchFrom;

  /// A quote whose original is not among the loaded posts: pages back until
  /// it is, and says so once the history or the search runs out.
  void _findOlderReplyTarget(String replyId) {
    // A page on its way: its arrival retries.
    if (_olderPageInFlight) {
      _pendingReplyId = replyId;
      return;
    }
    final from = _replySearchFrom ??= _watchLimit;
    if (_messages.length < _watchLimit ||
        _watchLimit - from >= _replySearchRows) {
      _replyNotFound();
      return;
    }
    _pendingReplyId = replyId;
    _loadOlderMessages();
  }

  void _replyNotFound() {
    _pendingReplyId = null;
    final from = _replySearchFrom;
    _replySearchFrom = null;
    // Put back only under a reader still among the rows shown before: one
    // who scrolled up meanwhile keeps what they are reading.
    final shownUpTo = _itemPositionsListener.itemPositions.value.fold(
      0,
      (top, p) => p.index > top ? p.index : top,
    );
    // The scroll listener asks for a page within 5 rows of the end.
    if (from != null && from < _watchLimit && shownUpTo < from - 5) {
      _watchLimit = from;
      _subscribeMessages(context.read<MeshCoreConnector>());
    }
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.chat_originalMessageNotFound),
      duration: const Duration(seconds: 2),
    );
  }

  void _retryPendingReply() {
    final replyId = _pendingReplyId;
    if (replyId == null) return;
    final connector = context.read<MeshCoreConnector>();
    // The list's own rows, or the index would be off by any hidden ones.
    final reversed = _visibleMessages(
      context.read<AppSettingsService>().isContactBlocked(
            widget.contact.publicKeyHex,
          ),
    ).reversed.toList();
    final index = reversed.indexWhere((m) => m.messageId == replyId);
    final reply = index == -1 ? null : MessageFacts.of(reversed[index].text).reply;
    if (reply == null) {
      _pendingReplyId = null;
      _replySearchFrom = null;
      return;
    }
    final target = _findReplyTargetIndex(reversed, index, reply, connector);
    if (target == -1) {
      _findOlderReplyTarget(replyId);
      return;
    }
    _pendingReplyId = null;
    _replySearchFrom = null;
    _openReplyTarget(target, reversed[target].messageId);
  }

  void _scrollToIndex(int index) {
    if (!_itemScrollController.isAttached) return;
    _anchoredAboveNewest = true;
    _itemScrollController.scrollTo(
      index: index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: 0.3,
    );
  }

  /// Room members who can be @-mentioned: authors seen in this conversation
  /// whose adverts we hold, the latest author first. Unresolvable prefixes
  /// and the room itself are excluded — there is no name to type.
  List<Contact> _roomMentionCandidates(MeshCoreConnector connector) {
    final stamp = (_messages, connector.contactsStamp);
    if (_roomAuthorsStamp != stamp) {
      final map = <String, Contact>{};
      final room = _resolveContact(connector);
      for (final m in _messages.reversed) {
        if (m.isOutgoing || m.fourByteRoomContactKey.length < 4) continue;
        final hex = pubKeyToHex(m.fourByteRoomContactKey);
        if (map.containsKey(hex)) continue;
        final author =
            _resolveContactFrom4Bytes(connector, m.fourByteRoomContactKey);
        if (author == null) continue;
        if (author.publicKeyHex == room.publicKeyHex) continue;
        map[hex] = author;
      }
      _roomAuthors = map.values.toList();
      _roomAuthorsStamp = stamp;
    }
    return _roomAuthors!;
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
      _roomMentionCandidates(connector),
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

  /// Paging is a bigger LIMIT on the watched query — SQL does the rest.
  /// Until the bigger window arrives the list is shorter than the limit,
  /// so a scroll that keeps asking starts nothing new.
  void _loadOlderMessages() {
    if (_messages.length < _watchLimit) return;
    _watchLimit += 200;
    _olderPageInFlight = true;
    _subscribeMessages(context.read<MeshCoreConnector>());
  }

  @override
  void dispose() {
    _messagesSub?.cancel();
    _clockTimer?.cancel();
    _resizeTimer?.cancel();
    _flashTimer?.cancel();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChatColors.isLight(context) ? ChatColors.background : null,
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: Consumer<MeshCoreConnector>(
          builder: (context, connector, _) {
            final contact = _resolveContact(connector);
            final unreadCount = connector.getUnreadCountForContactKey(
              widget.contact.publicKeyHex,
            );
            final pathLabel = _currentPathLabel(contact, connector);
            final roleLabel = _roomRoleLabel(_roomRole(connector));
            // "Unread: 0" is noise while the chat is open (it marks itself
            // read) and it ellipsized the role badge off the narrow title.
            final subtitle = [
              ?connector.realNameFor(contact.publicKeyHex),
              pathLabel,
              if (unreadCount > 0) context.l10n.chat_unread(unreadCount),
              ?roleLabel,
            ].join(' • ');

            // Show path details if we have non-empty path data (from device or override)
            final effectivePath = contact.pathOverrideBytes ?? contact.path;
            final hasPathData = effectivePath.isNotEmpty;

            final title = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(contact.name),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: hasPathData
                      ? () => _showFullPathDialog(
                            context,
                            effectivePath,
                            contact.pathOverrideBytes != null
                                ? contact.overrideHashSize(
                                    connector.pathHashByteWidth,
                                  )
                                : contact.pathHashSize,
                          )
                      : null,
                  child: Text(
                    subtitle,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.normal,
                      decoration: hasPathData ? TextDecoration.underline : null,
                      decorationStyle: TextDecorationStyle.dotted,
                    ),
                  ),
                ),
              ],
            );
            final chosen = context.select<AppSettingsService, ChatIcon?>(
              (s) => s.settings.chatIcons['contact:${contact.publicKeyHex}'],
            );
            if (chosen == null) return title;
            final isRoom = contact.type == advTypeRoom;
            final color = isRoom ? Colors.purple : Colors.green;
            return Row(
              children: [
                ChatAvatar(
                  size: 36,
                  color: color,
                  chosen: chosen,
                  badge: isRoom ? Icons.meeting_room : Icons.person,
                  badgeColor: color,
                  child: const SizedBox(),
                ),
                const SizedBox(width: 8),
                Expanded(child: title),
              ],
            );
          },
        ),
        centerTitle: false,
        actions: [
          Consumer<MeshCoreConnector>(
            builder: (context, connector, _) {
              final contact = _resolveContact(connector);
              return IconButton(
                icon: RoutingIcon(contact: contact),
                tooltip: context.l10n.routing_title,
                onPressed: () => RoutingDialog.show(context, contact: contact),
              );
            },
          ),
          if (widget.contact.type == advTypeRoom)
            Consumer<MeshCoreConnector>(
              builder: (context, connector, _) {
                final adminPassword = connector.roomAdminPassword(
                  widget.contact.publicKeyHex,
                );
                return IconButton(
                  icon: const Icon(Icons.admin_panel_settings),
                  tooltip: context.l10n.contacts_manageRoom,
                  onPressed: () {
                    final room = _resolveContact(connector);
                    if (adminPassword != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RepeaterHubScreen(
                            repeater: room,
                            password: adminPassword,
                            isAdmin: true,
                          ),
                        ),
                      );
                      return;
                    }
                    // No admin session this connection — verify with the
                    // server, then open the hub as admin or guest.
                    showDialog(
                      context: context,
                      builder: (dialogContext) => RoomLoginDialog(
                        room: room,
                        onLogin: (password, isAdmin) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RepeaterHubScreen(
                                repeater: room,
                                password: password,
                                isAdmin: isAdmin,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          Consumer<MeshCoreConnector>(
            builder: (context, connector, _) {
              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'info') {
                    ContactInfoDialog.show(context, _resolveContact(connector));
                  }
                  if (value == 'share') {
                    final contact = _resolveContact(connector);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ContactShareScreen(
                          name: contact.name,
                          pubKeyHex: contact.publicKeyHex,
                          type: contact.type,
                        ),
                      ),
                    );
                  }
                  if (value == 'settings') {
                    _showContactSettings(context);
                  }
                  if (value == 'telemetry') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            TelemetryScreen(contact: widget.contact),
                      ),
                    );
                  }
                  if (value == 'askRadio') {
                    RadioAskSheet.show(
                      context,
                      _resolveContact(connector),
                      onShowOnMap: (p) => LinkHandler.openMapAt(context, p),
                    );
                  }
                  if (value == 'commandLine') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CompanionCliScreen(
                          contact: _resolveContact(connector),
                        ),
                      ),
                    );
                  }
                  if (value == 'clearChat') {
                    ClearChatDialog.show(context).then((choice) {
                      if (choice == null) return;
                      connector.clearMessagesForContact(
                        widget.contact,
                        olderThan: choice.olderThan,
                      );
                    });
                  }
                  if (value == 'reloadPosts') {
                    _reloadRoomPosts(connector);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'info',
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 20),
                        const SizedBox(width: 12),
                        Text(context.l10n.contact_info),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        const Icon(Icons.qr_code, size: 20),
                        const SizedBox(width: 12),
                        Text(context.l10n.common_share),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'telemetry',
                    child: Row(
                      children: [
                        const Icon(Icons.bar_chart, size: 20),
                        const SizedBox(width: 12),
                        Text(context.l10n.contact_telemetry),
                      ],
                    ),
                  ),
                  if (widget.contact.type == advTypeChat &&
                      connector.isConnected)
                    PopupMenuItem(
                      value: 'askRadio',
                      child: Row(
                        children: [
                          const Icon(Icons.settings_input_antenna, size: 20),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              context.l10n.radioAsk_title(widget.contact.name),
                            ),
                          ),
                        ],
                      ),
                    ),
                  PopupMenuItem(
                    value: 'settings',
                    child: Row(
                      children: [
                        const Icon(Icons.settings, size: 20),
                        const SizedBox(width: 12),
                        Text(context.l10n.contact_settings),
                      ],
                    ),
                  ),
                  if (widget.contact.type == advTypeChat &&
                      connector.supportsCompanionCli)
                    PopupMenuItem(
                      value: 'commandLine',
                      child: Row(
                        children: [
                          const Icon(Icons.terminal, size: 20),
                          const SizedBox(width: 12),
                          Text(context.l10n.companionCli_title),
                        ],
                      ),
                    ),
                  if (_isRoom)
                    PopupMenuItem(
                      value: 'reloadPosts',
                      child: Row(
                        children: [
                          const Icon(Icons.history, size: 20),
                          const SizedBox(width: 12),
                          Text(context.l10n.room_reloadPosts),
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
              );
            },
          ),
        ],
      ),
      body: Consumer<MeshCoreConnector>(
        builder: (context, connector, child) {
          final settingsService = context.watch<AppSettingsService>();
          final messages = _visibleMessages(
            settingsService.isContactBlocked(widget.contact.publicKeyHex),
          );
          return Column(
            children: [
              ?ConnectionStatusBanner.ifDisconnected(context, connector) ??
                  ConnectionStatusBanner.ifSecondApp(context, connector),
              if (_isRoom) ?_buildClockSkewBanner(connector),
              _buildNarrowHashNotice(),
              _buildPinnedBar(messages, connector),
              Expanded(
                child: Stack(
                  children: [
                    messages.isEmpty
                        ? _buildEmptyState()
                        : _messageList(messages, connector),
                    Positioned(
                      bottom: 16,
                      right: 16,
                      child: ValueListenableBuilder<bool>(
                        valueListenable: _atBottom,
                        builder: (context, atBottom, button) => AnimatedScale(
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
              if (_showMentions)
                MentionsOverlay(
                  contacts: _filteredMentionContacts,
                  onSelect: _insertMention,
                  nicknameOf: (c) =>
                      connector.contactNote(c.publicKeyHex)?.pillName,
                ),
              if (_isRoom && _roomRole(connector) == 0)
                _buildReadOnlyBanner(),
              _buildInputBar(connector),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            context.l10n.chat_noMessages,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.chat_sendMessageTo(
              _resolveContact(context.read<MeshCoreConnector>()).name,
            ),
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  List<Message> _visibleMessages(bool contactBlocked) {
    if (!identical(_visibleFrom, _messages) ||
        _visibleBlocked != contactBlocked) {
      _visibleFrom = _messages;
      _visibleBlocked = contactBlocked;
      // Hide CLI plumbing that older versions stored as chat messages.
      final visible = _messages.where((m) => !m.isCli);
      _visible = contactBlocked
          ? visible.where((m) => m.isOutgoing).toList()
          : visible.toList();
    }
    return _visible;
  }

  /// The list, built again only when something its rows show has changed.
  /// The rows hear about settings, text size and theme by themselves.
  Widget _messageList(List<Message> messages, MeshCoreConnector connector) {
    _catchUpClock();
    // A room names its authors from every contact heard, and each advert
    // changes one; a 1:1 chat's rows read only the chat's own contact. That
    // is compared by identity: a Contact equals any other with its key.
    final contact = _resolveContact(connector);
    final key = (
      messages,
      _isRoom ? connector.contactsStamp : null,
      connector.selfName,
      _firstUnreadMessage,
      _flashedMessageId,
      _clockTick,
      DateUtils.dateOnly(DateTime.now()),
      Localizations.localeOf(context),
    );
    if (key != _listKey || !identical(contact, _listContact)) {
      _listKey = key;
      _listContact = contact;
      _list = _buildMessageList(messages, connector);
    }
    return _list!;
  }

  Widget _buildMessageList(
    List<Message> messages,
    MeshCoreConnector connector,
  ) {
    // Reverse messages so newest appear at bottom with reverse: true
    final reversedMessages = messages.reversed.toList();
    _shown = reversedMessages;
    final itemCount = reversedMessages.length;

    // Auto-scroll to bottom if user is already at bottom
    final currentMessageCount = messages.length;
    final newest = messages.isEmpty ? null : messages.last;
    // A row arrived below the old newest. The row count can't tell: a full
    // watched window drops its oldest row for each new one. An old newest
    // that is gone was removed, and what shows now is not new.
    final newRow = newest != null &&
        newest.messageId != _previousNewestId &&
        messages.any((m) => m.messageId == _previousNewestId);
    // A NEW newest row of ours: a room's held-back posts file in above our
    // post, and must not pull a reader who scrolled up back down.
    final justSent = newRow && newest.isOutgoing;
    final grew = currentMessageCount > _previousMessageCount;
    // Auto-scroll if: the user is already at the bottom, OR they just sent
    // the newest message (so their own send always scrolls into view).
    // A page of older rows, one loaded to find a quote's original too, is
    // not a new row to follow: it would cancel a jump to that original.
    if (_pendingReplyId == null &&
        !_olderPage &&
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
    _previousNewestId = newest?.messageId;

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
          Contact contact = _resolveContact(connector);
          final message = reversedMessages[messageIndex];
          Contact? roomAuthor;
          String fourByteHex = '';
          if (contact.type == advTypeRoom) {
            roomAuthor = _resolveContactFrom4Bytes(
              connector,
              message.fourByteRoomContactKey,
            );
            fourByteHex = message.fourByteRoomContactKey.isNotEmpty
                ? pubKeyToHex(message.fourByteRoomContactKey).toUpperCase()
                : "00000000";
            contact = roomAuthor ?? contact;
          }

          return SizeChangedLayoutNotifier(
            child: Builder(
            builder: (context) {
              final textScale = context.select<ChatTextScaleService, double>(
                (service) => service.scale,
              );
              final resolvedContact = _resolveContact(connector);
              final isRoom = resolvedContact.type == advTypeRoom;
              final senderName = isRoom
                  ? (roomAuthor?.name ??
                        context.l10n.chat_unknownAuthor(fourByteHex))
                  : contact.name;
              final isAnnouncement = _isServerPost(message, connector);
              final viaLabel = _viaPath(message, resolvedContact);
              final replyInfo =
                  isRoom ? MessageFacts.of(message.text).reply : null;
              // A post the room server authored (room.post) is an
              // announcement card even without a type keyword.
              final facts = MessageFacts.of(
                replyInfo?.actualMessage ?? message.text,
                announcement: isAnnouncement,
              );
              _rebuildAt(facts.changesAt(message.timestamp));
              final alert = _alerts(_visible, connector)[message.messageId];
              _rebuildAt(alert?.changesAt(DateTime.now()));
              final claimedAt = message.claimedAt;
              if (claimedAt != null) {
                _rebuildAt(DateTimeHelper.nextDay(claimedAt));
              }
              final replyTargetIndex = replyInfo == null
                  ? -1
                  : _findReplyTargetIndex(
                      reversedMessages, index, replyInfo, connector);
              final replyTarget = replyTargetIndex == -1
                  ? null
                  : reversedMessages[replyTargetIndex];
              Widget bubble = _MessageBubble(
                message: message,
                facts: facts,
                senderName: senderName,
                isRoomServer: isRoom,
                replyInfo: replyInfo,
                replyTarget: replyTarget,
                replyTargetIsSelf:
                    replyTarget != null && _isOwnPost(replyTarget, connector),
                onReplyTap: replyTarget == null
                    ? () {
                        // Already looking: a page's arrival retries.
                        if (_pendingReplyId == null) {
                          _findOlderReplyTarget(message.messageId);
                        }
                      }
                    : () => _openReplyTarget(
                          replyTargetIndex,
                          replyTarget.messageId,
                        ),
                viaLabel: viaLabel,
                isAnnouncement: isAnnouncement,
                alert: alert,
                textScale: textScale,
                onTap: () => message.isOutgoing &&
                        message.status == MessageStatus.failed
                    ? _retryMessage(message)
                    : _openMessagePath(message),
                onLongPress: () => _showMessageActions(message, contact,
                    plainText: facts.gifId == null && facts.structured == null),
                onRetryReaction: (msg, emoji) => _sendReaction(msg, emoji),
              );
              if (isRoom && !message.isOutgoing && !PlatformInfo.isDesktop) {
                bubble = SwipeReplyBubble(
                  maxSwipeOffset: 64.0,
                  replySwipeThreshold: 64.0,
                  onReplyTriggered: () => _setReplyingTo(message),
                  // No resolved name, nothing to type into the composer.
                  onMentionTriggered: roomAuthor == null
                      ? null
                      : () => _insertMentionOf(roomAuthor!.name),
                  hintBuilder: ({required mention}) =>
                      SwipeHint(mention: mention),
                  child: bubble,
                );
              }
              if (PlatformInfo.isDesktop) {
                bubble = ContextMenuRegion(
                  onContextMenu: (at) =>
                      _showMessageActions(message, contact, at: at),
                  child: bubble,
                );
              }
              bool showDayMarker = false;
              if (index == reversedMessages.length - 1) {
                showDayMarker = true;
              } else {
                final olderMessage = reversedMessages[index + 1];
                final currentDate = DateTime(message.timestamp.year, message.timestamp.month, message.timestamp.day);
                final olderDate = DateTime(olderMessage.timestamp.year, olderMessage.timestamp.month, olderMessage.timestamp.day);
                if (currentDate != olderDate) {
                  showDayMarker = true;
                }
              }

              Widget currentWidget = bubble;

              if (message.messageId == _flashedMessageId) {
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

              if (_firstUnreadMessage != null && 
                  message.timestamp == _firstUnreadMessage!.timestamp && 
                  message.text == _firstUnreadMessage!.text) {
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

              return currentWidget;
            },
            ),
          );
        },
      ),
      ),
    ),
    ),
    );
  }

  /// Re-asks the room for its recent backlog (the server holds up to 32
  /// posts in memory). The radio's sync cursor can only be rewound by
  /// deleting and re-adding the contact; the login that follows must carry
  /// the password — stock servers ignore the rewind on a blank re-login.
  Future<void> _reloadRoomPosts(MeshCoreConnector connector) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.room_reloadPosts),
            content: Text(l10n.room_reloadPostsExplain),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.common_cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.room_reloadPosts),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !mounted) return;

    final ok = await connector.resetRoomSyncCursor(_resolveContact(connector));
    if (!mounted) return;
    if (!ok) {
      showDismissibleSnackBar(
        context,
        content: Text(l10n.room_reloadFailed),
        backgroundColor: Colors.red,
      );
      return;
    }
    // The login (with the password) is what makes the server re-push.
    await showDialog(
      context: context,
      builder: (context) => RoomLoginDialog(
        room: widget.contact,
        onLogin: (password, isAdmin) {},
      ),
    );
  }

  /// Once per contact: their radio sends 1-byte repeater codes, which
  /// Pathfinder drops, so it can never learn routes to them. Listens on its
  /// own: Pathfinder notifies every few seconds, and this notice is all the
  /// screen shows of it.
  Widget _buildNarrowHashNotice() {
    final key = widget.contact.publicKeyHex;
    return Selector<PathGraphService, bool>(
      selector: (_, pathfinder) => pathfinder.showNarrowNotice(key),
      builder: (context, show, _) {
        if (!show) return const SizedBox.shrink();
        final colorScheme = Theme.of(context).colorScheme;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.only(left: 12, top: 2, bottom: 2),
          color: colorScheme.secondaryContainer,
          child: Row(
            children: [
              Icon(Icons.info_outline,
                  size: 18, color: colorScheme.onSecondaryContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.chat_narrowHashNotice(widget.contact.name),
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.close,
                    size: 18, color: colorScheme.onSecondaryContainer),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () =>
                    context.read<PathGraphService>().dismissNarrowNotice(key),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Amber strip when the room server's clock disagrees with ours by more
  /// than five minutes (its clock stamps every post). Admins get a one-tap
  /// fix; anyone can dismiss it for this visit.
  Widget? _buildClockSkewBanner(MeshCoreConnector connector) {
    if (_clockBannerDismissed) return null;
    final event =
        connector.lastMeasuredRoomLogin(widget.contact.publicKeyHex);
    final serverClock = event?.serverClock;
    if (event == null || serverClock == null) return null;
    // The measurement comes from the last login. After a fix was sent, stay
    // down until a NEWER login re-measures — re-warning from the stale
    // reading made the banner look like the fix never worked.
    final syncSentAt =
        connector.roomClockSyncSentAt(widget.contact.publicKeyHex);
    if (syncSentAt != null && event.at.isBefore(syncSentAt)) return null;
    final skew = serverClock.difference(event.at);
    if (skew.abs() < const Duration(minutes: 5)) return null;
    // The firmware only winds a clock FORWARD: a room running behind is
    // fixable from here, a room running ahead needs its own console.
    final fixable = skew.isNegative;
    final isAdmin = fixable &&
        connector.roomAdminPassword(widget.contact.publicKeyHex) != null;
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: colorScheme.tertiaryContainer,
      child: Row(
        children: [
          Icon(Icons.schedule, size: 18, color: colorScheme.onTertiaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.room_clockOff(skew.abs().inMinutes),
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onTertiaryContainer,
              ),
            ),
          ),
          if (isAdmin)
            TextButton(
              onPressed: () async {
                final timestampSeconds =
                    DateTime.now().millisecondsSinceEpoch ~/ 1000;
                try {
                  await connector.sendFrame(
                    buildSendCliCommandFrame(
                      _resolveContact(connector).publicKey,
                      'clock sync',
                      timestampSeconds: timestampSeconds,
                    ),
                  );
                } catch (_) {}
                connector.markRoomClockSyncSent(widget.contact.publicKeyHex);
                if (mounted) {
                  setState(() => _clockBannerDismissed = true);
                  showDismissibleSnackBar(
                    context,
                    content: Text(context.l10n.room_clockSyncSent),
                  );
                }
              },
              child: Text(context.l10n.room_fixClock),
            ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            color: colorScheme.onTertiaryContainer,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => setState(() => _clockBannerDismissed = true),
          ),
        ],
      ),
    );
  }

  /// Shown above the composer when the last login came back as a guest:
  /// the room relays nothing a guest posts (stock firmware never ACKs it).
  Widget _buildReadOnlyBanner() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: colorScheme.surfaceContainerHigh,
      child: Row(
        children: [
          Icon(
            Icons.visibility_outlined,
            size: 16,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.room_readOnlyNotice,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// For a contact DMs go to as MeshTrax's own packets: whether a text,
  /// packed as one, fits in one. Null for anyone else: the standard limit
  /// on the typed bytes.
  bool Function(String text)? _fitsMeshTrax(MeshCoreConnector connector) {
    if (_isRoom ||
        !connector.canSendMeshTraxDms ||
        !connector.sendsMeshTrax(widget.contact.publicKeyHex)) {
      return null;
    }
    final room = connector.meshTraxDmTextRoomFor(widget.contact);
    return (text) => MeshTraxDmText.pack(text).bytes.length <= room;
  }

  /// DMs to this contact on MeshTrax go as standard DMs: by the user's
  /// choice, or while their MeshTrax is not answering.
  bool _standardNow(MeshCoreConnector connector) =>
      connector.meshTraxStandardByUser(widget.contact.publicKeyHex) ||
      connector.meshTraxNotAnswering(widget.contact.publicKeyHex);

  Widget _buildInputBar(MeshCoreConnector connector) {
    // Reserve room for the reply prefix ("@[Name]\n><snippet>..\n") while a
    // reply is active, so the byte counter and typing limit account for it.
    final baseMaxBytes =
        _isRoom ? maxRoomMessageBytes() : maxContactMessageBytes();
    final reply = _replyingToMessage;
    final replyOverhead = reply == null
        ? 0
        : utf8
              .encode(
                '@[${_replyTargetName(reply, connector)}]\n>'
                '${ChannelMessage.buildReplySnippet(ChannelMessage.parseReply(reply.text)?.actualMessage ?? reply.text, 10)}..\n',
              )
              .length;
    final maxBytes = (baseMaxBytes - replyOverhead).clamp(0, baseMaxBytes);
    final colorScheme = Theme.of(context).colorScheme;
    // Same composer treatment as the channel screen: a soft upward shadow,
    // not the divider line (near-white in dark mode).
    final inputBar = Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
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
                        _sendMessage(connector);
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
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                              fallbackTextColor: colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                              maxSize: 160,
                            ) : Container(
                              height: 60,
                              color: colorScheme.surfaceContainerHighest,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.gif_box, color: colorScheme.onSurface.withValues(alpha: 0.6)),
                                  const SizedBox(width: 8),
                                  Text(
                                    "GIF",
                                    style: TextStyle(
                                      color: colorScheme.onSurface.withValues(alpha: 0.6),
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
                          _sendMessage(connector);
                          return KeyEventResult.handled;
                        }
                      }
                    }
                    return KeyEventResult.ignored;
                  },
                  child: ByteCountedTextField(
                    maxBytes: maxBytes,
                    // To a contact on MeshTrax what may be typed is what a
                    // MeshTrax DM holds, packed: the same number the
                    // counter shows.
                    fits: _fitsMeshTrax(connector),
                    controller: _textController,
                    focusNode: _textFieldFocusNode,
                    textInputAction: TextInputAction.newline,
                    hintText: context.l10n.chat_typeMessage,
                    onSubmitted: (_) => _sendMessage(connector),
                    // A contact on MeshTrax: the bytes left of a MeshTrax
                    // DM as the text is typed, and the way it will go. Not
                    // where every DM goes standard for want of Pathfinder's
                    // list (a version-1 contact with Pathfinder off): the
                    // box takes a standard DM's bytes, and says so.
                    counterBuilder: !_isRoom &&
                            connector.canSendMeshTraxDms &&
                            connector.runsMeshTrax(widget.contact.publicKeyHex) &&
                            (connector.sendsMeshTrax(
                                    widget.contact.publicKeyHex) ||
                                _standardNow(connector))
                        ? (context, text, counter) => MeshTraxDmCounter(
                              text: text,
                              room: connector.meshTraxDmTextRoomFor(widget.contact),
                              standard: counter,
                              // The user's choice, or theirs not answering.
                              standardByUser: _standardNow(connector),
                              onToggle: () => connector.setMeshTraxStandard(
                                  widget.contact.publicKeyHex,
                                  !_standardNow(connector)),
                            )
                        : null,
                    encoder:
                        connector.isContactSmazEnabled(
                          widget.contact.publicKeyHex,
                        )
                        ? (text) => connector.prepareContactOutboundText(
                            widget.contact,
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
            onSend: () => _sendMessage(connector),
            sendTooltip: context.l10n.chat_sendMessageTo(
              _resolveContact(connector).name,
            ),
          ),
        ],
      ),
    );
    // One bottom inset under the whole composer, so the tray opens right
    // under the input row and stays above the system navigation bar.
    return ColoredBox(
      color: colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (reply != null)
              Builder(
                builder: (context) {
                  final textScale =
                      context.select<ChatTextScaleService, double>(
                    (service) => service.scale,
                  );
                  return _buildReplyBanner(reply, connector, textScale);
                },
              ),
            PasteConversionBar(
              controller: _textController,
              onReplace: _insertComposerText,
            ),
            inputBar,
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              child: _trayOpen
                  ? _buildAttachTray(connector, maxBytes)
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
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

  /// [maxBytes]: what the message box has left, after any reply's quote.
  Widget _buildAttachTray(MeshCoreConnector connector, int maxBytes) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final isAdmin = _isRoom && _roomRole(connector) == 3;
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
          onTap: () =>
              _runTile(() => StructuredMessageDialogs.sos(context, connector)),
        ),
        AttachTile(
          icon: Icons.event,
          label: l10n.tray_event,
          onTap: () => _runTile(() => StructuredMessageDialogs.event(context)),
        ),
        if (!_isRoom)
          AttachTile(
            icon: Icons.campaign,
            label: l10n.tray_notice,
            onTap: () =>
                _runTile(() => StructuredMessageDialogs.notice(context)),
          )
        else if (isAdmin)
          AttachTile(
            icon: Icons.campaign,
            label: l10n.structured_announcement,
            onTap: () {
              setState(() => _trayOpen = false);
              showDialog(
                context: context,
                builder: (_) => RoomAnnouncementDialog(room: widget.contact),
              );
            },
          ),
        AttachTile(
          icon: Icons.draw,
          label: l10n.tray_drawing,
          onTap: () => _runTile(
            () => DrawingComposeScreen.open(
              context,
              // A DM past this gets fewer send attempts.
              maxBytes: maxBytes > maxTextBytesForLateAttempt
                  ? maxTextBytesForLateAttempt
                  : maxBytes,
            ),
          ),
        ),
      ],
    );
  }

  /// SOS, events, notices and (rooms) the newest server post, pinned above
  /// the list until dismissed or over. Only the newest 200 messages are
  /// read, and only again when they, the contacts or the dismissals change;
  /// the bar drops an entry that runs out by itself.
  Widget _buildPinnedBar(List<Message> messages, MeshCoreConnector connector) {
    return Consumer<UiViewStateService>(
      builder: (context, uiState, _) {
        final chatId = widget.contact.publicKeyHex;
        final dismissed = uiState.dismissedPins(chatId);
        _catchUpSoon();
        final key = (
          messages,
          // Only a room's pins read contacts (which posts the server made).
          _isRoom ? connector.contactsStamp : null,
          _clockTick,
          DateUtils.dateOnly(DateTime.now()),
        );
        if (key == _pinsKey && setEquals(dismissed, _pinsDismissed)) {
          return _pins;
        }
        _pinsKey = key;
        _pinsDismissed = dismissed;
        final total = messages.length;
        final start = total > 200 ? total - 200 : 0;
        final alerts = _alerts(messages, connector);
        final candidates = <PinCandidate>[
          for (var i = start; i < total; i++)
            PinCandidate(
              id: messages[i].messageId,
              text: messages[i].text,
              timestamp: messages[i].timestamp,
              index: total - 1 - i,
              serverAuthored: _isServerPost(messages[i], connector),
              alert: alerts[messages[i].messageId],
            ),
        ];
        final entries = PinnedMessagesBar.compute(
          candidates: candidates,
          dismissed: dismissed,
          isRoom: _isRoom,
        );
        // The bar drops an entry that runs out; the next one in line comes
        // in only when the pins are worked out again.
        _rebuildAt(PinnedMessagesBar.nextChange(entries));
        return _pins = entries.isEmpty
            ? const SizedBox.shrink()
            : PinnedMessagesBar(
                entries: entries,
                onTap: (e) => _scrollToIndex(e.index),
                onDismiss: (e) => uiState.dismissPin(chatId, e.id),
              );
      },
    );
  }

  Widget _buildReplyBanner(
    Message reply,
    MeshCoreConnector connector,
    double textScale,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final previewColor = colorScheme.onPrimaryContainer.withValues(alpha: 0.8);
    final previewSource =
        ChannelMessage.parseReply(reply.text)?.actualMessage ?? reply.text;
    final gifId = GifHelper.parseGif(previewSource);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        border: Border(
          bottom: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.reply, size: 18, color: colorScheme.onPrimaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n
                      .chat_replyingTo(_replyTargetName(reply, connector)),
                  style: TextStyle(
                    fontSize: 12 * textScale,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                if (gifId != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.gif_box, size: 14, color: previewColor),
                      const SizedBox(width: 4),
                      Text(
                        'GIF',
                        style: TextStyle(
                          fontSize: 11 * textScale,
                          color: previewColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    MarkdownHelper.toPlainText(
                      previewSource,
                      formatting: context
                          .read<AppSettingsService>()
                          .settings
                          .showTextFormatting,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11 * textScale,
                      color: previewColor,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: _cancelReply,
            color: colorScheme.onPrimaryContainer,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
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



  Future<void> _sendMessage(MeshCoreConnector connector) async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    if (!connector.isConnected) {
      // The connector drops sends silently while disconnected; the user has
      // to hear about it, and their text has to stay in the box.
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_notConnected),
      );
      return;
    }

    final now = DateTime.now();
    if (_lastTextSendAt != null &&
        now.difference(_lastTextSendAt!) < const Duration(seconds: 1)) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_sendCooldown),
      );
      return;
    }
    _lastTextSendAt = now;

    final contact = _resolveContact(connector);
    if (!await _onTheRadio(connector, contact) || !mounted) return;
    final maxBytes = _isRoom ? maxRoomMessageBytes() : maxContactMessageBytes();

    final fitsMeshTrax = _fitsMeshTrax(connector);
    bool fits(String candidate) {
      if (fitsMeshTrax?.call(candidate) ?? false) return true;
      final outbound = connector.prepareContactOutboundText(contact, candidate);
      return utf8.encode(outbound).length <= maxBytes;
    }

    String sendText = text;
    final replyTarget = _replyingToMessage;
    if (_isRoom && replyTarget != null) {
      // Build a compatible "@[Name]\n><snippet>..\n<text>" reply, shrinking
      // the snippet to fit the byte budget. Quoting a reply quotes its body,
      // not its own reply header.
      final built = ChannelMessage.buildReplyWireText(
        targetName: _replyTargetName(replyTarget, connector),
        quoteText: ChannelMessage.parseReply(replyTarget.text)?.actualMessage ??
            replyTarget.text,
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
      sendText = built;
    } else if (!fits(sendText)) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_messageTooLong(maxBytes)),
      );
      return;
    }

    // Adding a contact back takes a moment; keep what was typed meanwhile.
    if (_textController.text.trim() == text) _textController.clear();
    if (_replyingToMessage != null) _cancelReply();
    _textFieldFocusNode.requestFocus();
    connector.sendMessage(contact, sendText);
  }

  void _showFullPathDialog(BuildContext context, List<int> pathBytes, int hashSize) {
    if (pathBytes.isEmpty) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_pathDetailsNotAvailable),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final connector = context.read<MeshCoreConnector>();
    final allContacts = connector.allContacts;

    final formattedPath = PathHelper.formatPathHex(pathBytes, stride: hashSize);
    final resolvedNames = PathHelper.resolvePathNames(pathBytes, allContacts, stride: hashSize);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Expanded(child: Text(context.l10n.chat_fullPath)),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: context.l10n.common_close,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(formattedPath),
            const SizedBox(height: 8),
            SelectableText(
              resolvedNames,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _resolveContactIndex = -1;

  Contact _resolveContact(MeshCoreConnector connector) {
    if (_resolveContactIndex >= 0 &&
        _resolveContactIndex < connector.contacts.length &&
        connector.contacts[_resolveContactIndex].publicKeyHex ==
            widget.contact.publicKeyHex) {
      return connector.contacts[_resolveContactIndex];
    }
    _resolveContactIndex = connector.contacts.indexWhere(
      (c) => c.publicKeyHex == widget.contact.publicKeyHex,
    );
    if (_resolveContactIndex == -1) {
      return widget.contact;
    }
    return connector.contacts[_resolveContactIndex];
  }

  /// A post the room server authored (room.post): an announcement card,
  /// and the only post that pins or updates an alert there. The radio names
  /// a room post's author by the first 4 bytes of their key only, so this
  /// matches those 4 bytes, not the whole key.
  bool _isServerPost(Message message, MeshCoreConnector connector) =>
      _isRoom &&
      !message.isOutgoing &&
      _resolveContactFrom4Bytes(connector, message.fourByteRoomContactKey)
              ?.publicKeyHex ==
          _resolveContact(connector).publicKeyHex;

  /// What each alert's and weather report's other copies make of it,
  /// worked out once per list (and, in a room, per set of contacts, which
  /// say whose posts are the server's).
  Map<String, AlertState> _alerts(
    List<Message> messages,
    MeshCoreConnector connector,
  ) {
    final key = (messages, _isRoom ? connector.contactsStamp : null);
    if (key != _alertsKey) {
      _alertsKey = key;
      _alertStates = WeatherAlerts.resolve(
        _isRoom ? AlertChat.room : AlertChat.direct,
        messages.map(
          (m) => AlertCopy(
            messageId: m.messageId,
            text: m.text,
            timestamp: m.timestamp,
            isOutgoing: m.isOutgoing,
            serverPost: _isServerPost(m, connector),
          ),
        ),
      );
    }
    return _alertStates;
  }

  Object? _alertsKey;
  Map<String, AlertState> _alertStates = const {};

  /// Resolves a room post's 4-byte author prefix to a contact, or null when
  /// no advert from the author has been heard. A match on the room's own key
  /// is genuine — the room server authors its system posts.
  /// Discovered contacts count too: the post author doesn't have to be an
  /// active device contact for us to know their name.
  Contact? _resolveContactFrom4Bytes(
    MeshCoreConnector connector,
    Uint8List key4Bytes,
  ) =>
      connector.contactByKeyPrefix4(key4Bytes);

  String _currentPathLabel(Contact contact, MeshCoreConnector connector) {
    // Check if user has set a path override
    if (contact.pathOverride != null) {
      if (contact.pathOverride! < 0) return context.l10n.chat_floodForced;
      if (contact.pathOverride == 0) return context.l10n.chat_directForced;
      // Derive hop count from bytes when available — pathOverride int
      // may be stale if it was stored as a raw byte count by older code.
      if (contact.pathOverrideBytes != null &&
          contact.pathOverrideBytes!.isNotEmpty) {
        final hopCount = PathHelper.getHopCount(
          contact.pathOverrideBytes!,
          stride: contact.overrideHashSize(connector.pathHashByteWidth),
        );
        if (hopCount == 0) return context.l10n.chat_directForced;
        return context.l10n.chat_hopsForced(hopCount);
      }
      return context.l10n.chat_hopsForced(contact.pathOverride!);
    }

    // Use device's path — prefer trimmed byte count over raw pathLength
    // because pathLength may reflect a padded buffer full of trailing zeros.
    final effectivePath = contact.pathOverrideBytes ?? contact.path;
    if (effectivePath.isNotEmpty) {
      final hopCount = PathHelper.getHopCount(effectivePath, stride: contact.pathHashSize);
      if (hopCount == 0) return context.l10n.chat_direct;
      return context.l10n.chat_hopsCount(hopCount);
    }

    if (contact.pathLength < 0) return context.l10n.chat_floodAuto;
    if (contact.pathLength == 0) return context.l10n.chat_direct;
    return context.l10n.chat_hopsCount(contact.pathLength);
  }

  void _showContactSettings(BuildContext context) {
    final connector = Provider.of<MeshCoreConnector>(context, listen: false);
    connector.ensureContactSmazSettingLoaded(widget.contact.publicKeyHex);
    // The live row: widget.contact keeps the flags this chat opened with,
    // so the switches came up stale and Close wrote them back (owner,
    // 2026-10-26: permissions "not saving").
    final contact = _resolveContact(connector);
    bool smazEnabled = connector.isContactSmazEnabled(contact.publicKeyHex);
    final telemetryBefore = telemetryGrantsOf(contact);
    var telemetry = telemetryBefore;
    final showRemoteCli =
        contact.type == advTypeChat && connector.supportsCompanionCli;
    bool remoteCliAllowed = contact.remoteCliAllowed;
    // Saved however it closes: Close, a tap outside or Back.
    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(context.l10n.contact_settings),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (contact.hasLocation) ...[
                  _buildInfoRow(
                    context.l10n.chat_location,
                    '${contact.latitude?.toStringAsFixed(4)}, ${contact.longitude?.toStringAsFixed(4)}',
                  ),
                  const Divider(height: 8),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.channels_smazCompression),
                  subtitle: Text(context.l10n.chat_compressOutgoingMessages),
                  value: smazEnabled,
                  onChanged: (value) {
                    connector.setContactSmazEnabled(
                      contact.publicKeyHex,
                      value,
                    );
                    setDialogState(() => smazEnabled = value);
                  },
                ),
                const Divider(height: 8),
                ...telemetrySwitchTiles(
                  context,
                  connector: connector,
                  contactName: contact.name,
                  grants: telemetry,
                  onChanged: (next) => setDialogState(() => telemetry = next),
                  contentPadding: EdgeInsets.zero,
                ),
                if (showRemoteCli) ...[
                  const Divider(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.contact_remoteCli),
                    subtitle: Text(context.l10n.contact_remoteCliSubtitle),
                    value: remoteCliAllowed,
                    onChanged: (value) async {
                      if (value &&
                          !await _confirmRemoteCli(context, contact.name)) {
                        return;
                      }
                      setDialogState(() => remoteCliAllowed = value);
                    },
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.common_close),
            ),
          ],
        ),
      ),
    ).whenComplete(
      () => unawaited(saveTelemetryGrants(
        connector,
        contact,
        before: telemetryBefore,
        after: telemetry,
        remoteCli:
            showRemoteCli && remoteCliAllowed != contact.remoteCliAllowed
            ? remoteCliAllowed
            : null,
      )),
    );
  }

  Future<bool> _confirmRemoteCli(BuildContext context, String name) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: Text(l10n.contact_remoteCliWarningTitle(name)),
        content: Text(l10n.contact_remoteCliWarning(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.contact_remoteCliAllow),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: TextStyle(color: Colors.grey[600])),
          ),
          Expanded(child: SelectableText(value)),
        ],
      ),
    );
  }

  void _openChat(BuildContext context, Contact contact) {
    // Check if this is a repeater
    context.read<MeshCoreConnector>().markContactRead(contact.publicKeyHex);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ChatScreen(contact: contact)),
    );
  }

  void _openMessagePath(Message message) {
    final connector = context.read<MeshCoreConnector>();
    final fourByteHex = pubKeyToHex(message.fourByteRoomContactKey).toUpperCase();
    final String senderName;
    if (message.isOutgoing) {
      senderName = connector.selfName ?? context.l10n.chat_me;
    } else if (_resolveContact(connector).type == advTypeRoom) {
      final author =
          _resolveContactFrom4Bytes(connector, message.fourByteRoomContactKey);
      senderName =
          author?.name ?? context.l10n.chat_unknownAuthor(fourByteHex);
    } else {
      senderName = _resolveContact(connector).name;
    }
    final pathMessage = ChannelMessage(
      senderKey: null,
      senderName: senderName,
      text: message.text,
      timestamp: message.timestamp,
      isOutgoing: message.isOutgoing,
      status: ChannelMessageStatus.sent,
      repeatCount: 0,
      pathLength: message.pathLength,
      // An incoming row's bytes are its own path only when read from its
      // packet; older rows hold a copy of our route to the sender.
      pathBytes: message.isOutgoing || message.pathFromPacket
          ? message.pathBytes
          : Uint8List(0),
      pathHashSize:
          message.pathHashSize ?? _resolveContact(connector).pathHashSize,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        // An incoming row's bytes are its packet's path, sender first, as a
        // channel packet's are; an outgoing row's are our route, ours first.
        builder: (context) => ChannelMessagePathScreen(
          message: pathMessage,
          channelMessage: !message.isOutgoing,
          passingCopyHopsLeft: message.passingCopyHopsLeft,
        ),
      ),
    );
  }

  /// Same format as the channel screen: raw hop prefixes, not resolved
  /// names ("AA,3F"). Incoming: only the packet's own path, never a copy of
  /// our route to the sender. Null when none is known.
  String? _viaPath(Message message, Contact chatContact) {
    if (message.pathBytes.isEmpty ||
        !(message.isOutgoing || message.pathFromPacket)) {
      return null;
    }
    final hexPath = PathHelper.formatPathHex(
      message.pathBytes,
      stride: message.pathHashSize ?? chatContact.pathHashSize,
    );
    return hexPath.isEmpty ? null : hexPath;
  }

  /// The message's actions: a sheet after a long-press, a menu at [at]
  /// after a right-click on desktop. [plainText]: the bubble shows text,
  /// not a card or a GIF.
  void _showMessageActions(Message message, Contact contact,
      {Offset? at, bool plainText = false}) {
    final l10n = context.l10n;
    final chatContact = _resolveContact(context.read<MeshCoreConnector>());
    final viaPath =
        message.isOutgoing ? null : _viaPath(message, chatContact);
    final isRoom = chatContact.type == advTypeRoom;
    // In a room, [contact] is the resolved post author; it falls back to the
    // room itself when the author is unknown or the room authored the post.
    final isRoomItself =
        isRoom && contact.publicKeyHex == chatContact.publicKeyHex;
    final connector = context.read<MeshCoreConnector>();
    showMessageActions(
      context,
      position: at,
      header: SheetHeader(
        color: Theme.of(context).colorScheme.primary,
        icon: Icons.chat_bubble_outline,
        name: message.isOutgoing ? connector.selfName ?? '' : contact.name,
        facts: [
          MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay.fromDateTime(message.timestamp),
          ),
        ],
      ),
      [
      // Can't react to your own messages
      if (!message.isOutgoing)
        MessageAction(Icons.add_reaction_outlined, l10n.chat_addReaction,
            () => _showEmojiPicker(message)),
      if (isRoom)
        MessageAction(Icons.reply, l10n.chat_reply, () {
          _setReplyingTo(message);
          _textFieldFocusNode.requestFocus();
        }),
      if (isRoom && !message.isOutgoing && !isRoomItself)
        MessageAction(Icons.alternate_email, l10n.chat_mention,
            () => _insertMentionOf(contact.name)),
      if (PlatformInfo.isDesktop)
        MessageAction(
            Icons.route, l10n.chat_path, () => _openMessagePath(message)),
      MessageAction(
          Icons.copy, l10n.common_copy, () => _copyMessageText(message.text)),
      // A room post's path is the room's push to us, not its author's.
      if (viaPath != null)
        copyPathAction(
          context,
          isRoom ? chatContact.name : contact.name,
          viaPath,
        ),
      // A desktop bubble is selectable itself.
      if (plainText && !PlatformInfo.isDesktop)
        MessageAction(Icons.select_all, l10n.chat_selectText,
            () => showSelectTextDialog(context, message.text)),
      if (message.isOutgoing && message.status == MessageStatus.failed)
        MessageAction(
            Icons.refresh, l10n.common_retry, () => _retryMessage(message)),
      if (!message.isOutgoing &&
          isRoom &&
          !isRoomItself &&
          contact.type == advTypeChat)
        MessageAction(Icons.chat, l10n.contacts_openChat,
            () => _openChat(context, contact)),
      if (!message.isOutgoing) ...[
        MessageAction(
          Icons.flag_outlined,
          l10n.photo_report,
          () => ReportHelper.reportMessage(
            context,
            sender: contact.name,
            text: message.text,
            timestamp: message.timestamp,
          ),
        ),
        // Blocking a room post whose author is the room (or unknown)
        // would block the room itself and silence every member.
        if (!isRoomItself)
          MessageAction(Icons.block, l10n.photo_block(contact.name), () async {
            await context
                .read<AppSettingsService>()
                .blockContact(contact.publicKeyHex);
            if (mounted) {
              showDismissibleSnackBar(
                context,
                content: Text(l10n.photo_blockedSender(contact.name)),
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

  void _copyMessageText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.chat_messageCopied),
    );
  }

  Future<void> _deleteMessage(Message message) async {
    await context.read<MeshCoreConnector>().deleteMessage(
      message,
      byUser: true,
    );
    if (!mounted) return;
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.chat_messageDeleted),
    );
  }

  /// Opened from a notification, after the radio overwrote this contact:
  /// the radio can only send to one it holds, so it is added back first.
  /// False when it could not be, or is being already.
  Future<bool> _onTheRadio(MeshCoreConnector connector, Contact contact) async {
    if (!connector.wasDroppedByRadio(contact)) return true;
    if (_addingContactBack) return false;
    _addingContactBack = true;
    final added = await connector.importDiscoveredContact(contact);
    _addingContactBack = false;
    if (!mounted) return false;
    if (!added) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.contacts_contactImportFailed),
      );
    }
    return added;
  }

  Future<void> _retryMessage(Message message) async {
    final connector = Provider.of<MeshCoreConnector>(context, listen: false);
    final contact = _resolveContact(connector);
    // The failed bubble is replaced by the new send, on the usual ladder:
    // a flood for every try sent four floods in a row to a contact Pathfinder
    // had routes to (owner, 2026-12-18: no new floods).
    final override = contact.pathOverride;
    // Away from the radio the send would go nowhere, and the failed DM is
    // all that is left of the text: it stays until the radio is back.
    if (!connector.isConnected) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_notConnected),
      );
      return;
    }
    // Kept after a retry that went: its bubble goes when the list next
    // comes, and a tap before then would send it twice.
    if (!_retrying.add(message.messageId)) return;
    try {
      if (!await _onTheRadio(connector, contact)) {
        _retrying.remove(message.messageId);
        return;
      }
      // Sent first, and the failed row deleted only while the link is still
      // up: a drop in between leaves two rows, never none.
      await connector.sendMessage(contact, message.text);
      if (connector.isConnected) {
        await connector.deleteMessage(message);
      } else {
        // Kept, so it can be tried again once the radio is back.
        _retrying.remove(message.messageId);
      }
    } catch (_) {
      _retrying.remove(message.messageId);
      rethrow;
    }
    if (!mounted) return;
    showDismissibleSnackBar(
      context,
      content: Text(override != null && override >= 0
          ? context.l10n.chat_resendingByRoute
          : context.l10n.chat_resending),
    );
  }

  void _showEmojiPicker(Message message) {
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

  void _sendReaction(Message message, String emoji) {
    final connector = context.read<MeshCoreConnector>();
    // MeshCore One dialect: the SHA hash names the target on every client,
    // so unlike the legacy r: format there is no sender field and no fixed
    // emoji table — any emoji goes.
    connector.sendMessage(
      _resolveContact(connector),
      MeshCoreConnector.contactReactionText(
        message,
        emoji,
        // Rooms have many voices: name the author so the reaction reads
        // "@[author]👍" on every client, decoded or not.
        targetSender: _isRoom ? _replyTargetName(message, connector) : null,
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Message message;

  /// What the shown body says: the reply's own text in a reply.
  final MessageFacts facts;
  final String senderName;
  final bool isRoomServer;
  /// Parsed reply markup (rooms only): the bubble shows a quote box and the
  /// reply body instead of the raw wire text.
  final ReplyInfo? replyInfo;

  /// The quoted post when it is loaded on screen: the quote shows its full
  /// body and tapping it scrolls there. Null falls back to the wire snippet.
  final Message? replyTarget;
  final bool replyTargetIsSelf;
  final VoidCallback? onReplyTap;

  /// Hex hop prefixes for this message's path (channel-screen format),
  /// shown under the body when message tracing is on — outgoing: the route
  /// the send used; incoming: the repeaters its own packet passed, when the
  /// radio's raw log held it.
  final String? viaLabel;

  /// Post authored by the room server itself (room.post / system post),
  /// shown as an announcement card.
  final bool isAnnouncement;

  /// An alert's, a notice's with `id=` or a weather report's updates,
  /// cancel and end.
  final AlertState? alert;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final void Function(Message message, String emoji)? onRetryReaction;
  final double textScale;

  const _MessageBubble({
    required this.message,
    required this.facts,
    required this.senderName,
    required this.isRoomServer,
    required this.textScale,
    this.replyInfo,
    this.replyTarget,
    this.replyTargetIsSelf = false,
    this.onReplyTap,
    this.viaLabel,
    this.isAnnouncement = false,
    this.alert,
    this.onTap,
    this.onLongPress,
    this.onRetryReaction,
  });

  @override
  Widget build(BuildContext context) {
    // A stored MeshCore One reaction is one whose target message we don't
    // hold. It stays an ordinary bubble — same sender header, avatar and
    // timestamp as any message — but shows "{emoji}@[{target}]" instead of
    // the raw hash line, with a reaction icon marking what it is. If the
    // target arrives later the connector lands the reaction on it and
    // deletes this row.
    final orphanReaction = MessageFacts.of(message.text).reaction;
    final settingsService = context.watch<AppSettingsService>();
    final renderGifs =
        context.select<UiViewStateService, bool>((s) => s.renderGifs);
    final youTube = context.select<UiViewStateService, bool>(
      (s) => s.youTubeThumbnails,
    )
        ? facts.youTube
        : null;
    final enableTracing = settingsService.settings.enableMessageTracing;
    final isOutgoing = message.isOutgoing;
    final colorScheme = Theme.of(context).colorScheme;

    final gifId = facts.gifId;
    final structured = facts.structured;
    // A card hides the text around it: the mentions it was sent with go
    // above it. A reply's quote already names who it is for.
    final mentions = structured == null || replyInfo != null
        ? ''
        : StructuredMessage.leadingMentions(message.text);
    final isFailed = message.status == MessageStatus.failed;
    final warmLight = ChatColors.isLight(context);
    // Same palette as the channel chat screen: warm ChatColors in light
    // mode, primaryContainer/surfaceContainerHighest in dark.
    final bubbleColor = isFailed
        ? colorScheme.errorContainer
        : warmLight
            ? (isOutgoing ? ChatColors.outgoingBubble : ChatColors.incomingBubble)
            : (isOutgoing
                  ? colorScheme.primaryContainer
                  : colorScheme.surfaceContainerHighest);
    final textColor = isFailed
        ? colorScheme.onErrorContainer
        : warmLight
            ? ChatColors.bubbleText
            : colorScheme.onSurface;
    // An unresolved reaction shows what it reacted with and to — never the
    // Crockford hash line, which means nothing to a reader.
    final cleanDisplayText = orphanReaction != null
        ? (orphanReaction.targetSender != null
                ? '@[${orphanReaction.targetSender}]'
                : '') +
            orphanReaction.emoji
        : facts.withoutGif;

    final isJumboEmoji = facts.emojiOnly;
    // A GIF or a YouTube picture fills its bubble but for a thin edge; the
    // text around it keeps its own room.
    final framed = gifId != null || youTube != null;
    // A picture's bubble is the picture's width: a long path wraps under
    // it. With GIFs turned off a GIF is a small chip, in a text's bubble.
    Widget pictureWidth(Widget column) =>
        framed && (gifId == null || renderGifs)
        ? IntrinsicWidth(child: column)
        : column;
    final formatting = context.select<AppSettingsService, bool>(
      (s) => s.settings.showTextFormatting,
    );
    final displayBubbleColor = isJumboEmoji ? Colors.transparent : bubbleColor;
    final displayTextColor = isJumboEmoji ? colorScheme.onSurface : textColor;
    final displayMetaColor = structured != null
        ? StructuredPalette.of(context, structured).muted
        : displayTextColor.withValues(alpha: 0.7);
    // Grey like the observer ear: MeshTrax opened this from a copy the
    // radio dropped, picked out of the air while it still had hops to go.
    final pickedUp = isOutgoing || message.passingCopyHopsLeft == null
        ? null
        : Icon(
            Symbols.airwave,
            size: 12,
            color: Colors.grey[600],
            semanticLabel: context.l10n
                .channelPath_pickedUpOnItsWay(message.passingCopyHopsLeft!),
          );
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
            message: context.l10n.chat_reactionTargetMissing(senderName),
            triggerMode: TooltipTriggerMode.longPress,
            padding: const EdgeInsets.all(8),
            child: Icon(
              Icons.add_reaction_outlined,
              size: 15 * textScale,
              color: displayMetaColor,
            ),
          ),
        ),
      ],
      if (!enableTracing && isOutgoing) ...[
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: MessageStatusIcon(
            isAcked: message.status == MessageStatus.delivered,
            isFailed: message.status == MessageStatus.failed,
          ),
        ),
      ],
      if (!enableTracing && pickedUp != null) ...[
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: pickedUp,
        ),
      ],
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: isOutgoing
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          // A right-click or a long press on desktop: ContextMenuRegion
          // around the bubble, for a press on the text too.
          GestureDetector(
            onTap: onTap,
            onLongPress: PlatformInfo.isDesktop ? null : onLongPress,
            child: Row(
              mainAxisAlignment: isOutgoing
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isOutgoing) ...[
                  _buildAvatar(senderName, colorScheme),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Container(
                    padding: structured != null
                        ? const EdgeInsets.fromLTRB(14, 12, 14, 10)
                        : framed
                            ? const EdgeInsets.all(4)
                            : isJumboEmoji
                                ? EdgeInsets.zero
                                : const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                    constraints: BoxConstraints(
                      // A table gets a card's room too.
                      maxWidth:
                          structured != null ||
                              (facts.hasTable && formatting)
                          ? StructuredMessageCard.maxBubbleWidth(context)
                          : MediaQuery.sizeOf(context).width * 0.65,
                    ),
                    decoration: structured != null
                        ? StructuredMessageCard.bubbleDecoration(
                            context,
                            structured,
                            failed: isFailed,
                            sentAt: message.timestamp,
                            greyed: alert?.greyAt(DateTime.now()) ?? false,
                          )
                        : BoxDecoration(
                            color: displayBubbleColor,
                            borderRadius: BorderRadius.circular(16),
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
                                    senderName,
                                    style: TextStyle(
                                      fontSize: 12 * textScale,
                                      fontWeight: FontWeight.bold,
                                      color: settingsService
                                              .settings.senderNameColors
                                          ? _getColorForName(senderName)
                                          : colorScheme.primary,
                                    ),
                                  ),
                                ),
                                // Heard with zero hops: our radio heard
                                // theirs, no repeater in between.
                                if (message.pathLength == 0) ...[
                                  const SizedBox(width: 6),
                                  _buildDirectPill(context),
                                ],
                              ],
                            ),
                          )),
                          if (gifId == null) const SizedBox(height: 4),
                        ],
                        if (replyInfo != null) ...[
                          WrapsToBubble(
                            child: _buildReplyQuote(
                              context,
                              replyInfo!,
                              colorScheme,
                              renderGifs,
                            ),
                          ),
                        ],
                        if (structured != null) ...[
                          if (mentions.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: MessageText(
                                onTap: onTap,
                                text: mentions,
                                style: TextStyle(
                                  color: displayTextColor,
                                  fontSize: bodyFontSize * textScale,
                                ),
                              ),
                            ),
                          StructuredMessageCard(
                            message: structured,
                            textScale: textScale,
                            sentAt: message.timestamp,
                            isOutgoing: isOutgoing,
                            // A room's own post is nobody's position.
                            senderName: isAnnouncement ? null : senderName,
                            alert: alert,
                          ),
                        ] else if (gifId != null)
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: renderGifs ? GifMessage(
                                  url:
                                      'https://media.giphy.com/media/$gifId/giphy.gif',
                                  backgroundColor: Colors.transparent,
                                  fallbackTextColor: textColor.withValues(
                                    alpha: 0.7,
                                  ),
                                ) : Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: displayBubbleColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.gif_box, color: displayTextColor.withValues(alpha: 0.7)),
                                      const SizedBox(width: 8),
                                      Text(
                                        "GIF",
                                        style: TextStyle(
                                          color: displayTextColor.withValues(alpha: 0.7),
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
                                      color: bubbleColor,
                                      borderRadius: const BorderRadius.only(
                                        bottomLeft: Radius.circular(10),
                                        topRight: Radius.circular(12),
                                      ),
                                    ),
                                    child: MessageStatusIcon(
                                      isAcked:
                                          message.status == MessageStatus.delivered,
                                      isFailed:
                                          message.status ==
                                          MessageStatus.failed,
                                    ),
                                  ),
                                ),
                            ],
                          )
                        else ...[
                          if (youTube == null || bodyText.isNotEmpty)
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
                                                fontSize:
                                                    bodyFontSize * textScale,
                                              ),
                                            ),
                                          )
                                        : MessageText(
                                            onTap: onTap,
                                            text: bodyText,
                                            style: TextStyle(
                                              color: displayTextColor,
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
                                color: displayTextColor,
                                fontSize: bodyFontSize * textScale,
                              ),
                              textInset: 8,
                              trailing: lineEnd,
                            ),
                        ],
                        // Held by the radio past a failed read: it stands
                        // where it got here, with the time its sender claimed.
                        if (!isOutgoing && message.claimedAt != null)
                          WrapsToBubble(child: Padding(
                            padding: EdgeInsets.only(
                              top: 4,
                              left: framed ? 8 : 0,
                              right: framed ? 8 : 0,
                            ),
                            child: Text(
                              context.l10n.chat_sentByItsClock(
                                DateTimeHelper.timeWithDay(
                                  context,
                                  message.claimedAt!,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 10,
                                color: displayMetaColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )),
                        if (enableTracing &&
                            viaLabel != null &&
                            structured == null) ...[
                          const SizedBox(height: 4),
                          WrapsToBubble(child: Padding(
                            padding: framed
                                ? const EdgeInsets.symmetric(horizontal: 8)
                                : EdgeInsets.zero,
                            child: Text(
                              '${context.l10n.chat_via(PathHelper.wrapBetweenHops(viaLabel!))}'
                              '\u00A0(${PathHelper.hopsIn(viaLabel!)})',
                              style: TextStyle(
                                fontSize: 11,
                                color: displayMetaColor,
                              ),
                            ),
                          )),
                        ],
                        if (isOutgoing) ...[
                          WrapsToBubble(child: Builder(
                            builder: (context) {
                              final line = _deliveryStatus(
                                context,
                                detailed: enableTracing,
                              );
                              if (line == null) return const SizedBox.shrink();
                              final style = TextStyle(
                                fontSize: 10,
                                color: displayMetaColor,
                                fontWeight: FontWeight.w500,
                              );
                              // A Pathfinder route is marked by the amber
                              // path icon, just before the route kind (or
                              // the trip time when the kind isn't shown).
                              final mark =
                                  message.routeSource == RouteSource.graph
                                      ? line.indexOf(enableTracing
                                          ? _routeKind(context)
                                          : _tripSecs)
                                      : -1;
                              return Padding(
                                padding: EdgeInsets.only(
                                  top: 4,
                                  left: framed ? 8 : 0,
                                  right: framed ? 8 : 0,
                                ),
                                child: mark < 0
                                    ? Text(line, style: style)
                                    : Text.rich(
                                        TextSpan(
                                          style: style,
                                          children: [
                                            TextSpan(
                                                text: line.substring(0, mark)),
                                            WidgetSpan(
                                              alignment:
                                                  PlaceholderAlignment.middle,
                                              child: Icon(
                                                RoutingIcon.icon,
                                                size: 12,
                                                color: RoutingIcon
                                                    .pathfinderColor(context),
                                              ),
                                            ),
                                            TextSpan(
                                                text:
                                                    ' ${line.substring(mark)}'),
                                          ],
                                        ),
                                      ),
                              );
                            },
                          )),
                        ],
                        if (structured != null &&
                            (enableTracing ||
                                isOutgoing ||
                                StructuredCardFooter.showsAlways(structured)))
                          StructuredCardFooter(
                            message: structured,
                            time: enableTracing
                                ? DateTimeHelper.time(context, message.timestamp)
                                : null,
                            path: enableTracing ? viaLabel : null,
                            extra: [
                              if (enableTracing && !isOutgoing) ...[
                                ?_receivedKindLabel(context),
                                if (message.tripTimeMs != null &&
                                    message.status == MessageStatus.delivered)
                                  '${(message.tripTimeMs! / 1000).toStringAsFixed(1)}s',
                              ],
                            ],
                            status: !isOutgoing
                                ? pickedUp
                                : enableTracing
                                    ? _buildStatusIcon(displayMetaColor)
                                    : MessageStatusIcon(
                                        isAcked: message.status ==
                                            MessageStatus.delivered,
                                        isFailed: isFailed,
                                      ),
                          )
                        else if (enableTracing) ...[
                          const SizedBox(height: 4),
                          WrapsToBubble(child: Padding(
                            padding: framed
                                ? const EdgeInsets.only(
                                    left: 8,
                                    right: 8,
                                    bottom: 4,
                                  )
                                : EdgeInsets.zero,
                            child: Wrap(
                              spacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  DateTimeHelper.time(context, message.timestamp),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: displayMetaColor,
                                  ),
                                ),
                                if (!isOutgoing &&
                                    _receivedKindLabel(context) != null)
                                  Text(
                                    '· ${_receivedKindLabel(context)!}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: displayMetaColor,
                                    ),
                                  ),
                                ?pickedUp,
                                if (isOutgoing) ...[
                                  const SizedBox(width: 4),
                                  _buildStatusIcon(displayMetaColor),
                                ],
                                if (!isOutgoing &&
                                    message.tripTimeMs != null &&
                                    message.status ==
                                        MessageStatus.delivered) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.speed,
                                    size: 10,
                                    color: isOutgoing
                                        ? displayMetaColor
                                        : Colors.green[700],
                                  ),
                                  Text(
                                    '${(message.tripTimeMs! / 1000).toStringAsFixed(1)}s',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: isOutgoing
                                          ? displayMetaColor
                                          : Colors.green[700],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          )),
                        ],
                      ],
                    )),
                  ),
                ),
              ],
            ),
          ),
          if (message.reactions.isNotEmpty)
            // Chips ride up over the bubble's bottom edge, as in most
            // messaging apps, instead of floating below it.
            Transform.translate(
              offset: const Offset(0, -kReactionOverlap),
              child: Padding(
                padding: EdgeInsets.only(left: isOutgoing ? 0 : 48),
                child: _buildReactionsDisplay(context, message, colorScheme),
              ),
            ),
          if (isOutgoing && message.viaMeshTrax != null)
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 4),
              child: SentWayMark(meshTrax: message.viaMeshTrax!),
            ),
        ],
      ),
    );
  }

  Widget _buildReactionsDisplay(
    BuildContext context,
    Message message,
    ColorScheme colorScheme,
  ) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: message.reactions.entries.map((entry) {
        final emoji = entry.key;
        final count = entry.value;
        final status = message.reactionStatuses[emoji];
        final isPending =
            status == MessageStatus.pending || status == MessageStatus.sent;
        final isFailed = status == MessageStatus.failed;

        return GestureDetector(
          onTap: isFailed && onRetryReaction != null
              ? () => onRetryReaction!(message, emoji)
              : () => showReactionDetails(
                  context,
                  reactions: message.reactions,
                  senders: message.reactionSenders,
                  initialEmoji: emoji,
                ),
          child: Opacity(
            opacity: isPending ? 0.5 : 1.0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: isFailed
                    ? colorScheme.errorContainer
                    : colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isFailed
                      ? colorScheme.error
                      : colorScheme.outline.withValues(alpha: 0.3),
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
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                  if (isPending) ...[
                    const SizedBox(width: 2),
                    SizedBox(
                      width: 8,
                      height: 8,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                  if (isFailed) ...[
                    const SizedBox(width: 2),
                    Icon(Icons.replay, size: 10, color: colorScheme.error),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Compact quote box above a reply's body — same shape as the channel
  /// screen's reply preview. With a resolved [replyTarget] it shows the
  /// original's full body (GIF thumbnail / location label for those) and
  /// taps scroll to it; otherwise only the wire snippet, not tappable.
  Widget _buildReplyQuote(
    BuildContext context,
    ReplyInfo reply,
    ColorScheme colorScheme,
    bool renderGifs,
  ) {
    final warmLight = ChatColors.isLight(context);
    final connector = context.read<MeshCoreConnector>();
    final isOwnNode =
        replyTargetIsSelf || reply.mentionedNode == connector.selfName;
    final settings = context.read<AppSettingsService>().settings;
    final senderNameColors = settings.senderNameColors;
    final headerColor = isOwnNode
        ? colorScheme.secondary
        : senderNameColors
            ? _getColorForName(reply.mentionedNode)
            : warmLight
                ? ChatColors.quoteBorder
                : colorScheme.onSecondaryContainer;
    final snippetColor = (warmLight
            ? ChatColors.bubbleText
            : colorScheme.onSecondaryContainer)
        .withValues(alpha: 0.7);

    final target = replyTarget;
    final quoteText = target == null
        ? (reply.snippet.isEmpty ? '' : '${reply.snippet}..')
        : (MessageFacts.of(target.text).reply?.actualMessage ?? target.text);
    final quoted = target == null ? null : MessageFacts.of(quoteText);
    final gifId = quoted?.gifId;
    final structured = quoted?.quoteCard;

    Widget? preview;
    if (gifId != null) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: renderGifs
            ? GifMessage(
                url: 'https://media.giphy.com/media/$gifId/giphy.gif',
                backgroundColor: colorScheme.surfaceContainerHighest,
                fallbackTextColor: snippetColor,
                maxSize: 80,
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.gif_box, size: 14, color: snippetColor),
                  const SizedBox(width: 4),
                  Text(
                    'GIF',
                    style: TextStyle(
                      fontSize: 12 * textScale,
                      color: snippetColor,
                    ),
                  ),
                ],
              ),
      );
    } else if (structured != null) {
      preview = Row(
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
                formatting: settings.showTextFormatting,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12 * textScale, color: snippetColor),
            ),
          ),
        ],
      );
    } else if (quoteText.isNotEmpty) {
      preview = Text(
        MarkdownHelper.toPlainText(
          quoteText,
          formatting: settings.showTextFormatting,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12 * textScale,
          color: snippetColor,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    // Always takes its own tap, or it would fall through to the bubble's path
    // screen. The width floor keeps a short quote big enough for a thumb.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onReplyTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Container(
        constraints: const BoxConstraints(minWidth: 160),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: warmLight
              ? ChatColors.quoteBackground
              : colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(8),
          border: Border(
            left: BorderSide(
              color: warmLight ? ChatColors.quoteBorder : colorScheme.secondary,
              width: 3,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.chat_replyTo(reply.mentionedNode),
              style: TextStyle(
                fontSize: 11 * textScale,
                fontWeight: FontWeight.bold,
                color: headerColor,
              ),
            ),
            if (preview != null) ...[
              const SizedBox(height: 2),
              preview,
            ],
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildAvatar(String senderName, ColorScheme colorScheme) {
    final initial = _getFirstCharacterOrEmoji(senderName);
    final color = _getColorForName(senderName);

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

  Color _getColorForName(String name) {
    // Generate a consistent color based on the name hash
    final hash = name.hashCode;
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.pink,
      Colors.teal,
      Colors.indigo,
      Colors.cyan,
      Colors.amber,
      Colors.deepOrange,
    ];

    return colors[hash.abs() % colors.length];
  }

  /// One line that says where the send is in the attempt ladder. Delivered
  /// and failed always show; the in-flight detail only with tracing on.
  /// How a received packet reached us, from the hop count it reported:
  /// "route (N hops)". Zero hops wears the Direct pill by the sender name
  /// instead; null when the frame didn't say (older stored rows).
  String? _receivedKindLabel(BuildContext context) {
    final hops = message.pathLength;
    if (hops == null || hops <= 0) return null;
    return context.l10n.chat_kindRoute(hops);
  }

  /// Same pill as the channel screen: this copy of the message was heard
  /// with zero hops — our radio heard theirs, no repeater in between.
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

  String _routeKind(BuildContext context) {
    final l10n = context.l10n;
    final hops = message.pathLength;
    if (hops == null || hops < 0) return l10n.chat_kindFlood;
    if (hops == 0) return l10n.chat_kindDirect;
    return l10n.chat_kindRoute(hops);
  }

  String get _tripSecs =>
      ((message.tripTimeMs ?? 0) / 1000).toStringAsFixed(1);

  String? _deliveryStatus(BuildContext context, {required bool detailed}) {
    final l10n = context.l10n;
    final m = message;
    String kind() => _routeKind(context);
    final secs = _tripSecs;
    switch (m.status) {
      case MessageStatus.delivered:
        if (!detailed) return l10n.chat_statusDeliveredShort(secs);
        if (m.deliveredLate) return l10n.chat_statusDeliveredLate(kind(), secs);
        if (m.retryCount > 0) {
          return l10n.chat_statusDeliveredAttempt(m.retryCount + 1, kind(), secs);
        }
        return l10n.chat_statusDelivered(kind(), secs);
      case MessageStatus.failed:
        return detailed
            ? l10n.chat_statusFailed(m.retryCount + 1)
            : l10n.chat_statusFailedShort;
      case MessageStatus.pending:
      case MessageStatus.sent:
        // Waiting for a repeater says nothing, only the wait icon: "No
        // repeater heard you" confused people standing next to theirs
        // (owner, 2026-11-21).
        if (m.waitingForRepeater || !detailed) return null;
        // Selected, not read: the list is no longer rebuilt on every
        // notify, and the queue moves without the row changing.
        if (context.select<MessageRetryService, bool>(
          (s) => s.isQueued(m.messageId),
        )) {
          return l10n.chat_statusQueued;
        }
        if (m.retryCount > 0) {
          final max = context.read<AppSettingsService>().settings.maxMessageRetries;
          return l10n.chat_statusRetrying(m.retryCount + 1, max, kind());
        }
        return l10n.chat_statusSending(kind());
    }
  }

  Widget _buildStatusIcon(Color color) {
    IconData icon;
    switch (message.status) {
      case MessageStatus.pending:
        icon = Icons.access_time;
        break;
      case MessageStatus.sent:
        icon = Icons.schedule;
        break;
      case MessageStatus.delivered:
        icon = Icons.check;
        break;
      case MessageStatus.failed:
        icon = Icons.error_outline;
        break;
    }

    return Icon(icon, size: 12, color: color);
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
