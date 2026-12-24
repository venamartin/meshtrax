import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart'
    show Clipboard, ClipboardData, HardwareKeyboard;
import 'package:material_ui/material_ui.dart';

import '../helpers/path_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';

/// One entry of a message's action menu. [risky] ones (Delete in red,
/// Block in orange) come last, after a divider, in their colour.
class MessageAction {
  final IconData icon;
  final String label;
  final VoidCallback onSelected;
  final Color? risky;

  const MessageAction(this.icon, this.label, this.onSelected, {this.risky});
}

/// Shows a message's [actions]: as a bottom sheet after a long-press, under
/// [header], or, with [position] (a right-click on desktop), as a menu at
/// the pointer.
Future<void> showMessageActions(
  BuildContext context,
  List<MessageAction> actions, {
  Offset? position,
  Widget? header,
}) async {
  final safe = [for (final a in actions) if (a.risky == null) a];
  final risky = [for (final a in actions) if (a.risky != null) a];
  if (position != null) {
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final chosen = await showMenu<MessageAction>(
      context: context,
      position: RelativeRect.fromRect(
        position & Size.zero,
        Offset.zero & overlay.size,
      ),
      items: [
        for (final a in [...safe, ...risky]) ...[
          if (a == risky.firstOrNull && safe.isNotEmpty)
            const PopupMenuDivider(),
          PopupMenuItem(
            value: a,
            child: Row(
              children: [
                Icon(a.icon, size: 20, color: a.risky),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(a.label, style: TextStyle(color: a.risky)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
    chosen?.onSelected();
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      Widget tile(MessageAction a) => ListTile(
        leading: Icon(a.icon, color: a.risky),
        title: Text(a.label, style: TextStyle(color: a.risky)),
        onTap: () {
          Navigator.pop(sheetContext);
          a.onSelected();
        },
      );
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (header != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: header,
                ),
              for (final a in safe) tile(a),
              if (risky.isNotEmpty) ...[
                if (safe.isNotEmpty) const Divider(height: 1),
                for (final a in risky) tile(a),
              ],
            ],
          ),
        ),
      );
    },
  );
}

/// A message's [text] as Copy takes it, selectable, so that part of it can
/// be copied: a phone's bubbles are not.
Future<void> showSelectTextDialog(BuildContext context, String text) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(context.l10n.chat_selectText)),
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: context.l10n.common_close,
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
      content: SingleChildScrollView(child: SelectableText(text)),
    ),
  );
}

/// Copy path: the hops [sender]'s message came by, from [hexPath] (from
/// [PathHelper.formatPathHex]), as one line short enough to send back even
/// for a long path: "Ann to me, 2 hops:A277,BEEF".
MessageAction copyPathAction(
  BuildContext context,
  String sender,
  String hexPath,
) {
  final l10n = context.l10n;
  final hops = PathHelper.hopsIn(hexPath);
  return MessageAction(Icons.route, l10n.chat_copyPath, () {
    Clipboard.setData(
      ClipboardData(text: l10n.chat_pathCopyLine(sender, hops, hexPath)),
    );
    showDismissibleSnackBar(context, content: Text(l10n.chat_pathCopied(hops)));
  });
}

/// Reports a right-click, a Mac's Control-click, or a mouse button held
/// down without moving, anywhere inside [child], text included, where
/// SelectableText would otherwise take it. Raw pointer events, so no gesture
/// inside can win it away. A right-click fires on release, like a desktop
/// context menu; a Control-click (which Flutter reports as a left click) at
/// once; a long press once held. The last two then end the press for
/// everything inside, so the release is no click.
class ContextMenuRegion extends StatefulWidget {
  final void Function(Offset globalPosition)? onContextMenu;
  final Widget child;

  const ContextMenuRegion({
    super.key,
    required this.onContextMenu,
    required this.child,
  });

  @override
  State<ContextMenuRegion> createState() => _ContextMenuRegionState();
}

class _ContextMenuRegionState extends State<ContextMenuRegion> {
  int? _pointer;
  Offset? _pressedAt;
  Timer? _longPress;

  void _endPress() {
    _longPress?.cancel();
    _longPress = null;
    _pressedAt = null;
  }

  void _down(PointerDownEvent e) {
    _endPress();
    _pointer = null;
    if (e.kind != PointerDeviceKind.mouse) return;
    if (e.buttons == kSecondaryMouseButton) {
      _pointer = e.pointer;
    } else if (e.buttons == kPrimaryMouseButton &&
        defaultTargetPlatform == TargetPlatform.macOS &&
        HardwareKeyboard.instance.isControlPressed) {
      GestureBinding.instance.cancelPointer(e.pointer);
      widget.onContextMenu?.call(e.position);
    } else if (e.buttons == kPrimaryMouseButton) {
      _pressedAt = e.position;
      _longPress = Timer(kLongPressTimeout, () {
        _longPress = null;
        _pressedAt = null;
        GestureBinding.instance.cancelPointer(e.pointer);
        widget.onContextMenu?.call(e.position);
      });
    }
  }

  void _move(PointerMoveEvent e) {
    final at = _pressedAt;
    if (at != null && (e.position - at).distance > kTouchSlop) _endPress();
  }

  void _up(PointerUpEvent e) {
    _endPress();
    if (e.pointer != _pointer) return;
    _pointer = null;
    widget.onContextMenu?.call(e.position);
  }

  @override
  void dispose() {
    _endPress();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onContextMenu = widget.onContextMenu;
    if (onContextMenu == null) return widget.child;
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: (_) {
        _endPress();
        _pointer = null;
      },
      // A finger or a pen, on a desktop touchscreen: a long press as on a
      // phone, through the gestures, so a long press of its own inside (the
      // amber check's) still comes first (1.13.0 review: they had no way to
      // the menu).
      child: GestureDetector(
        supportedDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
        },
        onLongPressStart: (d) => onContextMenu(d.globalPosition),
        child: widget.child,
      ),
    );
  }
}
