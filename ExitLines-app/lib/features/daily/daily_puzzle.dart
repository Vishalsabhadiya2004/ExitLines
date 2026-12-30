import '../../engine/puzzle_difficulty.dart';
import '../../engine/rng.dart';
import '../../engine/shapes/shape.dart';
import '../../engine/shapes/shape_catalog.dart';
import '../create/custom_puzzle.dart';

/// The picture everyone gets on [day], from the library (no letters or plain geometry).
Shape dailyShape(ShapeCatalog catalog, int day) {
  final pictures = catalog.shapes.where((s) => !s.isLetter && s.category != 'math').toList();
  return pictures[Rng(day * 7919 + 101).nextInt(pictures.length)];
}

/// The puzzle everyone gets on [day]: medium on weekdays, hard at the weekend.
CustomPuzzle dailyPuzzle(ShapeCatalog catalog, int day) {
  final shape = dailyShape(catalog, day);
  final weekend = DateTime.utc(2026).add(Duration(days: day)).weekday >= DateTime.saturday;
  return CustomPuzzle(
    name: shape.nameEn,
    source: LibraryShape(shape.id),
    difficulty: weekend ? PuzzleDifficulty.hard : PuzzleDifficulty.medium,
    seed: 500000 + day,
    flip: shape.canFlip && Rng(day * 31 + 7).next() < 0.5,
  );
}
