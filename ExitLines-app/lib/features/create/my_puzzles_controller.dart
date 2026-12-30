import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'custom_puzzle.dart';

/// A puzzle the player made or received, with their best time on it.
class SavedPuzzle {
  const SavedPuzzle(this.code, this.bestMs);

  final String code;
  final int? bestMs;

  CustomPuzzle get puzzle => CustomPuzzle.decode(code)!;
}

final myPuzzlesProvider = NotifierProvider<MyPuzzlesController, List<SavedPuzzle>>(MyPuzzlesController.new);

class MyPuzzlesController extends Notifier<List<SavedPuzzle>> {
  static const _key = 'create.puzzles';

  @override
  List<SavedPuzzle> build() => [
    for (final raw in ref.watch(sharedPreferencesProvider).getStringList(_key) ?? const <String>[])
      if (jsonDecode(raw) case {'code': final String code, 'best': final int? best}) SavedPuzzle(code, best),
  ];

  /// Adds the puzzle at the top (without the friend's challenge time) if it is new.
  void save(CustomPuzzle puzzle) {
    final code = puzzle.withChallenge(null).encode();
    if (state.any((p) => p.code == code)) return;
    _set([SavedPuzzle(code, null), ...state]);
  }

  void remove(String code) => _set(state.where((p) => p.code != code).toList());

  void recordTime(CustomPuzzle puzzle, int ms) {
    final code = puzzle.withChallenge(null).encode();
    _set([for (final p in state) p.code == code && (p.bestMs == null || ms < p.bestMs!) ? SavedPuzzle(code, ms) : p]);
  }

  void _set(List<SavedPuzzle> puzzles) {
    state = puzzles;
    ref.read(sharedPreferencesProvider).setStringList(_key, [
      for (final p in puzzles) jsonEncode({'code': p.code, 'best': p.bestMs}),
    ]);
  }
}
