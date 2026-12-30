import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/clock.dart';
import '../../core/providers.dart';
import '../shop/store_controller.dart';
import '../village/village_controller.dart';
import '../wallet/wallet_controller.dart';

/// The 7-day gift calendar; the step goes back to day 1 after a missed day.
const List<Reward> giftCalendar = [
  (coins: 20, hints: 0, bricks: 0),
  (coins: 0, hints: 1, bricks: 0),
  (coins: 0, hints: 0, bricks: 3),
  (coins: 40, hints: 0, bricks: 0),
  (coins: 0, hints: 2, bricks: 0),
  (coins: 0, hints: 0, bricks: 5),
  (coins: 100, hints: 3, bricks: 0),
];

class DailyState {
  const DailyState({
    required this.streak,
    required this.lastSolvedDay,
    required this.lastGiftDay,
    required this.giftStep,
    required this.bestTimeMs,
    this.days = const {},
    this.trophies = const {},
  });

  /// Days in a row the daily puzzle was solved, up to [lastSolvedDay].
  final int streak;
  final int lastSolvedDay;
  final int lastGiftDay;

  /// Calendar step (0–6) of the last gift claimed.
  final int giftStep;

  /// Best time on the daily puzzle of [lastSolvedDay].
  final int bestTimeMs;

  /// Every day whose puzzle was solved, on time or later.
  final Set<int> days;

  /// Months solved completely, see [monthKey].
  final Set<String> trophies;

  DailyState copyWith({
    int? streak,
    int? lastSolvedDay,
    int? lastGiftDay,
    int? giftStep,
    int? bestTimeMs,
    Set<int>? days,
    Set<String>? trophies,
  }) => DailyState(
    streak: streak ?? this.streak,
    lastSolvedDay: lastSolvedDay ?? this.lastSolvedDay,
    lastGiftDay: lastGiftDay ?? this.lastGiftDay,
    giftStep: giftStep ?? this.giftStep,
    bestTimeMs: bestTimeMs ?? this.bestTimeMs,
    days: days ?? this.days,
    trophies: trophies ?? this.trophies,
  );
}

/// Names a month among the trophies, such as "2027-2".
String monthKey(DateTime month) => '${month.year}-${month.month}';

final dailyProvider = NotifierProvider<DailyController, DailyState>(DailyController.new);

/// The daily puzzle streak and the daily gift.
class DailyController extends Notifier<DailyState> {
  static const _streak = 'daily.streak';
  static const _solved = 'daily.lastSolved';
  static const _gift = 'daily.lastGift';
  static const _step = 'daily.giftStep';
  static const _time = 'daily.bestTime';
  static const _days = 'daily.days';
  static const _trophies = 'daily.trophies';

  /// The prize for solving every puzzle of a month.
  static const trophyCoins = 200;
  static const trophyBricks = 10;

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  DailyState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return DailyState(
      streak: prefs.getInt(_streak) ?? 0,
      lastSolvedDay: prefs.getInt(_solved) ?? -100,
      lastGiftDay: prefs.getInt(_gift) ?? -100,
      giftStep: prefs.getInt(_step) ?? -1,
      bestTimeMs: prefs.getInt(_time) ?? 0,
      // Before the calendar existed only the last solved day was kept.
      days: {...?prefs.getStringList(_days)?.map(int.parse), ?prefs.getInt(_solved)},
      trophies: {...?prefs.getStringList(_trophies)},
    );
  }

  /// The streak as it stands today: it is lost once more days were missed than the temple saves.
  int get currentStreak => _streakOn(ref.today);

  int _streakOn(int day) {
    final saves = ref.read(villageProvider).streakSaves;
    return state.lastSolvedDay >= day - 1 - saves ? state.streak : 0;
  }

  bool get solvedToday => state.lastSolvedDay == ref.today;

  bool isSolved(int day) => state.days.contains(day);

  bool get giftAvailable => state.lastGiftDay != ref.today;

  /// The calendar step today's gift would be.
  int get nextGiftStep => state.lastGiftDay == ref.today - 1 ? (state.giftStep + 1) % giftCalendar.length : 0;

  /// Records the puzzle of [day] (today unless it was finished after midnight).
  /// A late one, played from the calendar, does not touch the streak.
  /// Returns true if it completed its month (trophy given).
  bool recordSolve(int timeMs, {int? day, bool isLate = false}) {
    final solvedDay = day ?? ref.today;
    if (!isLate && solvedDay >= state.lastSolvedDay) {
      final first = state.lastSolvedDay != solvedDay;
      state = state.copyWith(
        streak: first ? _streakOn(solvedDay) + 1 : state.streak,
        bestTimeMs: first ? timeMs : min(timeMs, state.bestTimeMs),
        lastSolvedDay: solvedDay,
      );
      _prefs
        ..setInt(_streak, state.streak)
        ..setInt(_solved, solvedDay)
        ..setInt(_time, state.bestTimeMs);
    }
    state = state.copyWith(days: {...state.days, solvedDay});
    _prefs.setStringList(_days, [for (final d in state.days) '$d']);
    return _awardTrophy(dateOfDay(solvedDay));
  }

  bool _awardTrophy(DateTime month) {
    final key = monthKey(month);
    final first = dayNumberOf(DateTime.utc(month.year, month.month));
    final complete = [for (var d = 0; d < daysInMonth(month); d++) first + d].every(state.days.contains);
    if (!complete || state.trophies.contains(key)) return false;
    state = state.copyWith(trophies: {...state.trophies, key});
    _prefs.setStringList(_trophies, state.trophies.toList());
    ref.read(walletProvider.notifier).earn(coins: trophyCoins, bricks: trophyBricks);
    return true;
  }

  /// Gives today's gift: the calendar reward plus village and pass bonuses.
  Reward? claimGift() {
    if (!giftAvailable) return null;
    final step = nextGiftStep;
    final day = giftCalendar[step];
    final bonusHints = ref.read(villageProvider).dailyHints + (ref.read(passActiveProvider) ? 2 : 0);
    final reward = (coins: day.coins, hints: day.hints + bonusHints, bricks: day.bricks);
    ref.read(walletProvider.notifier).earn(coins: reward.coins, hints: reward.hints, bricks: reward.bricks);
    _prefs
      ..setInt(_gift, ref.today)
      ..setInt(_step, step);
    state = state.copyWith(lastGiftDay: ref.today, giftStep: step);
    return reward;
  }
}
