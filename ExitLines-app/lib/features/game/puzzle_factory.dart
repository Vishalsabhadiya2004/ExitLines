import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../engine/campaign.dart';
import '../../engine/puzzle_builder.dart';
import '../../engine/shapes/custom_shape.dart';
import '../../engine/shapes/level_shapes.dart';
import '../../engine/shapes/shape.dart';
import '../../engine/shapes/shape_catalog.dart';
import '../create/custom_puzzle.dart';
import '../create/picture_tools.dart';
import 'game_mode.dart';

/// Top level, so the isolate receives only the spec and nothing else.
Future<Puzzle> _buildInBackground(PuzzleSpec spec, int layout) =>
    Isolate.run(() => PuzzleBuilder().build(spec, layout: layout));

final puzzleFactoryProvider = Provider<PuzzleFactory>((ref) => PuzzleFactory(ref.watch(shapeCatalogProvider)));

/// Turns a [GameMode] into a ready board, building it on a background isolate
/// so the screen never stutters. The next campaign level is built ahead of time.
class PuzzleFactory {
  PuzzleFactory(this._catalog) : _campaign = Campaign(_catalog);

  final ShapeCatalog _catalog;
  final Campaign _campaign;
  final Map<int, Future<Puzzle>> _prebuilt = {};

  Future<Puzzle> build(GameMode mode, {int layout = 0}) async {
    if (mode is CampaignMode && layout == 0) {
      final ready = _prebuilt.remove(mode.number);
      if (ready != null) return ready;
    }
    return _buildInBackground(await specFor(mode), layout);
  }

  /// Starts building campaign level [number] in the background.
  void prebuild(int number) => _prebuilt[number] ??= build(CampaignMode(number))..ignore();

  Future<PuzzleSpec> specFor(GameMode mode) async => switch (mode) {
    CampaignMode(:final number) => _campaign.spec(number),
    PuzzleMode(:final puzzle) => puzzle.difficulty.spec(
      ShapePick(await shapeOf(puzzle), ShapeTwist(flip: puzzle.flip)),
      puzzle.seed,
    ),
  };

  /// The picture of a custom puzzle. Typed text is drawn on this phone.
  Future<Shape> shapeOf(CustomPuzzle puzzle) async => switch (puzzle.source) {
    LibraryShape(:final id) => _catalog.tryById(id) ?? _catalog.byId('star'),
    PictureShape(:final cells) => customShape(
      id: 'picture',
      name: puzzle.name,
      width: PictureShape.side,
      height: PictureShape.side,
      inside: cells,
    ),
    TextShape(:final text) => await _textShape(puzzle.name, text),
  };

  static Future<Shape> _textShape(String name, String text) async {
    final (cells, side) = await textCells(text);
    return customShape(id: 'text', name: name, width: side, height: side, inside: cells);
  }
}
