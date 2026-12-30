import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/game_palette.dart';
import '../../engine/shapes/shape_mask.dart';

/// Draws the solved picture with its name, stars and time as a PNG, ready to share.
Future<Uint8List> winPicture({
  required ShapeMask mask,
  required String appName,
  required String title,
  required String time,
  required int stars,
}) async {
  const size = Size(1080, 1350);
  const boardSide = 760.0;
  final p = GamePalette.all.first;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..drawRect(Offset.zero & size, Paint()..color = p.paper);

  void write(String text, double top, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: size.width - 120);
    painter
      ..paint(canvas, Offset((size.width - painter.width) / 2, top))
      ..dispose();
  }

  write(appName, 60, fredoka(76, weight: 700, color: p.accent));

  final cell = boardSide / mask.size;
  final corner = Offset((size.width - boardSide) / 2, 190);
  final tile = Paint()..color = p.accent;
  for (final c in mask.cells) {
    final rect = Rect.fromLTWH(
      corner.dx + (c.x + 0.04) * cell,
      corner.dy + (c.y + 0.04) * cell,
      cell * 0.92,
      cell * 0.92,
    );
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.28)), tile);
  }

  const star = Icons.star_rounded;
  for (var i = 0; i < 3; i++) {
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(star.codePoint),
        style: TextStyle(fontFamily: star.fontFamily, fontSize: 110, color: i < stars ? p.accent : p.dot),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, Offset(size.width / 2 + (i - 1) * 120 - painter.width / 2, 985))
      ..dispose();
  }
  write(title, 1110, fredoka(64, weight: 600, color: p.ink));
  write(time, 1205, fredoka(48, color: p.soft));

  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.toInt(), size.height.toInt());
  picture.dispose();
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}
