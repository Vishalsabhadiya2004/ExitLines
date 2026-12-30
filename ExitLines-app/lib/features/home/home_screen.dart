import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/clock.dart';
import '../../core/format.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/game_palette.dart';
import '../../core/widgets/paper_card.dart';
import '../../core/widgets/round_button.dart';
import '../../core/widgets/shape_thumbnail.dart';
import '../daily/daily_controller.dart';
import '../daily/daily_puzzle.dart';
import '../events/event_controller.dart';
import '../events/festivals.dart';
import '../game/progress_controller.dart';
import '../settings/settings_controller.dart';
import '../wallet/wallet_bar.dart';
import '../wallet/wallet_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final level = ref.watch(currentLevelProvider);
    // Rebuild when the streak or gift changes, or a new day begins.
    ref
      ..watch(dailyProvider)
      ..watch(todayProvider);
    final daily = ref.read(dailyProvider.notifier);
    final event = festivalOn(ref.watch(clockProvider)());

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                Text('🔥 ${daily.currentStreak}', style: fredoka(18, weight: 600, color: context.palette.ink)),
                const Spacer(),
                const WalletBar(),
                IconButton(
                  tooltip: t.settings,
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: () => context.push('/settings'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(t.appTitle, style: text.headlineLarge?.copyWith(fontSize: 46), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            if (daily.giftAvailable) ...[const _GiftCard(), const SizedBox(height: 12)],
            if (event != null) ...[
              _EventCard(festival: event.festival, year: event.start.year),
              const SizedBox(height: 12),
            ],
            const _DailyCard(),
            const SizedBox(height: 32),
            Center(
              child: RoundButton(
                icon: Icons.play_arrow_rounded,
                label: t.play,
                size: 112,
                active: true,
                onPressed: () => context.push('/play/level/$level'),
              ),
            ),
            const SizedBox(height: 12),
            Text(t.level(level), style: text.titleMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _GiftCard extends ConsumerWidget {
  const _GiftCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final step = ref.read(dailyProvider.notifier).nextGiftStep;
    return PaperCard(
      child: Row(
        children: [
          const Text('🎁', style: TextStyle(fontSize: 34)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.dailyGift, style: text.titleMedium),
                Text('${t.giftDay(step + 1)} · ${rewardText(giftCalendar[step])}', style: text.bodyMedium),
              ],
            ),
          ),
          FilledButton(
            onPressed: () {
              final reward = ref.read(dailyProvider.notifier).claimGift();
              if (reward == null) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.gotReward(rewardText(reward)))));
            },
            child: Text(t.claim),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends ConsumerWidget {
  const _EventCard({required this.festival, required this.year});

  final Festival festival;
  final int year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    ref.watch(eventProvider);
    final events = ref.read(eventProvider.notifier);
    final total = festival.shapeIds.length;
    final next = [for (var i = 0; i < total; i++) i].where((i) => !events.isSolved(festival, year, i)).firstOrNull;
    final name = ref.watch(settingsProvider).languageCode == 'gu' ? festival.nameGu : festival.nameEn;

    return PaperCard(
      onTap: next == null ? null : () => context.push('/play/event/$next'),
      child: Row(
        children: [
          Text(festival.emoji, style: const TextStyle(fontSize: 34)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.event(name), style: text.titleMedium),
                Text(
                  next == null ? t.eventFinished : t.eventProgress(events.solvedCount(festival, year), total),
                  style: text.bodyMedium,
                ),
              ],
            ),
          ),
          if (next != null) const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _DailyCard extends ConsumerWidget {
  const _DailyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final catalog = ref.watch(shapeCatalogProvider);
    final shape = dailyShape(catalog, ref.watch(todayProvider));
    final state = ref.watch(dailyProvider);
    final daily = ref.read(dailyProvider.notifier);
    final solved = daily.solvedToday;
    final name = ref.watch(settingsProvider).languageCode == 'gu' ? shape.nameGu : shape.nameEn;

    return PaperCard(
      onTap: () => context.push('/play/daily'),
      child: Row(
        children: [
          ShapeThumbnail(shape: shape, color: solved ? context.palette.accent : context.palette.soft),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.dailyPuzzle, style: text.titleMedium),
                Text(solved ? '$name · ${t.dailySolved(formatTime(state.bestTimeMs))}' : name, style: text.bodyMedium),
                if (daily.currentStreak > 0) Text(t.streak(daily.currentStreak), style: text.bodyMedium),
              ],
            ),
          ),
          IconButton(
            tooltip: t.calendar,
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () => context.push('/calendar'),
          ),
          IconButton.filled(
            tooltip: t.dailyPuzzle,
            icon: Icon(Icons.play_arrow_rounded, color: context.palette.paper),
            onPressed: () => context.push('/play/daily'),
          ),
        ],
      ),
    );
  }
}
