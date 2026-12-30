import 'dart:math';

import '../difficulty.dart';
import '../rng.dart';
import 'shape.dart';
import 'shape_catalog.dart';

/// A shape chosen for a level, with its twist.
class ShapePick {
  const ShapePick(this.shape, this.twist);

  final Shape shape;
  final ShapeTwist twist;
}

/// Decides which shape each level shows.
///
/// Levels 1–2 are squares. After that the game deals from shuffled decks of
/// every picture plus 40 letters, skipping cards that are too detailed for the
/// board or were used in the last 20 levels; skipped cards wait their turn.
class LevelShapes {
  LevelShapes(this._catalog)
    : _pictures = _catalog.shapes.where((s) => !s.isLetter).toList(),
      _letters = _catalog.shapes.where((s) => s.isLetter).toList();

  static const _firstDealtLevel = 3;
  static const _recentLevels = 20;
  static const _lettersPerDeck = 40;

  final ShapeCatalog _catalog;
  final List<Shape> _pictures;
  final List<Shape> _letters;

  /// Shape ids of levels 3, 4, 5…, worked out once in order.
  final List<String> _dealt = [];
  final List<Shape> _waiting = [];
  int _deckNumber = 0;
  int _deckPosition = 0;
  late List<Shape> _deck = _buildDeck(0);

  ShapePick pickFor(int level) {
    if (level < _firstDealtLevel) return ShapePick(_catalog.byId('square'), ShapeTwist.none);

    while (_dealt.length <= level - _firstDealtLevel) {
      _dealt.add(_dealFor(_dealt.length + _firstDealtLevel).id);
    }
    final shape = _catalog.byId(_dealt[level - _firstDealtLevel]);
    final rng = Rng(level * 977 + 3);
    return ShapePick(
      shape,
      ShapeTwist(
        flip: shape.canFlip && rng.next() < 0.5,
        quarterTurns: shape.canRotate ? rng.nextInt(4) : 0,
        hole: shape.canHaveHole && level > 6 && rng.next() < 0.35,
      ),
    );
  }

  Shape _dealFor(int level) {
    final size = boardSizeFor(level);
    final recent = _dealt.skip(max(0, _dealt.length - _recentLevels)).toSet();
    bool fits(Shape s) => s.minBoard <= size && !recent.contains(s.id);

    final waiting = _waiting.indexWhere(fits);
    if (waiting >= 0) return _waiting.removeAt(waiting);

    for (var tries = 0; tries < 2000; tries++) {
      final card = _nextCard();
      if (fits(card)) return card;
      _waiting.add(card);
    }
    throw StateError('No shape fits level $level');
  }

  Shape _nextCard() {
    if (_deckPosition >= _deck.length) {
      _deck = _buildDeck(++_deckNumber);
      _deckPosition = 0;
    }
    return _deck[_deckPosition++];
  }

  List<Shape> _buildDeck(int number) {
    final rng = Rng(number * 31337 + 7);
    final letters = rng.shuffle(_letters.toList()).take(_lettersPerDeck);
    return rng.shuffle([..._pictures, ...letters]);
  }
}
