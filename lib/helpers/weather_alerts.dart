import 'message_facts.dart';
import 'structured_message.dart';

/// Which kind of chat a message list is: who may update or cancel an alert
/// there (docs/message-format.md, "Weather alerts and reports").
enum AlertChat { channel, direct, room }

/// One loaded message, as [WeatherAlerts.resolve] reads it.
class AlertCopy {
  final String messageId;
  final String text;

  /// The stored time, after the check of sender clocks.
  final DateTime timestamp;
  final bool isOutgoing;

  /// A channel's sender; null elsewhere.
  final String? senderName;

  /// Rooms: the room server's own post (room.post).
  final bool serverPost;

  const AlertCopy({
    required this.messageId,
    required this.text,
    required this.timestamp,
    this.isOutgoing = false,
    this.senderName,
    this.serverPost = false,
  });
}

/// What the other copies of an alert, a notice with `id=` or a weather
/// report make of one copy.
class AlertState {
  /// The copy that pins, while [until] is ahead.
  final bool pins;

  /// When it stops pinning and greys: an alert's expiry capped at 48 hours
  /// after it was sent, a plain notice's expiry, a report's stale time.
  final DateTime? until;

  /// When this copy was sent: a report's sun or moon goes by it.
  final DateTime sentAt;

  /// A newer copy replaced this one then.
  final DateTime? updatedAt;

  /// A cancel from a sender that counts ended the alert then.
  final DateTime? cancelledAt;

  /// Channels: the name a cancel or a weakening update came from, which
  /// can't be verified; [unverifiedCancel] says which it was.
  final String? unverifiedFrom;
  final bool unverifiedCancel;

  /// `act=test`.
  final bool test;

  /// Greyed whatever the clock: replaced, cancelled, a test, a weakening
  /// or unverified copy.
  final bool done;

  /// How high its level is, 3 for a warning down to 0 for a statement or a
  /// plain notice.
  final int rank;

  /// Every copy of the same alert with its rank, this one included: a
  /// dismissal covers them all up to its level.
  final List<({String id, int rank})> copies;

  const AlertState({
    required this.sentAt,
    this.pins = false,
    this.until,
    this.updatedAt,
    this.cancelledAt,
    this.unverifiedFrom,
    this.unverifiedCancel = false,
    this.test = false,
    this.done = false,
    this.rank = 0,
    this.copies = const [],
  });

  /// Whether the card reads greyed at [now].
  bool greyAt(DateTime now) => done || (until != null && !until!.isAfter(now));

  /// The next moment the card reads differently by the clock, or null.
  DateTime? changesAt(DateTime now) =>
      until != null && until!.isAfter(now) ? until : null;

  /// Whether one of [dismissed] covers this copy: itself, or a copy of the
  /// same alert at the same level or higher. An update that raises the
  /// level pins again.
  bool dismissedIn(Set<String> dismissed) =>
      copies.any((c) => c.rank >= rank && dismissed.contains(c.id));
}

/// Updates and cancels, worked out once per chat list from the messages
/// loaded. Nothing is stored: the same list always gives the same answer.
///
/// An alert is its sender plus its `id=`, within 48 hours. Stored times
/// can't order one sender's copies (a clock check re-stamps one and not the
/// next), so a cancel that counts is final whatever the times, and only
/// updates go by time: the newest stored time wins, ties to the later
/// arrival. In a channel the sender is only a name: an update that keeps or
/// raises the alert counts, but a cancel or an update that ends it sooner
/// or lowers it can't be verified, so the copy before it keeps pinning.
abstract final class WeatherAlerts {
  /// How far apart copies of one alert may be, and how long an alert may
  /// pin after it was sent, whatever its expiry says.
  static const window = Duration(hours: 48);

  static final _maybe = RegExp(
    r'id=|act=|alert|weather|wx',
    caseSensitive: false,
  );

  /// An [AlertState] for each alert, notice with `id=` and weather report
  /// in [messages], by message id. [messages] are in arrival order.
  static Map<String, AlertState> resolve(
    AlertChat chat,
    Iterable<AlertCopy> messages,
  ) {
    final out = <String, AlertState>{};
    final groups = <(bool, String?, String, bool), List<_Copy>>{};
    var arrival = 0;
    for (final m in messages) {
      final order = arrival++;
      if (!_maybe.hasMatch(m.text)) continue;
      final card = MessageFacts.of(m.text).structured;
      final copy = switch (card) {
        WeatherMessage() => _Copy(m, card, order),
        NoticeMessage(announcement: false)
            when card.isAlert ||
                card.alertId != null ||
                card.act != AlertAct.issue =>
          _Copy(m, card, order),
        _ => null,
      };
      if (copy == null) continue;
      // A room member's post is a plain card: its act counts for nothing.
      if (chat == AlertChat.room && !m.serverPost) {
        out[m.messageId] = copy.plain();
        continue;
      }
      final id = copy.id;
      if (id == null) {
        out[m.messageId] = copy.alone();
        continue;
      }
      final from = chat == AlertChat.channel && !m.isOutgoing
          ? m.senderName
          : null;
      (groups[(m.isOutgoing, from, id, copy.report)] ??= []).add(copy);
    }
    for (final group in groups.values) {
      for (final alert in _within(group)) {
        if (alert.first.report) {
          _reports(alert, out);
        } else if (chat == AlertChat.channel &&
            !alert.first.message.isOutgoing) {
          _channel(alert, out);
        } else {
          _trusted(alert, out);
        }
      }
    }
    return out;
  }

  /// [group] by time, in runs of at most [window] from each run's first
  /// copy: a cancel ends its alert for 48 hours, not for as long as the
  /// bot keeps reusing the id.
  static List<List<_Copy>> _within(List<_Copy> group) {
    group.sort(_Copy.byTime);
    final out = <List<_Copy>>[];
    for (final c in group) {
      if (out.isEmpty || c.sentAt.difference(out.last.first.sentAt) > window) {
        out.add([c]);
      } else {
        out.last.add(c);
      }
    }
    return out;
  }

  /// The newest report stands; the others read Updated.
  static void _reports(List<_Copy> alert, Map<String, AlertState> out) {
    final newest = alert.last;
    for (final c in alert) {
      out[c.messageId] = identical(c, newest)
          ? c.state()
          : c.state(updatedAt: newest.sentAt, done: true);
    }
  }

  /// A direct message, or a room server's posts: every copy counts.
  static void _trusted(List<_Copy> alert, Map<String, AlertState> out) {
    final copies = _copies(alert);
    final cancels = alert.where((c) => c.act == AlertAct.cancel);
    final live = alert.where(
      (c) => c.act == AlertAct.issue || c.act == AlertAct.update,
    );
    final cancelledAt = cancels.isEmpty ? null : cancels.first.sentAt;
    final newest = live.isEmpty ? null : live.last;
    for (final c in alert) {
      out[c.messageId] = switch (c.act) {
        AlertAct.test => c.state(copies: copies),
        _ when cancelledAt != null => c.state(
          cancelledAt: cancelledAt,
          done: true,
          copies: copies,
        ),
        _ when identical(c, newest) => c.state(pins: true, copies: copies),
        _ => c.state(updatedAt: newest!.sentAt, done: true, copies: copies),
      };
    }
  }

  /// A channel: the name is all there is, so only what keeps or raises the
  /// alert counts in full. A cancel or a weaker update can't be verified:
  /// the copy before it keeps pinning, in full colour, marked as doubted.
  /// A weaker update is doubt only until a copy that keeps the alert comes
  /// after it; a cancel, which time can't place, stays doubt.
  static void _channel(List<_Copy> alert, Map<String, AlertState> out) {
    final copies = _copies(alert);
    _Copy? live;
    final weakening = <_Copy>{};
    var weakened = false;
    for (final c in alert) {
      if (c.act != AlertAct.issue && c.act != AlertAct.update) continue;
      final before = live;
      if (before == null || c.keeps(before)) {
        live = c;
        weakened = false;
      } else {
        weakening.add(c);
        weakened = true;
      }
    }
    final cancelled = alert.any((c) => c.act == AlertAct.cancel);
    final doubted = cancelled || weakened;
    final name = alert.first.from;
    for (final c in alert) {
      out[c.messageId] = switch (c.act) {
        AlertAct.test => c.state(copies: copies),
        AlertAct.cancel => c.state(
          done: true,
          unverifiedFrom: name,
          unverifiedCancel: true,
          copies: copies,
        ),
        _ when weakening.contains(c) => c.state(
          done: true,
          unverifiedFrom: name,
          copies: copies,
        ),
        _ when identical(c, live) => c.state(
          pins: true,
          unverifiedFrom: doubted ? name : null,
          unverifiedCancel: cancelled,
          copies: copies,
        ),
        _ => c.state(updatedAt: live!.sentAt, done: true, copies: copies),
      };
    }
  }

  static List<({String id, int rank})> _copies(List<_Copy> alert) => [
    for (final c in alert)
      if (c.act != AlertAct.test) (id: c.messageId, rank: c.rank),
  ];
}

class _Copy {
  final AlertCopy message;
  final StructuredMessage card;
  final int arrival;

  _Copy(this.message, this.card, this.arrival);

  String get messageId => message.messageId;
  DateTime get sentAt => message.timestamp;
  String? get from => message.senderName;
  bool get report => card is WeatherMessage;

  String? get id => switch (card) {
    NoticeMessage(:final alertId) || WeatherMessage(:final alertId) => alertId,
    _ => null,
  };

  /// A report's act is no part of the format.
  AlertAct get act => switch (card) {
    NoticeMessage(:final act) => act,
    _ => AlertAct.issue,
  };

  bool get _alert => switch (card) {
    NoticeMessage n => n.isAlert,
    _ => false,
  };

  int get rank => switch (card) {
    NoticeMessage(level: final level?) => 3 - level.index,
    _ => 0,
  };

  /// When this copy stops pinning and greys. An alert without an expiry
  /// never pins; a plain notice without one pins until dismissed.
  DateTime? get until => switch (card) {
    WeatherMessage w => w.staleAt(sentAt),
    NoticeMessage n when _alert => switch (n.expiresFor(sentAt)) {
      final e? when e.isBefore(sentAt.add(WeatherAlerts.window)) => e,
      _? => sentAt.add(WeatherAlerts.window),
      null => null,
    },
    NoticeMessage n => n.expiresFor(sentAt),
    _ => null,
  };

  /// Whether this update keeps or raises [before]: the same level or
  /// higher, and the same end or later.
  bool keeps(_Copy before) {
    if (rank < before.rank) return false;
    final (mine, theirs) = (until, before.until);
    if (_alert) {
      return theirs == null || (mine != null && !mine.isBefore(theirs));
    }
    return mine == null || (theirs != null && !mine.isBefore(theirs));
  }

  AlertState state({
    bool pins = false,
    DateTime? updatedAt,
    DateTime? cancelledAt,
    String? unverifiedFrom,
    bool unverifiedCancel = false,
    bool done = false,
    List<({String id, int rank})> copies = const [],
  }) => AlertState(
    sentAt: sentAt,
    pins: pins,
    until: until,
    updatedAt: updatedAt,
    cancelledAt: cancelledAt,
    unverifiedFrom: unverifiedFrom,
    unverifiedCancel: unverifiedCancel,
    test: act == AlertAct.test,
    done: done || act == AlertAct.test,
    rank: rank,
    copies: copies.isEmpty ? [(id: messageId, rank: rank)] : copies,
  );

  /// A room member's post: a plain card, whatever its act says.
  AlertState plain() => AlertState(
    sentAt: sentAt,
    until: until,
    rank: rank,
    copies: [(id: messageId, rank: rank)],
  );

  /// A copy with no `id=`, from a sender who counts: it stands alone.
  AlertState alone() => switch (act) {
    AlertAct.cancel => state(cancelledAt: sentAt, done: true),
    AlertAct.test => state(),
    _ => state(pins: !report),
  };

  static int byTime(_Copy a, _Copy b) {
    final t = a.sentAt.compareTo(b.sentAt);
    return t != 0 ? t : a.arrival.compareTo(b.arrival);
  }
}
