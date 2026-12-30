import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../game/progress_controller.dart';
import '../wallet/wallet_controller.dart';

/// Buildings of the Gaam village. Each gives a power that helps in later puzzles;
/// [costs] are the bricks for each level (its length is the top level).
enum Building {
  well('🪣', unlockLevel: 5, costs: [10, 30]),
  temple('🛕', unlockLevel: 8, costs: [25]),
  workshop('🛠️', unlockLevel: 12, costs: [15, 35, 60]),
  lighthouse('🗼', unlockLevel: 20, costs: [25, 50, 90]),
  clockTower('🕰️', unlockLevel: 30, costs: [30, 60]),
  banyan('🌳', unlockLevel: 40, costs: [20, 45, 80]);

  const Building(this.emoji, {required this.unlockLevel, required this.costs});

  final String emoji;

  /// Campaign level the player must reach before it can be built.
  final int unlockLevel;
  final List<int> costs;

  int get maxLevel => costs.length;
}

/// Built levels (0 = not built) and the powers they give.
class Village {
  const Village(this._levels);

  final Map<Building, int> _levels;

  int levelOf(Building b) => _levels[b] ?? 0;

  /// Extra water drops in every puzzle.
  int get extraDrops => levelOf(Building.well);

  /// Missed days the daily streak survives.
  int get streakSaves => levelOf(Building.temple);

  /// Free hints in the daily gift.
  int get dailyHints => levelOf(Building.workshop);

  /// Free hints in every puzzle, used before the player's own.
  int get freeHintsPerPuzzle => levelOf(Building.lighthouse);

  /// Blocked taps per puzzle that cost no drop.
  int get shieldsPerPuzzle => levelOf(Building.clockTower);

  /// Coins from puzzles are multiplied by this.
  double get coinMultiplier => 1 + 0.2 * levelOf(Building.banyan);
}

final villageProvider = NotifierProvider<VillageController, Village>(VillageController.new);

class VillageController extends Notifier<Village> {
  static String _key(Building b) => 'village.${b.name}';

  @override
  Village build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return Village({for (final b in Building.values) b: prefs.getInt(_key(b)) ?? 0});
  }

  bool isUnlocked(Building b) => ref.read(currentLevelProvider) >= b.unlockLevel;

  /// Bricks for the next level, or null when it is at the top.
  int? nextCost(Building b) {
    final level = state.levelOf(b);
    return level < b.maxLevel ? b.costs[level] : null;
  }

  /// Builds or upgrades [b] if it is unlocked and the bricks are there.
  bool upgrade(Building b) {
    final cost = nextCost(b);
    if (cost == null || !isUnlocked(b) || !ref.read(walletProvider.notifier).spend(bricks: cost)) return false;
    final level = state.levelOf(b) + 1;
    ref.read(sharedPreferencesProvider).setInt(_key(b), level);
    state = Village({for (final x in Building.values) x: x == b ? level : state.levelOf(x)});
    return true;
  }
}
