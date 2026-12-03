import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';

/// A button on a [ThingSheet].
class SheetAction {
  final IconData icon;
  final String label;

  /// Null shows the button greyed out.
  final VoidCallback? onPressed;
  final Color? iconColor;

  const SheetAction(this.icon, this.label, this.onPressed, {this.iconColor});
}

/// A tapped thing's sheet, in the look the whole app uses (CLAUDE.md, Look
/// and feel): its icon, bold name and one grey line of facts, flat
/// [readouts], then [actions] as buttons, the first one the main action.
/// Clear of the navigation bar, and it scrolls when the screen is short.
class ThingSheet extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String name;

  /// The grey line under the name, joined with " · ".
  final List<String> facts;

  /// After the facts, in the error colour ("may be old").
  final String? warning;

  /// Beside the name, usually a [CopyPositionButton].
  final Widget? trailing;

  /// Under the name, before the readouts.
  final List<Widget> body;
  final List<Readout> readouts;
  final List<SheetAction> actions;

  /// Below the buttons, e.g. a [KeyLine].
  final Widget? footer;

  const ThingSheet({
    super.key,
    required this.color,
    required this.icon,
    required this.name,
    this.facts = const [],
    this.warning,
    this.trailing,
    this.body = const [],
    this.readouts = const [],
    this.actions = const [],
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              color: color,
              icon: icon,
              name: name,
              facts: facts,
              warning: warning,
              trailing: trailing,
            ),
            for (final w in body) ...[const SizedBox(height: 8), w],
            if (readouts.isNotEmpty) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Wrap(spacing: 8, runSpacing: 8, children: readouts),
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (i, a) in actions.indexed)
                      if (i == 0)
                        FilledButton.tonalIcon(
                          onPressed: a.onPressed,
                          icon: Icon(a.icon, size: 18, color: a.iconColor),
                          label: Text(a.label),
                        )
                      else
                        OutlinedButton.icon(
                          onPressed: a.onPressed,
                          icon: Icon(a.icon, size: 18, color: a.iconColor),
                          label: Text(a.label),
                        ),
                  ],
                ),
              ),
            ],
            if (footer case final f?) ...[const SizedBox(height: 8), f],
          ],
        ),
      ),
    );
  }
}

/// Who or what a sheet is about: its icon, bold name and one grey line of
/// facts. The top of a [ThingSheet], and of a long-press menu.
class SheetHeader extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String name;
  final List<String> facts;
  final String? warning;
  final Widget? trailing;

  /// Drawn in place of [icon] on [color].
  final Widget? avatar;

  const SheetHeader({
    super.key,
    required this.color,
    required this.icon,
    required this.name,
    this.facts = const [],
    this.warning,
    this.trailing,
    this.avatar,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        avatar ??
            CircleAvatar(
              radius: 20,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 22),
            ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (facts.isNotEmpty || warning != null)
                Text.rich(
                  TextSpan(
                    text: facts.join(' · '),
                    children: [
                      if (warning case final w?)
                        TextSpan(
                          text: facts.isEmpty ? w : ' · $w',
                          style: TextStyle(color: scheme.error),
                        ),
                    ],
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// A value on a flat tonal chip: its [label] on a long-press. A readout,
/// not a button, so no outline or shadow.
class Readout extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;

  /// Turns the icon, for a heading.
  final double? degrees;
  final Color? color;

  const Readout({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    this.degrees,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final glyph = Icon(icon, size: 16, color: color ?? scheme.onSurfaceVariant);
    return Tooltip(
      message: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (degrees case final d?)
              Transform.rotate(angle: d * pi / 180, child: glyph)
            else
              glyph,
            const SizedBox(width: 6),
            Text(
              value,
              style: theme.textTheme.labelLarge?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// A public key as `<a1b2c3d4...e5f60718>`, with a button that copies the
/// whole key.
class KeyLine extends StatelessWidget {
  final String publicKeyHex;
  final String shortKey;

  const KeyLine({
    super.key,
    required this.publicKeyHex,
    required this.shortKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          shortKey,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontFamily: 'monospace',
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy, size: 18),
          tooltip: context.l10n.sheet_copyKey,
          visualDensity: VisualDensity.compact,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: publicKeyHex));
            if (context.mounted) {
              showDismissibleSnackBar(
                context,
                content: Text(context.l10n.common_copiedToClipboard),
              );
            }
          },
        ),
      ],
    );
  }
}
