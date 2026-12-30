import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// A reward: any mix of coins, hints and bricks.
typedef Reward = ({int coins, int hints, int bricks});

/// The reward as short text, such as "🪙 +20  💡 +1".
String rewardText(Reward r) => [
  if (r.coins > 0) '🪙 +${r.coins}',
  if (r.hints > 0) '💡 +${r.hints}',
  if (r.bricks > 0) '🧱 +${r.bricks}',
].join('  ');

/// What the player owns: coins (earned by playing), hints, and bricks (for the village).
class Wallet {
  const Wallet({required this.coins, required this.hints, required this.bricks});

  final int coins;
  final int hints;
  final int bricks;
}

final walletProvider = NotifierProvider<WalletController, Wallet>(WalletController.new);

class WalletController extends Notifier<Wallet> {
  /// Coins needed to buy one hint.
  static const hintPrice = 50;

  static const _coins = 'wallet.coins';
  static const _hints = 'wallet.hints';
  static const _bricks = 'wallet.bricks';

  @override
  Wallet build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return Wallet(
      coins: prefs.getInt(_coins) ?? 100, // a welcome gift
      hints: prefs.getInt(_hints) ?? 5,
      bricks: prefs.getInt(_bricks) ?? 0,
    );
  }

  void earn({int coins = 0, int hints = 0, int bricks = 0}) =>
      _set(Wallet(coins: state.coins + coins, hints: state.hints + hints, bricks: state.bricks + bricks));

  /// Takes the amounts if the player has them all; returns whether it did.
  bool spend({int coins = 0, int hints = 0, int bricks = 0}) {
    if (coins > state.coins || hints > state.hints || bricks > state.bricks) return false;
    _set(Wallet(coins: state.coins - coins, hints: state.hints - hints, bricks: state.bricks - bricks));
    return true;
  }

  bool buyHintWithCoins() {
    if (!spend(coins: hintPrice)) return false;
    earn(hints: 1);
    return true;
  }

  void _set(Wallet wallet) {
    state = wallet;
    ref.read(sharedPreferencesProvider)
      ..setInt(_coins, wallet.coins)
      ..setInt(_hints, wallet.hints)
      ..setInt(_bricks, wallet.bricks);
  }
}
