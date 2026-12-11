import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

/// A help or reading popup: a title with an X that closes it, a line, then
/// [body], which scrolls when long, and anything in [footer] below another
/// line.
class ReadingDialog extends StatelessWidget {
  const ReadingDialog({
    super.key,
    required this.title,
    required this.body,
    this.footer = const [],
  });

  final String title;
  final Widget body;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      namesRoute: true,
                      header: true,
                      child: Text(title, style: theme.textTheme.titleLarge),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: context.l10n.common_close,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(child: body),
            if (footer.isNotEmpty) ...[const Divider(height: 1), ...footer],
          ],
        ),
      ),
    );
  }
}
