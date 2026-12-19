import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// On iOS, the swipe that closes the keyboard leaves a chat's messages where
/// they are: the list neither follows the finger nor coasts on after it. The
/// next swipe scrolls as usual. Off iOS, [builder] gets no physics.
class KeyboardSwipeHold extends StatefulWidget {
  const KeyboardSwipeHold({super.key, required this.builder});

  final Widget Function(BuildContext context, ScrollPhysics? physics) builder;

  @override
  State<KeyboardSwipeHold> createState() => _KeyboardSwipeHoldState();
}

class _KeyboardSwipeHoldState extends State<KeyboardSwipeHold> {
  final _held = ValueNotifier(false);

  bool get _typing =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>() !=
      null;

  // The drag's end reads the hold first, so it lets go a moment later.
  void _release(PointerEvent _) => scheduleMicrotask(() => _held.value = false);

  @override
  void dispose() {
    _held.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return widget.builder(context, null);
    }
    return Listener(
      onPointerDown: (_) => _held.value = _typing,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: NotificationListener<ScrollStartNotification>(
        onNotification: (start) {
          if (_held.value && start.dragDetails != null) {
            FocusManager.instance.primaryFocus?.unfocus();
          }
          return false;
        },
        child: widget.builder(context, _HeldScrollPhysics(_held)),
      ),
    );
  }
}

/// Always scrollable, so a short chat takes the swipe too.
class _HeldScrollPhysics extends AlwaysScrollableScrollPhysics {
  const _HeldScrollPhysics(this.held, {super.parent});

  final ValueListenable<bool> held;

  @override
  _HeldScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      _HeldScrollPhysics(held, parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      held.value ? 0 : super.applyPhysicsToUserOffset(position, offset);

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) => held.value && !position.outOfRange
      ? null
      : super.createBallisticSimulation(position, velocity);
}
