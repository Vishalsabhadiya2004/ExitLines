import '../../engine/puzzle_difficulty.dart';
import '../create/custom_puzzle.dart';

/// A festival event: five themed puzzles for a few days around the festival.
class Festival {
  const Festival(
    this.id, {
    required this.emoji,
    required this.nameEn,
    required this.nameGu,
    required this.month,
    required this.day,
    required this.days,
    required this.shapeIds,
    this.year,
  });

  final String id;
  final String emoji;
  final String nameEn;
  final String nameGu;

  /// First day of the event. Fixed-date festivals repeat every year; festivals
  /// that follow the moon calendar give their [year] and need a new entry each year.
  final int month;
  final int day;
  final int? year;
  final int days;

  /// One puzzle per shape, in order.
  final List<String> shapeIds;

  /// When the event that covers [now] started, or null if it is not on.
  DateTime? startCovering(DateTime now) {
    for (final y in [now.year, now.year - 1]) {
      if (year != null && year != y) continue;
      final start = DateTime(y, month, day);
      if (!now.isBefore(start) && now.isBefore(start.add(Duration(days: days)))) return start;
    }
    return null;
  }

  CustomPuzzle puzzle(int index, int startYear) => CustomPuzzle(
    name: nameEn,
    source: LibraryShape(shapeIds[index]),
    difficulty: PuzzleDifficulty.medium,
    seed: id.codeUnits.fold(startYear, (h, c) => h * 31 + c) % 100000 * 10 + index,
  );
}

/// Moon-calendar dates (Holi, Raksha Bandhan, Janmashtami, Navratri, Diwali) must be checked and added for each new year.
const festivals = [
  Festival(
    'uttarayan',
    emoji: '🪁',
    nameEn: 'Uttarayan',
    nameGu: 'ઉત્તરાયણ',
    month: 1,
    day: 12,
    days: 4,
    shapeIds: ['kite', 'sun', 'cloud', 'sparrow', 'eagle'],
  ),
  Festival(
    'republic',
    emoji: '🇮🇳',
    nameEn: 'Republic Day',
    nameGu: 'પ્રજાસત્તાક દિન',
    month: 1,
    day: 24,
    days: 4,
    shapeIds: ['peacock', 'lotus', 'shield', 'plane', 'star'],
  ),
  Festival(
    'holi',
    emoji: '🎨',
    nameEn: 'Holi',
    nameGu: 'હોળી',
    month: 3,
    day: 19,
    year: 2027,
    days: 5,
    shapeIds: ['flower', 'drop', 'dhol', 'butterfly', 'umbrella'],
  ),
  Festival(
    'independence',
    emoji: '🇮🇳',
    nameEn: 'Independence Day',
    nameGu: 'સ્વાતંત્ર્ય દિન',
    month: 8,
    day: 13,
    days: 3,
    shapeIds: ['kite', 'peacock', 'mango', 'lotus', 'star'],
  ),
  Festival(
    'rakhi',
    emoji: '🎀',
    nameEn: 'Raksha Bandhan',
    nameGu: 'રક્ષાબંધન',
    month: 8,
    day: 16,
    year: 2027,
    days: 3,
    shapeIds: ['heart', 'flower', 'star6', 'ring', 'gem'],
  ),
  Festival(
    'janmashtami',
    emoji: '🦚',
    nameEn: 'Janmashtami',
    nameGu: 'જન્માષ્ટમી',
    month: 8,
    day: 23,
    year: 2027,
    days: 4,
    shapeIds: ['cow', 'peacock', 'kalash', 'crown', 'temple'],
  ),
  Festival(
    'navratri',
    emoji: '🪘',
    nameEn: 'Navratri',
    nameGu: 'નવરાત્રિ',
    month: 9,
    day: 30,
    year: 2027,
    days: 10,
    shapeIds: ['dhol', 'diya', 'kalash', 'lion', 'rangoli'],
  ),
  Festival(
    'diwali',
    emoji: '🪔',
    nameEn: 'Diwali',
    nameGu: 'દિવાળી',
    month: 10,
    day: 26,
    year: 2027,
    days: 7,
    shapeIds: ['diya', 'rangoli', 'kalash', 'lotus', 'temple'],
  ),
  Festival(
    'christmas',
    emoji: '🎄',
    nameEn: 'Christmas',
    nameGu: 'નાતાલ',
    month: 12,
    day: 20,
    days: 7,
    shapeIds: ['pine', 'star', 'bell', 'house', 'gem'],
  ),
  Festival(
    'newyear',
    emoji: '🎉',
    nameEn: 'New Year',
    nameGu: 'નવું વર્ષ',
    month: 12,
    day: 30,
    days: 4,
    shapeIds: ['rocket', 'clock', 'trophy', 'star6', 'hourglass'],
  ),
];

/// The festival on at [now], with the day it started.
({Festival festival, DateTime start})? festivalOn(DateTime now) {
  for (final festival in festivals) {
    final start = festival.startCovering(now);
    if (start != null) return (festival: festival, start: start);
  }
  return null;
}
