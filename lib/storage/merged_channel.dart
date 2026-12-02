import '../models/channel_message.dart';
import 'message_match.dart';

/// One channel row as the merge sees it: its v12 match columns and where it
/// stands, without its payload.
class MatchRow {
  const MatchRow({
    required this.id,
    required this.scope,
    required this.messageId,
    required this.timestampMs,
    required this.receivedAtUs,
    required this.isOutgoing,
    required this.unreadEligible,
    this.senderName,
    this.textKey,
    this.wireSecs,
    this.kind = MessageKind.text,
    this.photoKey,
  });

  final int id;
  final String scope;
  final String messageId;
  final int timestampMs;
  final int receivedAtUs;
  final bool isOutgoing;
  final bool unreadEligible;
  final String? senderName;
  final String? textKey;
  final int? wireSecs;
  final int kind;
  final String? photoKey;
}

/// The copies of one message, one per companion at most.
class MergedGroup {
  MergedGroup(this.rows);

  final List<MatchRow> rows;

  /// The copy that is shown: mine if one is, else the [scope] companion's,
  /// else the first to arrive.
  MatchRow representative(String scope) {
    for (final row in rows) {
      if (row.isOutgoing) return row;
    }
    for (final row in rows) {
      if (row.scope == scope) return row;
    }
    return rows.reduce((a, b) => a.receivedAtUs <= b.receivedAtUs ? a : b);
  }

  int get shownMs => rows.map((r) => r.timestampMs).reduce(_min);
  int get firstArrivalUs => rows.map((r) => r.receivedAtUs).reduce(_min);
  int get newestId => rows.map((r) => r.id).reduce((a, b) => a > b ? a : b);

  /// Counts toward unread: someone else's message no copy of which is mine.
  bool get unreadEligible =>
      !rows.any((r) => r.isOutgoing) && rows.any((r) => r.unreadEligible);

  bool holds(String messageId) => rows.any((r) => r.messageId == messageId);
}

int _min(int a, int b) => a < b ? a : b;

/// How far apart, in seconds, two companions' copies of one text can be on
/// the air: a retry gets a new time, and the same rule finds repeats on one
/// companion (MeshCoreConnector._isChannelRepeat).
const textCopyWindowSecs = 300;

/// An SOS is repeated every few minutes with a new time and position, and
/// two companions may first hear different repeats of it.
const sosCopyWindowSecs = 1800;

/// A photo's id wraps at 256, so its copies must also arrive close together.
const photoCopyWindowUs = 30 * 60 * 1000000;

/// [rows] (several companions' rows of one channel) as messages, newest
/// first in the order the chat shows: by the earliest time any copy shows,
/// then by arrival.
///
/// Two rows are copies when they share an id, or when they are from
/// different companions and match: a text by sender, text hash and air
/// time; an SOS by sender and air time; a photo by its key and arrival.
/// Rows of one companion are never merged with each other unless they share
/// an id: that companion's own repeat matching already merged its copies,
/// so its rows that remain are different messages.
List<MergedGroup> mergeCopies(Iterable<MatchRow> rows) {
  final groups = <List<MatchRow>>[];
  final byId = <String, List<MatchRow>>{};
  final buckets = <String, List<List<MatchRow>>>{};

  String? bucketOf(MatchRow r) {
    if (r.photoKey != null) return 'p:${r.photoKey}';
    final sender = r.senderName;
    if (sender == null || r.wireSecs == null) return null;
    if (r.kind == MessageKind.sos) return 's:$sender';
    final key = r.textKey;
    if (key == null || key.isEmpty) return null;
    return 't:$sender:$key';
  }

  int distance(MatchRow a, MatchRow b) => a.photoKey != null
      ? (a.receivedAtUs - b.receivedAtUs).abs()
      : (a.wireSecs! - b.wireSecs!).abs();

  int windowOf(MatchRow r) => r.photoKey != null
      ? photoCopyWindowUs
      : r.kind == MessageKind.sos
      ? sosCopyWindowSecs
      : textCopyWindowSecs;

  final sorted = rows.toList()
    ..sort((a, b) {
      final byWire = (a.wireSecs ?? 0).compareTo(b.wireSecs ?? 0);
      return byWire != 0 ? byWire : a.receivedAtUs.compareTo(b.receivedAtUs);
    });

  for (final row in sorted) {
    final same = byId[row.messageId];
    if (same != null) {
      same.add(row);
      continue;
    }
    List<MatchRow>? home;
    final bucket = bucketOf(row);
    if (bucket != null) {
      var best = windowOf(row) + 1;
      for (final group in buckets[bucket] ?? const <List<MatchRow>>[]) {
        if (group.any((r) => r.scope == row.scope)) continue;
        final d = group.map((r) => distance(r, row)).reduce(_min);
        if (d < best) {
          best = d;
          home = group;
        }
      }
    }
    if (home == null) {
      home = [row];
      groups.add(home);
      if (bucket != null) (buckets[bucket] ??= []).add(home);
    } else {
      home.add(row);
    }
    byId[row.messageId] = home;
  }

  final merged = [for (final g in groups) MergedGroup(g)];
  merged.sort((a, b) {
    final shown = b.shownMs.compareTo(a.shownMs);
    if (shown != 0) return shown;
    final arrival = b.firstArrivalUs.compareTo(a.firstArrivalUs);
    if (arrival != 0) return arrival;
    return b.newestId.compareTo(a.newestId);
  });
  return merged;
}

/// One message from its [copies] (the first is the one shown): what any
/// companion heard about it, put together. Reactions are joined by who
/// reacted; an SOS shows its newest repeat and is cancelled when any copy
/// says so; it was heard direct if any copy was; the time is the earliest.
ChannelMessage combineCopies(List<ChannelMessage> copies) {
  final shown = copies.first;
  if (copies.length == 1) return shown;

  final senders = <String, List<String>>{
    for (final e in shown.reactionSenders.entries) e.key: List.of(e.value),
  };
  final counts = Map<String, int>.of(shown.reactions);
  var newestSos = shown;
  var heardDirect = shown.heardDirect;
  var earliest = shown.timestamp;
  DateTime? cancelled = shown.sosCancelledAt;
  var repeats = shown.repeats;
  var repeatCount = shown.repeatCount;

  for (final copy in copies.skip(1)) {
    copy.reactionSenders.forEach((emoji, names) {
      final joined = senders[emoji] ??= [];
      for (final name in names) {
        if (!joined.contains(name)) joined.add(name);
      }
    });
    copy.reactions.forEach((emoji, count) {
      final known = counts[emoji] ?? 0;
      if (count > known) counts[emoji] = count;
    });
    final at = copy.sosUpdatedAt;
    if (at != null &&
        (newestSos.sosUpdatedAt == null || at.isAfter(newestSos.sosUpdatedAt!))) {
      newestSos = copy;
    }
    final cancel = copy.sosCancelledAt;
    if (cancel != null && (cancelled == null || cancel.isBefore(cancelled))) {
      cancelled = cancel;
    }
    heardDirect = heardDirect || copy.heardDirect;
    if (copy.timestamp.isBefore(earliest)) earliest = copy.timestamp;
    if (copy.repeats.length > repeats.length) repeats = copy.repeats;
    if (copy.repeatCount > repeatCount) repeatCount = copy.repeatCount;
  }
  senders.forEach((emoji, names) {
    if (names.length > (counts[emoji] ?? 0)) counts[emoji] = names.length;
  });

  return shown.copyWith(
    text: newestSos.sosUpdatedAt != null ? newestSos.text : null,
    sosUpdatedAt: newestSos.sosUpdatedAt,
    sosCancelledAt: cancelled,
    reactions: counts,
    reactionSenders: senders,
    heardDirect: heardDirect,
    timestamp: earliest,
    repeats: repeats,
    repeatCount: repeatCount,
  );
}
