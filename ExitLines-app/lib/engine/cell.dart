/// The four ways a line can point.
enum Direction {
  up(0, -1),
  right(1, 0),
  down(0, 1),
  left(-1, 0);

  const Direction(this.dx, this.dy);

  final int dx;
  final int dy;

  /// The direction of the step from [from] to its neighbour [to],
  /// or null when the two cells are not neighbours.
  static Direction? between(Cell from, Cell to) {
    for (final direction in values) {
      if (from + direction == to) return direction;
    }
    return null;
  }
}

/// A square of the board. x grows to the right, y grows downwards.
class Cell {
  const Cell(this.x, this.y);

  final int x;
  final int y;

  Cell operator +(Direction d) => Cell(x + d.dx, y + d.dy);

  @override
  bool operator ==(Object other) => other is Cell && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x, $y)';
}

/// The cells in front of [start] going [direction], up to the edge of a
/// [size] × [size] board. [start] itself is not included.
Iterable<Cell> rayFrom(Cell start, Direction direction, int size) sync* {
  var cell = start + direction;
  while (cell.x >= 0 && cell.y >= 0 && cell.x < size && cell.y < size) {
    yield cell;
    cell += direction;
  }
}
