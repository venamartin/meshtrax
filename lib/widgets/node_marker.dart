import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A node's shape far out on the map: ● person, ■ repeater, ◆ room,
/// ▲ sensor. Closer in only a repeater stays square.
enum NodeShape { round, square, diamond, triangle }

/// A node on the map at [size]: at [dotSize] a small shape with no icon,
/// bigger a white-ringed badge with its icon.
class NodeMarker extends StatelessWidget {
  static const double dotSize = 11;

  final Color color;
  final IconData icon;
  final NodeShape shape;
  final double size;

  const NodeMarker({
    super.key,
    required this.color,
    required this.icon,
    required this.shape,
    required this.size,
  });

  @override
  Widget build(BuildContext context) =>
      Center(child: size <= dotSize ? _dot() : _badge());

  Widget _badge() {
    final big = size >= 30;
    final square = shape == NodeShape.square;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square ? BorderRadius.circular(size * 0.22) : null,
        border: Border.all(color: Colors.white, width: big ? 2 : 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: big ? 4 : 3,
            offset: Offset(0, big ? 2 : 1),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.57),
    );
  }

  Widget _dot() {
    final s = size;
    final border = Border.all(color: Colors.white, width: 1.5);
    const shadow = [BoxShadow(color: Colors.black26, blurRadius: 2)];
    return switch (shape) {
      NodeShape.round => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: border,
          boxShadow: shadow,
        ),
      ),
      NodeShape.square => Container(
        width: s - 1,
        height: s - 1,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(1.5),
          border: border,
          boxShadow: shadow,
        ),
      ),
      NodeShape.diamond => Transform.rotate(
        angle: pi / 4,
        child: Container(
          width: s - 2.5,
          height: s - 2.5,
          decoration: BoxDecoration(
            color: color,
            border: border,
            boxShadow: shadow,
          ),
        ),
      ),
      NodeShape.triangle => CustomPaint(
        size: Size(s + 2, s + 1),
        painter: _Triangle(color),
      ),
    };
  }
}

class _Triangle extends CustomPainter {
  final Color color;

  const _Triangle(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawShadow(path, Colors.black, 1, false);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Triangle old) => old.color != color;
}
