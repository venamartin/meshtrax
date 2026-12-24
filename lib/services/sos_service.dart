import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/structured_message.dart';
import '../l10n/app_localizations.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../storage/prefs_manager.dart';
import 'notification_service.dart';

/// What the SOS dialog asks for in a channel.
class SosRequest {
  final SosMessage message;

  /// A copy to Public with the first message, never with the repeats.
  final bool alsoPublic;

  /// Repeats carry the radio's latest position. False when the user typed
  /// or picked a position over the radio's own: the repeats keep theirs.
  final bool followRadio;

  const SosRequest({
    required this.message,
    this.alsoPublic = false,
    this.followRadio = true,
  });
}

enum SosPhase {
  /// Sent, and sent again on its schedule.
  active,

  /// Restored after the app was closed for longer than
  /// [SosService.resumeWithin]: nothing goes out until the user says so.
  stopped,

  /// Cancelled; the cancel goes out once the radio is connected.
  cancelling,
}

/// The user's own SOS, while it lasts.
@immutable
class ActiveSos {
  final String channelIdKey;
  final String channelName;

  /// The row it was first sent from, and sent again from; null until the
  /// first message went out (the radio was not connected).
  final String? messageId;

  /// The copy that went to Public with the first message, if any.
  final String? publicIdKey;
  final String? publicMessageId;
  final bool alsoPublic;

  final String text;
  final String? note;
  final bool followRadio;

  /// The position last sent.
  final LatLng position;
  final DateTime startedAt;
  final DateTime? lastSentAt;
  final SosPhase phase;

  /// Who answered it, in the order their first reply came.
  final List<String> gotIt;

  const ActiveSos({
    required this.channelIdKey,
    required this.channelName,
    this.messageId,
    this.publicIdKey,
    this.publicMessageId,
    this.alsoPublic = false,
    required this.text,
    this.note,
    this.followRadio = true,
    required this.position,
    required this.startedAt,
    this.lastSentAt,
    this.phase = SosPhase.active,
    this.gotIt = const [],
  });

  SosMessage message([LatLng? at]) =>
      SosMessage(position: at ?? position, text: text, note: note);

  /// How it stands, in one line: on the Chats and Map screens, and in the
  /// notification shade.
  String status(AppLocalizations l10n, String Function(DateTime t) time) =>
      switch (phase) {
        SosPhase.active => switch (lastSentAt) {
          final last? => l10n.sos_activeLastSent(time(last)),
          null => l10n.sos_activeWaiting,
        },
        SosPhase.stopped => l10n.sos_stoppedSendAgain,
        SosPhase.cancelling => l10n.sos_cancelledWaiting,
      };

  ActiveSos copyWith({
    String? messageId,
    String? publicIdKey,
    String? publicMessageId,
    String? text,
    String? note,
    bool? followRadio,
    LatLng? position,
    DateTime? lastSentAt,
    SosPhase? phase,
    List<String>? gotIt,
  }) => ActiveSos(
    channelIdKey: channelIdKey,
    channelName: channelName,
    messageId: messageId ?? this.messageId,
    publicIdKey: publicIdKey ?? this.publicIdKey,
    publicMessageId: publicMessageId ?? this.publicMessageId,
    alsoPublic: alsoPublic,
    text: text ?? this.text,
    note: note ?? this.note,
    followRadio: followRadio ?? this.followRadio,
    position: position ?? this.position,
    startedAt: startedAt,
    lastSentAt: lastSentAt ?? this.lastSentAt,
    phase: phase ?? this.phase,
    gotIt: gotIt ?? this.gotIt,
  );

  Map<String, Object?> toJson() => {
    'channelIdKey': channelIdKey,
    'channelName': channelName,
    'messageId': messageId,
    'publicIdKey': publicIdKey,
    'publicMessageId': publicMessageId,
    'alsoPublic': alsoPublic,
    'text': text,
    'note': note,
    'followRadio': followRadio,
    'lat': position.latitude,
    'lon': position.longitude,
    'startedAt': startedAt.millisecondsSinceEpoch,
    'lastSentAt': lastSentAt?.millisecondsSinceEpoch,
    'phase': phase.name,
    'gotIt': gotIt,
  };

  static ActiveSos? fromJson(Map<String, Object?> json) {
    try {
      DateTime? time(Object? ms) =>
          ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
      return ActiveSos(
        channelIdKey: json['channelIdKey'] as String,
        channelName: json['channelName'] as String? ?? '',
        messageId: json['messageId'] as String?,
        publicIdKey: json['publicIdKey'] as String?,
        publicMessageId: json['publicMessageId'] as String?,
        alsoPublic: json['alsoPublic'] as bool? ?? false,
        text: json['text'] as String? ?? '',
        note: json['note'] as String?,
        followRadio: json['followRadio'] as bool? ?? true,
        position: LatLng(
          (json['lat'] as num).toDouble(),
          (json['lon'] as num).toDouble(),
        ),
        startedAt: time(json['startedAt'])!,
        lastSentAt: time(json['lastSentAt']),
        phase: SosPhase.values.byName(json['phase'] as String? ?? 'active'),
        gotIt: (json['gotIt'] as List<Object?>? ?? const [])
            .whereType<String>()
            .toList(),
      );
    } catch (_) {
      return null;
    }
  }
}

/// The user's own SOS in a channel: sent, then sent again every
/// [firstInterval] with the radio's latest position until cancelled, every
/// [slowInterval] once someone answered it. It lives here, not in a
/// screen, so leaving the chat never stops it, and is saved, so an app the
/// phone closed picks it up again ([restore]).
class SosService extends ChangeNotifier {
  SosService(this._connector, {DateTime Function()? now})
    : _now = now ?? DateTime.now {
    addListener(_showInShade);
  }

  final MeshCoreConnector _connector;
  final DateTime Function() _now;

  static const firstInterval = Duration(minutes: 2);
  static const slowInterval = Duration(minutes: 5);

  /// After a restart, an SOS last sent longer ago than this waits for the
  /// user instead of going out again by itself: it may be a test left on,
  /// or long over.
  static const resumeWithin = Duration(minutes: 30);

  static const _tickEvery = Duration(seconds: 5);
  static const _prefsKey = 'active_sos';
  static const _pendingKey = 'sos_pending_cancels';

  ActiveSos? _sos;
  Timer? _ticker;
  bool _busy = false;
  bool _viewingPosition = false;
  final Map<String, StreamSubscription<List<ChannelMessage>>> _watches = {};
  final Map<String, List<String>> _answers = {};

  /// The chats a cancel already went to, so a retry skips them.
  final Set<String> _cancelSent = {};

  /// Cancels of an SOS a new one replaced, each (chat, the row it went
  /// from), still to go: saved, and sent once the radio is there, so the
  /// new SOS never drops them.
  final List<(String, String)> _pendingCancels = [];

  ActiveSos? get current => _sos;

  bool activeIn(String channelIdKey) =>
      _sos != null &&
      _sos!.channelIdKey == channelIdKey &&
      _sos!.phase != SosPhase.cancelling;

  Duration get interval =>
      _sos == null || _sos!.gotIt.isEmpty ? firstInterval : slowInterval;

  /// When the next repeat is due, or null when none is.
  DateTime? get nextSendAt {
    final sos = _sos;
    if (sos == null || sos.phase != SosPhase.active) return null;
    final last = sos.lastSentAt;
    return last == null ? _now() : last.add(interval);
  }

  /// Picks up an SOS saved by an earlier run of the app.
  Future<void> restore() async {
    final pending = PrefsManager.instance.getString(_pendingKey);
    if (pending != null) {
      try {
        _pendingCancels.addAll([
          for (final e in jsonDecode(pending) as List)
            ((e as List)[0] as String, e[1] as String),
        ]);
      } catch (_) {
        await PrefsManager.instance.remove(_pendingKey);
      }
      if (_pendingCancels.isNotEmpty) _run();
    }
    final raw = PrefsManager.instance.getString(_prefsKey);
    if (raw == null) return;
    final saved = ActiveSos.fromJson(jsonDecode(raw) as Map<String, Object?>);
    if (saved == null) {
      await PrefsManager.instance.remove(_prefsKey);
      return;
    }
    final last = saved.lastSentAt ?? saved.startedAt;
    final stale = _now().difference(last) > resumeWithin;
    _sos = saved.phase == SosPhase.active && stale
        ? saved.copyWith(phase: SosPhase.stopped)
        : saved;
    _run();
    notifyListeners();
  }

  /// Starts an SOS in [channel]. An SOS already active there takes the new
  /// words and goes out again now; one in another chat is cancelled first.
  /// In Public it only goes once ([sendOnce]).
  Future<void> start(Channel channel, SosRequest request) async {
    if (channel.isPublicChannel) {
      await sendOnce(channel, request);
      return;
    }
    final old = _sos;
    if (old != null &&
        old.channelIdKey == channel.idKey &&
        old.phase != SosPhase.cancelling) {
      _sos = old.copyWith(
        text: request.message.text,
        note: request.message.note ?? '',
        followRadio: request.followRadio,
        position: request.message.position,
        phase: SosPhase.active,
      );
      await _save();
      _run();
      notifyListeners();
      await _repeat(now: true);
      return;
    }
    if (old != null) _retire(old);
    // Set at once, nothing awaited before: the old one's cancels go first
    // all the same ([_sendFirst] waits for them). Its cancels are saved
    // before the new SOS overwrites the old one's save.
    _sos = ActiveSos(
      channelIdKey: channel.idKey,
      channelName: channel.displayName,
      alsoPublic: request.alsoPublic && !channel.isPublicChannel,
      text: request.message.text,
      note: request.message.note,
      followRadio: request.followRadio,
      position: request.message.position,
      startedAt: _now(),
    );
    _answers.clear();
    await _savePending();
    await _save();
    _run();
    notifyListeners();
    await _sendFirst();
  }

  /// An SOS in Public goes once, like any message there (Martin,
  /// 2026-11-17): it is not repeated, saved or cancelled, and an SOS active
  /// in another channel carries on untouched. False when it was not sent
  /// (the radio not connected).
  Future<bool> sendOnce(Channel channel, SosRequest request) async {
    // A cancel owed there goes first: one after it would grey this one on
    // every phone that hears both. A send under way ends first.
    for (var i = 0; i < 100 && _busy; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await _sendCancelsOwedTo(channel);
    return await _connector.sendChannelMessage(
          channel,
          request.message.toWire(),
        ) !=
        null;
  }

  /// Takes back an SOS that went once (in Public): "SOS cancelled" once,
  /// and my card there greys. False when it was not sent (the radio not
  /// connected).
  Future<bool> cancelOnce(Channel channel, ChannelMessage sos) async {
    final id = await _connector.sendChannelMessage(
      channel,
      SosMessage.cancelText,
    );
    if (id == null) return false;
    await _connector.markSosCancelled(channel, sos.messageId);
    return true;
  }

  /// Sends a stopped SOS again, and keeps sending it.
  Future<void> resume() async {
    final sos = _sos;
    if (sos == null || sos.phase != SosPhase.stopped) return;
    _sos = sos.copyWith(phase: SosPhase.active);
    await _save();
    _run();
    notifyListeners();
    await _repeat(now: true);
  }

  /// [old], replaced by a new SOS in another chat: its cancel goes into
  /// [_pendingCancels] for every chat it went to, and goes now if it can.
  void _retire(ActiveSos old) {
    if (old.messageId case final id?) {
      if (!_cancelSent.contains(old.channelIdKey)) {
        _pendingCancels.add((old.channelIdKey, id));
      }
    }
    if ((old.publicIdKey, old.publicMessageId) case (final k?, final id?)) {
      if (!_cancelSent.contains(k)) _pendingCancels.add((k, id));
    }
    _cancelSent.clear();
    for (final sub in _watches.values) {
      unawaited(sub.cancel());
    }
    _watches.clear();
  }

  /// Every cancel owed to [channel], from [_pendingCancels] and from the
  /// SOS being cancelled. Each is taken off once it went, so none goes
  /// twice; one the radio would not take stays owed.
  Future<void> _sendCancelsOwedTo(Channel channel) async {
    if (!_connector.isConnected || _busy) return;
    final key = channel.idKey;
    final sos = _sos;
    final current = sos != null &&
            sos.phase == SosPhase.cancelling &&
            !_cancelSent.contains(key)
        ? (sos.channelIdKey == key
              ? sos.messageId
              : sos.publicIdKey == key
              ? sos.publicMessageId
              : null)
        : null;
    final owed = [
      for (final e in _pendingCancels)
        if (e.$1 == key) e,
      if (current != null) (key, current),
    ];
    if (owed.isEmpty) return;
    _busy = true;
    try {
      for (final entry in owed) {
        final id = await _connector.sendChannelMessage(
          channel,
          SosMessage.cancelText,
        );
        if (id == null) return;
        await _connector.markSosCancelled(channel, entry.$2);
        if (entry.$2 == current && _same(sos!, _sos)) {
          _cancelSent.add(key);
        } else {
          _pendingCancels.remove(entry);
          await _savePending();
        }
      }
    } finally {
      _busy = false;
    }
  }

  /// Whether the chat [idKey] names is gone from the radio for sure: its
  /// channels read whole, and none of them it. Right after a connect, or
  /// while they are read again, the list is not yet the radio's.
  bool _gone(String idKey) =>
      _connector.channelsVerified &&
      !_connector.isSyncingChannels &&
      _channel(idKey) == null;

  /// Sends what [_pendingCancels] holds, in order, while the radio takes
  /// them. A chat that is gone has nothing to take back.
  Future<void> _sendPendingCancels() async {
    if (_pendingCancels.isEmpty || _busy || !_connector.isConnected) return;
    _busy = true;
    try {
      while (_pendingCancels.isNotEmpty) {
        final entry = _pendingCancels.first;
        final (idKey, messageId) = entry;
        final channel = _channel(idKey);
        if (channel != null) {
          final id = await _connector.sendChannelMessage(
            channel,
            SosMessage.cancelText,
          );
          if (id == null) return;
          await _connector.markSosCancelled(channel, messageId);
        } else if (!_gone(idKey)) {
          return;
        }
        _pendingCancels.remove(entry);
        await _savePending();
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _savePending() async {
    if (_pendingCancels.isEmpty) {
      await PrefsManager.instance.remove(_pendingKey);
      return;
    }
    await PrefsManager.instance.setString(
      _pendingKey,
      jsonEncode([for (final (k, id) in _pendingCancels) [k, id]]),
    );
  }

  /// Stops the repeats and tells everyone it got to: [SosMessage.cancelText]
  /// in its chat, and in Public too when a copy went there. Waits for the
  /// radio when it is not connected.
  Future<void> cancel() async {
    final sos = _sos;
    if (sos == null) return;
    _sos = sos.copyWith(phase: SosPhase.cancelling);
    await _save();
    notifyListeners();
    await _sendCancel();
  }

  /// A receiver's Got it: a reply to [sos] using the app's reply format.
  /// False when it was not handed to the radio (not connected): the alert
  /// then stays, as nothing went. Handed over, the alert stops at once,
  /// even mid-sound, before the radio waits for a quiet channel to send.
  Future<bool> sendGotIt(Channel channel, ChannelMessage sos) async {
    if (!_connector.isConnected) return false;
    final maxBytes = _connector.channelMessageMaxBytes(channel);
    final wire = ChannelMessage.buildReplyWireText(
      targetName: sos.senderName,
      quoteText: sos.text,
      body: SosMessage.gotItText,
      fits: (candidate) =>
          utf8
              .encode(
                _connector.prepareChannelOutboundText(channel.index, candidate),
              )
              .length <=
          maxBytes,
    );
    if (wire == null) return false;
    unawaited(NotificationService().cancelSos(channel.idKey, sos.senderName));
    final id = await _connector.sendChannelMessage(
      channel,
      wire,
      replyTarget: sos,
    );
    return id != null;
  }

  /// The Got it on an SOS notification: card [messageId] in [channel],
  /// unless it is mine or was cancelled since.
  Future<void> gotItFor(Channel channel, String messageId) async {
    final rows = await _connector.loadChannelMessagesFor(channel);
    final sos = rows.where((m) => m.messageId == messageId).firstOrNull;
    if (sos == null || sos.isOutgoing || sos.sosCancelledAt != null) return;
    await sendGotIt(channel, sos);
  }

  /// Who answered the SOS rows [ids] among [rows]: the senders of replies
  /// to them, mine left out, each once.
  static List<String> answeredBy(
    Iterable<ChannelMessage> rows,
    Set<String> ids,
  ) {
    final names = <String>[];
    for (final m in rows) {
      if (m.isOutgoing || !ids.contains(m.replyToMessageId)) continue;
      if (!names.contains(m.senderName)) names.add(m.senderName);
    }
    return names;
  }

  /// Who replied to each message among [rows], by the id replied to, me
  /// as well: what a card shows.
  static Map<String, List<String>> repliesTo(Iterable<ChannelMessage> rows) {
    final out = <String, List<String>>{};
    for (final m in rows) {
      final target = m.replyToMessageId;
      if (target == null) continue;
      final names = out.putIfAbsent(target, () => []);
      if (!names.contains(m.senderName)) names.add(m.senderName);
    }
    return out;
  }

  @override
  void dispose() {
    _stop();
    unawaited(NotificationService().cancelMySos());
    super.dispose();
  }

  // -------------------------------------------------------------------

  /// Every change shows in the notification shade too, while it lasts.
  void _showInShade() {
    final sos = _sos;
    final shade = NotificationService();
    if (sos == null) {
      unawaited(shade.cancelMySos());
      return;
    }
    unawaited(
      shade.showMySos(
        sos.status,
        chat: sos.channelName,
        channelIndex: _channel(sos.channelIdKey)?.index,
      ),
    );
  }

  void _run() {
    _ticker ??= Timer.periodic(_tickEvery, (_) => unawaited(_tick()));
    final sos = _sos;
    final want = sos != null && sos.phase == SosPhase.active;
    if (want && !_viewingPosition) {
      _connector.addSelfPositionViewer();
      _viewingPosition = true;
    } else if (!want && _viewingPosition) {
      _connector.removeSelfPositionViewer();
      _viewingPosition = false;
    }
    _watchAnswers();
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
    if (_viewingPosition) {
      _connector.removeSelfPositionViewer();
      _viewingPosition = false;
    }
    for (final sub in _watches.values) {
      unawaited(sub.cancel());
    }
    _watches.clear();
  }

  Channel? _channel(String? idKey) {
    if (idKey == null) return null;
    for (final c in _connector.channels) {
      if (c.idKey == idKey) return c;
    }
    return null;
  }

  Future<void> _tick() async {
    await _sendPendingCancels();
    final sos = _sos;
    if (sos == null) {
      if (_pendingCancels.isEmpty) _stop();
      return;
    }
    _watchAnswers();
    switch (sos.phase) {
      case SosPhase.cancelling:
        await _sendCancel();
      case SosPhase.active:
        if (sos.messageId == null) {
          await _sendFirst();
        } else {
          await _repeat();
        }
      case SosPhase.stopped:
        break;
    }
  }

  Future<void> _sendFirst() async {
    // The cancels of an SOS it replaced go first: one after it in the
    // same chat would grey it on every phone that hears both.
    await _sendPendingCancels();
    if (_pendingCancels.isNotEmpty) return;
    final sos = _sos;
    if (sos == null || sos.messageId != null || _busy) return;
    final channel = _channel(sos.channelIdKey);
    if (channel == null || !_connector.isConnected) return;
    _busy = true;
    try {
      final position = _position(sos);
      final wire = sos.message(position).toWire();
      final id = await _connector.sendChannelMessage(channel, wire);
      if (id == null) return;
      // Replaced while it was handed to the radio: it went all the same,
      // so it is taken back as the one it replaced is.
      if (!_same(sos, _sos)) {
        _pendingCancels.add((channel.idKey, id));
        await _savePending();
        return;
      }
      var next = _sos!.copyWith(
        messageId: id,
        position: position,
        lastSentAt: _now(),
      );
      final public = sos.alsoPublic
          ? _connector.channels.where((c) => c.isPublicChannel).firstOrNull
          : null;
      if (public != null) {
        final publicId = await _connector.sendChannelMessage(public, wire);
        if (!_same(sos, _sos)) {
          _pendingCancels.addAll([
            (channel.idKey, id),
            if (publicId != null) (public.idKey, publicId),
          ]);
          await _savePending();
          return;
        }
        if (publicId != null) {
          next = next.copyWith(
            publicIdKey: public.idKey,
            publicMessageId: publicId,
          );
        }
      }
      _sos = next;
      await _save();
      _watchAnswers();
      notifyListeners();
    } finally {
      _busy = false;
    }
  }

  Future<void> _repeat({bool now = false}) async {
    final sos = _sos;
    if (sos == null || sos.phase != SosPhase.active || _busy) return;
    final id = sos.messageId;
    if (id == null) return _sendFirst();
    final due = nextSendAt;
    if (!now && due != null && _now().isBefore(due)) return;
    final channel = _channel(sos.channelIdKey);
    if (channel == null) return;
    _busy = true;
    try {
      final position = _position(sos);
      final sent = await _connector.repeatChannelMessage(
        channel,
        id,
        sos.message(position).toWire(),
      );
      if (!sent || !_same(sos, _sos) || _sos?.phase != SosPhase.active) {
        return;
      }
      _sos = _sos!.copyWith(position: position, lastSentAt: _now());
      await _save();
      notifyListeners();
    } finally {
      _busy = false;
    }
  }

  Future<void> _sendCancel() async {
    final sos = _sos;
    if (sos == null || sos.phase != SosPhase.cancelling || _busy) return;
    if (sos.messageId == null) {
      // Nothing went out: nothing to take back.
      await _clear();
      return;
    }
    if (!_connector.isConnected) return;
    final targets = {
      sos.channelIdKey: sos.messageId!,
      if (sos.publicIdKey != null && sos.publicMessageId != null)
        sos.publicIdKey!: sos.publicMessageId!,
    };
    _busy = true;
    try {
      for (final MapEntry(key: idKey, value: messageId) in targets.entries) {
        if (_cancelSent.contains(idKey)) continue;
        final channel = _channel(idKey);
        if (channel == null) {
          // A chat gone for sure has nothing to take back: done there, or
          // it would wait for good. One not read yet is waited for.
          if (!_gone(idKey)) return;
          _cancelSent.add(idKey);
          continue;
        }
        final id = await _connector.sendChannelMessage(
          channel,
          SosMessage.cancelText,
        );
        if (id == null) return;
        await _connector.markSosCancelled(channel, messageId);
        // Replaced while it went ([_retire] put it with the cancels owed):
        // it went, so it is owed no more, and the new SOS stays.
        if (!_same(sos, _sos)) {
          _pendingCancels.remove((idKey, messageId));
          await _savePending();
          return;
        }
        _cancelSent.add(idKey);
      }
      if (!_same(sos, _sos)) return;
      await _clear();
    } finally {
      _busy = false;
    }
  }

  Future<void> _clear() async {
    _sos = null;
    _answers.clear();
    _cancelSent.clear();
    _stop();
    // Cancels of an SOS replaced before still wait for the radio.
    if (_pendingCancels.isNotEmpty) _run();
    await PrefsManager.instance.remove(_prefsKey);
    notifyListeners();
  }

  /// Whether [b] is still the SOS [a] was: the same chat, started at the
  /// same moment.
  static bool _same(ActiveSos a, ActiveSos? b) =>
      b != null && b.startedAt == a.startedAt && b.channelIdKey == a.channelIdKey;

  LatLng _position(ActiveSos sos) {
    final lat = _connector.selfLatitude;
    final lon = _connector.selfLongitude;
    if (sos.followRadio && _connector.hasValidLocation(lat, lon)) {
      return LatLng(lat!, lon!);
    }
    return sos.position;
  }

  /// Follows the chats the SOS went to for replies to it.
  void _watchAnswers() {
    final sos = _sos;
    if (sos == null) return;
    final wanted = {
      if (sos.messageId != null) sos.channelIdKey,
      if (sos.publicMessageId != null) sos.publicIdKey!,
    };
    for (final key in wanted) {
      if (_watches.containsKey(key)) continue;
      final channel = _channel(key);
      if (channel == null) continue;
      _watches[key] = _connector
          .watchChannelMessages(channel, limit: 200)
          .listen((rows) => _onRows(key, rows));
    }
  }

  void _onRows(String idKey, List<ChannelMessage> rows) {
    final sos = _sos;
    if (sos == null) return;
    final ids = {?sos.messageId, ?sos.publicMessageId};
    _answers[idKey] = answeredBy(rows, ids);
    final names = <String>[...sos.gotIt];
    for (final list in _answers.values) {
      for (final name in list) {
        if (!names.contains(name)) names.add(name);
      }
    }
    if (listEquals(names, sos.gotIt)) return;
    _sos = sos.copyWith(gotIt: names);
    unawaited(_save());
    notifyListeners();
  }

  Future<void> _save() async {
    final sos = _sos;
    if (sos == null) {
      await PrefsManager.instance.remove(_prefsKey);
      return;
    }
    await PrefsManager.instance.setString(_prefsKey, jsonEncode(sos.toJson()));
  }
}
