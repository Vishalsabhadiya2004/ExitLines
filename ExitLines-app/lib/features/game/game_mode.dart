import '../create/custom_puzzle.dart';
import '../events/festivals.dart';

/// Which puzzle a game is: it decides the board, the drops and the rewards.
sealed class GameMode {
  const GameMode();

  /// Names this puzzle among the unfinished games kept on the phone.
  String get saveKey;
}

class CampaignMode extends GameMode {
  const CampaignMode(this.number);

  final int number;

  @override
  String get saveKey => 'level/$number';

  @override
  bool operator ==(Object other) => other is CampaignMode && other.number == number;

  @override
  int get hashCode => number.hashCode;
}

/// A puzzle described by a [CustomPuzzle]: the daily one, a festival one, or a player's own.
sealed class PuzzleMode extends GameMode {
  const PuzzleMode(this.puzzle);

  final CustomPuzzle puzzle;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType && other is PuzzleMode && other.puzzle.encode() == puzzle.encode();

  @override
  int get hashCode => Object.hash(runtimeType, puzzle.encode());
}

class DailyMode extends PuzzleMode {
  const DailyMode(super.puzzle, this.day, {this.isLate = false});

  final int day;

  /// Opened from the calendar on a later day: it fills the calendar but not the streak.
  final bool isLate;

  @override
  String get saveKey => 'daily/$day';
}

class EventMode extends PuzzleMode {
  const EventMode(super.puzzle, {required this.festival, required this.year, required this.index});

  final Festival festival;
  final int year;
  final int index;

  @override
  String get saveKey => 'event/${puzzle.encode()}';
}

class CustomMode extends PuzzleMode {
  const CustomMode(super.puzzle);

  @override
  String get saveKey => 'custom/${puzzle.encode()}';
}
