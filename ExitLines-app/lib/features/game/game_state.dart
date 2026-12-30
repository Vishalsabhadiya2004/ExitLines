import '../../engine/puzzle_builder.dart';
import '../wallet/wallet_controller.dart';

enum GameStatus { loading, playing, won, lost, stuck, failed }

/// What happened when a line was tapped.
sealed class TapResult {
  const TapResult();
}

class LineLeft extends TapResult {
  const LineLeft();
}

class LineBlocked extends TapResult {
  const LineBlocked(this.blockerId, {required this.shielded});

  final int blockerId;

  /// The clock tower took the hit, so no drop was lost.
  final bool shielded;
}

/// The ice on a frozen line broke; the next tap sends it out.
class IceCracked extends TapResult {
  const IceCracked();
}

/// The line is locked until its key line has left. This costs no drop.
class LineLocked extends TapResult {
  const LineLocked(this.keyId);

  final int keyId;
}

class TapIgnored extends TapResult {
  const TapIgnored();
}

/// What the player earned for solving the puzzle.
class WinSummary {
  const WinSummary({
    required this.timeMs,
    required this.reward,
    required this.newSticker,
    required this.eventCompleted,
    this.monthCompleted = false,
  });

  final int timeMs;
  final Reward reward;
  final bool newSticker;
  final bool eventCompleted;

  /// The last missing daily puzzle of a month: its trophy is won.
  final bool monthCompleted;
}

class GameState {
  const GameState({
    required this.status,
    this.puzzle,
    this.remaining = const {},
    this.lives = 0,
    this.maxLives = 0,
    this.freeHints = 0,
    this.shields = 0,
    this.mistakes = 0,
    this.fails = 0,
    this.hintLineId,
    this.win,
    this.coaching = false,
    this.cracked = const {},
  });

  const GameState.loading() : this(status: GameStatus.loading);

  /// The board could not be built.
  const GameState.failed() : this(status: GameStatus.failed);

  final GameStatus status;
  final Puzzle? puzzle;

  /// Ids of the lines still on the board.
  final Set<int> remaining;
  final int lives;
  final int maxLives;

  /// Lighthouse hints for this puzzle, used before the player's own.
  final int freeHints;

  /// Clock tower shields left: blocked taps that cost no drop.
  final int shields;
  final int mistakes;

  /// Times the player has run out of drops on this puzzle.
  final int fails;

  /// The line the last hint points at, while it is still on the board.
  final int? hintLineId;

  /// Set once the puzzle is solved.
  final WinSummary? win;

  /// A new player's first level: it explains itself while it is played.
  final bool coaching;

  /// Frozen lines whose ice is already broken.
  final Set<int> cracked;

  int get stars => switch (mistakes) {
    0 => 3,
    1 => 2,
    _ => 1,
  };

  GameState copyWith({
    GameStatus? status,
    Set<int>? remaining,
    int? lives,
    int? freeHints,
    int? shields,
    int? mistakes,
    int? fails,
    int? Function()? hintLineId,
    WinSummary? win,
    Set<int>? cracked,
  }) => GameState(
    status: status ?? this.status,
    puzzle: puzzle,
    remaining: remaining ?? this.remaining,
    lives: lives ?? this.lives,
    maxLives: maxLives,
    freeHints: freeHints ?? this.freeHints,
    shields: shields ?? this.shields,
    mistakes: mistakes ?? this.mistakes,
    fails: fails ?? this.fails,
    hintLineId: hintLineId != null ? hintLineId() : this.hintLineId,
    win: win ?? this.win,
    coaching: coaching,
    cracked: cracked ?? this.cracked,
  );
}
