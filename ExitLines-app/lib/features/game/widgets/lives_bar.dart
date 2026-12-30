import 'package:flutter/material.dart';

import '../../../core/theme/game_palette.dart';

/// Water drops: one is lost on every blocked tap.
class LivesBar extends StatelessWidget {
  const LivesBar({required this.lives, required this.max, super.key});

  final int lives;
  final int max;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$lives / $max',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < max; i++)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: AnimatedScale(
              scale: i < lives ? 1 : 0.8,
              duration: const Duration(milliseconds: 250),
              child: AnimatedOpacity(
                opacity: i < lives ? 1 : 0.18,
                duration: const Duration(milliseconds: 250),
                child: CustomPaint(size: const Size(24, 28), painter: _DropPainter(context.palette.drop)),
              ),
            ),
          ),
      ],
    ),
  );
}

class _DropPainter extends CustomPainter {
  const _DropPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 24 × 24 grid, like the web icon.
    canvas.scale(size.width / 24, size.height / 24);
    final drop = Path()
      ..moveTo(12, 2.5)
      ..cubicTo(9, 7, 5, 10.8, 5, 15)
      ..arcToPoint(const Offset(19, 15), radius: const Radius.circular(7), clockwise: false)
      ..cubicTo(19, 10.8, 15, 7, 12, 2.5)
      ..close();
    canvas.drawPath(drop, Paint()..color = color);
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(12, 15.5), radius: 3),
      1.73, // from the bottom of the drop…
      1.41, // …round to its left side

      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DropPainter old) => old.color != color;
}
