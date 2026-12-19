import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

/// Ask for the rest of a transfer coming in with packets lost, a photo's or
/// a TREX's ([DtpMesh.askForRest]); before that, greyed, how long until it
/// can be asked for if no more comes; once asked, what became of the ask.
/// Nothing when there is nothing to ask for.
class DtpAsk extends StatefulWidget {
  const DtpAsk({
    super.key,
    required this.canAsk,
    required this.askableAt,
    required this.asking,
    required this.othersAsked,
    required this.asked,
    required this.onAsk,
  });

  /// As [DtpIncoming] says them.
  final bool canAsk;
  final DateTime? askableAt;
  final bool asking;
  final bool othersAsked;
  final int asked;

  /// Asks; false when nothing could be asked for, or the radio didn't take
  /// the ask.
  final Future<bool> Function() onAsk;

  /// The time it is; tests set it.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  @override
  State<DtpAsk> createState() => _DtpAskState();
}

class _DtpAskState extends State<DtpAsk> {
  Timer? _tick;

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  /// Time left until the rest can be asked for; null when it can be now, or
  /// can't be at all.
  Duration? get _left {
    final at = widget.askableAt;
    if (widget.canAsk || at == null) return null;
    final left = at.difference(DtpAsk.clock());
    return left > Duration.zero ? left : null;
  }

  bool get _ready =>
      widget.canAsk || (widget.askableAt != null && _left == null);

  /// Ticks each second while a countdown shows, so it counts down and the
  /// button turns on at its end.
  void _keepTicking(bool counting) {
    if (!counting) {
      _tick?.cancel();
      _tick = null;
      return;
    }
    _tick ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final waiting = widget.asking || widget.othersAsked || widget.asked > 0;
    final left = waiting ? null : _left;
    _keepTicking(left != null);
    if (_ready && !widget.asking) {
      return FilledButton.tonal(
        onPressed: () => _ask(context),
        style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
        child: Text(l10n.photo_askForRest),
      );
    }
    if (left != null) {
      return FilledButton.tonal(
        onPressed: null,
        style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
        child: Text(l10n.photo_askIn(_clockText(left))),
      );
    }
    if (!waiting) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(
        widget.asking
            ? l10n.photo_asking
            : widget.othersAsked
            ? l10n.photo_othersAsked
            : l10n.photo_askedFor(widget.asked),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  /// Minutes and seconds, the seconds rounded up: "2:10".
  static String _clockText(Duration left) {
    final seconds = (left.inMilliseconds + 999) ~/ 1000;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  Future<void> _ask(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.photo_askFailed;
    if (!await widget.onAsk()) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}

/// The X beside [DtpAsk]: cancels a photo, TREX or voice note coming in or
/// incomplete, for those who don't want it (owner, 2026-12-15): it goes,
/// what came of it is deleted, and later packets of it are ignored.
class DtpCancel extends StatelessWidget {
  const DtpCancel({super.key, required this.onCancel});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.common_cancel,
    visualDensity: VisualDensity.compact,
    icon: const Icon(Icons.close, size: 20),
    onPressed: onCancel,
  );
}
