import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart' show listEquals;

import 'package:material_ui/material_ui.dart';

import '../connector/meshcore_protocol.dart';
import '../helpers/path_helper.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../services/path_trace_run.dart';
import '../services/path_trace_session.dart';
import 'path_trace_timeline.dart';

/// A path trace put together on the map, in a sheet over the bottom of the
/// map that slides between a bar (what to do next) and open (the way, and
/// Trace), or a panel at the [side] on a wide screen: the line of sight
/// sheet's place and manner (owner, 2026-11-29: "Make it follow the flow of
/// other UI like Trax and LOS"). It took the place of a card of six
/// buttons with no words on them.
class PathTraceSheet extends StatefulWidget {
  final PathTraceSession session;
  final VoidCallback onClose;

  /// Sends the trace the session describes.
  final VoidCallback onTrace;

  /// The nodes that pass a trace on: for a repeater typed by its code or
  /// name.
  final List<Contact> Function() nodes;

  /// A repeater's name by its code ([width] bytes, hex), or null when no
  /// contact has it.
  final String? Function(String code, int width) nameOf;
  final bool side;

  /// As [RouteSheet.bottomInset].
  final double bottomInset;

  /// How much of the map's bottom the sheet covers, as it slides.
  final ValueChanged<double>? onHeight;

  /// The trace that was sent, while the sheet shows how it went in place
  /// of the way being put together.
  final PathTraceRun? run;

  /// Sends the same trace again; and back to putting the way together.
  final VoidCallback? onTraceAgain;
  final VoidCallback? onChangeWay;

  /// The radio's spreading factor, by which a level is graded.
  final int? spreadingFactor;

  const PathTraceSheet({
    super.key,
    required this.session,
    required this.onClose,
    required this.onTrace,
    required this.nodes,
    required this.nameOf,
    this.side = false,
    this.bottomInset = 0,
    this.onHeight,
    this.run,
    this.onTraceAgain,
    this.onChangeWay,
    this.spreadingFactor,
  });

  @override
  State<PathTraceSheet> createState() => PathTraceSheetState();
}

class PathTraceSheetState extends State<PathTraceSheet> {
  final _sheet = DraggableScrollableController();
  final _headerKey = GlobalKey();
  final _bodyKey = GlobalKey();
  ScrollController? _scroll;

  // The sliding is the line of sight sheet's (line_of_sight_sheet.dart),
  // kept the same so the two tools move alike.
  double _bar = 96, _open = 260;
  double room = 0;
  bool _lowered = false;
  bool _toRest = true;
  bool _stopsBuilt = false;

  @override
  void initState() {
    super.initState();
    _sheet.addListener(_onSlide);
  }

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  double get _low => (_bar / room).clamp(0.0, 1.0);
  double get _top => (_open / room).clamp(_low, 1.0);
  double get _rest => (math.min(_open, 0.6 * room) / room).clamp(_low, _top);

  var _reporting = false;

  void _onSlide() {
    if (_reporting || widget.onHeight == null) return;
    _reporting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reporting = false;
      if (!mounted || !_sheet.isAttached || room == 0) return;
      widget.onHeight?.call(_sheet.pixels + widget.bottomInset);
    });
  }

  /// Brings a raised sheet back down; false when it wasn't raised.
  bool lower() {
    if (!_sheet.isAttached || room == 0 || _sheet.size <= _rest + 0.02) {
      return false;
    }
    _slideTo(_rest);
    return true;
  }

  void _toggle() {
    if (!_sheet.isAttached || room == 0) return;
    _lowered = _sheet.size > _low + 0.02;
    _slideTo(_lowered ? _low : _rest);
  }

  void _slideTo(double size) {
    if (size < 1 && (_scroll?.hasClients ?? false)) _scroll!.jumpTo(0);
    _sheet.animateTo(
      size,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  double _heightOf(GlobalKey key) =>
      (key.currentContext?.findRenderObject() as RenderBox?)?.size.height ?? 0;

  void _measure() {
    if (!mounted) return;
    final bar = _heightOf(_headerKey);
    if (bar == 0) return;
    final open = bar + _heightOf(_bodyKey);
    if (bar != _bar || open != _open) {
      setState(() {
        _bar = bar;
        _open = open;
        _toRest = true;
        _stopsBuilt = false;
      });
      return;
    }
    if (_toRest && _stopsBuilt && _sheet.isAttached && room > 0) {
      _toRest = false;
      _sheet.jumpTo(_lowered ? _low : _rest);
      _onSlide();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Each listened to as it is, never merged anew at a build: a sheet on
    // its way out is still built after the map has let go of its trace,
    // and must not start listening to it again.
    return ListenableBuilder(
      listenable: widget.session,
      // The same two builders with or without a trace sent, so the sheet
      // under them is kept, and its slide with it.
      builder: (context, _) => ListenableBuilder(
        listenable: widget.run ?? _noRun,
        builder: (context, _) => _slidingSheet(),
      ),
    );
  }

  // Listened to while no trace has been sent: it never speaks.
  static final _noRun = ValueNotifier<bool>(false);

  Widget _slidingSheet() {
    return Builder(
      builder: (context) {
        if (widget.side) return _content(null);
        return Padding(
          padding: EdgeInsets.only(bottom: widget.bottomInset),
          child: LayoutBuilder(
            builder: (context, box) {
              if (box.maxHeight != room) {
                room = box.maxHeight;
                _toRest = true;
              }
              _stopsBuilt = true;
              WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
              final low = _low, top = _top, rest = _rest;
              return NotificationListener<DraggableScrollableNotification>(
                // Scaffold dims the map under a tall bottom sheet: not this
                // one.
                onNotification: (n) {
                  _lowered = n.extent <= low + 0.01;
                  return true;
                },
                child: DraggableScrollableSheet(
                  controller: _sheet,
                  expand: false,
                  shouldCloseOnMinExtent: false,
                  snap: true,
                  snapSizes: [if (rest - low > 0.02 && top - rest > 0.02) rest],
                  minChildSize: low,
                  initialChildSize: _lowered ? low : rest,
                  maxChildSize: top,
                  builder: (context, scroll) {
                    _scroll = scroll;
                    return ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          dragDevices: PointerDeviceKind.values.toSet(),
                        ),
                        child: _content(scroll),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _content(ScrollController? scroll) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      child: SafeArea(
        top: false,
        right: false,
        child: NotificationListener<ViewportNotificationMixin>(
          onNotification: (_) => true,
          child: CustomScrollView(
            controller: scroll,
            slivers: [
              PinnedHeaderSliver(
                child: KeyedSubtree(key: _headerKey, child: _header()),
              ),
              SliverToBoxAdapter(
                child: KeyedSubtree(key: _bodyKey, child: _body()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PathTraceSession get _s => widget.session;

  /// What to do next, in a sentence.
  String _sentence() {
    final l10n = context.l10n;
    final s = _s;
    if (s.plan != null) return l10n.pathTrace_pathfinderPicked;
    if (!s.ownWay) return l10n.pathTrace_tapDestination;
    // The tap went to a node Pathfinder has no way to.
    if (s.noWayTo case final node?) {
      return l10n.pathTrace_noWayToPick(node.name);
    }
    return s.picked.isEmpty ? l10n.pathTrace_pickWay : l10n.pathTrace_pickNext;
  }

  Widget _header() {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      child: InkWell(
        onTap: widget.side ? null : _toggle,
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.side)
                const SizedBox(height: 8)
              else
                SizedBox(
                  height: 16,
                  child: Center(
                    child: Container(
                      width: 32,
                      height: 4,
                      decoration: BoxDecoration(
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: widget.run != null
                        ? _runTitle(widget.run!)
                        : Text(
                            l10n.contacts_pathTrace,
                            style: theme.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close),
                    tooltip: l10n.common_close,
                    onPressed: widget.onClose,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12, bottom: 10),
                child: Text(
                  widget.run != null ? _runSentence(widget.run!) : _sentence(),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  // ---- a trace that was sent --------------------------------------------

  String _seconds(Duration took) =>
      (took.inMilliseconds / 1000).toStringAsFixed(1);

  String _stopName(String code, int width) =>
      widget.nameOf(code, width) ?? code.toUpperCase();

  /// The word the answer comes down to, in its colour.
  Widget _runTitle(PathTraceRun run) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (word, color, beside) = switch (run.state) {
      PathTraceRunState.reached => (
        l10n.pathTrace_reached,
        Colors.green,
        run.answer!.tryNumber == 1
            ? l10n.pathTrace_tookFirstTry(_seconds(run.answer!.took))
            : l10n.pathTrace_tookTry(
                _seconds(run.answer!.took),
                run.answer!.tryNumber,
              ),
      ),
      PathTraceRunState.noAnswer => (
        l10n.pathTrace_noAnswer,
        Colors.red,
        l10n.pathTrace_triesCount(run.tries),
      ),
      PathTraceRunState.notSent => (l10n.pathTrace_notSent, Colors.red, ''),
      PathTraceRunState.trying => (
        run.tryNumber <= 1
            ? l10n.pathTrace_tracing
            : l10n.pathTrace_tryingAgain,
        Colors.amber,
        l10n.pathTrace_tryOf(run.tryNumber, run.tries),
      ),
    };
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            word,
            style: theme.textTheme.titleMedium!.copyWith(
              color: onColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            beside,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
        ),
      ],
    );
  }

  /// The answer, or how it stands, in a sentence.
  String _runSentence(PathTraceRun run) {
    final l10n = context.l10n;
    switch (run.state) {
      case PathTraceRunState.notSent:
        return switch (run.notSent) {
          PathTraceNotSent.width => l10n.pathTrace_notSentWidth(run.way.width),
          PathTraceNotSent.offline => l10n.pathTrace_notSentOffline,
          _ => l10n.pathTrace_notSentRefused,
        };
      case PathTraceRunState.trying:
        return run.tryNumber <= 1
            ? l10n.pathTrace_waiting
            : l10n.pathTrace_noAnswerSoFar;
      case PathTraceRunState.noAnswer:
        final other = run.ways.any((w) => !listEquals(w.path, run.ways.first.path));
        return other
            ? l10n.pathTrace_didNotComeBackEither
            : l10n.pathTrace_didNotComeBack;
      case PathTraceRunState.reached:
        final a = run.answer!;
        final parts = <String>[
          if (a.way.outHops != null) l10n.pathTrace_thereAndBack,
        ];
        if (a.levels.length == a.hops.length + 1 && a.hops.isNotEmpty) {
          var worst = 0;
          for (var i = 1; i < a.levels.length; i++) {
            if (a.levels[i] < a.levels[worst]) worst = i;
          }
          final you = l10n.pathTrace_you;
          parts.add(l10n.pathTrace_weakestLink(
            worst == 0 ? you : _stopName(a.hops[worst - 1], a.width),
            worst == a.hops.length ? you : _stopName(a.hops[worst], a.width),
          ));
        }
        if (a.late) parts.add(l10n.pathTrace_cameLate);
        return parts.join(' ');
    }
  }

  Widget _runBody(PathTraceRun run) {
    final l10n = context.l10n;
    final answer = run.answer;
    // The way of the try that was answered, which need not be the last.
    final way = answer?.way ?? run.way;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (run.state == PathTraceRunState.trying)
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: LinearProgressIndicator(minHeight: 3),
            ),
          PathTraceTimeline(
            hops: answer?.hops ?? way.hops,
            width: answer?.width ?? way.width,
            levels: answer?.levels,
            outHops: way.outHops,
            nameOf: widget.nameOf,
            spreadingFactor: widget.spreadingFactor,
          ),
          if (run.state != PathTraceRunState.trying)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: widget.onTraceAgain,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.pathTrace_again),
                  ),
                  if (widget.onChangeWay != null)
                    TextButton(
                      onPressed: widget.onChangeWay,
                      child: Text(l10n.pathTrace_changeWay),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// A repeater as the sheet names it: its name, then its two-byte code in
  /// a quieter hand (owner, 2026-11-29: "We do need to include the two
  /// byte prefix"). The code alone when no contact has it.
  InlineSpan _repeater(String? name, String code) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return TextSpan(
      children: [
        if (name != null) TextSpan(text: '$name '),
        TextSpan(text: code.toUpperCase(), style: name == null ? null : quiet),
      ],
    );
  }

  /// The two-byte code of a picked repeater, or its code as typed.
  String _codeOf(PathTraceStop stop) => switch (stop.contact) {
    final c? => PathHelper.hopHex(
      PathHelper.pubKeyPrefix(c.publicKey, stride: 2),
    ),
    null => stop.code,
  };

  String? _nameOf(PathTraceStop stop) =>
      stop.contact?.name ?? widget.nameOf(stop.code, _s.radioWidth);

  /// A way in names and codes: [before], the repeaters, [after].
  InlineSpan _way(
    Iterable<String> codes,
    int width, {
    String? before,
    String? after,
  }) {
    final parts = <InlineSpan>[
      if (before != null) TextSpan(text: before),
      for (final code in codes) _repeater(widget.nameOf(code, width), code),
      if (after != null) TextSpan(text: after),
    ];
    return TextSpan(
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) const TextSpan(text: ' › '),
          parts[i],
        ],
      ],
    );
  }

  Widget _body() {
    if (widget.run case final run?) return _runBody(run);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final s = _s;
    final plan = s.plan;
    final you = l10n.pathTrace_you;
    final link = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      visualDensity: VisualDensity.compact,
    );
    final trace = FilledButton.icon(
      onPressed: s.ready ? widget.onTrace : null,
      icon: const Icon(Icons.radar),
      label: Text(l10n.pathTrace_trace),
    );

    final List<Widget> children;
    if (plan != null) {
      final to = s.picked.single;
      children = [
        _Row(
          label: l10n.pathTrace_to,
          text: _repeater(_nameOf(to), _codeOf(to)),
        ),
        _Row(
          label: l10n.pathTrace_out,
          text: _way(plan.outHops, plan.width, before: you),
        ),
        _Row(
          label: l10n.pathTrace_back,
          text: _way(plan.backHops, plan.width, after: you),
          note: plan.back == null ? l10n.pathTrace_backIsGuess : null,
        ),
        const SizedBox(height: 8),
        trace,
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            style: link,
            onPressed: s.chooseOwnWay,
            child: Text(l10n.pathTrace_chooseMyself),
          ),
        ),
      ];
    } else if (!s.ownWay) {
      children = [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            style: link,
            onPressed: s.chooseOwnWay,
            child: Text(l10n.pathTrace_chooseMyself),
          ),
        ),
      ];
    } else {
      children = [
        for (var i = 0; i < s.picked.length; i++)
          _Row(
            label: '${i + 1}',
            text: _repeater(_nameOf(s.picked[i]), _codeOf(s.picked[i])),
            trailing: IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 18),
              tooltip: l10n.common_remove,
              onPressed: () => s.removeAt(i),
            ),
          ),
        _CodeField(
          width: s.radioWidth,
          nodes: widget.nodes,
          onAdd: (code, contact) => s.addCode(code, contact: contact),
        ),
        // One row to tap and to read out, the switch with its words.
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(
            l10n.pathTrace_backSameWay,
            style: theme.textTheme.bodyMedium,
          ),
          value: s.backSameWay,
          onChanged: (value) => s.backSameWay = value,
        ),
        trace,
        if (s.pathfinderRuns)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              style: link,
              onPressed: () {
                final last = s.picked.lastOrNull;
                if (!s.letPathfinderChoose()) {
                  final name = _nameOf(last!) ?? last.code;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.pathTrace_noWayShort(name))),
                  );
                }
              },
              child: Text(l10n.pathTrace_letPathfinder),
            ),
          ),
      ];
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// A row of the sheet: what it is, and its text, as the line of sight
/// sheet's From and To.
class _Row extends StatelessWidget {
  final String label;
  final InlineSpan text;

  /// A line under the text, in a quieter hand.
  final String? note;
  final Widget? trailing;

  const _Row({
    required this.label,
    required this.text,
    this.note,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56),
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                label,
                style: theme.textTheme.labelLarge!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  text,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
                if (note != null)
                  Text(
                    note!,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// The box a repeater is added by: its code or name typed, and one of the
/// nodes that fit tapped. Several codes may be pasted at once.
class _CodeField extends StatefulWidget {
  /// The radio's code width, in bytes.
  final int width;
  final List<Contact> Function() nodes;
  final void Function(String code, Contact? contact) onAdd;

  const _CodeField({
    required this.width,
    required this.nodes,
    required this.onAdd,
  });

  @override
  State<_CodeField> createState() => _CodeFieldState();
}

enum _Wrong { none, codeLength, noName }

class _CodeFieldState extends State<_CodeField> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  var _wrong = _Wrong.none;

  static final _hex = RegExp(r'^[0-9A-Fa-f ,]+$');

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  int get _chars => widget.width * 2;

  String get _typed => _text.text.trim();

  /// The codes typed, or null when the text is not whole codes.
  List<String>? get _codes {
    if (!_hex.hasMatch(_typed)) return null;
    final codes = <String>[];
    for (final token in _typed.split(RegExp('[ ,]+'))) {
      if (token.isEmpty) continue;
      if (token.length % _chars != 0) return null;
      for (var i = 0; i < token.length; i += _chars) {
        codes.add(token.substring(i, i + _chars).toUpperCase());
      }
    }
    return codes.isEmpty ? null : codes;
  }

  String _codeOf(Contact c) => PathHelper.hopHex(
    PathHelper.pubKeyPrefix(c.publicKey, stride: widget.width),
  );

  List<Contact> _withCode(String code) => [
    for (final c in widget.nodes())
      if (_codeOf(c) == code) c,
  ];

  /// The nodes the text fits: a code that begins so first, then a name
  /// that begins so, then one that has it anywhere.
  List<Contact> _found() {
    final want = _typed.toLowerCase();
    if (want.isEmpty || (_codes?.length ?? 0) > 1) return const [];
    final byCode = <Contact>[], byStart = <Contact>[], byPart = <Contact>[];
    for (final c in widget.nodes()) {
      final name = c.name.toLowerCase();
      if (_codeOf(c).toLowerCase().startsWith(want)) {
        byCode.add(c);
      } else if (name.startsWith(want)) {
        byStart.add(c);
      } else if (name.contains(want)) {
        byPart.add(c);
      }
    }
    int byName(Contact a, Contact b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return [
      ...byCode..sort(byName),
      ...byStart..sort(byName),
      ...byPart..sort(byName),
    ];
  }

  void _clear() {
    _text.clear();
    _focus.requestFocus();
    setState(() => _wrong = _Wrong.none);
  }

  void _addTyped() {
    if (_typed.isEmpty) return;
    if (_codes case final codes?) {
      for (final code in codes) {
        // Named when only one node has it; else the map names it as it
        // names a code Pathfinder heard.
        final having = _withCode(code);
        widget.onAdd(code, having.length == 1 ? having.single : null);
      }
      _clear();
      return;
    }
    final found = _found();
    if (found.length == 1) return _addContact(found.single);
    if (found.isEmpty) {
      setState(
        () =>
            _wrong = _hex.hasMatch(_typed) ? _Wrong.codeLength : _Wrong.noName,
      );
    }
  }

  void _addContact(Contact c) {
    widget.onAdd(_codeOf(c), c);
    _clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final codes = _codes;
    final found = _found();
    final unknown =
        codes != null && codes.length == 1 && _withCode(codes.single).isEmpty
        ? codes.single
        : null;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _text,
            focusNode: _focus,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              isDense: true,
              border: const OutlineInputBorder(),
              labelText: l10n.pathTrace_addByCodeOrName,
              hintText: widget.width == 1 ? 'A2' : 'A277',
              errorText: switch (_wrong) {
                _Wrong.codeLength => l10n.pathTrace_codeLength(_chars),
                _Wrong.noName => l10n.pathTrace_noSuchName,
                _Wrong.none => null,
              },
              suffixIcon: IconButton(
                icon: const Icon(Icons.add),
                tooltip: l10n.common_add,
                onPressed: codes != null || found.length == 1
                    ? _addTyped
                    : null,
              ),
            ),
            onChanged: (_) => setState(() => _wrong = _Wrong.none),
            onSubmitted: (_) => _addTyped(),
          ),
          for (final c in found.take(4))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              // As the map draws it.
              leading: Icon(switch (c.type) {
                advTypeRoom => Icons.meeting_room,
                advTypeSensor => Icons.sensors,
                _ => Icons.router,
              }),
              title: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${c.name} '),
                    TextSpan(text: _codeOf(c), style: quiet),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.add_circle_outline),
              onTap: () => _addContact(c),
            ),
          if (unknown != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 12),
              child: Text(l10n.pathTrace_codeUnknown(unknown), style: quiet),
            ),
        ],
      ),
    );
  }
}
