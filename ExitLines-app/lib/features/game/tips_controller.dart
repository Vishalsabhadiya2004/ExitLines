import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// Rules that are explained the first time they appear in a level.
enum GameTip { locks, ice }

final tipsProvider = NotifierProvider<TipsController, Set<GameTip>>(TipsController.new);

/// The tips the player no longer needs.
class TipsController extends Notifier<Set<GameTip>> {
  static const _key = 'game.tipsSeen';

  @override
  Set<GameTip> build() {
    final names = ref.watch(sharedPreferencesProvider).getStringList(_key) ?? const [];
    return GameTip.values.where((tip) => names.contains(tip.name)).toSet();
  }

  void markSeen(Iterable<GameTip> tips) {
    if (state.containsAll(tips)) return;
    state = {...state, ...tips};
    ref.read(sharedPreferencesProvider).setStringList(_key, [for (final tip in state) tip.name]);
  }
}
