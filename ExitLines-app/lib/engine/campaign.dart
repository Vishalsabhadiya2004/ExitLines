import 'dart:math';

import 'difficulty.dart';
import 'puzzle_builder.dart';
import 'shapes/level_shapes.dart';
import 'shapes/shape_catalog.dart';

/// The endless series of numbered levels: which picture, how big, how hard.
class Campaign {
  Campaign(ShapeCatalog catalog) : _shapes = LevelShapes(catalog);

  final LevelShapes _shapes;

  /// Levels where the special lines first appear.
  static const firstIceLevel = 8;
  static const firstLockLevel = 14;
  static const _firstMixedLevel = 23;

  /// From level 8 the levels take turns: ice, plain, locks, and later both together.
  static ({int ice, int locks}) specialsFor(int number) {
    if (number < firstIceLevel) return (ice: 0, locks: 0);
    final ice = min(2 + number ~/ 15, 6);
    final locks = min(1 + number ~/ 30, 3);
    return switch ((number - firstIceLevel) % 4) {
      0 => (ice: ice, locks: 0),
      2 when number >= firstLockLevel => (ice: 0, locks: locks),
      3 when number >= _firstMixedLevel => (ice: ice, locks: locks),
      _ => (ice: 0, locks: 0),
    };
  }

  PuzzleSpec spec(int number) {
    final size = boardSizeFor(number);
    final specials = specialsFor(number);
    return PuzzleSpec(
      shape: _shapes.pickFor(number),
      boardSize: size,
      target: targetScore(number),
      seed: number * 7919 + 13,
      baseLength: min(4 + number, (size * 1.4).round()),
      iceLines: specials.ice,
      lockedLines: specials.locks,
    );
  }
}
