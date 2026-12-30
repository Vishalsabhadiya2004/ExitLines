import 'dart:math';

import 'cell.dart';
import 'line.dart';
import 'line_grid.dart';
import 'solver.dart';

/// Board side length for a level: 8 at level 1, 20 at level 12 (from there every
/// picture fits), then slowly up to 26 so lines stay big enough to tap.
int boardSizeFor(int level) => switch (level) {
  1 => 8,
  <= 12 => level + 8,
  _ => min(20 + (level - 12) ~/ 6, 26),
};

/// Every 10th level is a challenge.
bool isChallengeLevel(int level) => level % 10 == 0;

/// How a board plays when solved perfectly, freeing every movable line at once each turn.
class BoardStats {
  const BoardStats({
    required this.lineCount,
    required this.freeAtStart,
    required this.waves,
    required this.averageLength,
    required this.turnsPerLine,
  });

  final int lineCount;

  /// Share of lines (0–1) that can leave on the first turn.
  final double freeAtStart;

  /// Turns needed to clear the board.
  final int waves;

  final double averageLength;
  final double turnsPerLine;
}

BoardStats measureBoard(List<Line> lines, int size) {
  final grid = LineGrid.of(size, lines);
  final waveSizes = <int>[];
  var left = lines;
  while (left.isNotEmpty) {
    final free = left.where((l) => blockerOf(l, grid) == null).toList();
    if (free.isEmpty) break;
    waveSizes.add(free.length);
    free.forEach(grid.clear);
    left = left.where((l) => !free.contains(l)).toList();
  }
  final cells = lines.fold(0, (sum, l) => sum + l.length);
  final turns = lines.fold(0, (sum, l) => sum + _turnsIn(l));
  return BoardStats(
    lineCount: lines.length,
    freeAtStart: waveSizes.first / lines.length,
    waves: waveSizes.length,
    averageLength: cells / lines.length,
    turnsPerLine: turns / lines.length,
  );
}

int _turnsIn(Line line) {
  var turns = 0;
  final path = line.path;
  for (var i = 2; i < path.length; i++) {
    if (Direction.between(path[i - 2], path[i - 1]) != Direction.between(path[i - 1], path[i])) turns++;
  }
  return turns;
}

/// Difficulty from 0 (very easy) to 100 (very hard).
int difficultyScore(BoardStats s) {
  double part(double value) => value.clamp(0, 1).toDouble();
  return (100 *
          (0.35 * part((0.6 - s.freeAtStart) / 0.45) + // few lines can move at the start
              0.25 * part((s.waves - 3) / 12) + // long chains before the last line is free
              0.15 * part((s.averageLength - 3) / 4) + // long lines are harder to trace
              0.10 * part(s.turnsPerLine / 1.8) + // bends per line
              0.15 * part((s.lineCount - 10) / 80))) // more lines to work through
      .round();
}

/// The difficulty a level aims for: a fast ramp, then a slow climb.
/// A challenge level is harder, the level after it a breather, and each new
/// layout asked for after failing is 10 easier (at most 30).
int targetScore(int level, {int layout = 0}) {
  var target = 22 + 40 * (1 - exp(-level / 30)) + 0.06 * level;
  if (isChallengeLevel(level)) {
    target += 12;
  } else if (level % 10 == 1 && level > 1) {
    target -= 8;
  }
  target -= min(3, layout) * 10;
  return target.round().clamp(8, 92);
}
