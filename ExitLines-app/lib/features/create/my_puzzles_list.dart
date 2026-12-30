import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/format.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/widgets/paper_card.dart';
import 'my_puzzles_controller.dart';

/// Saved puzzles: tap to play, or share or delete one.
class MyPuzzlesList extends ConsumerWidget {
  const MyPuzzlesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final saved = ref.watch(myPuzzlesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.myPuzzles, style: text.titleMedium),
        const SizedBox(height: 8),
        if (saved.isEmpty) Text(t.noPuzzles, style: text.bodyMedium),
        for (final item in saved)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PaperCard(
              padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
              onTap: () => context.push('/play/custom?code=${item.code}'),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.puzzle.name, style: text.titleMedium),
                        if (item.bestMs != null) Text(t.bestTime(formatTime(item.bestMs!)), style: text.bodyMedium),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: t.share,
                    icon: const Icon(Icons.share_rounded),
                    onPressed: () =>
                        SharePlus.instance.share(ShareParams(text: t.shareMessageNoTime(item.puzzle.name, item.code))),
                  ),
                  IconButton(
                    tooltip: t.delete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => ref.read(myPuzzlesProvider.notifier).remove(item.code),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
