import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:material_ui/material_ui.dart';

/// On iOS a swipe down on a chat's messages closes the keyboard, as in
/// iMessage and WhatsApp, and leaves the messages where they are: the list
/// neither follows the finger nor coasts on after it. A swipe up scrolls and
/// keeps the keyboard. Off iOS, [builder] gets no physics.
class KeyboardSwipeHold extends StatefulWidget {
  const KeyboardSwipeHold({super.key, required this.builder});

  final Widget Function(BuildContext context, ScrollPhysics? physics) builder;

  @override
  State<KeyboardSwipeHold> createState() => _KeyboardSwipeHoldState();
}

class _KeyboardSwipeHoldState extends State<KeyboardSwipeHold> {
  final _held = ValueNotifier(false);

  /// Where a touch began while typing, until its way is known.
  double? _downY;

  bool get _typing =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>() !=
      null;

  // The drag's end reads the hold first, so it lets go a moment later.
  void _release(PointerEvent _) {
    _downY = null;
    scheduleMicrotask(() => _held.value = false);
  }

  // Known before the list starts to scroll (kTouchSlop).
  void _move(PointerMoveEvent event) {
    final downY = _downY;
    if (downY == null) return;
    final dy = event.position.dy - downY;
    if (dy.abs() < kTouchSlop / 2) return;
    _downY = null;
    _held.value = dy > 0;
  }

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
      onPointerDown: (event) => _downY = _typing ? event.position.dy : null,
      onPointerMove: _move,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: NotificationListener<ScrollStartNotification>(
        onNotification: (start) {
          if (_held.value && start.dragDetails != null) {
            FocusManager.instance.primaryFocus?.unfocus();
          }
          return false;
        },
        child: ScrollConfiguration(
          behavior: const _KeyboardStays(),
          child: widget.builder(context, _HeldScrollPhysics(_held)),
        ),
      ),
    );
  }
}

/// Only this widget closes the keyboard here, not every drag.
class _KeyboardStays extends MaterialScrollBehavior {
  const _KeyboardStays();

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) => ScrollViewKeyboardDismissBehavior.manual;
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
