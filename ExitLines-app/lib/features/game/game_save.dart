import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';

/// An unfinished game, so leaving the screen or closing the app loses nothing.
class GameSave {
  const GameSave({
    required this.key,
    required this.layout,
    required this.lineCount,
    required this.remaining,
    required this.lives,
    required this.maxLives,
    required this.freeHints,
    required this.shields,
    required this.mistakes,
    required this.playedMs,
    this.hintLineId,
    this.cracked = const [],
  });

  /// Which puzzle this is, see GameMode.saveKey.
  final String key;
  final int layout;

  /// Lines on the full board; a save whose board has changed since is ignored.
  final int lineCount;
  final List<int> remaining;
  final int lives;
  final int maxLives;
  final int freeHints;
  final int shields;
  final int mistakes;
  final int playedMs;
  final int? hintLineId;

  /// Frozen lines whose ice is already broken.
  final List<int> cracked;

  String encode() => jsonEncode({
    'key': key,
    'layout': layout,
    'lines': lineCount,
    'left': remaining,
    'lives': lives,
    'max': maxLives,
    'free': freeHints,
    'shields': shields,
    'mistakes': mistakes,
    'ms': playedMs,
    'hint': hintLineId,
    'cracked': cracked,
  });

  static GameSave? decode(String text) {
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      return GameSave(
        key: json['key'] as String,
        layout: json['layout'] as int,
        lineCount: json['lines'] as int,
        remaining: (json['left'] as List).cast<int>().toList(),
        lives: json['lives'] as int,
        maxLives: json['max'] as int,
        freeHints: json['free'] as int,
        shields: json['shields'] as int,
        mistakes: json['mistakes'] as int,
        playedMs: json['ms'] as int,
        hintLineId: json['hint'] as int?,
        cracked: (json['cracked'] as List? ?? const []).cast<int>().toList(),
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}

final gameSavesProvider = Provider<GameSaves>((ref) => GameSaves(ref.watch(sharedPreferencesProvider)));

/// The latest unfinished games, newest first.
class GameSaves {
  const GameSaves(this._prefs);

  static const _key = 'game.saves';
  static const _limit = 10;

  final SharedPreferences _prefs;

  List<GameSave> get _all => [
    for (final text in _prefs.getStringList(_key) ?? const <String>[]) ?GameSave.decode(text),
  ];

  GameSave? find(String key) => _all.where((s) => s.key == key).firstOrNull;

  void put(GameSave save) => _write([save, ..._all.where((s) => s.key != save.key)].take(_limit));

  void remove(String key) => _write(_all.where((s) => s.key != key));

  void _write(Iterable<GameSave> saves) => _prefs.setStringList(_key, [for (final s in saves) s.encode()]);
}
