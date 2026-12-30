import 'dart:math';

import 'board_builder.dart';
import 'difficulty.dart';
import 'line.dart';
import 'shapes/level_shapes.dart';
import 'shapes/shape_mask.dart';
import 'solver.dart';
import 'specials.dart';

/// What to build: a picture on a board, a difficulty to aim for, and a seed.
/// The same spec always builds the same puzzle.
class PuzzleSpec {
  const PuzzleSpec({
    required this.shape,
    required this.boardSize,
    required this.target,
    required this.seed,
    required this.baseLength,
    this.iceLines = 0,
    this.lockedLines = 0,
  });

  final ShapePick shape;
  final int boardSize;

  /// Difficulty to aim for, 0–100 (see [difficultyScore]).
  final int target;
  final int seed;

  /// Typical line length before style factors, in cells.
  final int baseLength;

  /// How many lines get an extra rule, see [Specials].
  final int iceLines;
  final int lockedLines;
}

/// A ready-to-play board.
class Puzzle {
  const Puzzle({
    required this.spec,
    required this.layout,
    required this.mask,
    required this.lines,
    required this.difficulty,
    this.specials = Specials.none,
  });

  final PuzzleSpec spec;

  /// 0 for the first board; each "new layout" after failing adds 1.
  final int layout;
  final ShapeMask mask;
  final List<Line> lines;

  /// Score from 0 to 100, see [difficultyScore].
  final int difficulty;
  final Specials specials;

  ShapePick get shape => spec.shape;
  int get boardSize => mask.size;
}

/// Line length factor, chance to go straight, chance a head points outward.
typedef _Style = (double length, double straight, double outward);

const List<_Style> _styles = [
  (0.6, 0.6, 0.85),
  (1, 0.75, 0.85),
  (1.5, 0.88, 0.85),
  (0.6, 0.6, 0.5),
  (1, 0.75, 0.5),
  (1.5, 0.88, 0.5),
  (0.6, 0.6, 0.15),
  (1, 0.75, 0.15),
  (1.5, 0.88, 0.15),
  (0.8, 0.7, 1),
  (1.2, 0.8, 0.3),
  (1.8, 0.9, 0),
];

/// Extra easy styles, tried when the player asks for a new layout.
const List<_Style> _easyStyles = [
  (0.4, 0.5, 1),
  (0.5, 0.55, 0.95),
  (0.6, 0.6, 1),
  (0.45, 0.65, 0.9),
  (0.7, 0.6, 1),
  (0.55, 0.5, 0.9),
];

class _Candidate {
  const _Candidate(this.board, this.difficulty);

  final BuiltBoard board;
  final int difficulty;

  bool get isFull => board.fillRatio >= 1;
}

/// Builds puzzles: tries many layouts and keeps the one closest to the
/// target difficulty. Each new layout of the same spec is clearly easier.
class PuzzleBuilder {
  final Map<(int, int), int> _difficultyCache = {};

  Puzzle build(PuzzleSpec spec, {int layout = 0}) {
    final mask = spec.shape.shape.maskFor(spec.boardSize, spec.shape.twist);
    final cap = layout == 0 ? null : _difficultyOf(spec, layout - 1) - 4;
    final target = min((spec.target - min(3, layout) * 10).clamp(8, 92), cap ?? 100);

    final candidates = <_Candidate>[];
    void tryBuild(int key, _Style style) {
      final settings = BuildSettings(
        maxLength: max(3, (spec.baseLength * style.$1).round()),
        straightness: style.$2,
        outwardBias: style.$3,
      );
      final board = BoardBuilder(mask, settings, spec.seed + layout * 1000003 + key * 7777).build();
      if (!isValidBoard(board.lines, mask.size)) return; // never ship a broken board
      candidates.add(_Candidate(board, difficultyScore(measureBoard(board.lines, mask.size))));
    }

    for (final (key, style) in _styles.indexed) {
      tryBuild(key, style);
    }
    if (cap != null) {
      for (final (key, style) in _easyStyles.indexed) {
        tryBuild(200 + key, style);
        tryBuild(300 + key, style);
      }
    }
    for (var key = 0; candidates.isEmpty && key < 40; key++) {
      tryBuild(500 + key, _styles[key % _styles.length]);
    }
    if (cap != null) {
      for (var round = 0; round < 4 && !candidates.any((c) => c.isFull && c.difficulty < cap + 4); round++) {
        for (final (key, style) in _easyStyles.indexed) {
          tryBuild(1000 + round * 50 + key, style);
        }
      }
    }
    if (candidates.isEmpty) throw StateError('No valid board for seed ${spec.seed}');

    final best = _choose(candidates, target, cap);
    _difficultyCache[(spec.seed, layout)] = best.difficulty;
    return Puzzle(
      spec: spec,
      layout: layout,
      mask: mask,
      lines: best.board.lines,
      difficulty: best.difficulty,
      specials: placeSpecials(
        best.board.lines,
        mask.size,
        iceCount: spec.iceLines,
        lockCount: spec.lockedLines,
        seed: spec.seed + layout * 101 + 5,
      ),
    );
  }

  /// Prefers boards that fill the whole shape, then the one closest to
  /// [target] without going over [cap]; if all are over, the easiest.
  _Candidate _choose(List<_Candidate> candidates, int target, int? cap) {
    final full = candidates.where((c) => c.isFull).toList();
    final pool = full.isEmpty ? candidates : full;
    final underCap = pool.where((c) => cap == null || c.difficulty <= cap).toList();
    if (underCap.isEmpty) return pool.reduce((a, b) => b.difficulty < a.difficulty ? b : a);
    return underCap.reduce((a, b) => (b.difficulty - target).abs() < (a.difficulty - target).abs() ? b : a);
  }

  int _difficultyOf(PuzzleSpec spec, int layout) =>
      _difficultyCache[(spec.seed, layout)] ?? build(spec, layout: layout).difficulty;
}
