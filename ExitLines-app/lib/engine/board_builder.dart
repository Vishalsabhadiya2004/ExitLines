import 'cell.dart';
import 'line.dart';
import 'line_grid.dart';
import 'rng.dart';
import 'shapes/shape_mask.dart';
import 'solver.dart';

/// Knobs for one layout attempt.
class BuildSettings {
  const BuildSettings({required this.maxLength, required this.straightness, required this.outwardBias});

  /// Rough upper length of a line, in cells.
  final int maxLength;

  /// Chance (0–1) that a growing line keeps going straight.
  final double straightness;

  /// Chance (0–1) that a line's head points the short way out of the shape.
  final double outwardBias;
}

/// A finished layout and the share of the shape (0–1) its lines cover.
class BuiltBoard {
  const BuiltBoard(this.lines, this.fillRatio);

  final List<Line> lines;
  final double fillRatio;
}

/// A line not yet on the board: its cells and where its head points.
typedef _Placement = ({List<Cell> path, Direction direction});

/// Packs a shape with arrow lines while keeping the board clearable.
///
/// Four passes: grow random lines, untangle lines that block each other,
/// fill the cells left empty, then merge single-cell arrows into neighbours.
class BoardBuilder {
  BoardBuilder(this.mask, this.settings, int seed) : _rng = Rng(seed), _grid = LineGrid(mask.size);

  final ShapeMask mask;
  final BuildSettings settings;
  final Rng _rng;
  final LineGrid _grid;

  /// Lines by id; a removed line leaves null so ids stay stable.
  final List<Line?> _lines = [];

  BuiltBoard build() {
    _growLines();
    _untangle();
    _fillGaps();
    _mergeSingleCells();
    final lines = [for (final (i, line) in _lines.nonNulls.indexed) line.withId(i)];
    final covered = lines.fold(0, (sum, l) => sum + l.length);
    return BuiltBoard(lines, covered / mask.cellCount);
  }

  // ---- 1. grow a random line from every empty cell ----

  void _growLines() {
    for (final start in _rng.shuffle(mask.cells.toList())) {
      if (!_grid.isEmpty(start)) continue;
      final path = _growPath(start);
      if (path.length < 2) continue;
      final options = _headOptions(path);
      if (options.isNotEmpty) _put(options.first);
    }
  }

  List<Cell> _growPath(Cell start) {
    final path = [start];
    final target = 2 + (_rng.next() * _rng.next() * settings.maxLength + _rng.next() * 3).floor();
    while (path.length < target) {
      final steps = Direction.values.where((d) {
        final next = path.last + d;
        return mask.contains(next) && _grid.isEmpty(next) && !path.contains(next);
      }).toList();
      if (steps.isEmpty) break;

      var step = steps[_rng.nextInt(steps.length)];
      final straight = headDirection(path);
      if (steps.contains(straight) && _rng.next() < settings.straightness) step = straight!;
      path.add(path.last + step);
    }
    return path;
  }

  // ---- 2. untangle: reverse a stuck line, else split it, else take it out ----

  void _untangle() {
    for (var guard = 0; guard < 400; guard++) {
      final stuck = stuckLines(_lines.nonNulls.toList(), _grid);
      if (stuck.isEmpty) return;

      final line = _lines[stuck[_rng.nextInt(stuck.length)]]!;
      if (_replaceIfLessStuck(line, [_reversed(line)], stuck.length)) continue;
      if (line.length >= 4 && _replaceIfLessStuck(line, _halves(line), stuck.length)) continue;
      _remove(line);
    }
  }

  _Placement? _reversed(Line line) {
    if (line.length < 2) return null;
    final path = line.path.reversed.toList();
    return (path: path, direction: headDirection(path)!);
  }

  List<_Placement?> _halves(Line line) {
    final middle = line.length ~/ 2;
    return [
      _headOptions(line.path.sublist(0, middle)).firstOrNull,
      _headOptions(line.path.sublist(middle)).firstOrNull,
    ];
  }

  /// Swaps [old] for [parts] if that leaves fewer than [stuckBefore] stuck lines.
  bool _replaceIfLessStuck(Line old, List<_Placement?> parts, int stuckBefore) {
    if (parts.any((p) => p == null || !_canPoint(p))) return false;
    _remove(old);
    final added = [for (final p in parts) _put(p!)];
    if (stuckLines(_lines.nonNulls.toList(), _grid).length < stuckBefore) return true;
    added.forEach(_remove);
    _restore(old);
    return false;
  }

  // ---- 3. fill every empty cell of the shape ----

  void _fillGaps() {
    for (var pass = 0; pass < 6; pass++) {
      final gaps = _rng.shuffle(mask.cells.where(_grid.isEmpty).toList());
      if (gaps.isEmpty) return;
      for (final cell in gaps) {
        if (!_grid.isEmpty(cell)) continue;
        final filled = _growTailInto(cell) || _addPairAt(cell) || _turnHeadInto(cell) || _addSingleAt(cell);
        if (filled || pass == 5) continue;
        // Free a neighbour so the next pass can re-pack this corner.
        final neighbour = _neighbourLines(cell).firstOrNull;
        if (neighbour != null) _remove(neighbour);
      }
    }
  }

  /// A neighbour line whose tail touches [cell] grows backwards into it.
  /// (Single-cell lines are left to [_turnHeadInto], since their head would turn.)
  bool _growTailInto(Cell cell) => _neighbourLines(cell).any(
    (line) =>
        line.length > 1 &&
        Direction.between(line.tail, cell) != null &&
        _swap(line, (path: [cell, ...line.path], direction: line.direction)),
  );

  /// A new two-cell line on [cell] and an empty neighbour.
  bool _addPairAt(Cell cell) =>
      _neighbours(cell)
          .where((n) => mask.contains(n) && _grid.isEmpty(n))
          .any((n) => _headOptions([cell, n]).any(_tryAdd));

  /// A neighbour line whose head touches [cell] turns into it.
  bool _turnHeadInto(Cell cell) => _neighbourLines(cell).any(
    (line) =>
        Direction.between(line.head, cell) != null &&
        _swap(line, (path: [...line.path, cell], direction: Direction.between(line.head, cell)!)),
  );

  /// Last resort: a one-cell arrow, pointing the short way out first.
  bool _addSingleAt(Cell cell) {
    final options = [
      for (final d in Direction.values) (path: [cell], direction: d),
    ]..sort((a, b) => _cellsInFront(a).compareTo(_cellsInFront(b)));
    return options.any(_tryAdd);
  }

  // ---- 4. merge single-cell arrows into a neighbour ----

  void _mergeSingleCells() {
    for (var pass = 0; pass < 3; pass++) {
      for (final single in _lines.nonNulls.where((l) => l.length == 1).toList()) {
        if (_lines[single.id] == single) _mergeIntoNeighbour(single);
      }
    }
  }

  void _mergeIntoNeighbour(Line single) {
    for (final other in _neighbourLines(single.head)) {
      final merged = _joined(single.head, other);
      if (merged == null || !_canPoint(merged)) continue;
      _remove(single);
      _remove(other);
      final line = _put(merged);
      if (stuckLines(_lines.nonNulls.toList(), _grid).isEmpty) return;
      _remove(line);
      _restore(other);
      _restore(single);
    }
  }

  /// [other] extended onto its neighbouring [cell], or null if [cell] touches
  /// neither of its ends.
  _Placement? _joined(Cell cell, Line other) {
    if (other.length == 1) return (path: [cell, other.head], direction: Direction.between(cell, other.head)!);
    if (Direction.between(other.tail, cell) != null) {
      return (path: [cell, ...other.path], direction: other.direction);
    }
    if (Direction.between(other.head, cell) != null) {
      return (path: [...other.path, cell], direction: Direction.between(other.head, cell)!);
    }
    return null;
  }

  // ---- helpers ----

  /// The ways [path] can sit as an arrow (either end as head), best first.
  List<_Placement> _headOptions(List<Cell> path) {
    final options = [
      path,
      path.reversed.toList(),
    ].map((p) => (path: p, direction: headDirection(p)!)).where(_canPoint).toList();
    if (options.length == 2) {
      options.sort((a, b) => _cellsInFront(a).compareTo(_cellsInFront(b)));
      if (_rng.next() >= settings.outwardBias) options.add(options.removeAt(0));
    }
    return options;
  }

  bool _canPoint(_Placement p) => !hitsItself(p.path, p.direction, mask.size);

  /// Shape cells between the head and the edge: fewer means an easier way out.
  int _cellsInFront(_Placement p) => rayFrom(p.path.last, p.direction, mask.size).where(mask.contains).length;

  /// Puts [p] on the board if the board stays clearable.
  bool _tryAdd(_Placement p) {
    if (!_canPoint(p)) return false;
    final line = _put(p);
    if (stuckLines(_lines.nonNulls.toList(), _grid).isEmpty) return true;
    _remove(line);
    return false;
  }

  /// Replaces [old] with [replacement] if the board stays clearable.
  bool _swap(Line old, _Placement replacement) {
    _remove(old);
    if (_tryAdd(replacement)) return true;
    _restore(old);
    return false;
  }

  Iterable<Cell> _neighbours(Cell cell) => Direction.values.map((d) => cell + d).where(_grid.contains);

  /// Distinct lines on the cells next to [cell].
  Iterable<Line> _neighbourLines(Cell cell) =>
      _neighbours(cell).where((n) => !_grid.isEmpty(n)).map((n) => _lines[_grid[n]]!).toSet();

  Line _put(_Placement p) {
    final line = Line(id: _lines.length, path: p.path, direction: p.direction);
    _lines.add(line);
    _grid.place(line);
    return line;
  }

  void _remove(Line line) {
    _grid.clear(line);
    _lines[line.id] = null;
  }

  void _restore(Line line) {
    _lines[line.id] = line;
    _grid.place(line);
  }
}
