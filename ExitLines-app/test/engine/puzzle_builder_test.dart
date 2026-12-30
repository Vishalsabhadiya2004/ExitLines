import 'dart:io';

import 'package:exit_lines/engine/campaign.dart';
import 'package:exit_lines/engine/difficulty.dart';
import 'package:exit_lines/engine/line_grid.dart';
import 'package:exit_lines/engine/puzzle_builder.dart';
import 'package:exit_lines/engine/shapes/level_shapes.dart';
import 'package:exit_lines/engine/shapes/shape.dart';
import 'package:exit_lines/engine/shapes/shape_catalog.dart';
import 'package:exit_lines/engine/solver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = ShapeCatalog.fromJson(File('assets/shapes/shapes.json').readAsStringSync());
  final campaign = Campaign(catalog);
  Puzzle level(int number, {int layout = 0}) => PuzzleBuilder().build(campaign.spec(number), layout: layout);

  void expectPlayable(Puzzle puzzle, String name) {
    final covered = puzzle.lines.fold(0, (sum, l) => sum + l.length);
    expect(isValidBoard(puzzle.lines, puzzle.boardSize), isTrue, reason: '$name is valid');
    expect(covered, puzzle.mask.cellCount, reason: '$name fills its shape');
    expect(stuckLines(puzzle.lines, LineGrid.of(puzzle.boardSize, puzzle.lines)), isEmpty, reason: '$name clears');
  }

  test('every shape has cells on the smallest board it is used on', () {
    for (final shape in catalog.shapes) {
      expect(shape.maskFor(shape.minBoard).cellCount, greaterThan(10), reason: shape.id);
    }
  });

  test('levels 1 to 60 are valid, fill their shape and can be cleared', () {
    for (var number = 1; number <= 60; number++) {
      expectPlayable(level(number), 'level $number');
    }
  });

  test('any shape can be built at any size (daily and custom puzzles)', () {
    for (final (i, id) in ['kite', 'diya', 'en-A', 'gu-ka', 'elephant'].indexed) {
      for (final size in [12, 20, 30]) {
        final spec = PuzzleSpec(
          shape: ShapePick(catalog.byId(id), ShapeTwist.none),
          boardSize: size,
          target: 50,
          seed: i * 31 + size,
          baseLength: size,
        );
        expectPlayable(PuzzleBuilder().build(spec), '$id at $size');
      }
    }
  });

  test('the same level always builds the same board', () {
    final a = level(37);
    final b = level(37);
    expect(a.shape.shape.id, b.shape.shape.id);
    expect([for (final l in a.lines) '${l.path}${l.direction}'], [for (final l in b.lines) '${l.path}${l.direction}']);
  });

  test('a new layout after failing is easier', () {
    final builder = PuzzleBuilder();
    final first = builder.build(campaign.spec(40));
    final second = builder.build(campaign.spec(40), layout: 1);
    expect(second.difficulty, lessThan(first.difficulty));
    expect(second.shape.shape.id, first.shape.shape.id);
  });

  test('target difficulty climbs, with challenge and breather levels', () {
    expect(targetScore(50), greaterThan(targetScore(5)));
    expect(targetScore(20), greaterThan(targetScore(19)));
    expect(targetScore(21), lessThan(targetScore(19)));
    expect(targetScore(40, layout: 1), targetScore(40) - 10);
  });

  test('boards grow slowly and stay big enough to tap', () {
    for (var n = 2; n <= 200; n++) {
      expect(boardSizeFor(n) - boardSizeFor(n - 1), inInclusiveRange(0, 2), reason: 'level $n');
    }
    expect(boardSizeFor(12), 20);
    expect(boardSizeFor(200), 26);
  });

  test('a deep level builds in reasonable time', () {
    final watch = Stopwatch()..start();
    level(150);
    // Debug-mode JIT on a desktop; release builds on phones are faster.
    expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
  });
}
