import 'package:flutter/widgets.dart';

/// The board's zoom: pinch it, or switch it with the zoom button.
class BoardZoom extends TransformationController {
  static const double maxScale = 3.5;
  static const double _buttonScale = 2;

  /// Side of the board in pixels, kept up to date by the board view.
  double side = 0;

  double get scale => value.getMaxScaleOnAxis();

  bool get isZoomed => scale > 1.01;

  void reset() => value = Matrix4.identity();

  /// Zooms in on the middle of the board, or back out.
  void toggle() {
    if (isZoomed) return reset();
    final shift = -side * (_buttonScale - 1) / 2;
    value = Matrix4.identity()
      ..translateByDouble(shift, shift, 0, 1)
      ..scaleByDouble(_buttonScale, _buttonScale, 1, 1);
  }
}
