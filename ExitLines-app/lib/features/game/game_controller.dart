import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../engine/cell.dart';
import '../../engine/difficulty.dart';
import '../../engine/line_grid.dart';
import '../../engine/puzzle_builder.dart';
import '../../engine/solver.dart';
import '../album/album_controller.dart';
import '../create/my_puzzles_controller.dart';
import '../daily/daily_controller.dart';
import '../events/event_controller.dart';
import '../shop/store_controller.dart';
import '../village/village_controller.dart';
import '../wallet/wallet_controller.dart';
import 'game_mode.dart';
import 'game_save.dart';
import 'game_state.dart';
import 'progress_controller.dart';
import 'puzzle_factory.dart';
import 'rewards.dart';

final gameProvider = NotifierProvider.autoDispose.family<GameController, GameState, GameMode>(GameController.new);

/// The rules of one game: tap lines out, lose a drop on a blocked tap,
/// and collect the rewards when the board is clear.
class GameController extends Notifier<GameState> {
  GameController(this.mode);

  static const campaignDrops = 3;

  /// Lines the first level points out one after another.
  static const _coachedLines = 3;

  final GameMode mode;

  /// Lines still on the board, by cell.
  LineGrid _grid = LineGrid(0);

  /// Play time before [_runningSince]; the timer stands still while that is null.
  int _playedMs = 0;
  DateTime? _runningSince;

  ProgressController get _progress => ref.read(progressProvider.notifier);

  GameSaves get _saves => ref.read(gameSavesProvider);

  @override
  GameState build() {
    final save = _saves.find(mode.saveKey);
    final layout = switch (mode) {
      CampaignMode(:final number) => _progress.layoutOf(number),
      PuzzleMode(:final puzzle) => puzzle.layout,
    };
    _load(save?.layout ?? layout, save: save);
    return const GameState.loading();
  }

  Future<void> restart() => _reload(state.puzzle!.layout);

  Future<void> newLayout() => _reload(state.puzzle!.layout + 1);

  Future<void> _reload(int layout) {
    _saves.remove(mode.saveKey);
    _runningSince = null;
    state = const GameState.loading();
    return _load(layout);
  }

  Future<void> _load(int layout, {GameSave? save}) async {
    final factory = ref.read(puzzleFactoryProvider);
    final Puzzle puzzle;
    try {
      puzzle = await factory.build(mode, layout: layout);
    } catch (error, stack) {
      if (!ref.mounted) return;
      FlutterError.reportError(FlutterErrorDetails(exception: error, stack: stack, library: 'puzzle builder'));
      state = const GameState.failed();
      return;
    }
    if (!ref.mounted) return;
    if (save != null && save.lineCount != puzzle.lines.length) save = null;

    var fails = 0;
    var coaching = false;
    if (mode case CampaignMode(:final number)) {
      await _progress.saveLayout(number, layout);
      if (!ref.mounted) return;
      coaching = number == 1 && ref.read(progressProvider).starsOn(1) == 0;
      fails = _progress.failsOn(number);
      factory.prebuild(number + 1);
    }
    final village = ref.read(villageProvider);
    final drops =
        switch (mode) {
          CampaignMode() => campaignDrops,
          PuzzleMode(:final puzzle) => puzzle.difficulty.drops,
        } +
        village.extraDrops;

    final remaining = save?.remaining.toSet() ?? {for (final line in puzzle.lines) line.id};
    _grid = LineGrid.of(puzzle.boardSize, puzzle.lines);
    for (final line in puzzle.lines) {
      if (!remaining.contains(line.id)) _grid.clear(line);
    }
    _playedMs = save?.playedMs ?? 0;
    _runningSince = ref.read(clockProvider)();
    state = GameState(
      status: GameStatus.playing,
      puzzle: puzzle,
      remaining: remaining,
      lives: save?.lives ?? drops,
      maxLives: save?.maxLives ?? drops,
      freeHints: save?.freeHints ?? village.freeHintsPerPuzzle,
      shields: save?.shields ?? village.shieldsPerPuzzle,
      mistakes: save?.mistakes ?? 0,
      fails: fails,
      hintLineId: save?.hintLineId,
      coaching: coaching,
      cracked: save?.cracked.toSet() ?? const {},
    );
    if (coaching) _pointOutNextLine();
  }

  int get _elapsedMs {
    final since = _runningSince;
    return _playedMs + (since == null ? 0 : ref.read(clockProvider)().difference(since).inMilliseconds);
  }

  /// Stops the timer: the app went to the background, or an ad is showing.
  void pause() {
    _playedMs = _elapsedMs;
    _runningSince = null;
    if (state.status == GameStatus.playing) _save();
  }

  void resume() {
    if (state.status == GameStatus.playing) _runningSince ??= ref.read(clockProvider)();
  }

  void _save() => _saves.put(
    GameSave(
      key: mode.saveKey,
      layout: state.puzzle!.layout,
      lineCount: state.puzzle!.lines.length,
      remaining: state.remaining.toList(),
      lives: state.lives,
      maxLives: state.maxLives,
      freeHints: state.freeHints,
      shields: state.shields,
      mistakes: state.mistakes,
      playedMs: _elapsedMs,
      hintLineId: state.hintLineId,
      cracked: state.cracked.toList(),
    ),
  );

  int? get _freeLine => state.remaining.where(canLeave).firstOrNull;

  /// On the first level the next few lines glow, free of charge.
  void _pointOutNextLine() {
    final cleared = state.puzzle!.lines.length - state.remaining.length;
    if (cleared < _coachedLines) state = state.copyWith(hintLineId: () => _freeLine);
  }

  /// The id of the line on [cell], if one is still on the board.
  int? lineAt(Cell cell) {
    if (!_grid.contains(cell)) return null;
    final id = _grid[cell];
    return id == LineGrid.empty ? null : id;
  }

  /// The line standing in the way of [lineId], or null if its path is clear.
  int? blockerFor(int lineId) => blockerOf(state.puzzle!.lines[lineId], _grid);

  /// The key line that still holds [lineId] locked, if any.
  int? keyFor(int lineId) {
    final key = state.puzzle!.specials.keys[lineId];
    return key != null && state.remaining.contains(key) ? key : null;
  }

  bool canLeave(int lineId) => blockerFor(lineId) == null && keyFor(lineId) == null;

  TapResult tap(int lineId) {
    if (state.status != GameStatus.playing || !state.remaining.contains(lineId)) return const TapIgnored();

    if (keyFor(lineId) case final key?) return LineLocked(key);
    final blocker = blockerFor(lineId);
    if (blocker != null) return _blocked(blocker);
    if (state.puzzle!.specials.ice.contains(lineId) && !state.cracked.contains(lineId)) {
      state = state.copyWith(cracked: {...state.cracked, lineId});
      _save();
      return const IceCracked();
    }

    _grid.clear(state.puzzle!.lines[lineId]);
    final remaining = {...state.remaining}..remove(lineId);
    state = state.copyWith(
      remaining: remaining,
      status: remaining.isEmpty || _hasFreeLine(remaining) ? null : GameStatus.stuck,
      hintLineId: state.hintLineId == lineId ? () => null : null,
    );
    if (remaining.isEmpty) {
      _win();
    } else {
      if (state.coaching && state.hintLineId == null) _pointOutNextLine();
      _save();
    }
    return const LineLeft();
  }

  /// Marks one line that can leave now. Uses a free lighthouse hint first,
  /// then one of the player's. Returns false when there are none to use.
  bool useHint() {
    if (state.status != GameStatus.playing) return false;
    final free = _freeLine;
    if (free == null || state.hintLineId != null) return true;
    if (state.freeHints > 0) {
      state = state.copyWith(freeHints: state.freeHints - 1, hintLineId: () => free);
      _save();
      return true;
    }
    if (!ref.read(walletProvider.notifier).spend(hints: 1)) return false;
    state = state.copyWith(hintLineId: () => free);
    _save();
    return true;
  }

  /// After a rewarded ad on the lose screen: one more drop on the same board.
  void continueWithExtraDrop() {
    if (state.status != GameStatus.lost) return;
    state = state.copyWith(status: GameStatus.playing, lives: 1);
    resume();
    _save();
  }

  TapResult _blocked(int blocker) {
    if (state.shields > 0) {
      state = state.copyWith(shields: state.shields - 1);
      _save();
      return LineBlocked(blocker, shielded: true);
    }
    final lives = state.lives - 1;
    final lost = lives == 0;
    state = state.copyWith(
      lives: lives,
      mistakes: state.mistakes + 1,
      status: lost ? GameStatus.lost : null,
      fails: lost ? state.fails + 1 : null,
    );
    if (lost) {
      pause();
      _saves.remove(mode.saveKey);
      if (mode case CampaignMode(:final number)) _progress.recordFail(number);
    } else {
      _save();
    }
    return LineBlocked(blocker, shielded: false);
  }

  bool _hasFreeLine(Set<int> ids) =>
      ids.any((id) => blockerFor(id) == null && !ids.contains(state.puzzle!.specials.keys[id]));

  void _win() {
    final timeMs = _elapsedMs;
    _playedMs = timeMs;
    _runningSince = null;
    _saves.remove(mode.saveKey);
    final shape = state.puzzle!.shape.shape;
    final fromLibrary = shape.category != 'custom';
    final newSticker = fromLibrary && mode is! CustomMode && ref.read(albumProvider.notifier).collect(shape.id);
    var eventCompleted = false;
    var monthCompleted = false;

    // A cleared level pays again only for stars it did not have yet.
    final starsBefore = switch (mode) {
      CampaignMode(:final number) => ref.read(progressProvider).starsOn(number),
      _ => 0,
    };
    final kind = switch (mode) {
      CampaignMode() when starsBefore > 0 => RewardKind.replay,
      CampaignMode(:final number) => isChallengeLevel(number) ? RewardKind.challenge : RewardKind.campaign,
      DailyMode(:final day, :final isLate) =>
        ref.read(dailyProvider.notifier).isSolved(day)
            ? RewardKind.none
            : (isLate ? RewardKind.lateDaily : RewardKind.daily),
      EventMode(:final festival, :final year, :final index) =>
        ref.read(eventProvider.notifier).isSolved(festival, year, index) ? RewardKind.none : RewardKind.event,
      CustomMode() => RewardKind.none,
    };
    final reward = puzzleReward(
      kind: kind,
      stars: max(0, state.stars - starsBefore),
      coinMultiplier: ref.read(villageProvider).coinMultiplier,
      hasPass: ref.read(passActiveProvider),
    );
    ref.read(walletProvider.notifier).earn(coins: reward.coins, bricks: reward.bricks);

    switch (mode) {
      case CampaignMode(:final number):
        _progress.completeLevel(number, state.stars);
      case DailyMode(:final day, :final isLate):
        monthCompleted = ref.read(dailyProvider.notifier).recordSolve(timeMs, day: day, isLate: isLate);
      case EventMode(:final festival, :final year, :final index):
        eventCompleted = ref.read(eventProvider.notifier).solve(festival, year, index);
      case CustomMode(:final puzzle):
        // An easier layout is another board, so its time does not count.
        if (state.puzzle!.layout == puzzle.layout) ref.read(myPuzzlesProvider.notifier).recordTime(puzzle, timeMs);
    }

    state = state.copyWith(
      status: GameStatus.won,
      win: WinSummary(
        timeMs: timeMs,
        reward: reward,
        newSticker: newSticker,
        eventCompleted: eventCompleted,
        monthCompleted: monthCompleted,
      ),
    );
  }
}
