import 'package:flutter/material.dart';

import '../../engine/shapes/shape.dart';
import '../../engine/shapes/shape_mask.dart';

/// A small picture of a shape, drawn as rounded cells like the solved board.
class ShapeThumbnail extends StatelessWidget {
  const ShapeThumbnail({required this.shape, required this.color, this.size = 56, super.key});

  final Shape shape;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _ThumbnailPainter(shape.maskFor(18), color));
}

class _ThumbnailPainter extends CustomPainter {
  const _ThumbnailPainter(this.mask, this.color);

  final ShapeMask mask;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / mask.size;
    final paint = Paint()..color = color;
    for (final c in mask.cells) {
      final rect = Rect.fromLTWH(c.x * cell + cell * 0.08, c.y * cell + cell * 0.08, cell * 0.84, cell * 0.84);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.25)), paint);
    }
  }

  @override
  bool shouldRepaint(_ThumbnailPainter old) => old.mask != mask || old.color != color;
}
