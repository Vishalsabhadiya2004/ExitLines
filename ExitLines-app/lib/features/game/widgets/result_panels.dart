import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/game_palette.dart';

/// Shown at the bottom when the puzzle is solved; the picture stays visible above it.
class WinPanel extends StatelessWidget {
  const WinPanel({
    required this.stars,
    required this.title,
    required this.subtitle,
    required this.notes,
    required this.primaryLabel,
    required this.onPrimary,
    this.onShare,
    this.shareLabel,
    super.key,
  });

  final int stars;
  final String title;

  /// The name in the other language, shown smaller underneath.
  final String subtitle;

  /// Short lines: mistakes, time, rewards, sticker, duel result.
  final List<String> notes;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback? onShare;
  final String? shareLabel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    return Container(
      alignment: Alignment.bottomCenter,
      child: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [p.paper.withValues(alpha: 0), p.paper.withValues(alpha: 0.96)],
              stops: const [0, 0.2],
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++) Icon(Icons.star_rounded, size: 40, color: i < stars ? p.accent : p.dot),
                ],
              ),
              Text(t.cleared, style: text.headlineLarge),
              Text(title, style: text.titleMedium),
              if (subtitle != title) Text(subtitle, style: text.bodyMedium),
              const SizedBox(height: 6),
              for (final note in notes) Text(note, style: text.bodyMedium, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  if (onShare != null)
                    OutlinedButton.icon(
                      onPressed: onShare,
                      icon: const Icon(Icons.share_rounded),
                      label: Text(shareLabel ?? t.challengeFriend),
                    ),
                  FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when the drops run out. After the second fail the easier new layout is the main choice.
class LostPanel extends StatelessWidget {
  const LostPanel({
    required this.fails,
    required this.canGetEasier,
    required this.onRetry,
    required this.onNewLayout,
    this.onWatchAd,
    super.key,
  });

  final int fails;
  final bool canGetEasier;
  final VoidCallback onRetry;
  final VoidCallback onNewLayout;

  /// Watch a rewarded ad for one more drop on the same board (shown when an ad is ready).
  final VoidCallback? onWatchAd;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final suggestNew = fails >= 2;
    Widget button(String label, VoidCallback onPressed, {required bool main}) => main
        ? FilledButton(onPressed: onPressed, child: Text(label))
        : OutlinedButton(onPressed: onPressed, child: Text(label));
    return _Overlay(
      title: t.outOfDrops,
      body: t.blockedTip,
      note: suggestNew && canGetEasier ? t.easierNote : null,
      actions: [
        if (onWatchAd != null) button(t.continueWithAd, onWatchAd!, main: true),
        button(t.tryAgain, onRetry, main: onWatchAd == null && !suggestNew),
        button(t.newLayout, onNewLayout, main: onWatchAd == null && suggestNew),
      ],
    );
  }
}

/// Shown when no line can leave any more (rare); a fresh layout is free.
class StuckPanel extends StatelessWidget {
  const StuckPanel({required this.onShuffle, super.key});

  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return _Overlay(
      title: t.noMovesTitle,
      body: t.noMovesBody,
      actions: [FilledButton(onPressed: onShuffle, child: Text(t.shuffle))],
    );
  }
}

/// Shown when a puzzle could not be built, for example from a damaged code.
class FailedPanel extends StatelessWidget {
  const FailedPanel({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return _Overlay(
      title: t.buildFailedTitle,
      body: t.buildFailedBody,
      actions: [FilledButton(onPressed: onBack, child: Text(t.back))],
    );
  }
}

class _Overlay extends StatelessWidget {
  const _Overlay({required this.title, required this.body, required this.actions, this.note});

  final String title;
  final String body;
  final String? note;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(color: p.paper.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: text.headlineLarge, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              body,
              style: text.bodyLarge?.copyWith(color: p.soft),
              textAlign: TextAlign.center,
            ),
            if (note != null) ...[
              const SizedBox(height: 8),
              Text(note!, style: text.bodyMedium, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 18),
            Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: actions),
          ],
        ),
      ),
    );
  }
}
