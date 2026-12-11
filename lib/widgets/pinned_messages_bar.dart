import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../helpers/date_time_helper.dart';
import '../helpers/markdown_helper.dart';
import '../helpers/structured_message.dart';
import '../helpers/weather_alerts.dart';
import '../l10n/l10n.dart';
import '../services/app_settings_service.dart';
import 'structured_message_card.dart';

/// One message the pinned bar may pick from.
class PinCandidate {
  final String id;
  final String text;
  final DateTime timestamp;

  /// Index in the list the screen scrolls, so a tap can jump there.
  final int index;

  /// Rooms: a post the room server authored (room.post).
  final bool serverAuthored;

  /// An SOS its sender repeats: when the latest repeat came in.
  final DateTime? sosUpdatedAt;

  /// An SOS its sender cancelled, which no longer pins.
  final bool sosCancelled;

  /// An alert, a notice with `id=` or a weather report: what its other
  /// copies make of it ([WeatherAlerts.resolve]).
  final AlertState? alert;

  const PinCandidate({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.index,
    this.serverAuthored = false,
    this.sosUpdatedAt,
    this.sosCancelled = false,
    this.alert,
  });
}

class PinnedEntry {
  final String id;
  final StructuredMessage message;
  final int index;

  /// An SOS: when it was sent, or last repeated, shown on its row.
  final DateTime? at;

  /// An alert or notice: when it stops pinning, an alert's expiry capped
  /// at 48 hours.
  final DateTime? until;

  const PinnedEntry({
    required this.id,
    required this.message,
    required this.index,
    this.at,
    this.until,
  });
}

/// The bar above a chat's message list. Which messages it shows is decided
/// by [compute]; the screen only supplies candidates and dismissals.
///
/// Rules: everything stacks, one row per message, each until dismissed
/// (owner, 2026-10-26: "if three came in, you should see them all"). Every
/// SOS until dismissed or cancelled, newest (or newest repeated) first,
/// with its time; then every weather warning (or `Alert:`), newest first;
/// then every Event until it is over, soonest first; then every notice,
/// lesser weather alerts among them, until it expires, newest first; in a
/// room only the server's own notices and alerts (room.post), with the
/// newest of the server's other posts (a plain announcement) last. Of an
/// alert's copies only the one [WeatherAlerts.resolve] says pins, until its
/// expiry or 48 hours, and never without an expiry; a cancel, a test or a
/// weather report never pins. A dismissed alert stays dismissed across its
/// updates until one raises its level. A Location never pins. An entry
/// that runs out while the chat is open drops off on its own.
class PinnedMessagesBar extends StatefulWidget {
  final List<PinnedEntry> entries;
  final void Function(PinnedEntry entry) onTap;
  final void Function(PinnedEntry entry) onDismiss;

  const PinnedMessagesBar({
    super.key,
    required this.entries,
    required this.onTap,
    required this.onDismiss,
  });

  static const maxRows = 5;

  static List<PinnedEntry> compute({
    required Iterable<PinCandidate> candidates,
    required Set<String> dismissed,
    required bool isRoom,
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final sos = <(DateTime, PinnedEntry)>[];
    final warnings = <(DateTime, PinnedEntry)>[];
    // Keyed by start, not by when it was posted.
    final events = <(DateTime, PinnedEntry)>[];
    final notices = <(DateTime, PinnedEntry)>[];
    (DateTime, PinnedEntry)? announcement;

    for (final c in candidates) {
      final alert = c.alert;
      if (dismissed.contains(c.id) ||
          (alert?.dismissedIn(dismissed) ?? false)) {
        continue;
      }
      final server = isRoom && c.serverAuthored;
      final parsed = server
          ? StructuredMessage.parseAnnouncement(c.text, now: clock)
          : StructuredMessage.parse(c.text, now: clock);
      if (parsed == null) continue;
      if (parsed is SosMessage) {
        if (c.sosCancelled) continue;
        final at = c.sosUpdatedAt ?? c.timestamp;
        sos.add((
          at,
          PinnedEntry(id: c.id, message: parsed, index: c.index, at: at),
        ));
        continue;
      }
      final entry = PinnedEntry(id: c.id, message: parsed, index: c.index);

      switch (parsed) {
        case EventMessage(when: final span):
          if (span.effectiveEnd.isAfter(clock)) events.add((span.start, entry));
        case WeatherMessage():
        case NoticeMessage(act: AlertAct.cancel || AlertAct.test):
          break;
        case NoticeMessage notice when notice.isAlert:
          final until = alert?.until;
          if (alert == null ||
              !alert.pins ||
              (isRoom && !server) ||
              until == null ||
              !until.isAfter(clock)) {
            break;
          }
          final pinned = PinnedEntry(
            id: c.id,
            message: parsed,
            index: c.index,
            until: until,
          );
          (notice.level == WxLevel.warning ? warnings : notices)
              .add((c.timestamp, pinned));
        // An older copy of a notice with id=.
        case NoticeMessage() when alert != null && !alert.pins:
          break;
        // In a room a member's notice is just a post, and the server's
        // without an expiry is its announcement.
        case NoticeMessage notice
            when !isRoom ||
                (server && notice.expiresFor(c.timestamp) != null):
          final until = notice.expiresFor(c.timestamp);
          if (until == null || until.isAfter(clock)) {
            notices.add((
              c.timestamp,
              PinnedEntry(
                id: c.id,
                message: parsed,
                index: c.index,
                until: until,
              ),
            ));
          }
        default:
          if (server &&
              (announcement == null || c.timestamp.isAfter(announcement.$1))) {
            announcement = (c.timestamp, entry);
          }
      }
    }
    int newestFirst((DateTime, PinnedEntry) a, (DateTime, PinnedEntry) b) =>
        b.$1.compareTo(a.$1);
    sos.sort(newestFirst);
    warnings.sort(newestFirst);
    events.sort((a, b) => a.$1.compareTo(b.$1));
    notices.sort(newestFirst);
    return [
      for (final (_, e) in sos) e,
      for (final (_, e) in warnings) e,
      for (final (_, e) in events) e,
      for (final (_, e) in notices) e,
      ?announcement?.$2,
    ].take(maxRows).toList();
  }

  /// Whether [entry] still pins at [now]: an alert until its
  /// [PinnedEntry.until], an event until it is over, a notice until it
  /// expires.
  static bool stillPinned(PinnedEntry entry, DateTime now) =>
      switch (entry.message) {
        _ when entry.until != null => entry.until!.isAfter(now),
        EventMessage(when: final span) => span.effectiveEnd.isAfter(now),
        _ => true,
      };

  /// The soonest moment one of [entries] stops pinning, or null.
  static DateTime? nextChange(Iterable<PinnedEntry> entries) {
    DateTime? soonest;
    for (final e in entries) {
      final at = e.until ?? switch (e.message) {
        EventMessage(when: final span) => span.effectiveEnd,
        _ => null,
      };
      if (at != null && (soonest == null || at.isBefore(soonest))) {
        soonest = at;
      }
    }
    return soonest;
  }

  @override
  State<PinnedMessagesBar> createState() => _PinnedMessagesBarState();
}

class _PinnedMessagesBarState extends State<PinnedMessagesBar> {
  Timer? _timer;
  DateTime? _timerAt;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Rebuilds once [at] has passed, so an entry that runs out leaves.
  void _wakeAt(DateTime? at) {
    if (at == _timerAt) return;
    _timer?.cancel();
    _timerAt = at;
    if (at == null) return;
    final wait = at.difference(DateTime.now());
    final delay =
        wait.isNegative ? Duration.zero : wait + const Duration(seconds: 1);
    // At most a day: a web timer past ~24.8 days overflows and fires at
    // once. Waking early only rebuilds and waits again.
    _timer = Timer(
      delay > const Duration(days: 1) ? const Duration(days: 1) : delay,
      () {
        if (!mounted) return;
        setState(() => _timerAt = null);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final entries = widget.entries
        .where((e) => PinnedMessagesBar.stillPinned(e, now))
        .toList();
    _wakeAt(PinnedMessagesBar.nextChange(entries));
    if (entries.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final media = MediaQuery.of(context);
    return Material(
      color: scheme.surfaceContainerHigh,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // A stack of pins never takes more than a quarter of the room
          // above the keyboard (a phone on its side); past that it scrolls.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (media.size.height - media.viewInsets.bottom) * 0.25,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final entry in entries) _row(context, entry, scheme),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, PinnedEntry entry, ColorScheme scheme) {
    return InkWell(
      onTap: () => widget.onTap(entry),
      child: Padding(
        padding: const EdgeInsets.only(left: 12, top: 2, bottom: 2),
        child: Row(
          children: [
            Icon(
              StructuredMessageCard.iconFor(entry.message),
              size: 18,
              color: StructuredPalette.of(context, entry.message).ink,
            ),
            const SizedBox(width: 8),
            Expanded(
              // Plain: a spoiler the card hides must not show here.
              child: Text(
                MarkdownHelper.toPlainText(
                  entry.message.summary,
                  formatting: context.select<AppSettingsService, bool>(
                    (s) => s.settings.showTextFormatting,
                  ),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: scheme.onSurface),
              ),
            ),
            if (entry.at case final at?) ...[
              const SizedBox(width: 8),
              Text(
                DateTimeHelper.time(context, at),
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              tooltip: context.l10n.pinned_dismiss,
              visualDensity: VisualDensity.compact,
              onPressed: () => widget.onDismiss(entry),
            ),
          ],
        ),
      ),
    );
  }
}
