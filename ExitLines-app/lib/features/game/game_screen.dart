import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/clock.dart';
import '../../core/format.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/services/ads_service.dart';
import '../../core/theme/game_palette.dart';
import '../../core/widgets/paper_card.dart';
import '../../core/widgets/round_button.dart';
import '../../engine/difficulty.dart';
import '../../engine/puzzle_builder.dart';
import '../daily/daily_controller.dart';
import '../events/event_controller.dart';
import '../settings/reminder_permission.dart';
import '../settings/settings_controller.dart';
import '../shop/free_hint_options.dart';
import '../wallet/wallet_controller.dart';
import 'game_controller.dart';
import 'game_feedback.dart';
import 'game_mode.dart';
import 'game_state.dart';
import 'tips_controller.dart';
import 'widgets/board_view.dart';
import 'widgets/board_zoom.dart';
import 'widgets/lives_bar.dart';
import 'widgets/result_panels.dart';
import 'win_picture.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({required this.mode, super.key});

  final GameMode mode;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  /// Result panels wait a moment so the last move (or the win reveal) can be seen.
  static const _panelDelay = {
    GameStatus.won: Duration(milliseconds: 1300),
    GameStatus.lost: Duration(milliseconds: 450),
    GameStatus.stuck: Duration(milliseconds: 500),
  };

  bool _panelVisible = false;
  Timer? _panelTimer;
  final _zoom = BoardZoom();

  /// The timer stands still while the app is in the background or an ad shows.
  late final AppLifecycleListener _lifecycle;

  GameController get _controller => ref.read(gameProvider(widget.mode).notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: () => _controller.pause(), onResume: () => _controller.resume());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !ref.read(settingsProvider).seenIntro) ref.read(settingsProvider.notifier).markIntroSeen();
    });
  }

  /// Leaving keeps the time played so far with the saved game.
  @override
  void deactivate() {
    _controller.pause();
    super.deactivate();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _zoom.dispose();
    _panelTimer?.cancel();
    super.dispose();
  }

  void _onStatus(GameStatus? _, GameStatus status) {
    if (status == GameStatus.won) ref.read(gameFeedbackProvider).won();
    _panelTimer?.cancel();
    setState(() => _panelVisible = false);
    final delay = _panelDelay[status];
    if (delay != null) {
      _zoom.reset();
      _panelTimer = Timer(delay, () => _showPanel(status));
    }
  }

  void _showPanel(GameStatus status) {
    setState(() => _panelVisible = true);
    if (status == GameStatus.won) {
      ref.read(tipsProvider.notifier).markSeen(_tipsIn(ref.read(gameProvider(widget.mode)).puzzle!));
    }
    // The best moment to offer the reminder: the player has just enjoyed a daily puzzle.
    if (status == GameStatus.won && widget.mode is DailyMode) unawaited(ref.read(reminderPermissionProvider).askOnce());
  }

  Future<void> _restart() async {
    final game = ref.read(gameProvider(widget.mode));
    final started = game.mistakes > 0 || game.remaining.length < game.puzzle!.lines.length;
    if (game.status == GameStatus.playing && started) {
      final t = AppLocalizations.of(context);
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: context.palette.paper,
          title: Text(t.restartTitle),
          content: Text(t.restartBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.restart)),
          ],
        ),
      );
      if (sure != true || !mounted) return;
    }
    _zoom.reset();
    await _controller.restart();
  }

  void _leave() => context.canPop() ? context.pop() : context.go('/');

  @override
  Widget build(BuildContext context) {
    ref.listen(gameProvider(widget.mode).select((s) => s.status), _onStatus);
    final game = ref.watch(gameProvider(widget.mode));
    final puzzle = game.puzzle;
    final ready = puzzle != null && game.status != GameStatus.loading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                _Header(title: _title(context), onRestart: ready ? _restart : null, onBack: _leave),
                if (ready)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                    child: Row(
                      children: [
                        LivesBar(lives: game.lives, max: game.maxLives),
                        if (game.shields > 0) Text('🛡️${game.shields}'),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _info(context, puzzle, game.remaining.length),
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (ready && game.status == GameStatus.playing)
                  if (_tip(context, game) case final tip?) _TipCard(tip),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: switch (game.status) {
                      GameStatus.failed => FailedPanel(onBack: _leave),
                      _ when ready => _board(puzzle, game),
                      _ => Center(child: CircularProgressIndicator(color: context.palette.ink)),
                    },
                  ),
                ),
                _Footer(game: game, onHint: _useHint, zoom: _zoom),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static List<GameTip> _tipsIn(Puzzle puzzle) => [
    if (puzzle.specials.keys.isNotEmpty) GameTip.locks,
    if (puzzle.specials.ice.isNotEmpty) GameTip.ice,
  ];

  /// What to explain right now: the first level, or a rule the player meets for the first time.
  String? _tip(BuildContext context, GameState game) {
    final t = AppLocalizations.of(context);
    if (game.coaching) return _coachMessage(t, game);
    final seen = ref.watch(tipsProvider);
    return switch (_tipsIn(game.puzzle!).where((tip) => !seen.contains(tip)).firstOrNull) {
      GameTip.locks => t.tipLocks,
      GameTip.ice => t.tipIce,
      null => null,
    };
  }

  static String _coachMessage(AppLocalizations t, GameState game) {
    final cleared = game.puzzle!.lines.length - game.remaining.length;
    return switch (cleared) {
      _ when game.mistakes > 0 && cleared < 6 => t.coachBlocked,
      < 2 => t.coachTap,
      < 5 => t.coachHold,
      _ => t.coachFinish,
    };
  }

  Widget _board(Puzzle puzzle, GameState game) {
    final panel = switch (game.status) {
      GameStatus.won => _winPanel(context, puzzle, game),
      GameStatus.lost => ValueListenableBuilder(
        valueListenable: ref.read(adsServiceProvider).ready,
        builder: (context, adReady, _) => LostPanel(
          fails: game.fails,
          canGetEasier: puzzle.layout < 3,
          onRetry: _controller.restart,
          onNewLayout: _controller.newLayout,
          onWatchAd: adReady ? _continueWithAd : null,
        ),
      ),
      GameStatus.stuck => StuckPanel(onShuffle: _controller.newLayout),
      _ => null,
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        // The solved picture moves up to make room for the panel below it.
        AnimatedAlign(
          alignment: game.status == GameStatus.won && _panelVisible ? Alignment.topCenter : Alignment.center,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: BoardView(key: ObjectKey(puzzle), mode: widget.mode, puzzle: puzzle, zoom: _zoom),
        ),
        if (panel != null && _panelVisible)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, v, child) => Opacity(
              opacity: v,
              child: Transform.scale(scale: 0.96 + 0.04 * v, child: child),
            ),
            child: panel,
          ),
      ],
    );
  }

  Widget _winPanel(BuildContext context, Puzzle puzzle, GameState game) {
    final t = AppLocalizations.of(context);
    final win = game.win!;
    final names = _names(puzzle);
    final challengeMs = switch (widget.mode) {
      CustomMode(:final puzzle) => puzzle.challengeMs,
      _ => null,
    };
    return WinPanel(
      stars: game.stars,
      title: names.main,
      subtitle: names.other,
      notes: [
        game.mistakes == 0 ? t.perfectRun : t.wrongTaps(game.mistakes),
        t.time(formatTime(win.timeMs)),
        if (win.reward.coins + win.reward.bricks > 0) t.gotReward(rewardText(win.reward)),
        if (win.newSticker) t.newSticker,
        if (win.monthCompleted) t.monthComplete(DailyController.trophyCoins, DailyController.trophyBricks),
        if (win.eventCompleted) t.eventComplete(EventController.completionCoins, EventController.completionBricks),
        if (challengeMs != null) win.timeMs <= challengeMs ? t.youWon : t.friendWon,
      ],
      primaryLabel: widget.mode is CampaignMode ? t.nextLevel : t.done,
      onPrimary: switch (widget.mode) {
        CampaignMode(:final number) => () => context.pushReplacement('/play/level/${number + 1}'),
        _ => _leave,
      },
      shareLabel: widget.mode is CampaignMode ? t.share : t.challengeFriend,
      onShare: () => _share(puzzle, game),
    );
  }

  /// Shares the solved picture; outside the campaign with a code to play the same board.
  Future<void> _share(Puzzle puzzle, GameState game) async {
    final t = AppLocalizations.of(context);
    final time = formatTime(game.win!.timeMs);
    final name = _names(puzzle).main;
    final text = switch (widget.mode) {
      CampaignMode(:final number) => t.shareLevel(number, name, time),
      PuzzleMode(puzzle: final custom) => t.shareMessage(
        custom.name,
        time,
        custom.withChallenge(game.win!.timeMs, layout: puzzle.layout).encode(),
      ),
    };
    final picture = await winPicture(
      mask: puzzle.mask,
      appName: t.appTitle,
      title: name,
      time: t.time(time),
      stars: game.stars,
    );
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        files: [XFile.fromData(picture, mimeType: 'image/png')],
        fileNameOverrides: const ['exit-lines.png'],
      ),
    );
  }

  Future<void> _continueWithAd() async {
    final earned = await ref.read(adsServiceProvider).showRewarded();
    if (earned && mounted) _controller.continueWithExtraDrop();
  }

  void _useHint() {
    if (_controller.useHint()) return;
    final t = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.palette.paper,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.noHintsLeft, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            const FreeHintOptions(),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.push('/shop');
              },
              child: Text(t.hintPacks),
            ),
          ],
        ),
      ),
    );
  }

  String _title(BuildContext context) {
    final t = AppLocalizations.of(context);
    final gujarati = ref.read(settingsProvider).languageCode == 'gu';
    return switch (widget.mode) {
      CampaignMode(:final number) => t.level(number),
      DailyMode(:final day, isLate: true) => MaterialLocalizations.of(context).formatShortDate(dateOfDay(day)),
      DailyMode() => t.dailyPuzzle,
      EventMode(:final festival) => t.event(gujarati ? festival.nameGu : festival.nameEn),
      CustomMode(:final puzzle) => puzzle.name,
    };
  }

  ({String main, String other}) _names(Puzzle puzzle) {
    final shape = puzzle.shape.shape;
    if (shape.category == 'custom') return (main: shape.nameEn, other: shape.nameEn);
    final gujarati = ref.read(settingsProvider).languageCode == 'gu';
    return gujarati ? (main: shape.nameGu, other: shape.nameEn) : (main: shape.nameEn, other: shape.nameGu);
  }

  String _info(BuildContext context, Puzzle puzzle, int linesLeft) {
    final t = AppLocalizations.of(context);
    final hole = puzzle.shape.twist.hole ? ' (${t.withHole})' : '';
    return [
      if (widget.mode case CampaignMode(:final number) when isChallengeLevel(number)) '★ ${t.challenge}',
      if (widget.mode case CustomMode(:final puzzle) when puzzle.challengeMs != null)
        t.beatTime(formatTime(puzzle.challengeMs!))
      else
        '${_names(puzzle).main}$hole',
      t.linesLeft(linesLeft),
    ].join(' · ');
  }
}

/// A short explanation right above the board.
class _TipCard extends StatelessWidget {
  const _TipCard(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
    child: PaperCard(
      child: SizedBox(
        width: double.infinity,
        child: Semantics(
          liveRegion: true,
          child: Text(message, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
        ),
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onRestart, required this.onBack});

  final String title;
  final VoidCallback? onRestart;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.palette.ink.withValues(alpha: 0.18), width: 2)),
      ),
      child: Row(
        children: [
          IconButton(tooltip: t.back, icon: const Icon(Icons.arrow_back_rounded), onPressed: onBack),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(tooltip: t.restart, icon: const Icon(Icons.refresh_rounded), onPressed: onRestart),
          IconButton(
            tooltip: t.settings,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }
}

class _Footer extends ConsumerWidget {
  const _Footer({required this.game, required this.onHint, required this.zoom});

  final GameState game;
  final VoidCallback onHint;
  final BoardZoom zoom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final guides = ref.watch(settingsProvider.select((s) => s.pathGuides));
    final hints = game.freeHints + ref.watch(walletProvider).hints;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RoundButton(
            icon: Icons.lightbulb_outline_rounded,
            label: t.hint,
            badge: hints,
            onPressed: game.status == GameStatus.playing ? onHint : null,
          ),
          const SizedBox(width: 26),
          RoundButton(
            icon: Icons.grid_on_rounded,
            label: t.pathGuides,
            active: guides,
            onPressed: () => ref.read(settingsProvider.notifier).setPathGuides(!guides),
          ),
          const SizedBox(width: 26),
          ListenableBuilder(
            listenable: zoom,
            builder: (context, _) => RoundButton(
              icon: zoom.isZoomed ? Icons.zoom_out_rounded : Icons.zoom_in_rounded,
              label: t.zoom,
              active: zoom.isZoomed,
              onPressed: game.status == GameStatus.playing ? zoom.toggle : null,
            ),
          ),
        ],
      ),
    );
  }
}
