import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Beside a contact's name: their phone runs MeshTrax, so direct messages
/// to them go as MeshTrax's own packets. It follows what is heard from
/// them: shown once one of those packets arrives.
class MeshTraxPill extends StatelessWidget {
  const MeshTraxPill({super.key, this.label, this.muted = false});

  /// The short form, for a row with no room for the word.
  const MeshTraxPill.short({super.key})
      : label = 'MT',
        muted = false;

  /// The word in it; MeshTrax when null.
  final String? label;

  /// In the grey of a choice that is off.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = muted ? scheme.onSurfaceVariant : scheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ink.withValues(alpha: 0.55), width: 0.8),
      ),
      child: Text(
        label ?? 'MeshTrax',
        semanticsLabel: label == 'MT' ? 'MeshTrax' : null,
        maxLines: 1,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: ink,
          height: 1.25,
        ),
      ),
    );
  }
}

/// [name] with the MeshTrax pill after it. The pill says MeshTrax while
/// the whole name still fits beside it, and MT when the word would cut
/// the name short (owner, 2026-11-28: "What if MeshTrax goes to MT when
/// space is limited?").
class NameWithMeshTraxPill extends MultiChildRenderObjectWidget {
  NameWithMeshTraxPill({super.key, required Widget name})
      : super(children: [
          name,
          const MeshTraxPill(),
          const MeshTraxPill.short(),
        ]);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNameAndPill();
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

class _RenderNameAndPill extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  static const double _gap = 6;

  late RenderBox _pill;

  RenderBox get _name => firstChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  @override
  void performLayout() {
    final word = childAfter(_name)!;
    final short = childAfter(word)!;
    final loose = BoxConstraints(maxHeight: constraints.maxHeight);
    word.layout(loose, parentUsesSize: true);
    short.layout(loose, parentUsesSize: true);
    final wanted = _name.getMaxIntrinsicWidth(double.infinity);
    _pill = wanted + _gap + word.size.width <= constraints.maxWidth
        ? word
        : short;
    _name.layout(
      BoxConstraints(
        maxWidth: math.max(0, constraints.maxWidth - _gap - _pill.size.width),
        maxHeight: constraints.maxHeight,
      ),
      parentUsesSize: true,
    );
    final height = math.max(_name.size.height, _pill.size.height);
    size = constraints.constrain(
      Size(_name.size.width + _gap + _pill.size.width, height),
    );
    (_name.parentData! as _Slot).offset =
        Offset(0, (height - _name.size.height) / 2);
    (_pill.parentData! as _Slot).offset = Offset(
      _name.size.width + _gap,
      (height - _pill.size.height) / 2,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _gap + lastChild!.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _name.getMaxIntrinsicWidth(height) +
      _gap +
      childAfter(_name)!.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _name.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _name.getMaxIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _name.getDistanceToActualBaseline(baseline);
    return distance == null
        ? null
        : distance + (_name.parentData! as _Slot).offset.dy;
  }

  void _shown(void Function(RenderBox child) visit) {
    visit(_name);
    visit(_pill);
  }

  @override
  void paint(PaintingContext context, Offset offset) => _shown(
        (child) => context.paintChild(
          child,
          offset + (child.parentData! as _Slot).offset,
        ),
      );

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var hit = false;
    _shown((child) {
      final at = (child.parentData! as _Slot).offset;
      hit = hit ||
          result.addWithPaintOffset(
            offset: at,
            position: position,
            hitTest: (result, moved) => child.hitTest(result, position: moved),
          );
    });
    return hit;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      _shown(visitor);
}
