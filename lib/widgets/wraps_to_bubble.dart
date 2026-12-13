import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A line that wraps to its bubble instead of widening it: under an
/// [IntrinsicWidth] it asks for no width of its own, so a GIF's bubble
/// stays the GIF's width and a long path or name wraps under it.
class WrapsToBubble extends SingleChildRenderObjectWidget {
  const WrapsToBubble({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWrapsToBubble();
}

class _RenderWrapsToBubble extends RenderProxyBox {
  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;
}
