import '../wallet/wallet_controller.dart';

/// Coins and bricks for solving a puzzle. Custom puzzles give nothing, so
/// they cannot be farmed; replaying the daily puzzle gives nothing either.
Reward puzzleReward({
  required RewardKind kind,
  required int stars,
  required double coinMultiplier,
  required bool hasPass,
}) {
  final (coins, bricks) = switch (kind) {
    RewardKind.campaign => (10 + 5 * stars, 1),
    RewardKind.challenge => (30 + 5 * stars, 3),
    RewardKind.daily => (30, 2),
    RewardKind.lateDaily => (10, 1),
    RewardKind.event => (20, 1),
    RewardKind.replay => (5 * stars, 0), // stars gained over last time
    RewardKind.none => (0, 0),
  };
  return (coins: (coins * coinMultiplier).round(), hints: 0, bricks: bricks * (hasPass ? 2 : 1));
}

enum RewardKind { campaign, challenge, daily, lateDaily, event, replay, none }
