import 'package:exit_lines/engine/cell.dart';
import 'package:exit_lines/engine/line.dart';
import 'package:exit_lines/engine/line_grid.dart';
import 'package:exit_lines/engine/solver.dart';
import 'package:flutter_test/flutter_test.dart';

Line _line(int id, List<(int, int)> cells, Direction direction) =>
    Line(id: id, path: [for (final (x, y) in cells) Cell(x, y)], direction: direction);

void main() {
  test('a line with a clear way out has no blocker', () {
    final line = _line(0, [(0, 0), (1, 0)], Direction.right);
    expect(blockerOf(line, LineGrid.of(4, [line])), isNull);
  });

  test('a line in front blocks the way out', () {
    final a = _line(0, [(0, 0), (1, 0)], Direction.right);
    final b = _line(1, [(3, 0), (3, 1)], Direction.down);
    expect(blockerOf(a, LineGrid.of(4, [a, b])), 1);
  });

  test('two lines pointing at each other are stuck', () {
    final a = _line(0, [(0, 0), (1, 0)], Direction.right);
    final b = _line(1, [(3, 0), (2, 0)], Direction.left);
    expect(stuckLines([a, b], LineGrid.of(4, [a, b])), unorderedEquals([0, 1]));
    expect(isValidBoard([a, b], 4), isFalse);
  });

  test('a chain clears once the front line has left', () {
    final a = _line(0, [(0, 0), (1, 0)], Direction.right);
    final b = _line(1, [(3, 1), (3, 0)], Direction.up);
    expect(isValidBoard([a, b], 4), isTrue);
  });

  test('rejects a line whose direction does not match its last step', () {
    expect(
      isValidBoard([
        _line(0, [(0, 0), (1, 0)], Direction.up),
      ], 4),
      isFalse,
    );
  });

  test('rejects broken and overlapping lines', () {
    expect(
      isValidBoard([
        _line(0, [(0, 0), (2, 0)], Direction.right),
      ], 4),
      isFalse,
    );
    final a = _line(0, [(0, 0), (1, 0)], Direction.right);
    final b = _line(1, [(1, 1), (1, 0)], Direction.up);
    expect(isValidBoard([a, b], 4), isFalse);
  });

  test('a hooked line that would hit its own body', () {
    final path = [const Cell(1, 0), const Cell(1, 1), const Cell(0, 1), const Cell(0, 0)];
    expect(hitsItself(path, Direction.right, 4), isTrue);
    expect(hitsItself(path, Direction.up, 4), isFalse);
  });
}
