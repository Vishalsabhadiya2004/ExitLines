import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';

/// The player's place in the campaign.
class CampaignProgress {
  const CampaignProgress(this.level, this.stars);

  /// The highest level unlocked: the one to play next.
  final int level;

  /// Best stars per cleared level.
  final Map<int, int> stars;

  int starsOn(int level) => stars[level] ?? 0;
}

final progressProvider = NotifierProvider<ProgressController, CampaignProgress>(ProgressController.new);

/// The level to play next.
final currentLevelProvider = Provider<int>((ref) => ref.watch(progressProvider).level);

/// Campaign progress, saved on the phone.
class ProgressController extends Notifier<CampaignProgress> {
  static const _level = 'progress.level';
  static const _stars = 'progress.stars';
  static String _layoutKey(int level) => 'progress.layout.$level';
  static String _failsKey(int level) => 'progress.fails.$level';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  CampaignProgress build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stars = (jsonDecode(prefs.getString(_stars) ?? '{}') as Map<String, dynamic>).map(
      (level, stars) => MapEntry(int.parse(level), stars as int),
    );
    return CampaignProgress(prefs.getInt(_level) ?? 1, stars);
  }

  /// Which layout of [level] the player is on (0 unless they asked for a new one).
  int layoutOf(int level) => _prefs.getInt(_layoutKey(level)) ?? 0;

  int failsOn(int level) => _prefs.getInt(_failsKey(level)) ?? 0;

  Future<void> saveLayout(int level, int layout) => _prefs.setInt(_layoutKey(level), layout);

  Future<void> recordFail(int level) => _prefs.setInt(_failsKey(level), failsOn(level) + 1);

  Future<void> completeLevel(int level, int stars) async {
    final next = max(state.level, level + 1);
    final allStars = {...state.stars, level: max(stars, state.starsOn(level))};
    state = CampaignProgress(next, allStars);
    await _prefs.setInt(_level, next);
    await _prefs.setString(_stars, jsonEncode(allStars.map((level, stars) => MapEntry('$level', stars))));
    await _prefs.remove(_failsKey(level));
  }
}
