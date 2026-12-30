import 'dart:convert';
import 'dart:typed_data';

import '../../engine/puzzle_difficulty.dart';

/// Where a puzzle's picture comes from.
sealed class ShapeSource {
  const ShapeSource();
}

/// A picture from the built-in library.
class LibraryShape extends ShapeSource {
  const LibraryShape(this.id);

  final String id;
}

/// Typed text drawn in the game font, such as a name.
class TextShape extends ShapeSource {
  const TextShape(this.text);

  final String text;
}

/// A finger drawing or photo outline, as [PictureShape.side] × [PictureShape.side] cells.
class PictureShape extends ShapeSource {
  const PictureShape(this.cells);

  static const side = 48;

  final List<bool> cells;
}

/// A puzzle outside the campaign: made by a player, the daily puzzle, or a festival puzzle.
/// It travels as a short code ("EL1…") so it can be shared and played on another phone.
class CustomPuzzle {
  const CustomPuzzle({
    required this.name,
    required this.source,
    required this.difficulty,
    required this.seed,
    this.flip = false,
    this.challengeMs,
    this.layout = 0,
  });

  final String name;
  final ShapeSource source;
  final PuzzleDifficulty difficulty;
  final int seed;
  final bool flip;

  /// A friend's time to beat, when the code came as a challenge.
  final int? challengeMs;

  /// The layout to start on, so a friend gets the very board that was played.
  final int layout;

  static const _maxLayout = 99;

  static const _prefix = 'EL1';

  CustomPuzzle withChallenge(int? ms, {int? layout}) => CustomPuzzle(
    name: name,
    source: source,
    difficulty: difficulty,
    seed: seed,
    flip: flip,
    challengeMs: ms,
    layout: layout ?? this.layout,
  );

  String encode() {
    final (kind, value) = switch (source) {
      LibraryShape(:final id) => ('l', id),
      TextShape(:final text) => ('t', text),
      PictureShape(:final cells) => ('p', base64Encode(_pack(cells))),
    };
    final json = {
      'n': name,
      'k': kind,
      'v': value,
      'd': difficulty.name,
      's': seed,
      if (flip) 'f': 1,
      'c': ?challengeMs,
      if (layout > 0) 'y': layout,
    };
    return _prefix + base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  }

  /// Finds a code anywhere in [text] (a pasted WhatsApp message works) and reads it.
  static CustomPuzzle? decode(String text) {
    final match = RegExp('$_prefix([A-Za-z0-9_-]+)').firstMatch(text);
    if (match == null) return null;
    try {
      final body = match.group(1)!;
      final json = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(body)))) as Map<String, dynamic>;
      final value = json['v'] as String;
      return CustomPuzzle(
        name: json['n'] as String,
        source: switch (json['k']) {
          'l' => LibraryShape(value),
          't' => TextShape(value),
          _ => PictureShape(_unpack(base64Decode(value))),
        },
        difficulty: PuzzleDifficulty.values.byName(json['d'] as String),
        seed: json['s'] as int,
        flip: json['f'] == 1,
        challengeMs: json['c'] as int?,
        layout: RangeError.checkValueInInterval(json['y'] as int? ?? 0, 0, _maxLayout),
      );
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    } on TypeError {
      return null;
    }
  }

  static Uint8List _pack(List<bool> cells) {
    final bytes = Uint8List((cells.length + 7) ~/ 8);
    for (final (i, on) in cells.indexed) {
      if (on) bytes[i >> 3] |= 0x80 >> (i & 7);
    }
    return bytes;
  }

  static List<bool> _unpack(Uint8List bytes) => [
    for (var i = 0; i < PictureShape.side * PictureShape.side; i++) bytes[i >> 3] & (0x80 >> (i & 7)) != 0,
  ];
}
