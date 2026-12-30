import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current time; replaced in tests to move between days.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// One number per calendar day (local time), counting from 1 Jan 2026.
int dayNumberOf(DateTime time) => DateTime.utc(time.year, time.month, time.day).difference(DateTime.utc(2026)).inDays;

/// The date of a day number, the reverse of [dayNumberOf].
DateTime dateOfDay(int day) => DateTime.utc(2026).add(Duration(days: day));

int daysInMonth(DateTime month) => DateTime.utc(month.year, month.month + 1, 0).day;

extension TodayRef on Ref {
  int get today => dayNumberOf(read(clockProvider)());
}

/// Today's day number for screens to watch: they rebuild when a new day has begun.
final todayProvider = NotifierProvider<TodayController, int>(TodayController.new);

class TodayController extends Notifier<int> {
  @override
  int build() => ref.today;

  /// Called when the app comes back to the front, perhaps on a later day.
  void refresh() => state = ref.today;
}
