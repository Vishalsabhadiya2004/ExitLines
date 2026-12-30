import 'dart:typed_data';

import 'cell.dart';
import 'line.dart';

/// Which line covers each cell of a square board.
class LineGrid {
  LineGrid(this.size) : _cells = Int32List(size * size)..fillRange(0, size * size, empty);

  LineGrid._(this.size, this._cells);

  factory LineGrid.of(int size, Iterable<Line> lines) {
    final grid = LineGrid(size);
    lines.forEach(grid.place);
    return grid;
  }

  /// The value of a cell with no line on it.
  static const empty = -1;

  final int size;
  final Int32List _cells;

  bool contains(Cell c) => c.x >= 0 && c.y >= 0 && c.x < size && c.y < size;

  /// The id of the line on [c], or [empty].
  int operator [](Cell c) => _cells[c.y * size + c.x];

  bool isEmpty(Cell c) => this[c] == empty;

  void place(Line line) => _fill(line, line.id);

  void clear(Line line) => _fill(line, empty);

  LineGrid copy() => LineGrid._(size, Int32List.fromList(_cells));

  void _fill(Line line, int value) {
    for (final c in line.path) {
      _cells[c.y * size + c.x] = value;
    }
  }
}
