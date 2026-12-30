import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/game_palette.dart';
import '../../core/widgets/paper_card.dart';
import '../game/progress_controller.dart';

/// Every level in groups of ten: cleared ones show their stars, the next is
/// highlighted, later ones are locked. Any cleared level can be replayed.
class LevelMapScreen extends ConsumerStatefulWidget {
  const LevelMapScreen({super.key});

  @override
  ConsumerState<LevelMapScreen> createState() => _LevelMapScreenState();
}

class _LevelMapScreenState extends ConsumerState<LevelMapScreen> {
  static const _perGroup = 10;
  final _currentGroup = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _currentGroup.currentContext;
      if (target != null) Scrollable.ensureVisible(target, alignment: 0.3);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final current = ref.watch(currentLevelProvider);
    final groups = (current - 1) ~/ _perGroup + 2; // the current group and the one after

    return Scaffold(
      appBar: AppBar(
        title: Text(t.navLevels, style: Theme.of(context).textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          children: [
            for (var g = 0; g < groups; g++)
              Padding(
                key: g == (current - 1) ~/ _perGroup ? _currentGroup : null,
                padding: const EdgeInsets.only(bottom: 14),
                child: _Group(first: g * _perGroup + 1, count: _perGroup, current: current),
              ),
          ],
        ),
      ),
    );
  }
}

class _Group extends ConsumerWidget {
  const _Group({required this.first, required this.count, required this.current});

  final int first;
  final int count;
  final int current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final tier = switch (first) {
      <= 10 => t.tierEasy,
      <= 30 => t.tierMedium,
      <= 60 => t.tierHard,
      _ => t.tierExpert,
    };
    final progress = ref.watch(progressProvider);
    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.tierRange(tier, first, first + count - 1), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: [
              for (var n = first; n < first + count; n++)
                _LevelDot(number: n, stars: progress.starsOn(n), isCurrent: n == current, locked: n > current),
            ],
          ),
        ],
      ),
    );
  }
}

class _LevelDot extends StatelessWidget {
  const _LevelDot({required this.number, required this.stars, required this.isCurrent, required this.locked});

  final int number;
  final int stars;
  final bool isCurrent;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cleared = !locked && !isCurrent;
    return Semantics(
      button: !locked,
      label: '$number',
      child: GestureDetector(
        onTap: locked ? null : () => context.push('/play/level/$number'),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cleared ? p.ink : (locked ? p.dot : p.button),
                border: isCurrent ? Border.all(color: p.accent, width: 4) : null,
              ),
              child: locked
                  ? Icon(Icons.lock_rounded, size: 18, color: p.soft)
                  : Text('$number', style: fredoka(17, weight: 700, color: cleared ? p.paper : p.ink)),
            ),
            const SizedBox(height: 2),
            Text(cleared ? '★' * stars : ' ', style: TextStyle(color: p.accent, fontSize: 11, letterSpacing: -1)),
          ],
        ),
      ),
    );
  }
}
