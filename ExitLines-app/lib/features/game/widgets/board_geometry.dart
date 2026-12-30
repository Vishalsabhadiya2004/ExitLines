import 'dart:ui';

/// Maps board cells to pixels on a square canvas of side [width].
class BoardGeometry {
  BoardGeometry(double width, this.boardSize) : padding = width * 0.03, cell = width * 0.94 / boardSize;

  final int boardSize;
  final double padding;

  /// Side of one cell in pixels.
  final double cell;

  /// Pixel centre of the cell at grid position (x, y); fractions are allowed.
  Offset toCanvas(Offset grid) => Offset(padding + (grid.dx + 0.5) * cell, padding + (grid.dy + 0.5) * cell);

  /// Grid position under a pixel, as fractions of cells.
  Offset toGrid(Offset canvas) => Offset((canvas.dx - padding) / cell - 0.5, (canvas.dy - padding) / cell - 0.5);
}
