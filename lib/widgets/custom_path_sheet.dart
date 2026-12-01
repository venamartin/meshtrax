import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../helpers/path_helper.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import 'repeater_box.dart';

/// A contact's custom path, picked repeater by repeater: each one a row
/// with its own remove, and the box to add one by its code or name, as the
/// path trace sheet picks a way (owner, 2026-11-30: the old box for a
/// typed path was "clunky"). No repeaters is Direct.
class CustomPathSheet extends StatefulWidget {
  /// Who the path goes to.
  final String name;

  /// The radio's code width, in bytes.
  final int width;

  /// The path to start from, at [width].
  final Uint8List initial;

  /// The nodes that may be on the way, to find by code or name.
  final List<Contact> Function() nodes;

  const CustomPathSheet({
    super.key,
    required this.name,
    required this.width,
    required this.initial,
    required this.nodes,
  });

  /// The path saved, empty for Direct; null when the sheet is closed
  /// without saving.
  static Future<Uint8List?> show(
    BuildContext context, {
    required String name,
    required int width,
    required Uint8List initial,
    required List<Contact> Function() nodes,
  }) => showModalBottomSheet<Uint8List>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => CustomPathSheet(
      name: name,
      width: width,
      initial: initial,
      nodes: nodes,
    ),
  );

  @override
  State<CustomPathSheet> createState() => _CustomPathSheetState();
}

class _CustomPathSheetState extends State<CustomPathSheet> {
  late final List<({String code, Contact? contact})> _hops = [
    for (final hop in PathHelper.getHops(widget.initial, stride: widget.width))
      _hop(PathHelper.hopHex(hop)),
  ];

  /// [code] named by the one node that has it, if only one does.
  ({String code, Contact? contact}) _hop(String code, [Contact? contact]) {
    if (contact != null) return (code: code, contact: contact);
    final having = [
      for (final c in widget.nodes())
        if (PathHelper.hopHex(
              PathHelper.pubKeyPrefix(c.publicKey, stride: widget.width),
            ) ==
            code)
          c,
    ];
    return (code: code, contact: having.length == 1 ? having.single : null);
  }

  int get _most => PathHelper.maxHops(widget.width);

  void _save() {
    Navigator.pop(
      context,
      PathHelper.parsePathHex(
        _hops.map((h) => h.code).join(','),
        stride: widget.width,
      ).path,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.routing_custom, style: theme.textTheme.titleMedium),
              Text(l10n.customPath_to(widget.name), style: quiet),
              const SizedBox(height: 8),
              for (var i = 0; i < _hops.length; i++)
                Row(
                  children: [
                    SizedBox(
                      width: 32,
                      child: Text(
                        '${i + 1}',
                        style: theme.textTheme.labelLarge!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            if (_hops[i].contact case final c?)
                              TextSpan(text: '${c.name} '),
                            TextSpan(
                              text: _hops[i].code,
                              style: _hops[i].contact == null ? null : quiet,
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close, size: 18),
                      tooltip: l10n.common_remove,
                      onPressed: () => setState(() => _hops.removeAt(i)),
                    ),
                  ],
                ),
              if (_hops.isEmpty) ...[
                Text(l10n.path_direct),
                Text(l10n.path_directSubtitle, style: quiet),
              ],
              if (_hops.length < _most)
                RepeaterBox(
                  width: widget.width,
                  nodes: widget.nodes,
                  onAdd: (code, contact) {
                    if (_hops.length >= _most) return;
                    setState(() => _hops.add(_hop(code, contact)));
                  },
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l10n.customPath_full(_most), style: quiet),
                ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: _save,
                child: Text(l10n.common_save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
