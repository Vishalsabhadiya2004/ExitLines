import '../cell.dart';

/// The cells of a [size] × [size] board that belong to the picture.
class ShapeMask {
  const ShapeMask(this.size, this._inside);

  final int size;
  final List<bool> _inside;

  /// Whether [c] is on the board and inside the picture.
  bool contains(Cell c) => c.x >= 0 && c.y >= 0 && c.x < size && c.y < size && _inside[c.y * size + c.x];

  Iterable<Cell> get cells sync* {
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        if (_inside[y * size + x]) yield Cell(x, y);
      }
    }
  }

  int get cellCount => _inside.where((inside) => inside).length;
}
