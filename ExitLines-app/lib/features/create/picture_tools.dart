import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'custom_puzzle.dart';

/// Cells of a [size] × [size] image that [paint] covers (alpha above half).
Future<List<bool>> _rasterize(int size, void Function(Canvas canvas) paint) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  final image = await recorder.endRecording().toImage(size, size);
  final rgba = (await image.toByteData())!;
  image.dispose();
  return [for (var i = 0; i < size * size; i++) rgba.getUint8(i * 4 + 3) > 110];
}

/// Typed text in the heavy game font, as cells. Any script the phone can show works.
Future<(List<bool>, int)> textCells(String text, {int size = 160}) async {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: const TextStyle(
        fontFamily: 'Fredoka',
        fontWeight: FontWeight.w700,
        fontVariations: [FontVariation.weight(700)],
        fontSize: 100,
        color: Color(0xFF000000),
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final scale = min(size / painter.width, size / painter.height) * 0.95;
  final cells = await _rasterize(size, (canvas) {
    canvas
      ..translate((size - painter.width * scale) / 2, (size - painter.height * scale) / 2)
      ..scale(scale);
    painter.paint(canvas, Offset.zero);
  });
  painter.dispose();
  return (cells, size);
}

/// Finger strokes drawn on a square of side [canvasSide], as [PictureShape] cells.
Future<List<bool>> drawingCells(List<List<Offset>> strokes, double canvasSide) {
  const side = PictureShape.side;
  final paint = Paint()
    ..color = const Color(0xFF000000)
    ..style = PaintingStyle.stroke
    ..strokeWidth = side * 0.09
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  return _rasterize(side, (canvas) {
    canvas.scale(side / canvasSide);
    for (final stroke in strokes) {
      canvas.drawPoints(ui.PointMode.polygon, stroke.length == 1 ? [stroke[0], stroke[0]] : stroke, paint);
    }
  });
}

/// The outline of the main object in a photo, as [PictureShape] cells, or null
/// if none stands out. Works best with one object on a plain background.
Future<List<bool>?> photoCells(Uint8List photo) async {
  const side = PictureShape.side;
  final descriptor = await ui.ImageDescriptor.encoded(await ui.ImmutableBuffer.fromUint8List(photo));
  final landscape = descriptor.width >= descriptor.height;
  // Shrink the longer edge to [side]; the other keeps the photo's proportions.
  final codec = await descriptor.instantiateCodec(
    targetWidth: landscape ? side : null,
    targetHeight: landscape ? null : side,
  );
  final image = (await codec.getNextFrame()).image;
  final (width, height) = (image.width, image.height);
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  image.dispose();
  descriptor.dispose();

  final object = silhouette(rgba, width, height);
  if (object == null) return null;
  final (left, top) = ((side - width) ~/ 2, (side - height) ~/ 2);
  return [
    for (var y = 0; y < side; y++)
      for (var x = 0; x < side; x++)
        x >= left && y >= top && x < left + width && y < top + height && object[(y - top) * width + (x - left)],
  ];
}

/// Splits a [width] × [height] RGBA image into light and dark (Otsu's method),
/// takes the side touching the border least as the object, and keeps its
/// biggest connected part. Null when no object of a useful size stands out.
List<bool>? silhouette(Uint8List rgba, int width, int height) {
  final n = width * height;
  final light = [
    for (var i = 0; i < n; i++) (rgba[i * 4] * 299 + rgba[i * 4 + 1] * 587 + rgba[i * 4 + 2] * 114) ~/ 1000,
  ];
  final threshold = _otsu(light);
  final dark = [for (final v in light) v < threshold];

  bool onBorder(int i) => i % width == 0 || i % width == width - 1 || i < width || i >= n - width;
  final border = [
    for (var i = 0; i < n; i++)
      if (onBorder(i)) dark[i],
  ];
  final darkBackground = border.where((d) => d).length * 2 > border.length;
  final object = darkBackground ? [for (final d in dark) !d] : dark;

  final biggest = _biggestPart(object, width, height);
  return biggest.where((on) => on).length < n * 0.04 ? null : biggest;
}

int _otsu(List<int> values) {
  final histogram = List.filled(256, 0);
  for (final v in values) {
    histogram[v]++;
  }
  final total = values.length;
  final sumAll = [for (var i = 0; i < 256; i++) i * histogram[i]].fold(0, (a, b) => a + b);
  var (sumBelow, countBelow, best, bestScore) = (0, 0, 128, -1.0);
  for (var t = 0; t < 256; t++) {
    countBelow += histogram[t];
    sumBelow += t * histogram[t];
    final countAbove = total - countBelow;
    if (countBelow == 0 || countAbove == 0) continue;
    final meanBelow = sumBelow / countBelow;
    final meanAbove = (sumAll - sumBelow) / countAbove;
    final score = countBelow * countAbove * pow(meanBelow - meanAbove, 2).toDouble();
    if (score > bestScore) (bestScore, best) = (score, t + 1);
  }
  return best;
}

List<bool> _biggestPart(List<bool> cells, int width, int height) {
  final label = List.filled(cells.length, -1);
  var biggestLabel = -1;
  var biggestSize = 0;
  for (var start = 0; start < cells.length; start++) {
    if (!cells[start] || label[start] >= 0) continue;
    final stack = [start];
    label[start] = start;
    var size = 0;
    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      size++;
      final (x, y) = (i % width, i ~/ width);
      for (final (nx, ny) in [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]) {
        final j = ny * width + nx;
        if (nx < 0 || ny < 0 || nx >= width || ny >= height || !cells[j] || label[j] >= 0) continue;
        label[j] = start;
        stack.add(j);
      }
    }
    if (size > biggestSize) (biggestSize, biggestLabel) = (size, start);
  }
  return [for (final l in label) l == biggestLabel && biggestLabel >= 0];
}
