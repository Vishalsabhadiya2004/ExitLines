import 'dart:io';
import 'dart:typed_data';

import 'package:exit_lines/engine/puzzle_builder.dart';
import 'package:exit_lines/engine/puzzle_difficulty.dart';
import 'package:exit_lines/engine/shapes/shape_catalog.dart';
import 'package:exit_lines/engine/solver.dart';
import 'package:exit_lines/features/create/custom_puzzle.dart';
import 'package:exit_lines/features/create/picture_tools.dart';
import 'package:exit_lines/features/daily/daily_puzzle.dart';
import 'package:exit_lines/features/events/festivals.dart';
import 'package:exit_lines/features/game/game_mode.dart';
import 'package:exit_lines/features/game/puzzle_factory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = ShapeCatalog.fromJson(File('assets/shapes/shapes.json').readAsStringSync());

  group('puzzle codes', () {
    test('every kind of puzzle survives being shared', () {
      final picture = [for (var i = 0; i < PictureShape.side * PictureShape.side; i++) i % 7 == 0];
      for (final source in [const LibraryShape('star'), const TextShape('મહાદેવ'), PictureShape(picture)]) {
        final puzzle = CustomPuzzle(
          name: 'Test',
          source: source,
          difficulty: PuzzleDifficulty.hard,
          seed: 42,
          challengeMs: 61000,
        );
        final back = CustomPuzzle.decode('Try this! ${puzzle.encode()} 🙂')!;
        expect(back.encode(), puzzle.encode());
        expect(back.challengeMs, 61000);
      }
    });

    test('a friend gets the very layout that was played', () async {
      const puzzle = CustomPuzzle(
        name: 'Star',
        source: LibraryShape('star'),
        difficulty: PuzzleDifficulty.easy,
        seed: 5,
      );
      final shared = CustomPuzzle.decode(puzzle.withChallenge(1000, layout: 2).encode())!;
      expect(shared.layout, 2);
      expect(puzzle.withChallenge(null).encode(), puzzle.encode(), reason: 'saved puzzles keep their code');
    });

    test('broken codes are refused, not crashed on', () {
      for (final text in ['', 'hello', 'EL1', 'EL1abc', 'EL1${'A' * 40}']) {
        expect(CustomPuzzle.decode(text), isNull, reason: text);
      }
    });
  });

  test('a photo silhouette finds the object and ignores the background', () {
    const w = 40, h = 30;
    final rgba = Uint8List(w * h * 4);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final inside = (x - 20) * (x - 20) + (y - 15) * (y - 15) < 100; // a dark disc on white
        rgba.fillRange((y * w + x) * 4, (y * w + x) * 4 + 4, inside ? 20 : 240);
      }
    }
    final object = silhouette(rgba, w, h)!;
    expect(object[15 * w + 20], isTrue);
    expect(object[0], isFalse);
    expect(silhouette(Uint8List.fromList(List.filled(w * h * 4, 200)), w, h), isNull);
  });

  test('daily and festival puzzles build into valid boards', () async {
    final factory = PuzzleFactory(catalog);
    final builder = PuzzleBuilder();
    final festival = festivals.first;
    for (final puzzle in [dailyPuzzle(catalog, 100), dailyPuzzle(catalog, 101), festival.puzzle(0, 2027)]) {
      final built = builder.build(await factory.specFor(CustomMode(puzzle)));
      expect(isValidBoard(built.lines, built.boardSize), isTrue, reason: puzzle.name);
    }
    expect(dailyPuzzle(catalog, 100).encode(), dailyPuzzle(catalog, 100).encode(), reason: 'same for everyone');
  });
}
