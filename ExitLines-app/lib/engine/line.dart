import 'cell.dart';

/// One arrow on the board: a chain of neighbouring cells from tail to head.
/// When tapped it slides out head-first in [direction].
class Line {
  const Line({required this.id, required this.path, required this.direction});

  final int id;
  final List<Cell> path;
  final Direction direction;

  Cell get head => path.last;
  Cell get tail => path.first;
  int get length => path.length;

  Line withId(int newId) => Line(id: newId, path: path, direction: direction);
}

/// The direction of the last step of [path], or null for a single cell.
Direction? headDirection(List<Cell> path) =>
    path.length < 2 ? null : Direction.between(path[path.length - 2], path.last);
