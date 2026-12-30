import 'package:exit_lines/core/clock.dart';
import 'package:exit_lines/core/providers.dart';
import 'package:exit_lines/features/daily/daily_controller.dart';
import 'package:exit_lines/features/game/progress_controller.dart';
import 'package:exit_lines/features/game/rewards.dart';
import 'package:exit_lines/features/shop/store_controller.dart';
import 'package:exit_lines/features/village/village_controller.dart';
import 'package:exit_lines/features/wallet/wallet_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime now;

  Future<ProviderContainer> start([Map<String, Object> saved = const {}]) async {
    now = DateTime(2026, 3, 10, 12);
    SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs), clockProvider.overrideWithValue(() => now)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('wallet', () {
    test('a hint costs 50 coins, and spending never goes below zero', () async {
      final c = await start({'wallet.coins': 60, 'wallet.hints': 0});
      final wallet = c.read(walletProvider.notifier);
      expect(wallet.buyHintWithCoins(), isTrue);
      expect(wallet.buyHintWithCoins(), isFalse);
      expect(c.read(walletProvider).coins, 10);
      expect(c.read(walletProvider).hints, 1);
    });
  });

  group('village', () {
    test('buildings need their level and bricks, and give their power', () async {
      final c = await start({'wallet.bricks': 100});
      final village = c.read(villageProvider.notifier);
      expect(village.upgrade(Building.well), isFalse, reason: 'locked until level 5');

      await c.read(progressProvider.notifier).completeLevel(4, 3);
      expect(village.upgrade(Building.well), isTrue);
      expect(c.read(villageProvider).extraDrops, 1);
      expect(c.read(walletProvider).bricks, 100 - Building.well.costs.first);
    });
  });

  group('daily', () {
    test('the streak grows day by day and breaks after a missed day', () async {
      final c = await start();
      final daily = c.read(dailyProvider.notifier);
      daily.recordSolve(30000);
      now = now.add(const Duration(days: 1));
      daily.recordSolve(40000);
      expect(daily.currentStreak, 2);

      now = now.add(const Duration(days: 2));
      expect(daily.currentStreak, 0);
    });

    test('the temple saves the streak over one missed day', () async {
      final c = await start({'village.temple': 1});
      final daily = c.read(dailyProvider.notifier);
      daily.recordSolve(30000);
      now = now.add(const Duration(days: 2));
      expect(daily.currentStreak, 1);
    });

    test('the gift can be claimed once a day and walks the calendar', () async {
      final c = await start({'wallet.coins': 0});
      final daily = c.read(dailyProvider.notifier);
      expect(daily.claimGift(), giftCalendar[0]);
      expect(daily.claimGift(), isNull);
      expect(c.read(walletProvider).coins, giftCalendar[0].coins);

      now = now.add(const Duration(days: 1));
      expect(daily.nextGiftStep, 1);
      now = now.add(const Duration(days: 1));
      expect(daily.nextGiftStep, 0, reason: 'a missed day starts the calendar again');
    });
  });

  test('a puzzle finished after midnight counts for its own day', () async {
    final c = await start();
    final daily = c.read(dailyProvider.notifier);
    final day = dayNumberOf(now);
    now = now.add(const Duration(days: 1));
    daily.recordSolve(30000, day: day);
    expect(daily.solvedToday, isFalse);
    daily.recordSolve(30000);
    expect(daily.currentStreak, 2);
  });

  test('a missed day fills the calendar but not the streak', () async {
    final c = await start();
    final daily = c.read(dailyProvider.notifier);
    final today = dayNumberOf(now);
    daily.recordSolve(30000);
    daily.recordSolve(20000, day: today - 1, isLate: true);
    expect(daily.currentStreak, 1);
    expect(c.read(dailyProvider).bestTimeMs, 30000);
    expect(daily.isSolved(today - 1), isTrue);
    expect(daily.isSolved(today - 2), isFalse);
  });

  test('a whole month solved wins its trophy once', () async {
    final c = await start({'wallet.coins': 0});
    final daily = c.read(dailyProvider.notifier);
    final first = dayNumberOf(DateTime(2026, 2));
    for (var d = 0; d < 27; d++) {
      expect(daily.recordSolve(1000, day: first + d, isLate: true), isFalse);
    }
    expect(daily.recordSolve(1000, day: first + 27, isLate: true), isTrue);
    expect(daily.recordSolve(1000, day: first + 27, isLate: true), isFalse);
    expect(c.read(walletProvider).coins, DailyController.trophyCoins);
    expect(c.read(dailyProvider).trophies, {'2026-2'});
  });

  group('store', () {
    PurchaseDetails bought(StoreItem item, {String token = 'a', PurchaseStatus status = PurchaseStatus.purchased}) =>
        PurchaseDetails(
          productID: item.productId,
          verificationData: PurchaseVerificationData(
            localVerificationData: '',
            serverVerificationData: token,
            source: 'test',
          ),
          transactionDate: null,
          status: status,
        );

    test('a pack is delivered exactly once, also when it is reported again later', () async {
      final c = await start({'wallet.hints': 0});
      final store = c.read(storeProvider.notifier);
      await store.onPurchases([bought(StoreItem.hints5, status: PurchaseStatus.restored)]);
      expect(c.read(walletProvider).hints, 5, reason: 'paid for before the app closed');
      await store.onPurchases([bought(StoreItem.hints5)]);
      expect(c.read(walletProvider).hints, 5);
      await store.onPurchases([bought(StoreItem.hints5, token: 'b')]);
      expect(c.read(walletProvider).hints, 10);
    });

    test('an unpaid (pending) purchase gives nothing yet', () async {
      final c = await start({'wallet.hints': 0});
      await c.read(storeProvider.notifier).onPurchases([bought(StoreItem.hints5, status: PurchaseStatus.pending)]);
      expect(c.read(walletProvider).hints, 0);
      expect(c.read(storeProvider).notice!.event, StoreEvent.pending);
    });
  });

  test('replaying a level pays only for new stars', () {
    Reward replay(int newStars) =>
        puzzleReward(kind: RewardKind.replay, stars: newStars, coinMultiplier: 1, hasPass: true);
    expect(replay(0), (coins: 0, hints: 0, bricks: 0));
    expect(replay(2), (coins: 10, hints: 0, bricks: 0));
  });

  test('rewards: stars, the banyan tree and the pass all count', () {
    expect(puzzleReward(kind: RewardKind.campaign, stars: 3, coinMultiplier: 1, hasPass: false), (
      coins: 25,
      hints: 0,
      bricks: 1,
    ));
    expect(puzzleReward(kind: RewardKind.campaign, stars: 3, coinMultiplier: 1.2, hasPass: true).coins, 30);
    expect(puzzleReward(kind: RewardKind.campaign, stars: 3, coinMultiplier: 1, hasPass: true).bricks, 2);
    expect(puzzleReward(kind: RewardKind.none, stars: 3, coinMultiplier: 2, hasPass: true).coins, 0);
  });
}
