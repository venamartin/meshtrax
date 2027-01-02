import 'channel_kind.dart';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/geo_format.dart';
import '../helpers/link_handler.dart';
import '../helpers/path_helper.dart';
import '../helpers/navigate_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/structured_message.dart';
import '../helpers/weather_alerts.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../models/app_settings.dart';
import '../models/channel.dart';
import '../models/trax.dart';
import '../screens/channel_chat_screen.dart';
import '../screens/chat_screen.dart';
import '../services/app_settings_service.dart';
import '../services/trax_service.dart';
import '../utils/calendar_export.dart';
import 'drawing_canvas.dart';
import 'drawing_map_view.dart';
import 'message_text.dart';
import 'mini_map.dart';
import 'structured_message_dialogs.dart';
import 'trax_dialogs.dart';

/// Colours of one card kind. Each kind has one accent per brightness; every
/// other colour is the accent's hue at a fixed saturation and lightness, so
/// all cards share one look and a new kind needs only its accents.
class StructuredPalette {
  final Color surface;
  final Color border;

  /// Fill of the badge, the date tile and the primary button.
  final Color accent;
  final Color onAccent;

  /// Accent-coloured text on the surface: the type label and the venue pin.
  final Color ink;
  final Color title;
  final Color body;
  final Color muted;

  /// Fill of the secondary buttons and the chips.
  final Color tonal;
  final Color onTonal;

  /// The pin on the map. Map tiles are light in both themes.
  final Color pin;

  /// Behind the distance label on the map, with [onScrim] for its arrow.
  final Color scrim;
  final Color onScrim;

  const StructuredPalette._({
    required this.surface,
    required this.border,
    required this.accent,
    required this.onAccent,
    required this.ink,
    required this.title,
    required this.body,
    required this.muted,
    required this.tonal,
    required this.onTonal,
    required this.pin,
    required this.scrim,
    required this.onScrim,
  });

  static StructuredPalette of(BuildContext context, StructuredMessage message) =>
      forAccents(accentsOf(message), Theme.of(context).brightness);

  /// (dark theme, light theme) accents of each kind. Share kinds use the
  /// colours the chats and contacts lists already give them.
  static (Color, Color) accentsOf(StructuredMessage message) =>
      switch (message) {
        EventMessage() => (const Color(0xFF8AB8FF), const Color(0xFF3367D6)),
        // A warning, and an Alert: with no wx= that pins with them, has a
        // crimson of its own, apart from SOS's red.
        NoticeMessage(level: WxLevel.warning) =>
          (const Color(0xFFFF80AB), const Color(0xFFC2185B)),
        // A watch takes the repeater share's orange.
        NoticeMessage(level: WxLevel.watch) ||
        ShareMessage(kind: ShareKind.repeater) =>
          (const Color(0xFFFFB74D), const Color(0xFFEF6C00)),
        NoticeMessage() => (const Color(0xFFFFC24D), const Color(0xFFF2A900)),
        WeatherMessage() => (const Color(0xFF81D4FA), const Color(0xFF0277BD)),
        LocationMessage() =>
          (const Color(0xFF5FD4BF), const Color(0xFF00796B)),
        SosMessage() => (const Color(0xFFFF8A80), const Color(0xFFC62828)),
        ShareMessage(kind: ShareKind.channel) =>
          (const Color(0xFF90CAF9), const Color(0xFF1565C0)),
        ShareMessage(kind: ShareKind.room) =>
          (const Color(0xFFCE93D8), const Color(0xFF8E24AA)),
        ShareMessage() => (const Color(0xFF81C784), const Color(0xFF2E7D32)),
        SvgMessage() => (const Color(0xFF7BE08A), const Color(0xFF2E7D32)),
        TraxMessage() => (const Color(0xFFFF8A65), const Color(Trax.orange)),
        // Neutral, so each repeater's battery colour carries the news.
        RepeaterStatusMessage() =>
          (const Color(0xFFB0BEC5), const Color(0xFF546E7A)),
      };

  static StructuredPalette forAccents(
    (Color, Color) accents,
    Brightness brightness,
  ) {
    final (dark, light) = accents;
    final h = HSLColor.fromColor(light).hue;
    final deep = _hsl(h, 0.55, 0.11);
    if (brightness == Brightness.dark) {
      return StructuredPalette._(
        surface: _hsl(h, 0.48, 0.16),
        border: _hsl(h, 0.45, 0.27),
        accent: dark,
        onAccent: deep,
        ink: dark,
        title: _hsl(h, 0.70, 0.94),
        body: _hsl(h, 0.30, 0.86),
        muted: _hsl(h, 0.25, 0.70),
        tonal: _hsl(h, 0.45, 0.25),
        onTonal: _hsl(h, 0.65, 0.87),
        pin: light,
        scrim: deep,
        onScrim: dark,
      );
    }
    return StructuredPalette._(
      surface: _hsl(h, 0.65, 0.94),
      border: _hsl(h, 0.45, 0.80),
      accent: light,
      onAccent: contrast(Colors.white, light) >= contrast(deep, light)
          ? Colors.white
          : deep,
      ink: _hsl(h, 0.75, 0.26),
      title: _hsl(h, 0.50, 0.12),
      body: _hsl(h, 0.25, 0.18),
      muted: _hsl(h, 0.20, 0.36),
      tonal: _hsl(h, 0.55, 0.86),
      onTonal: _hsl(h, 0.60, 0.20),
      pin: light,
      scrim: deep,
      onScrim: dark,
    );
  }

  static Color _hsl(double h, double s, double l) =>
      HSLColor.fromAHSL(1, h, s, l).toColor();

  /// WCAG contrast ratio between two colours.
  static double contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }
}

/// What a chat knows about an SOS card beyond its text.
class SosCardState {
  /// When the sender's latest repeat came in.
  final DateTime? updatedAt;
  final DateTime? cancelledAt;

  /// Who replied to it, Got it or anything else.
  final List<String> gotIt;

  /// Sends Got it; null where it isn't offered (my own SOS, a cancelled
  /// one, a direct message).
  final VoidCallback? onGotIt;

  /// Cancels my own SOS in Public, which went once and has no bar to
  /// cancel it from; null elsewhere.
  final VoidCallback? onCancel;

  const SosCardState({
    this.updatedAt,
    this.cancelledAt,
    this.gotIt = const [],
    this.onGotIt,
    this.onCancel,
  });
}

class _Action {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool primary;

  const _Action(this.icon, this.label, this.onTap, {this.primary = true});
}

/// Renders a parsed [StructuredMessage] as the whole chat bubble: the
/// screens give the bubble [bubbleDecoration] and put the sender, reply
/// quote and [StructuredCardFooter] around this.
class StructuredMessageCard extends StatelessWidget {
  final StructuredMessage message;
  final double textScale;

  /// The clock for an event's Today / Past chip; tests pin it.
  final DateTime? now;

  /// When it was sent: a notice with a time and no date in `expires=`
  /// expires at the first such time after.
  final DateTime? sentAt;

  /// Whose message this is. A Location titled "My location" is the
  /// sender's own position: "My location" on yours, "{name}'s location" on
  /// others ([locationTitle]).
  final bool isOutgoing;
  final String? senderName;

  /// The private channel a TRAX message came on, for the newest one from
  /// the others only: that card alone offers to switch or leave too.
  final Channel? traxChannel;

  /// An SOS card's repeats, cancel and answers.
  final SosCardState? sos;

  /// An alert's, a notice's with `id=` or a weather report's updates,
  /// cancel and end, from [WeatherAlerts.resolve].
  final AlertState? alert;

  /// A card that no longer applies (expired, stale, cancelled, over): its
  /// colours taken out and faded, so a red or amber one can't be taken for
  /// a live one at a glance.
  static Widget _greyed(Widget card) => Opacity(
    opacity: 0.5,
    child: ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0, //
        0, 0, 0, 1, 0,
      ]),
      child: card,
    ),
  );

  /// An alert or report that no longer applies, folded to one line: its
  /// icon, [title] and [status]. A tap opens the whole [card], greyed too.
  Widget _folded(
    StructuredPalette p,
    IconData icon,
    String title,
    String status,
    Widget card,
  ) => _FoldedCard(
    folded: _greyed(
      Row(
        children: [
          Icon(icon, size: 18 * textScale, color: p.ink),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$title · $status',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.title,
                fontSize: 15 * textScale,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ),
    open: _greyed(card),
  );

  const StructuredMessageCard({
    super.key,
    required this.message,
    required this.textScale,
    this.now,
    this.sentAt,
    this.isOutgoing = false,
    this.senderName,
    this.traxChannel,
    this.sos,
    this.alert,
  });

  /// What a location is called on screen: the sender's own position by
  /// whose it is, any other title as written, no title just "Location".
  static String locationTitle(
    AppLocalizations l10n,
    LocationMessage m, {
    required bool isOutgoing,
    String? senderName,
  }) {
    if (!m.isSendersOwn) {
      final label = m.label;
      return label == null || label.isEmpty ? l10n.chat_location : label;
    }
    if (isOutgoing) return l10n.tray_myLocation;
    return senderName == null || senderName.isEmpty
        ? l10n.chat_location
        : l10n.structured_locationOf(senderName);
  }

  /// The icon that stands for a message type in previews and pinned rows.
  static IconData iconFor(StructuredMessage message) => switch (message) {
        LocationMessage() => Icons.location_on,
        SosMessage() => Icons.warning_rounded,
        EventMessage() => Icons.event,
        NoticeMessage(:final wx?) => _eventIcon(wx.event),
        NoticeMessage(alert: true) => Icons.warning_amber_rounded,
        NoticeMessage() => Icons.campaign,
        WeatherMessage(:final values) => skyIcon(values['sky']),
        ShareMessage(:final kind, :final name, :final keyHex) => switch (kind) {
            ShareKind.channel => ChannelKind.of(name, keyHex).icon,
            ShareKind.contact => Icons.person,
            ShareKind.room => Icons.meeting_room,
            ShareKind.repeater => Icons.cell_tower,
            ShareKind.sensor => Icons.sensors,
          },
        SvgMessage() => Icons.draw,
        TraxMessage() => Icons.hiking,
        RepeaterStatusMessage() => Icons.battery_charging_full,
      };

  /// A weather alert's event group, by its VTEC code
  /// (docs/proposals/weather-format.md, "Events").
  static IconData _eventIcon(String event) => switch (event) {
        'TO' => Icons.tornado,
        'SV' || 'LT' || 'MA' => Icons.thunderstorm,
        'FF' || 'FA' || 'FL' || 'CF' || 'LS' || 'SS' || 'TS' => Icons.flood,
        'HU' || 'TR' || 'TY' => Icons.cyclone,
        'WS' || 'BZ' || 'IS' || 'LE' || 'WW' || 'SQ' || 'AV' => Icons.ac_unit,
        'EC' || 'CW' || 'WC' || 'FZ' || 'FR' || 'HZ' => Icons.severe_cold,
        'EH' || 'HT' => Icons.thermostat,
        'EW' || 'HW' || 'WI' || 'LW' => Icons.air,
        'FW' || 'SM' || 'AQ' || 'AF' || 'DS' || 'DU' =>
          Icons.local_fire_department,
        'FG' || 'ZF' => Icons.foggy,
        'SC' || 'GL' || 'SE' || 'SR' || 'HF' || 'SU' || 'RP' || 'BH' || 'UP' =>
          Icons.waves,
        'GM' || 'RB' || 'SP' => Icons.satellite_alt,
        _ => Icons.warning_amber_rounded,
      };

  /// A report's `sky=` drawn by its main word; a sun or moon by [night].
  static IconData skyIcon(String? sky, {bool night = false}) {
    final main = (sky ?? '')
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && w != 'light' && w != 'heavy')
        .firstOrNull;
    return switch (main) {
      'clear' || 'sunny' || 'fair' =>
        night ? Icons.nightlight_round : Icons.wb_sunny,
      'partly' => night ? Icons.nights_stay : Icons.cloud_queue,
      'cloudy' => Icons.wb_cloudy,
      'overcast' => Icons.cloud,
      'fog' || 'frz-fog' || 'mist' || 'haze' => Icons.foggy,
      'smoke' || 'dust' || 'sand' => Icons.blur_on,
      'ash' => Icons.volcano,
      'drizzle' || 'rain' || 'showers' => Icons.water_drop,
      'tstorm' => Icons.thunderstorm,
      'snow' || 'blsnow' => Icons.ac_unit,
      'sleet' || 'frz-rain' => Icons.cloudy_snowing,
      'hail' => Icons.grain,
      'wind' => Icons.air,
      'funnel' => Icons.tornado,
      _ => Icons.wb_cloudy,
    };
  }

  /// Cards need room for a map and a row of buttons, more than a text
  /// bubble's 65%. The size only: a row that read all of MediaQuery was
  /// built again on every frame of the keyboard sliding.
  static double maxBubbleWidth(BuildContext context) =>
      math.min(MediaQuery.sizeOf(context).width * 0.85, 420);

  static BoxDecoration bubbleDecoration(
    BuildContext context,
    StructuredMessage message, {
    bool failed = false,

    /// An alert, report or SOS that no longer applies: a plain grey bubble.
    /// A past event and an expired notice (sent at [sentAt]) grey by
    /// themselves.
    bool greyed = false,
    DateTime? sentAt,
  }) {
    final now = DateTime.now();
    final grey =
        greyed ||
        switch (message) {
          EventMessage(when: final span) => !span.effectiveEnd.isAfter(now),
          NoticeMessage n => n.isExpired(now, sentAt),
          _ => false,
        };
    final p = StructuredPalette.of(context, message);
    final scheme = Theme.of(context).colorScheme;
    return BoxDecoration(
      color: grey ? scheme.surfaceContainerHigh : p.surface,
      borderRadius: BorderRadius.circular(20),
      border: failed
          ? Border.all(color: scheme.error, width: 1.5)
          : Border.all(color: grey ? scheme.outlineVariant : p.border),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = StructuredPalette.of(context, message);
    return switch (message) {
      LocationMessage m => _locationCard(context, p, m),
      SosMessage m => _sosCard(context, p, m),
      EventMessage m => _event(context, p, m),
      NoticeMessage m => _notice(context, p, m),
      WeatherMessage m => _weather(context, p, m),
      ShareMessage m => _share(context, p, m),
      SvgMessage m => _drawing(context, p, m),
      TraxMessage m => _trax(context, p, m),
      RepeaterStatusMessage m => _repeaterStatus(context, p, m),
    };
  }

  /// How a group of repeaters stands: a one-line header, then a row each,
  /// the battery drawn from the stage the sender reports. The rows say it
  /// all, so nothing above them sums them up (the owner, 2026-11-19). The
  /// chemistry is the sender's business, so volts are only written.
  Widget _repeaterStatus(
    BuildContext context,
    StructuredPalette p,
    RepeaterStatusMessage m,
  ) {
    final l10n = context.l10n;
    final page = m.page, pages = m.pages;
    final chips = [
      if (page != null && pages != null)
        _chip(p, l10n.repeaterStatus_page(page, pages)),
      if (m.dryRun) _chip(p, l10n.repeaterStatus_dryRun),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 30 * textScale,
              height: 30 * textScale,
              decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
              child: Icon(
                Icons.battery_charging_full,
                size: 17 * textScale,
                color: p.onAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.structured_repeaterStatus,
                style: TextStyle(
                  color: p.title,
                  fontSize: 15 * textScale,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 4, children: chips),
        ],
        for (final r in m.repeaters) _repeaterRow(context, p, r),
        for (final line in m.extraText)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: MessageText(
              text: line,
              style: TextStyle(
                color: p.body,
                fontSize: 14 * textScale,
                height: 1.3,
              ),
            ),
          ),
        for (final e in m.extensions.entries)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${e.key}: ${e.value}',
              style: TextStyle(color: p.muted, fontSize: 12 * textScale),
            ),
          ),
      ],
    );
  }

  static String _stateWord(AppLocalizations l10n, RepeaterState s) =>
      switch (s) {
        RepeaterState.unreachable => l10n.repeaterStatus_unreachable,
        RepeaterState.crit => l10n.repeaterStatus_stateCritical,
        RepeaterState.vlow => l10n.repeaterStatus_stateVeryLow,
        RepeaterState.low => l10n.repeaterStatus_stateLow,
        RepeaterState.noReading => l10n.repeaterStatus_noReading,
        RepeaterState.waiting => l10n.repeaterStatus_waiting,
        RepeaterState.ok => l10n.repeaterStatus_stateOk,
        RepeaterState.other => '',
      };

  static RepeaterState _stateOfStage(RepeaterStage stage) => switch (stage) {
        RepeaterStage.ok => RepeaterState.ok,
        RepeaterStage.low => RepeaterState.low,
        RepeaterStage.vlow => RepeaterState.vlow,
        RepeaterStage.crit => RepeaterState.crit,
      };

  /// 40 min, 3 h or 2 d, in the unit it was sent in.
  static String _duration(AppLocalizations l10n, Duration d) {
    if (d.inDays > 0 && d.inHours % 24 == 0) {
      return l10n.repeaterStatus_days(d.inDays);
    }
    if (d.inHours > 0 && d.inMinutes % 60 == 0) {
      return l10n.repeaterStatus_hours(d.inHours);
    }
    return l10n.repeaterStatus_minutes(d.inMinutes);
  }

  /// A repeater's `key=value` pairs in plain words, in the order sent;
  /// unknown keys as "key: value".
  static List<String> _keyTexts(AppLocalizations l10n, RepeaterReport r) {
    String stageWord(String value) => switch (RepeaterReport.stageOf(value)) {
          final s? => _stateWord(l10n, _stateOfStage(s)),
          null => value,
        };
    return [
      for (final MapEntry(:key, :value) in r.keys.entries)
        if (key != 'label')
          switch (key) {
            'was' => l10n.repeaterStatus_was(stageWord(value)),
            'stage' => l10n.repeaterStatus_lastStage(stageWord(value)),
            'tx' => l10n.repeaterStatus_tx(value),
            'repeat' when value == 'on' => l10n.repeaterStatus_repeatOn,
            'repeat' when value == 'off' => l10n.repeaterStatus_repeatOff,
            'trend' => value.replaceAll('-', '−'),
            'missed' when int.tryParse(value) != null =>
              l10n.repeaterStatus_missed(int.parse(value)),
            'next' when RepeaterReport.ageOf(value) != null =>
              l10n.repeaterStatus_nextPoll(
                _duration(l10n, RepeaterReport.ageOf(value)!),
              ),
            'for' => l10n.repeaterStatus_for(value),
            'reading' => l10n.repeaterStatus_readingIgnored(value),
            _ => '$key: $value',
          },
    ];
  }

  Widget _repeaterRow(
    BuildContext context,
    StructuredPalette p,
    RepeaterReport r,
  ) {
    final l10n = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final state = r.state;
    final (icon, colour) = switch (state) {
      RepeaterState.ok => (
          Icons.battery_full,
          dark ? const Color(0xFF81C784) : const Color(0xFF2E7D32),
        ),
      RepeaterState.low => (
          Icons.battery_4_bar,
          dark ? const Color(0xFFFFD54F) : const Color(0xFFF9A825),
        ),
      RepeaterState.vlow => (
          Icons.battery_2_bar,
          dark ? const Color(0xFFFFB74D) : const Color(0xFFEF6C00),
        ),
      RepeaterState.crit => (
          Icons.battery_1_bar,
          dark ? const Color(0xFFEF9A9A) : const Color(0xFFC62828),
        ),
      RepeaterState.unreachable => (Icons.battery_alert, Colors.grey),
      RepeaterState.noReading ||
      RepeaterState.waiting =>
        (Icons.battery_unknown, Colors.grey),
      RepeaterState.other => (Icons.cell_tower, p.muted),
    };
    final hasLevel = switch (state) {
      RepeaterState.ok ||
      RepeaterState.low ||
      RepeaterState.vlow ||
      RepeaterState.crit =>
        true,
      _ => false,
    };
    final word = _stateWord(l10n, state);
    // A level reads "Critical", or the name the sender gave that stage; the
    // grey states stay in small letters.
    String capitalized(String s) =>
        s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
    final stateText = switch (state) {
      RepeaterState.other => null,
      _ when hasLevel =>
        capitalized(r.keys['label']?.replaceAll('-', ' ') ?? word),
      _ => word,
    };
    final details = [
      if (r.age case final age?) l10n.repeaterStatus_ago(_duration(l10n, age)),
      ..._keyTexts(l10n, r),
      ?r.note,
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28 * textScale, color: colour),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text(
                      r.name,
                      style: TextStyle(
                        color: hasLevel || state == RepeaterState.other
                            ? p.title
                            : p.muted,
                        fontSize: 15 * textScale,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (r.volts case final volts?)
                      Text(
                        '$volts V',
                        style: TextStyle(color: p.body, fontSize: 15 * textScale),
                      ),
                    if (stateText case final text?)
                      Text(
                        text,
                        style: TextStyle(
                          color: colour,
                          fontSize: 13 * textScale,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                if (details.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      details.join(' · '),
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 12 * textScale,
                        height: 1.3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A member switched to TRAX mode or is leaving it. On a private channel
  /// the card offers the same: one tap, never by itself.
  Widget _trax(BuildContext context, StructuredPalette p, TraxMessage m) {
    final l10n = context.l10n;
    final name = senderName ?? '';
    final trax = context.watch<TraxService?>();
    final channel = traxChannel;
    final until = m.until;
    final ended = until != null && !until.isAfter(now ?? DateTime.now());
    final on = m.on ? (trax?.inModeOf(m) ?? false) : (trax?.isOn ?? false);
    return _scaffold(
      context,
      p,
      lead: Container(
        width: 40 * textScale,
        height: 40 * textScale,
        decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
        child: Center(child: TraxIcon(size: 24 * textScale, color: p.onAccent)),
      ),
      overline: l10n.trax_title,
      title: m.on
          ? (isOutgoing ? l10n.trax_cardYouOn : l10n.trax_cardOn(name))
          : (isOutgoing ? l10n.trax_cardYouOff : l10n.trax_cardOff(name)),
      titleSize: 18,
      chips: [
        if (m.on && ended)
          _chip(p, l10n.trax_ended)
        else if (m.on && on && !isOutgoing)
          _chip(p, l10n.trax_youreOn, highlight: true),
      ],
      lines: [
        if (until != null) l10n.trax_until(traxTimeText(context, until)),
        if (m.preset case final preset?)
          '${preset.label}\n${l10n.trax_repeatOn}',
        if (m.onMesh) l10n.trax_modeOnMesh,
      ],
      actions: [
        if (trax != null && channel != null && !isOutgoing)
          if (m.on && !ended && !on)
            _Action(
              Icons.login,
              l10n.trax_switchToo,
              () => showTraxFollowDialog(
                context,
                trax,
                sender: name,
                message: m,
                channel: channel,
              ),
            )
          else if (!m.on && on)
            _Action(
              Icons.logout,
              l10n.trax_leaveToo,
              () =>
                  showTraxPrompt(context, trax, TraxLeavePrompt(name, channel)),
            ),
      ],
    );
  }

  /// MeshTrax's own offline map first: Navigate may hand the point to an
  /// app with no maps out there.
  Widget _sosCard(BuildContext context, StructuredPalette p, SosMessage m) {
    final l10n = context.l10n;
    final state = sos;
    final cancelled = state?.cancelledAt;
    final updated = state?.updatedAt;
    String time(DateTime t) => DateTimeHelper.time(context, t);
    final label = m.text.isEmpty ? l10n.structured_sos : m.text;
    final gotIt = state?.gotIt ?? const <String>[];
    final card = _scaffold(
      context,
      p,
      lead: _badge(p, Icons.warning_rounded),
      overline: l10n.structured_sos,
      title: m.text.isEmpty ? l10n.structured_sos : m.text,
      richTitle: m.text.isNotEmpty,
      chips: [
        if (cancelled != null)
          _chip(p, l10n.sos_cancelledAt(time(cancelled)), highlight: true)
        else if (updated != null)
          _chip(p, l10n.sos_updated(time(updated)), highlight: true),
      ],
      lines: [
        ?m.note,
        if (gotIt.isNotEmpty) l10n.sos_gotItBy(gotIt.length, gotIt.join(', ')),
      ],
      position: m.position,
      positionLabel: label,
      actions: [
        _Action(
          Icons.map_outlined,
          l10n.structured_map,
          () => LinkHandler.openMapAt(
            context,
            m.position,
            label: label,
            sos: true,
          ),
        ),
        if (cancelled == null && state?.onGotIt != null)
          _Action(Icons.check, l10n.sos_gotIt, state!.onGotIt, primary: false),
        if (cancelled == null && state?.onCancel != null)
          _Action(
            Icons.close,
            l10n.sos_cancel,
            state!.onCancel,
            primary: false,
          ),
        _Action(
          Icons.near_me_outlined,
          l10n.structured_navigate,
          () => NavigateHelper.navigate(context, m.position, label: label),
          primary: false,
        ),
      ],
    );
    if (cancelled == null) return card;
    return _folded(
      p,
      Icons.warning_rounded,
      label,
      l10n.sos_cancelledAt(time(cancelled)),
      card,
    );
  }

  Widget _drawing(BuildContext context, StructuredPalette p, SvgMessage m) {
    final look = context.select<AppSettingsService, DrawingLook?>(
      (s) => s.settings.showDrawings ? DrawingLook.of(s.settings) : null,
    );
    if (look == null) {
      return Text(
        m.toWire(),
        style: drawingCodeStyle.copyWith(color: p.body, fontSize: 13 * textScale),
      );
    }
    final caption = m.drawing.caption;
    final onMap = m.drawing.map != null && DrawingMapView.available(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (onMap) {
              return DrawingMapView(
                drawing: m.drawing,
                look: look,
                width: width,
                onTap: () => StructuredMessageDialogs.drawingViewer(context, m),
                noteColor: p.tonal,
                onNoteColor: p.onTonal,
              );
            }
            return Stack(
              children: [
                DrawingCanvas(
                  drawing: m.drawing,
                  look: look,
                  size: Size(width, math.min(width, 240)),
                ),
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () =>
                          StructuredMessageDialogs.drawingViewer(context, m),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        if (caption.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: MessageText(
              text: caption,
              style: TextStyle(
                color: p.body,
                fontSize: 14 * textScale,
                height: 1.3,
              ),
            ),
          ),
      ],
    );
  }

  /// A notice, or an alert in its level's colour. With [alert] it reads
  /// what later copies did to it.
  Widget _notice(BuildContext context, StructuredPalette p, NoticeMessage m) {
    final l10n = context.l10n;
    final clock = now ?? DateTime.now();
    final state = alert;
    String time(DateTime t) => DateTimeHelper.time(context, t);
    final test = state?.test ?? m.act == AlertAct.test;
    final stated = m.expiresFor(sentAt);
    final until = state == null ? stated : state.until;
    final expired = until != null && !until.isAfter(clock);
    final cancelled = state?.cancelledAt;
    final updated = state?.updatedAt;
    final doubted = state?.unverifiedFrom;
    final card = _scaffold(
      context,
      p,
      lead: _badge(p, iconFor(m)),
      overline: m.announcement
          ? l10n.structured_announcement
          : switch (m.wx?.level) {
              WxLevel.warning => l10n.alert_warning,
              WxLevel.watch => l10n.alert_watch,
              WxLevel.advisory => l10n.alert_advisory,
              WxLevel.statement => l10n.alert_statement,
              null => m.alert ? l10n.alert_general : l10n.structured_notice,
            },
      title: m.headline,
      titleSize: 18,
      richTitle: true,
      chips: [
        if (test) _chip(p, l10n.alert_test, highlight: true),
        if (cancelled != null)
          _chip(p, l10n.alert_cancelledAt(time(cancelled)), highlight: true)
        else if (doubted != null)
          _chip(
            p,
            state!.unverifiedCancel
                ? l10n.alert_cancelNotVerified(doubted)
                : l10n.alert_updateNotVerified(doubted),
            highlight: true,
          )
        else if (updated != null)
          _chip(p, l10n.alert_updated(time(updated)), highlight: true),
        if (cancelled == null && updated == null)
          if (expired)
            _chip(p, l10n.structured_expired)
          else if (stated != null)
            _chip(p, l10n.structured_until(_expiryText(context, m, stated))),
      ],
      lines: m.lines.skip(1).toList(),
      position: m.position,
      positionLabel: m.headline,
      actions: [
        if (m.position != null)
          _Action(
            Icons.map_outlined,
            l10n.structured_map,
            () => LinkHandler.openMapAt(context, m.position!, label: m.headline),
            primary: false,
          ),
      ],
    );
    final grey = state?.greyAt(clock) ?? (expired || test);
    if (!grey) return card;
    final status = cancelled != null
        ? l10n.alert_cancelledAt(time(cancelled))
        : updated != null
        ? l10n.alert_updated(time(updated))
        : test
        ? l10n.alert_test
        : l10n.structured_expired;
    return _folded(p, iconFor(m), m.headline, status, card);
  }

  /// A weather report or forecast: its readings as chips in this phone's
  /// units, greyed once stale or replaced.
  Widget _weather(BuildContext context, StructuredPalette p, WeatherMessage m) {
    final l10n = context.l10n;
    final clock = now ?? DateTime.now();
    final state = alert;
    final period = m.period;
    final updated = state?.updatedAt;
    final night = m.isNightAt(period?.start ?? state?.sentAt ?? clock);
    final stale = state?.greyAt(clock) ??
        !m.staleAt(sentAt ?? clock).isAfter(clock);
    final card = _scaffold(
      context,
      p,
      lead: _badge(p, skyIcon(m.values['sky'], night: night)),
      overline: period == null
          ? l10n.weather_report
          : l10n.weather_forecast(
              DateFormat.MMMEd(DateTimeHelper.localeOf(context))
                  .format(period.start),
            ),
      title: m.headline,
      titleSize: 18,
      richTitle: true,
      chips: [
        if (updated != null)
          _chip(
            p,
            l10n.alert_updated(DateTimeHelper.time(context, updated)),
            highlight: true,
          ),
        if (updated == null && stale) _chip(p, l10n.structured_expired),
      ],
      lines: m.lines.skip(1).toList(),
      // The readings across the card under the headline and its lines,
      // as a Location card's motion chips.
      keyRow: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _readingChips(context, p, m, night: night),
        ),
      ),
      position: m.position,
      positionLabel: m.headline,
      actions: [
        if (m.position != null)
          _Action(
            Icons.map_outlined,
            l10n.structured_map,
            () => LinkHandler.openMapAt(context, m.position!, label: m.headline),
            primary: false,
          ),
      ],
    );
    if (!stale) return card;
    final status = updated != null
        ? l10n.alert_updated(DateTimeHelper.time(context, updated))
        : l10n.structured_expired;
    return _folded(
      p,
      skyIcon(m.values['sky'], night: night),
      m.headline,
      status,
      card,
    );
  }

  static final _windShape = RegExp(
    r'^(?:(\S+)\s+)?(\d+(?:\.\d+)?\s?[a-z/]+)(?:\s+g(\d+(?:\.\d+)?))?$',
    caseSensitive: false,
  );
  static final _stageShape = RegExp(
    r'^(\d+(?:\.\d+)?)\s*/\s*(\d+(?:\.\d+)?)\s?(m|ft)$',
    caseSensitive: false,
  );

  /// Each `[number][unit]` in [raw] with a unit of [units] (alternatives,
  /// longest first) as [format] writes it; anything else as sent.
  static String _convert(
    String raw,
    String units,
    String? Function(String value) format,
  ) =>
      raw.replaceAllMapped(
        RegExp(
          '(?<![\\w.])(-?\\d+(?:\\.\\d+)?)\\s?($units)(?![a-z])',
          caseSensitive: false,
        ),
        (m) => format('${m[1]}${m[2]}') ?? m[0]!,
      );

  /// A report's readings in the order sent: an icon, the value in this
  /// phone's units, and what it is on a long press. A value without a unit
  /// it knows shows as sent.
  List<Widget> _readingChips(
    BuildContext context,
    StructuredPalette p,
    WeatherMessage m, {
    required bool night,
  }) {
    final l10n = context.l10n;
    final units = context.select<AppSettingsService, UnitSystem>(
      (s) => s.settings.unitSystem,
    );
    String temperature(String v) => _convert(
          v,
          '°?c|°?f',
          (t) => switch (Units.celsius(t)) {
            final c? => GeoFormat.temperatureText(c, units),
            null => null,
          },
        );
    String? speed(String v) => switch (Units.metresPerSecond(v)) {
          final s? => GeoFormat.speedText(s, units),
          null => null,
        };
    String distance(String v) => _convert(
          v,
          'km|mi|m',
          (d) => switch (Units.distance(d)) {
            final m? => GeoFormat.distanceText(m, units),
            null => null,
          },
        );
    String height(String v) => _convert(
          v,
          'm|ft',
          (h) => switch (Units.metres(h)) {
            final m? => GeoFormat.heightText(m, units, fine: true),
            null => null,
          },
        );
    String wind(String v) {
      final w = _windShape.firstMatch(v.trim());
      final mean = w == null ? null : speed(w[2]!);
      if (w == null || mean == null) return v;
      final unit = w[2]!.replaceFirst(RegExp(r'^[\d.\s]+'), '');
      final gust = w[3] == null ? null : speed('${w[3]}$unit');
      return [
        '${w[1] == null ? '' : '${w[1]} '}$mean',
        if (gust != null) l10n.weather_gusts(gust),
      ].join(', ');
    }

    String pressure(String v) => _convert(
          v,
          'hpa|mb|inhg',
          (h) => switch (Units.hectopascals(h)) {
            final hpa? => GeoFormat.pressureText(hpa, units),
            null => null,
          },
        );
    String precipitation(String v, bool snow) => _convert(
          v,
          'mm|cm|in',
          (x) => switch (Units.millimetres(x)) {
            final mm? => snow
                ? GeoFormat.snowText(mm, units)
                : GeoFormat.rainText(mm, units),
            null => null,
          },
        );
    String stage(String v) {
      final s = _stageShape.firstMatch(v.trim());
      if (s == null) return height(v);
      return '${height('${s[1]}${s[3]}')} / ${height('${s[2]}${s[3]}')}';
    }

    final wx = m.wx;
    return [
      for (final MapEntry(:key, :value) in m.values.entries)
        switch (key) {
          't' => _chip(p, temperature(value),
              icon: Icons.thermostat, tooltip: l10n.weather_temperature),
          'fl' => _chip(p, l10n.weather_feelsLike(temperature(value)),
              icon: Icons.accessibility_new, tooltip: l10n.weather_temperature),
          'dp' => _chip(p, l10n.weather_dewPoint(temperature(value)),
              icon: Icons.opacity, tooltip: l10n.weather_humidity),
          'hi' => _chip(p, l10n.weather_high(temperature(value)),
              icon: Icons.arrow_upward, tooltip: l10n.weather_temperature),
          'lo' => _chip(p, l10n.weather_low(temperature(value)),
              icon: Icons.arrow_downward, tooltip: l10n.weather_temperature),
          'sst' => _chip(p, l10n.weather_sea(temperature(value)),
              icon: Icons.pool, tooltip: l10n.weather_temperature),
          'rh' => _chip(p, value,
              icon: Icons.water_drop_outlined, tooltip: l10n.weather_humidity),
          'w' => _chip(p, wind(value),
              icon: Icons.air, tooltip: l10n.weather_wind),
          'p' => _chip(p, pressure(value),
              icon: Icons.compress, tooltip: l10n.weather_pressure),
          'sky' => _chip(p, _skyText(l10n, value),
              icon: skyIcon(value, night: night),
              tooltip: l10n.weather_skyLabel),
          'vis' => _chip(p, distance(value),
              icon: Icons.visibility, tooltip: l10n.weather_visibility),
          'cloud' => _chip(p, value,
              icon: Icons.cloud_queue, tooltip: l10n.weather_cloud),
          'rain' => _chip(p, precipitation(value, false),
              icon: Icons.water_drop, tooltip: l10n.weather_rain),
          'snow' => _chip(p, precipitation(value, true),
              icon: Icons.ac_unit, tooltip: l10n.weather_snow),
          'pop' => _chip(p, value,
              icon: Icons.umbrella, tooltip: l10n.weather_rainChance),
          'uv' => _chip(p, 'UV $value',
              icon: Icons.wb_sunny, tooltip: l10n.weather_uv),
          'aqi' => _chip(p, 'AQI $value',
              icon: Icons.masks, tooltip: l10n.weather_airQuality),
          'pm25' => _chip(p, 'PM2.5 $value',
              icon: Icons.masks, tooltip: l10n.weather_airQuality),
          'ltg' => _chip(p, distance(value),
              icon: Icons.bolt, tooltip: l10n.weather_lightning),
          'wave' => _chip(p, height(value),
              icon: Icons.waves, tooltip: l10n.weather_waves),
          'tide' => _chip(p, height(value),
              icon: Icons.water, tooltip: l10n.weather_tide),
          'stage' => _chip(p, stage(value),
              icon: Icons.straighten, tooltip: l10n.weather_river),
          'kp' => _chip(p, 'Kp $value',
              icon: Icons.satellite_alt, tooltip: l10n.weather_space),
          'sfi' => _chip(p, 'SFI $value',
              icon: Icons.satellite_alt, tooltip: l10n.weather_space),
          'sun' => _chip(p, value.replaceAll('-', '–'),
              icon: Icons.wb_twilight, tooltip: l10n.weather_sun),
          _ => _chip(p, value,
              icon: Icons.location_city, tooltip: l10n.weather_station),
        },
      if (wx != null)
        _chip(
          p,
          switch (wx.level) {
            WxLevel.warning => l10n.alert_warning,
            WxLevel.watch => l10n.alert_watch,
            WxLevel.advisory => l10n.alert_advisory,
            WxLevel.statement => l10n.alert_statement,
          },
          icon: _eventIcon(wx.event),
          tooltip: l10n.weather_alertInForce,
        ),
    ];
  }

  /// `sky=` in words: "Heavy thunderstorm, hail". A word MeshTrax doesn't
  /// know shows as sent.
  static String _skyText(AppLocalizations l10n, String sky) {
    final out = <String>[];
    String? intensity;
    for (final word in sky.toLowerCase().split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      if (word == 'light' || word == 'heavy') {
        intensity = word;
        continue;
      }
      final key = word.replaceAll('-', '_');
      final name = l10n.weather_sky(key);
      final shown = name == key ? word : name;
      out.add(switch (intensity) {
        'light' => l10n.weather_light(shown),
        'heavy' => l10n.weather_heavy(shown),
        _ => shown,
      });
      intensity = null;
    }
    final text = out.join(', ');
    return text.isEmpty ? sky : text[0].toUpperCase() + text.substring(1);
  }

  /// "Thu, Oct 30" for the end of a day, else "Thu, Oct 30, 6:00 PM".
  static String _expiryText(
    BuildContext context,
    NoticeMessage m,
    DateTime end,
  ) {
    final locale = DateTimeHelper.localeOf(context);
    if (m.expiresAtDayEnd) {
      return DateFormat.MMMEd(locale).format(m.expiryDay);
    }
    return '${DateFormat.MMMEd(locale).format(end)}, '
        '${DateTimeHelper.time(context, end)}';
  }

  Widget _event(BuildContext context, StructuredPalette p, EventMessage m) {
    final l10n = context.l10n;
    final clock = now ?? DateTime.now();
    final when = m.when;
    final past = !when.effectiveEnd.isAfter(clock);
    final days = EventWhen.daysBetween(clock, when.start);
    final dayCount = when.dayCount;
    final running = !past && days < 0;
    final relative = past
        ? l10n.structured_past
        : running && dayCount > 1
            ? l10n.structured_dayOfDays(1 - days, dayCount)
            : days <= 0
                ? l10n.structured_today
                : days == 1
                    ? l10n.structured_tomorrow
                    : l10n.structured_inDays(days);
    final card = _scaffold(
      context,
      p,
      lead: _dateTile(context, p, when),
      overline: l10n.structured_event,
      title: m.title,
      chips: [
        Tooltip(
          message: _whenText(context, m.when),
          child: _chip(p, relative, highlight: !past && days <= 0),
        ),
        _chip(p, _timeChip(context, m.when)),
      ],
      venue: m.place,
      position: m.position,
      positionLabel: m.title,
      actions: [
        if (!past)
          _Action(Icons.event_available, l10n.structured_addToCalendar,
              () => _addToCalendar(context, m)),
        if (m.position != null)
          _Action(
            Icons.map_outlined,
            l10n.structured_map,
            () => LinkHandler.openMapAt(context, m.position!, label: m.title),
            primary: false,
          ),
      ],
    );
    if (!past) return card;
    return _folded(p, Icons.event, m.title, l10n.structured_past, card);
  }

  Widget _share(BuildContext context, StructuredPalette p, ShareMessage m) {
    final l10n = context.l10n;
    final (have, isSelf) = context.select<MeshCoreConnector, (bool, bool)>(
      (c) => (_haveShared(c, m), _isSelf(c, m)),
    );
    final (overline, addLabel) = switch (m.kind) {
      ShareKind.channel => (l10n.structured_channel, l10n.structured_joinChannel),
      ShareKind.contact => (l10n.structured_contact, l10n.structured_addContact),
      ShareKind.room => (l10n.structured_room, l10n.structured_addRoom),
      ShareKind.repeater => (l10n.structured_repeater, l10n.structured_addRepeater),
      ShareKind.sensor => (l10n.structured_sensor, l10n.structured_addSensor),
    };
    final canOpen = m.kind == ShareKind.channel ||
        m.kind == ShareKind.contact ||
        m.kind == ShareKind.room;
    final _Action? action = isSelf
        ? null
        : !have
            ? _Action(Icons.add, addLabel,
                () => LinkHandler.handleMeshCoreLink(context, m.url))
            : canOpen
                ? _Action(Icons.chat_bubble_outline, l10n.structured_open,
                    () => _openShared(context, m))
                : _Action(Icons.check, l10n.structured_added, null,
                    primary: false);
    return _scaffold(
      context,
      p,
      lead: _badge(p, iconFor(m)),
      overline: overline,
      title: m.name.isEmpty ? overline : m.name,
      lines: [?m.note],
      // A channel's key is its secret: the join dialog shows it, not chat.
      keyRow: m.kind == ShareKind.channel
          ? null
          : _copyRow(
              context,
              p,
              text: '${m.keyHex.substring(0, 8).toUpperCase()}…',
              copy: m.keyHex,
            ),
      actions: [?action],
    );
  }

  static bool _haveShared(MeshCoreConnector c, ShareMessage m) {
    final key = m.keyHex.toLowerCase();
    if (m.kind == ShareKind.channel) {
      return c.channels.any((ch) => ch.idKey.toLowerCase() == key);
    }
    return c.contacts.any((ct) => ct.publicKeyHex.toLowerCase() == key);
  }

  static bool _isSelf(MeshCoreConnector c, ShareMessage m) =>
      m.kind != ShareKind.channel &&
      c.selfPublicKeyHex.toLowerCase() == m.keyHex.toLowerCase();

  void _openShared(BuildContext context, ShareMessage m) {
    final connector = context.read<MeshCoreConnector>();
    final key = m.keyHex.toLowerCase();
    if (m.kind == ShareKind.channel) {
      final channel = connector.channels
          .where((c) => c.idKey.toLowerCase() == key)
          .firstOrNull;
      if (channel == null) return;
      // Tapped inside that very chat: stay put, don't stack a second copy.
      final here = context.findAncestorWidgetOfExactType<ChannelChatScreen>();
      if (here != null && here.channel.idKey.toLowerCase() == key) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChannelChatScreen(channel: channel)),
      );
      return;
    }
    final contact = connector.contacts
        .where((c) => c.publicKeyHex.toLowerCase() == key)
        .firstOrNull;
    if (contact == null) return;
    final here = context.findAncestorWidgetOfExactType<ChatScreen>();
    if (here != null && here.contact.publicKeyHex.toLowerCase() == key) return;
    // A room asks for its password when none is remembered.
    ChatScreen.open(context, contact);
  }

  Widget _locationCard(
    BuildContext context,
    StructuredPalette p,
    LocationMessage m,
  ) {
    final l10n = context.l10n;
    final title = locationTitle(
      l10n,
      m,
      isOutgoing: isOutgoing,
      senderName: senderName,
    );
    // A place without a title gets no name on the map either.
    final pinLabel = m.label == null ? null : title;
    return _scaffold(
      context,
      p,
      lead: _badge(p, Icons.location_on),
      overline: m.label == null || m.isSendersOwn ? null : l10n.chat_location,
      title: title,
      chips: [
        // When the sender was there, or will be, in this phone's time.
        if (m.at case final t?)
          _chip(
            p,
            DateTimeHelper.timeWithDay(context, t.toLocal()),
            icon: Icons.schedule,
            tooltip: l10n.location_time,
          ),
        ..._motionChips(context, p, m),
      ],
      lines: [?m.note],
      position: m.position,
      positionLabel: pinLabel,
      actions: [
        _Action(Icons.map_outlined, l10n.structured_openMap,
            () => LinkHandler.openMapAt(context, m.position, label: pinLabel)),
        _Action(
          Icons.near_me_outlined,
          l10n.structured_navigate,
          () => NavigateHelper.navigate(context, m.position, label: pinLabel),
          primary: false,
        ),
      ],
    );
  }

  Widget _scaffold(
    BuildContext context,
    StructuredPalette p, {
    required Widget lead,
    String? overline,
    required String title,
    double titleSize = 21,

    /// Markdown and tappable links in the title: written text, not a name.
    bool richTitle = false,
    List<Widget> chips = const [],
    String? venue,
    List<String> lines = const [],
    LatLng? position,
    String? positionLabel,
    Widget? keyRow,
    List<_Action> actions = const [],
  }) {
    final l10n = context.l10n;
    final link = message.link;
    final allActions = [
      ...actions,
      if (link != null)
        _Action(Icons.open_in_new, l10n.structured_details,
            () => LinkHandler.handleLinkTap(context, link),
            primary: actions.isEmpty),
    ];
    final bodyStyle =
        TextStyle(color: p.body, fontSize: 14 * textScale, height: 1.3);
    final titleStyle = TextStyle(
      color: p.title,
      fontSize: titleSize * textScale,
      fontWeight: FontWeight.w500,
      height: 1.2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            lead,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (overline != null)
                    Text(
                      overline.toUpperCase(),
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 11 * textScale,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  if (richTitle)
                    MessageText(text: title, style: titleStyle)
                  else
                    Text(title, style: titleStyle),
                  if (chips.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 4, children: chips),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (venue != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.place_outlined, size: 18 * textScale, color: p.ink),
              const SizedBox(width: 6),
              Flexible(child: MessageText(text: venue, style: bodyStyle)),
            ],
          ),
        ],
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: MessageText(text: line, style: bodyStyle),
          ),
        if (position != null) ...[
          const SizedBox(height: 12),
          _map(context, p, position, positionLabel),
          const SizedBox(height: 2),
          _copyRow(
            context,
            p,
            text: StructuredMessage.formatCoordinates(position),
          ),
        ],
        ?keyRow,
        for (final line in message.extraText)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: MessageText(text: line, style: bodyStyle),
          ),
        for (final e in message.extensions.entries)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${e.key}: ${e.value}',
              style: TextStyle(color: p.muted, fontSize: 12 * textScale),
            ),
          ),
        if (allActions.isNotEmpty) ...[
          SizedBox(height: position != null || keyRow != null ? 6 : 14),
          _actionRow(context, p, allActions),
        ],
      ],
    );
  }

  Widget _badge(StructuredPalette p, IconData icon) => Container(
        width: 40 * textScale,
        height: 40 * textScale,
        decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
        child: Icon(icon, size: 22 * textScale, color: p.onAccent),
      );

  /// Month over day; a multi-day event shows its range, "OCT / 20–22" or
  /// "OCT–NOV / 30–2".
  Widget _dateTile(BuildContext context, StructuredPalette p, EventWhen when) {
    final locale = DateTimeHelper.localeOf(context);
    final month = DateFormat.MMM(locale);
    final day = DateFormat.d(locale);
    final start = when.start;
    final end = when.dayCount > 1 ? when.end : null;
    final months = end == null || end.month == start.month
        ? month.format(start)
        : '${month.format(start)}–${month.format(end)}';
    final days =
        end == null ? day.format(start) : '${day.format(start)}–${day.format(end)}';
    return Container(
      constraints: BoxConstraints(minWidth: 56 * textScale),
      height: 62 * textScale,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: p.accent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            months.toUpperCase(),
            style: TextStyle(
              color: p.onAccent,
              fontSize: 12 * textScale,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              height: 1.1,
            ),
          ),
          Text(
            days,
            style: TextStyle(
              color: p.onAccent,
              fontSize: (end == null ? 26 : 22) * textScale,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  /// [icon] turned by [degrees] when given; [tooltip] names what it shows.
  Widget _chip(
    StructuredPalette p,
    String text, {
    bool highlight = false,
    IconData? icon,
    double? degrees,
    String? tooltip,
  }) {
    final color = highlight ? p.onAccent : p.onTonal;
    final label = Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 12 * textScale,
        fontWeight: FontWeight.w500,
      ),
    );
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: highlight ? p.accent : p.tonal,
        borderRadius: BorderRadius.circular(999),
      ),
      child: icon == null
          ? label
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.rotate(
                  angle: (degrees ?? 0) * math.pi / 180,
                  child: Icon(icon, size: 14 * textScale, color: color),
                ),
                const SizedBox(width: 4),
                label,
              ],
            ),
    );
    return tooltip == null ? chip : Tooltip(message: tooltip, child: chip);
  }

  /// Which way, how fast and how high the sender was going, as the map
  /// shows it for TRAX.
  List<Widget> _motionChips(
    BuildContext context,
    StructuredPalette p,
    LocationMessage m,
  ) {
    if (m.altitude == null && m.heading == null && m.speed == null) {
      return const [];
    }
    final l10n = context.l10n;
    final units = context.select<AppSettingsService, UnitSystem>(
      (s) => s.settings.unitSystem,
    );
    return [
      if (m.isStill)
        _chip(p, l10n.map_notMoving, icon: Icons.pause_circle_outline)
      else ...[
        if (m.heading case final h?)
          _chip(p, GeoFormat.headingText(h),
              icon: Icons.north, degrees: h, tooltip: l10n.map_heading),
        if (m.speed case final v?)
          _chip(p, GeoFormat.speedText(v, units),
              icon: Icons.speed, tooltip: l10n.map_speed),
      ],
      if (m.altitude case final a?)
        _chip(p, GeoFormat.heightText(a, units),
            icon: Icons.terrain, tooltip: l10n.gps_altitude),
    ];
  }

  Widget _map(
    BuildContext context,
    StructuredPalette p,
    LatLng position,
    String? label,
  ) {
    final (lat, lon, old, knownAt) = context.select<MeshCoreConnector,
        (double?, double?, bool, DateTime?)>(
      (c) => (
        c.selfLatitude,
        c.selfLongitude,
        c.selfPositionMayBeOld,
        c.selfPositionMayBeOld ? c.selfGpsChangedAt : null,
      ),
    );
    final units = context.select<AppSettingsService, UnitSystem>(
      (s) => s.settings.unitSystem,
    );
    final offset = GeoFormat.isValidPosition(lat, lon)
        ? GeoFormat.offset(LatLng(lat!, lon!), position, units)
        : null;
    // Measured from a position that may be old: the map's mark, under it.
    final lastKnown = !old
        ? null
        : knownAt == null
            ? context.l10n.map_lastKnown
            : context.l10n.map_lastKnownAt(DateTimeHelper.time(context, knownAt));
    return Stack(
      children: [
        MiniMap(
          position: position,
          label: label,
          markerColor: p.pin,
          height: 170,
          sos: message is SosMessage,
        ),
        // Your own shared spot is "0 m N" away: say nothing.
        if (offset != null && offset.meters >= 50)
          Positioned(
            left: 10,
            bottom: 10,
            child: IgnorePointer(
              child: _distanceLabel(p, offset, lastKnown),
            ),
          ),
      ],
    );
  }

  Widget _distanceLabel(
    StructuredPalette p,
    GeoOffset offset,
    String? lastKnown,
  ) =>
      Container(
        padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
        decoration: BoxDecoration(
          color: p.scrim.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(lastKnown == null ? 999 : 12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.rotate(
                  angle: offset.bearing * math.pi / 180,
                  child: Icon(
                    lastKnown == null
                        ? Icons.navigation
                        : Icons.navigation_outlined,
                    size: 13,
                    color: p.onScrim,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  offset.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            if (lastKnown != null)
              Text(
                lastKnown,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
          ],
        ),
      );

  /// Small mono text that copies [copy] (or [text]) when tapped.
  Widget _copyRow(
    BuildContext context,
    StructuredPalette p, {
    required String text,
    String? copy,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        Clipboard.setData(ClipboardData(text: copy ?? text));
        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.common_copiedToClipboard),
        );
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: p.muted,
                  fontSize: 12 * textScale,
                  // "monospace" only exists on Android.
                  fontFamily: 'monospace',
                  fontFamilyFallback: const ['Menlo', 'Consolas', 'DejaVu Sans Mono'],
                ),
              ),
            ),
            Icon(Icons.copy_rounded, size: 16, color: p.muted),
          ],
        ),
      ),
    );
  }

  Widget _actionRow(
    BuildContext context,
    StructuredPalette p,
    List<_Action> actions,
  ) {
    final first = actions.first;
    final second = actions.length > 1 ? actions[1] : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _button(context, p, first)),
            if (second != null) ...[
              const SizedBox(width: 8),
              _button(context, p, second),
            ],
          ],
        ),
        if (actions.length > 2) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final a in actions.skip(2)) _button(context, p, a)],
          ),
        ],
      ],
    );
  }

  Widget _button(BuildContext context, StructuredPalette p, _Action a) {
    return FilledButton.icon(
      onPressed: a.onTap,
      style: FilledButton.styleFrom(
        backgroundColor: a.primary ? p.accent : p.tonal,
        foregroundColor: a.primary ? p.onAccent : p.onTonal,
        disabledBackgroundColor: p.tonal,
        disabledForegroundColor: p.onTonal,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
        // From the theme, or the label loses the app's font family.
        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 14 * textScale,
              fontWeight: FontWeight.w600,
            ),
      ),
      icon: Icon(a.icon, size: 18),
      label: Text(a.label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }

  /// "All day", "3 days" (the dates are in the tile), "6:30 PM – 8:00 PM",
  /// or "6:00 PM – Sat 12:00 PM" when it ends on another day.
  static String _timeChip(BuildContext context, EventWhen when) {
    final l10n = context.l10n;
    String time(DateTime t) => DateTimeHelper.time(context, t);
    final start = when.start;
    final end = when.end;
    if (when.allDay) {
      return when.dayCount > 1
          ? l10n.structured_days(when.dayCount)
          : l10n.structured_allDay;
    }
    if (end == null) return time(start);
    if (_sameDay(start, end)) return '${time(start)} – ${time(end)}';
    return '${time(start)} – ${DateTimeHelper.weekday(context, end)} ${time(end)}';
  }

  static String _whenText(BuildContext context, EventWhen when) {
    final l10n = context.l10n;
    final day = DateFormat.yMMMEd(DateTimeHelper.localeOf(context));
    String time(DateTime t) => DateTimeHelper.time(context, t);
    final start = when.start;
    final end = when.end;
    if (when.allDay) {
      final text = day.format(start);
      if (end == null || _sameDay(start, end)) return '$text · ${l10n.structured_allDay}';
      return '$text – ${day.format(end)}';
    }
    final head = '${day.format(start)} ${time(start)}';
    if (end == null) return head;
    if (_sameDay(start, end)) return '$head – ${time(end)}';
    return '$head – ${day.format(end)} ${time(end)}';
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _addToCalendar(BuildContext context, EventMessage event) async {
    final ok = await CalendarExport.addEvent(event);
    if (!ok && context.mounted) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.structured_calendarFailed),
        backgroundColor: Colors.red,
      );
    }
  }
}

/// A card that no longer applies: [folded] with a down arrow until tapped,
/// then [open] with an up arrow that folds it again.
class _FoldedCard extends StatefulWidget {
  final Widget folded;
  final Widget open;

  const _FoldedCard({required this.folded, required this.open});

  @override
  State<_FoldedCard> createState() => _FoldedCardState();
}

class _FoldedCardState extends State<_FoldedCard> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final colour = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _open = !_open),
      child: Row(
        crossAxisAlignment: _open
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Expanded(child: _open ? widget.open : widget.folded),
          Icon(_open ? Icons.expand_less : Icons.expand_more, color: colour),
        ],
      ),
    );
  }
}

/// The one meta line under a card: "12:29 · A277 › BEEF (2) · ⟲ 3", with the
/// delivery ticks on the right. Ticks keep their own status colours. An
/// alert's ends with who issued it, relayed: it is not an official
/// warning system.
class StructuredCardFooter extends StatelessWidget {
  final StructuredMessage message;
  final String? time;

  /// Hop prefixes as the screens format them ("A277,BEEF").
  final String? path;
  final int repeats;
  final List<String> extra;
  final Widget? status;

  const StructuredCardFooter({
    super.key,
    required this.message,
    this.time,
    this.path,
    this.repeats = 0,
    this.extra = const [],
    this.status,
  });

  /// Whether [message] has a footer of its own, shown even when the screen
  /// shows no time or ticks: an alert's.
  static bool showsAlways(StructuredMessage message) =>
      message is NoticeMessage && message.isAlert;

  @override
  Widget build(BuildContext context) {
    final p = StructuredPalette.of(context, message);
    final style = TextStyle(fontSize: 12, color: p.muted);
    final spans = <InlineSpan>[];
    void add(InlineSpan span) {
      if (spans.isNotEmpty) spans.add(const TextSpan(text: ' · '));
      spans.add(span);
    }

    if (time != null) add(TextSpan(text: time));
    if (path != null && path!.isNotEmpty) {
      add(TextSpan(
        text:
            '${PathHelper.arrowHops(path!)}\u00A0(${PathHelper.hopsIn(path!)})',
      ));
    }
    if (repeats > 0) {
      add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.repeat, size: 12, color: p.muted),
            const SizedBox(width: 2),
            Text('$repeats', style: style),
          ],
        ),
      ));
    }
    for (final e in extra) {
      add(TextSpan(text: e));
    }
    if (message case NoticeMessage(isAlert: true, :final source)) {
      final l10n = context.l10n;
      add(TextSpan(
        text: source == null
            ? l10n.alert_relayed
            : l10n.alert_relayedFrom(source),
      ));
    }
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(child: Text.rich(TextSpan(style: style, children: spans))),
          if (status != null) ...[const SizedBox(width: 8), status!],
        ],
      ),
    );
  }
}
