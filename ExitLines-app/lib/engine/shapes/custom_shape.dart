import 'dart:math';
import 'dart:typed_data';

import 'shape.dart';

/// Turns a rough picture (typed, drawn or photographed) into a [Shape]:
/// crops it to the picture, centres it in a square and scales it to the
/// standard resolution, the same way the built-in shapes were baked.
///
/// [inside] holds [width] × [height] cells, row by row.
Shape customShape({
  required String id,
  required String name,
  required int width,
  required int height,
  required List<bool> inside,
}) {
  var (left, top, right, bottom) = (width, height, -1, -1);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      if (!inside[y * width + x]) continue;
      left = min(left, x);
      right = max(right, x);
      top = min(top, y);
      bottom = max(bottom, y);
    }
  }
  if (right < 0) throw ArgumentError('The picture is empty');

  const resolution = 128;
  final centreX = (left + right + 1) / 2;
  final centreY = (top + bottom + 1) / 2;
  final half = max(right - left + 1, bottom - top + 1) / 2 * 1.03;
  final bits = Uint8List(resolution * resolution ~/ 8);
  for (var i = 0; i < resolution * resolution; i++) {
    final x = (centreX + ((i % resolution + 0.5) / resolution * 2 - 1) * half).floor();
    final y = (centreY + ((i ~/ resolution + 0.5) / resolution * 2 - 1) * half).floor();
    if (x >= 0 && y >= 0 && x < width && y < height && inside[y * width + x]) bits[i >> 3] |= 0x80 >> (i & 7);
  }

  return Shape(
    id: id,
    nameEn: name,
    nameGu: name,
    category: 'custom',
    isLetter: false,
    canFlip: false,
    canRotate: false,
    canHaveHole: false,
    minBoard: 16,
    resolution: resolution,
    bits: bits,
  );
}
