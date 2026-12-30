import 'dart:math';
import 'dart:typed_data';

import 'shape_mask.dart';

/// How a shape is varied on a level: mirrored, turned, or with a hole.
class ShapeTwist {
  const ShapeTwist({this.flip = false, this.quarterTurns = 0, this.hole = false});

  static const none = ShapeTwist();

  final bool flip;
  final int quarterTurns;
  final bool hole;
}

/// A picture the lines are packed into, stored as a square bitmap
/// (baked from the web shape library by tool/bake_shapes).
class Shape {
  const Shape({
    required this.id,
    required this.nameEn,
    required this.nameGu,
    required this.category,
    required this.isLetter,
    required this.canFlip,
    required this.canRotate,
    required this.canHaveHole,
    required this.minBoard,
    required this.resolution,
    required this.bits,
  });

  final String id;
  final String nameEn;
  final String nameGu;
  final String category;
  final bool isLetter;
  final bool canFlip;
  final bool canRotate;
  final bool canHaveHole;

  /// The smallest board on which the picture is still recognisable.
  final int minBoard;

  final int resolution;

  /// resolution × resolution cells, row by row, 8 per byte, high bit first.
  final Uint8List bits;

  static const _holeRadius = 0.26;

  /// The picture sampled onto a [size] × [size] board.
  ShapeMask maskFor(int size, [ShapeTwist twist = ShapeTwist.none]) {
    final inside = List.filled(size * size, false);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        // Board position in [-1, 1], then undo the twist to find the picture point.
        var u = (x + 0.5) / size * 2 - 1;
        var v = (y + 0.5) / size * 2 - 1;
        if (twist.flip) u = -u;
        for (var i = 0; i < twist.quarterTurns; i++) {
          (u, v) = (v, -u);
        }
        final inHole = twist.hole && sqrt(u * u + v * v) < _holeRadius;
        inside[y * size + x] = !inHole && _contains(u, v);
      }
    }
    return ShapeMask(size, inside);
  }

  /// Whether the picture point (u, v), both in [-1, 1], is inside.
  bool _contains(double u, double v) {
    final x = ((u + 1) / 2 * resolution).floor();
    final y = ((v + 1) / 2 * resolution).floor();
    if (x < 0 || y < 0 || x >= resolution || y >= resolution) return false;
    final i = y * resolution + x;
    return bits[i >> 3] & (0x80 >> (i & 7)) != 0;
  }
}
