import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

/// Moves and scales a photo inside a circle, then gives back the square
/// around the circle as a [side]-pixel PNG.
class PhotoCropScreen extends StatefulWidget {
  final Uint8List image;

  /// Sharp at 52 dp on a 3x screen, and small to keep.
  static const side = 192;

  const PhotoCropScreen({super.key, required this.image});

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  final _square = GlobalKey();
  bool _saving = false;

  Future<void> _use() async {
    setState(() => _saving = true);
    final boundary =
        _square.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: PhotoCropScreen.side / boundary.size.width,
    );
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (!mounted) return;
    Navigator.pop(context, png!.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(context.l10n.chatIcon_cropTitle),
        centerTitle: true,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final side = math.min(box.maxWidth, box.maxHeight) - 32;
                  return Center(
                    child: SizedBox.square(
                      dimension: side,
                      child: Stack(
                        children: [
                          RepaintBoundary(
                            key: _square,
                            child: ClipRect(
                              child: InteractiveViewer(
                                maxScale: 6,
                                child: Image.memory(
                                  widget.image,
                                  width: side,
                                  height: side,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          IgnorePointer(
                            child: CustomPaint(
                              size: Size.square(side),
                              painter: _OutsideCircle(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _use,
                  child: Text(context.l10n.chatIcon_usePhoto),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dims what falls outside the round icon.
class _OutsideCircle extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect)
        ..addOval(rect),
      Paint()..color = Colors.black54,
    );
  }

  @override
  bool shouldRepaint(_OutsideCircle oldDelegate) => false;
}
