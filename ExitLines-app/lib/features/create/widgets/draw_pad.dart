import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/game_palette.dart';

/// A square the player draws on with a finger. [onChanged] gets every stroke
/// (scaled to the pad's side) each time a stroke ends or the pad is cleared.
class DrawPad extends StatefulWidget {
  const DrawPad({required this.onChanged, super.key});

  final void Function(List<List<Offset>> strokes, double side) onChanged;

  @override
  State<DrawPad> createState() => DrawPadState();
}

class DrawPadState extends State<DrawPad> {
  final _strokes = <List<Offset>>[];
  double _side = 1;

  /// The finger that is drawing; others are ignored until it lifts.
  int? _pointer;

  void clear() {
    setState(_strokes.clear);
    _pointer = null;
    widget.onChanged(const [], _side);
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null) return;
    _pointer = e.pointer;
    setState(() => _strokes.add([e.localPosition]));
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer == _pointer) setState(() => _strokes.last.add(e.localPosition));
  }

  void _end(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    widget.onChanged([for (final s in _strokes) List.of(s)], _side);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _side = constraints.maxWidth;
      return RawGestureDetector(
        // Claims every touch at once, so the page behind never scrolls while drawing.
        gestures: {
          EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
            EagerGestureRecognizer.new,
            (_) {},
          ),
        },
        child: Listener(
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _end,
          onPointerCancel: _end,
          child: Container(
            width: _side,
            height: _side,
            decoration: BoxDecoration(
              color: context.palette.button,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.palette.dot, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CustomPaint(painter: _StrokePainter(_strokes, context.palette.ink, _side)),
            ),
          ),
        ),
      );
    },
  );
}

class _StrokePainter extends CustomPainter {
  _StrokePainter(this.strokes, this.color, this.side);

  final List<List<Offset>> strokes;
  final Color color;
  final double side;

  @override
  void paint(Canvas canvas, Size size) {
    // The same pen width the puzzle uses, so what you see is what you get.
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final stroke in strokes) {
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final p in stroke.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      if (stroke.length == 1) path.lineTo(stroke.first.dx, stroke.first.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_StrokePainter old) => true;
}
