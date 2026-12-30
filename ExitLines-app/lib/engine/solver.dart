import 'cell.dart';
import 'line.dart';
import 'line_grid.dart';

/// The id of the first other line in front of [line]'s head,
/// or null when its way out is clear.
int? blockerOf(Line line, LineGrid grid) {
  for (final cell in rayFrom(line.head, line.direction, grid.size)) {
    final id = grid[cell];
    if (id != LineGrid.empty && id != line.id) return id;
  }
  return null;
}

/// Whether an arrow on [path] pointing [direction] would run into its own body.
bool hitsItself(List<Cell> path, Direction direction, int size) =>
    rayFrom(path.last, direction, size).any(path.contains);

/// Ids of the lines that can never leave, however the board is played.
/// An empty result means the whole board can be cleared.
///
/// [grid] must hold exactly [lines]; it is not changed.
List<int> stuckLines(List<Line> lines, LineGrid grid) {
  final board = grid.copy();
  var left = lines;
  var moved = true;
  while (moved && left.isNotEmpty) {
    moved = false;
    final blocked = <Line>[];
    for (final line in left) {
      if (blockerOf(line, board) == null) {
        board.clear(line);
        moved = true;
      } else {
        blocked.add(line);
      }
    }
    left = blocked;
  }
  return [for (final line in left) line.id];
}

/// Final safety check before a board is used: lines are unbroken, never
/// overlap, point the way their last step goes, and the board can be cleared.
bool isValidBoard(List<Line> lines, int size) {
  final grid = LineGrid(size);
  for (final line in lines) {
    for (final (i, cell) in line.path.indexed) {
      if (!grid.contains(cell) || !grid.isEmpty(cell)) return false;
      if (i > 0 && Direction.between(line.path[i - 1], cell) == null) return false;
    }
    if (line.length > 1 && headDirection(line.path) != line.direction) return false;
    grid.place(line);
  }
  return stuckLines(lines, grid).isEmpty;
}
