import 'dart:math';

import 'puzzle_builder.dart';
import 'shapes/level_shapes.dart';

/// Difficulty presets for puzzles outside the campaign (daily, custom, events).
enum PuzzleDifficulty {
  easy(boardSize: 16, target: 25, drops: 5),
  medium(boardSize: 22, target: 45, drops: 3),
  hard(boardSize: 26, target: 62, drops: 3),
  expert(boardSize: 30, target: 80, drops: 2);

  const PuzzleDifficulty({required this.boardSize, required this.target, required this.drops});

  final int boardSize;
  final int target;

  /// Water drops (lives) the player starts with.
  final int drops;

  PuzzleSpec spec(ShapePick shape, int seed) {
    final size = max(boardSize, shape.shape.minBoard);
    return PuzzleSpec(shape: shape, boardSize: size, target: target, seed: seed, baseLength: (size * 1.2).round());
  }
}
