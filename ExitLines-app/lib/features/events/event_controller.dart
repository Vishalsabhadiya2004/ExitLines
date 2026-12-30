import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../wallet/wallet_controller.dart';
import 'festivals.dart';

final eventProvider = NotifierProvider<EventController, Set<String>>(EventController.new);

/// Which festival puzzles are solved, as "festival-year/index".
class EventController extends Notifier<Set<String>> {
  static const _key = 'events.solved';

  /// Bonus for solving all five puzzles of an event.
  static const completionCoins = 150;
  static const completionBricks = 8;

  @override
  Set<String> build() => (ref.watch(sharedPreferencesProvider).getStringList(_key) ?? const []).toSet();

  static String _id(Festival f, int year, int index) => '${f.id}-$year/$index';

  bool isSolved(Festival f, int year, int index) => state.contains(_id(f, year, index));

  int solvedCount(Festival f, int year) =>
      [for (var i = 0; i < f.shapeIds.length; i++) i].where((i) => isSolved(f, year, i)).length;

  /// Marks the puzzle solved; returns true if that completed the event (bonus given).
  bool solve(Festival f, int year, int index) {
    if (isSolved(f, year, index)) return false;
    state = {...state, _id(f, year, index)};
    ref.read(sharedPreferencesProvider).setStringList(_key, state.toList());
    final completed = solvedCount(f, year) == f.shapeIds.length;
    if (completed) ref.read(walletProvider.notifier).earn(coins: completionCoins, bricks: completionBricks);
    return completed;
  }
}
