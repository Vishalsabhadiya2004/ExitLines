import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/clock.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/game_palette.dart';
import '../../core/widgets/paper_card.dart';
import 'daily_controller.dart';

/// Every daily puzzle by month: play the ones you missed, and solve a whole
/// month to win its trophy.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  /// Months before the one of today that is shown.
  int _back = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final p = context.palette;
    final local = MaterialLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final daily = ref.watch(dailyProvider);

    final now = dateOfDay(today);
    final month = DateTime.utc(now.year, now.month - _back);
    final first = dayNumberOf(month);
    final length = daysInMonth(month);
    final solved = [for (var d = first; d < first + length; d++) d].where(daily.days.contains).length;
    final trophy = daily.trophies.contains(monthKey(month));
    final blanks = (month.weekday % 7 - local.firstDayOfWeekIndex + 7) % 7;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.calendar, style: text.headlineSmall),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: local.previousMonthTooltip,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: first <= 0 ? null : () => setState(() => _back++),
              ),
              Expanded(
                child: Text(local.formatMonthYear(month), style: text.titleMedium, textAlign: TextAlign.center),
              ),
              IconButton(
                tooltip: local.nextMonthTooltip,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: _back == 0 ? null : () => setState(() => _back--),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: [
              for (var i = 0; i < 7; i++)
                Center(child: Text(local.narrowWeekdays[(i + local.firstDayOfWeekIndex) % 7], style: text.bodyMedium)),
              for (var i = 0; i < blanks; i++) const SizedBox.shrink(),
              for (var d = first; d < first + length; d++)
                _Day(
                  number: d - first + 1,
                  solved: daily.days.contains(d),
                  isToday: d == today,
                  onTap: d > today ? null : () => context.push('/play/daily/$d'),
                ),
            ],
          ),
          const SizedBox(height: 20),
          PaperCard(
            child: Row(
              children: [
                Icon(Icons.emoji_events_rounded, size: 44, color: trophy ? p.accent : p.dot),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.monthProgress(solved, length), style: text.titleMedium),
                      Text(
                        trophy ? t.trophyWon : t.trophyInfo(DailyController.trophyCoins, DailyController.trophyBricks),
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(t.calendarInfo, style: text.bodyMedium, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.number, required this.solved, required this.isToday, required this.onTap});

  final int number;
  final bool solved;
  final bool isToday;

  /// Null for days still to come.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final open = onTap != null;
    return Semantics(
      button: open,
      checked: solved,
      child: Material(
        color: solved ? p.ink : (open ? p.button : Colors.transparent),
        shape: CircleBorder(
          side: isToday
              ? BorderSide(color: p.accent, width: 3)
              : BorderSide(color: open && !solved ? p.dot : Colors.transparent, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text('$number', style: fredoka(16, weight: 600, color: solved ? p.paper : (open ? p.ink : p.soft))),
          ),
        ),
      ),
    );
  }
}
