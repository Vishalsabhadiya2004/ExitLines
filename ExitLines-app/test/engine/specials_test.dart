import 'dart:io';

import 'package:exit_lines/engine/campaign.dart';
import 'package:exit_lines/engine/line_grid.dart';
import 'package:exit_lines/engine/puzzle_builder.dart';
import 'package:exit_lines/engine/shapes/shape_catalog.dart';
import 'package:exit_lines/engine/solver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final campaign = Campaign(ShapeCatalog.fromJson(File('assets/shapes/shapes.json').readAsStringSync()));

  /// Clears greedily, always obeying the locks; returns whether the board empties.
  bool clears(Puzzle puzzle) {
    final grid = LineGrid.of(puzzle.boardSize, puzzle.lines);
    final left = {for (final l in puzzle.lines) l.id};
    while (left.isNotEmpty) {
      final next = left
          .where((id) => !left.contains(puzzle.specials.keys[id]) && blockerOf(puzzle.lines[id], grid) == null)
          .firstOrNull;
      if (next == null) return false;
      grid.clear(puzzle.lines[next]);
      left.remove(next);
    }
    return true;
  }

  test('special lines arrive one kind at a time', () {
    for (var n = 1; n < Campaign.firstIceLevel; n++) {
      expect(Campaign.specialsFor(n), (ice: 0, locks: 0));
    }
    expect(Campaign.specialsFor(Campaign.firstIceLevel).ice, greaterThan(0));
    expect(Campaign.specialsFor(Campaign.firstLockLevel), (ice: 0, locks: 1));
    for (var n = 1; n < Campaign.firstLockLevel; n++) {
      expect(Campaign.specialsFor(n).locks, 0);
    }
  });

  test('boards with ice and locks can always be cleared', () {
    var locks = 0;
    for (var n = 8; n <= 70; n++) {
      final wanted = Campaign.specialsFor(n);
      if (wanted.ice + wanted.locks == 0) continue;
      final puzzle = PuzzleBuilder().build(campaign.spec(n));
      expect(puzzle.specials.keys, hasLength(wanted.locks), reason: 'level $n');
      expect(puzzle.specials.ice, hasLength(wanted.ice), reason: 'level $n');
      expect(clears(puzzle), isTrue, reason: 'level $n');
      locks += wanted.locks;
    }
    expect(locks, greaterThan(20));
  });
}
