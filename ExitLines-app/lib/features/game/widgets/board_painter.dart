import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/game_palette.dart';
import '../../../engine/cell.dart';
import '../../../engine/line.dart';
import '../../../engine/puzzle_builder.dart';
import 'board_geometry.dart';
import 'line_motion.dart';

/// Everything the board needs to draw one frame. The board view updates it
/// every tick and calls [repaint].
class BoardScene extends ChangeNotifier {
  BoardScene(this.puzzle) : motions = [for (final _ in puzzle.lines) LineMotion()];

  final Puzzle puzzle;
  final List<LineMotion> motions;
  GamePalette palette = GamePalette.all.first;

  /// Seconds since the board appeared; drives the hint blink.
  double clock = 0;

  /// 0 until the level is won, then grows to 1 as the picture fills in.
  double reveal = 0;

  int? hintLineId;

  /// Lines still on the board, and frozen ones whose ice is broken.
  Set<int> remaining = const {};
  Set<int> cracked = const {};
  bool showPathGuides = false;

  /// The line being held, and the line in its way (if any).
  ({int lineId, int? blockerId})? guide;

  void repaint() => notifyListeners();
}

class BoardPainter extends CustomPainter {
  BoardPainter(this.scene) : super(repaint: scene);

  final BoardScene scene;

  @override
  void paint(Canvas canvas, Size size) {
    final g = BoardGeometry(size.width, scene.puzzle.boardSize);
    _paintDots(canvas, g);
    if (scene.showPathGuides) _paintPathGuides(canvas, g, size);
    if (scene.guide case final guide?) _paintGuide(canvas, g, guide.lineId, guide.blockerId);
    if (scene.reveal > 0) _paintReveal(canvas, g);
    for (final line in scene.puzzle.lines) {
      final motion = scene.motions[line.id];
      if (motion.gone) continue;
      if (scene.puzzle.specials.ice.contains(line.id) && !scene.cracked.contains(line.id)) _paintIce(canvas, g, line);
      _paintLine(canvas, g, line, motion);
    }
    for (final (i, MapEntry(key: locked, value: key)) in scene.puzzle.specials.keys.entries.indexed) {
      final color = _lockColors[i % _lockColors.length];
      if (scene.remaining.contains(key)) _paintBadge(canvas, g, locked, Icons.lock_rounded, color);
      _paintBadge(canvas, g, key, Icons.key_rounded, color);
    }
  }

  /// One colour per lock and its key.
  static const _lockColors = [Color(0xFF7C4DCB), Color(0xFF12806F), Color(0xFFC2376F)];
  static const _ice = Color(0xFF8CCBF2);

  /// A frozen line lies in a wide block of ice.
  void _paintIce(Canvas canvas, BoardGeometry g, Line line) {
    final points = [for (final c in line.path) g.toCanvas(_offset(c))];
    final d = line.direction;
    points.add(points.last + Offset(d.dx * g.cell * 0.1, d.dy * g.cell * 0.1));
    final body = Path()..addPolygon(points, false);
    for (final (width, color) in [(0.92, _ice), (0.74, Color.lerp(_ice, scene.palette.paper, 0.6)!)]) {
      canvas.drawPath(
        body,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = g.cell * width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  /// A small round sign in the middle of a line; it travels with the line.
  void _paintBadge(Canvas canvas, BoardGeometry g, int lineId, IconData icon, Color color) {
    final line = scene.puzzle.lines[lineId];
    final motion = scene.motions[lineId];
    if (motion.gone) return;
    final centre = g.toCanvas(_pointOnWay(line, motion.slide + motion.bump + (line.length - 1) ~/ 2));
    final radius = max(7.5, g.cell * 0.52);
    canvas
      ..drawCircle(centre, radius + 1.5, Paint()..color = scene.palette.paper.withValues(alpha: motion.opacity))
      ..drawCircle(centre, radius, Paint()..color = color.withValues(alpha: motion.opacity));
    final glyph = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          fontSize: radius * 1.35,
          height: 1,
          color: Colors.white.withValues(alpha: motion.opacity),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    glyph
      ..paint(canvas, centre - Offset(glyph.width / 2, glyph.height / 2))
      ..dispose();
  }

  /// A dot on every cell of the picture; they show once its line has left.
  void _paintDots(Canvas canvas, BoardGeometry g) {
    final paint = Paint()..color = scene.palette.dot;
    final radius = max(1.5, g.cell * 0.1);
    for (final cell in scene.puzzle.mask.cells) {
      canvas.drawCircle(g.toCanvas(_offset(cell)), radius, paint);
    }
  }

  /// A faint line from every arrowhead to the edge of the board.
  void _paintPathGuides(Canvas canvas, BoardGeometry g, Size size) {
    final paint = Paint()
      ..color = scene.palette.soft.withValues(alpha: 0.45)
      ..strokeWidth = max(1, g.cell * 0.08)
      ..strokeCap = StrokeCap.round;
    for (final line in scene.puzzle.lines) {
      if (scene.motions[line.id].leaving) continue;
      final d = line.direction;
      final start = g.toCanvas(_offset(line.head) + Offset(d.dx * 0.5, d.dy * 0.5));
      final end = Offset(
        d.dx > 0 ? size.width : (d.dx < 0 ? 0 : start.dx),
        d.dy > 0 ? size.height : (d.dy < 0 ? 0 : start.dy),
      );
      canvas.drawLine(start, end, paint);
    }
  }

  /// While a line is held: a dashed path, green to the edge or red up to the blocker.
  void _paintGuide(Canvas canvas, BoardGeometry g, int lineId, int? blockerId) {
    final line = scene.puzzle.lines[lineId];
    final blocker = blockerId == null ? null : scene.puzzle.lines[blockerId];
    var last = line.head;
    for (final cell in rayFrom(line.head, line.direction, scene.puzzle.boardSize)) {
      if (blocker != null && blocker.path.contains(cell)) break;
      last = cell;
    }
    final overshoot = blocker == null ? 1.5 : 0.5;
    final d = line.direction;
    final paint = Paint()
      ..color = blocker == null ? GamePalette.clearPath : GamePalette.blocked
      ..strokeWidth = max(1.5, g.cell * 0.14)
      ..strokeCap = StrokeCap.round;
    _dashedLine(
      canvas,
      g.toCanvas(_offset(line.head)),
      g.toCanvas(_offset(last) + Offset(d.dx * overshoot, d.dy * overshoot)),
      g.cell * 0.25,
      paint,
    );
  }

  /// The picture fills with colour from the centre outwards.
  void _paintReveal(Canvas canvas, BoardGeometry g) {
    final n = scene.puzzle.boardSize;
    final eased = 1 - pow(1 - scene.reveal, 3);
    for (final cell in scene.puzzle.mask.cells) {
      final distance = sqrt(pow(cell.x - n / 2, 2) + pow(cell.y - n / 2, 2)) / (n * 0.7);
      final amount = (eased * 2.2 - distance).clamp(0.0, 1.0);
      if (amount == 0) continue;
      final side = g.cell * (0.35 + 0.6 * amount);
      final rect = Rect.fromCenter(center: g.toCanvas(_offset(cell)), width: side, height: side);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(side * 0.3)),
        Paint()..color = scene.palette.accent.withValues(alpha: 0.25 + 0.75 * amount),
      );
    }
  }

  void _paintLine(Canvas canvas, BoardGeometry g, Line line, LineMotion motion) {
    final color = _colorOf(line, motion).withValues(alpha: motion.opacity);
    final start = motion.slide + motion.bump;
    final last = line.length - 1;

    final points = [_pointOnWay(line, start)];
    for (var i = start.floor() + 1; i < start + last; i++) {
      points.add(_cellOnWay(line, i));
    }
    points.add(_pointOnWay(line, start + last));
    final d = line.direction;
    if (last == 0) points[0] -= Offset(d.dx * 0.42, d.dy * 0.42); // one-cell arrow: a short stub

    final body = Path()..addPolygon([for (final p in points) g.toCanvas(p)], false);
    canvas.drawPath(
      body,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.6, g.cell * 0.19)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Arrowhead: 60% of a cell wide, tip kept inside its own cell.
    final halfWidth = (g.cell * 0.30).clamp(3.5, 11.0);
    final tip = g.toCanvas(points.last) + Offset(d.dx * g.cell * 0.44, d.dy * g.cell * 0.44);
    final base = tip - Offset(d.dx * halfWidth * 1.6, d.dy * halfWidth * 1.6);
    final side = Offset(-d.dy * halfWidth, d.dx * halfWidth);
    canvas.drawPath(Path()..addPolygon([tip, base + side, base - side], true), Paint()..color = color);
  }

  Color _colorOf(Line line, LineMotion motion) {
    final p = scene.palette;
    if (motion.flash > 0) return GamePalette.blocked;
    if (motion.shine > 0) return p.accent;
    if (line.id == scene.hintLineId && !motion.leaving) return sin(scene.clock * 7) > 0 ? p.accent : p.ink;
    if (line.id == scene.guide?.lineId) return p.accent;
    return p.ink;
  }

  /// Grid point [u] cells along the line's way out (its body, then straight on).
  Offset _pointOnWay(Line line, double u) {
    final i = max(0.0, u).floor();
    return Offset.lerp(_cellOnWay(line, i), _cellOnWay(line, i + 1), max(0.0, u) - i)!;
  }

  Offset _cellOnWay(Line line, int i) {
    if (i < line.length) return _offset(line.path[i]);
    final beyond = i - line.length + 1;
    return _offset(line.head) + Offset(line.direction.dx * beyond.toDouble(), line.direction.dy * beyond.toDouble());
  }

  static Offset _offset(Cell c) => Offset(c.x.toDouble(), c.y.toDouble());

  static void _dashedLine(Canvas canvas, Offset from, Offset to, double dash, Paint paint) {
    final length = (to - from).distance;
    if (length == 0) return;
    final step = (to - from) / length;
    for (var at = 0.0; at < length; at += dash * 2) {
      canvas.drawLine(from + step * at, from + step * min(at + dash, length), paint);
    }
  }

  @override
  bool shouldRepaint(BoardPainter old) => old.scene != scene;
}
