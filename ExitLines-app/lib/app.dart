import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/clock.dart';
import 'core/l10n/generated/app_localizations.dart';
import 'core/providers.dart';
import 'core/services/ads_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/game_palette.dart';
import 'features/album/album_screen.dart';
import 'features/create/create_screen.dart';
import 'features/create/custom_puzzle.dart';
import 'features/daily/calendar_screen.dart';
import 'features/daily/daily_puzzle.dart';
import 'features/events/festivals.dart';
import 'features/game/game_mode.dart';
import 'features/game/game_screen.dart';
import 'features/home/home_screen.dart';
import 'features/levels/level_map_screen.dart';
import 'features/onboarding/intro_screen.dart';
import 'features/settings/settings_controller.dart';
import 'features/settings/settings_screen.dart';
import 'features/shop/shop_screen.dart';
import 'features/shop/store_controller.dart';
import 'features/village/village_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  GameMode? modeFor(GoRouterState state) {
    final now = ref.read(clockProvider)();
    return switch (state.pathParameters['kind']) {
      'level' => CampaignMode(int.tryParse(state.pathParameters['id'] ?? '') ?? 1),
      'daily' => switch (int.tryParse(state.pathParameters['id'] ?? '') ?? dayNumberOf(now)) {
        final day when day >= 0 && day <= dayNumberOf(now) => DailyMode(
          dailyPuzzle(ref.read(shapeCatalogProvider), day),
          day,
          isLate: day < dayNumberOf(now),
        ),
        _ => null,
      },
      'event' => switch ((festivalOn(now), int.tryParse(state.pathParameters['id'] ?? ''))) {
        ((:final festival, :final start)?, final index?) when index < festival.shapeIds.length => EventMode(
          festival.puzzle(index, start.year),
          festival: festival,
          year: start.year,
          index: index,
        ),
        _ => null,
      },
      'custom' => switch (CustomPuzzle.decode(state.uri.queryParameters['code'] ?? '')) {
        final puzzle? => CustomMode(puzzle),
        null => null,
      },
      _ => null,
    };
  }

  final router = GoRouter(
    // New players start on level 1, which explains itself; opening it marks the intro as seen.
    redirect: (_, state) =>
        !ref.read(settingsProvider).seenIntro && state.matchedLocation == '/' ? '/play/level/1' : null,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _MainShell(shell),
        branches: [
          for (final (path, screen) in [
            ('/', const HomeScreen()),
            ('/levels', const LevelMapScreen()),
            ('/create', const CreateScreen()),
            ('/village', const VillageScreen()),
            ('/album', const AlbumScreen()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => screen)],
            ),
        ],
      ),
      GoRoute(
        path: '/play/:kind/:id',
        redirect: (_, state) => modeFor(state) == null ? '/' : null,
        builder: (_, state) => _PlayPage(() => modeFor(state), key: ValueKey(state.uri)),
      ),
      GoRoute(
        path: '/play/:kind',
        redirect: (_, state) => modeFor(state) == null ? '/' : null,
        builder: (_, state) => _PlayPage(() => modeFor(state), key: ValueKey(state.uri)),
      ),
      GoRoute(path: '/calendar', builder: (_, _) => const CalendarScreen()),
      GoRoute(path: '/shop', builder: (_, _) => const ShopScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/intro', builder: (_, _) => const IntroScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Works out the mode once, when the page opens, so a game keeps its puzzle
/// even if midnight or the end of a festival passes while it is played.
class _PlayPage extends StatefulWidget {
  const _PlayPage(this.findMode, {super.key});

  final GameMode? Function() findMode;

  @override
  State<_PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<_PlayPage> {
  late final GameMode _mode = widget.findMode()!;

  @override
  Widget build(BuildContext context) => GameScreen(mode: _mode);
}

class ExitLinesApp extends ConsumerWidget {
  const ExitLinesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(GamePalette.all[settings.themeIndex]),
      locale: Locale(settings.languageCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => _AppServices(child: child!),
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell(this.shell);

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        backgroundColor: context.palette.paper,
        indicatorColor: context.palette.dot,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_rounded), label: t.navHome),
          NavigationDestination(icon: const Icon(Icons.map_rounded), label: t.navLevels),
          NavigationDestination(icon: const Icon(Icons.brush_rounded), label: t.navCreate),
          NavigationDestination(icon: const Icon(Icons.cottage_rounded), label: t.navVillage),
          NavigationDestination(icon: const Icon(Icons.collections_rounded), label: t.navAlbum),
        ],
      ),
    );
  }
}

/// Starts ads and the store in the background, notices a new day when the app
/// comes back, and keeps the daily reminder in step with the setting and the language.
class _AppServices extends ConsumerStatefulWidget {
  const _AppServices({required this.child});

  final Widget child;

  @override
  ConsumerState<_AppServices> createState() => _AppServicesState();
}

class _AppServicesState extends ConsumerState<_AppServices> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    ref
      ..read(adsServiceProvider)
      ..read(storeProvider);
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.read(todayProvider.notifier).refresh();
        ref.read(storeProvider.notifier).sync();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Runs at start and whenever the language changes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    final t = AppLocalizations.of(context);
    final notifications = ref.read(notificationServiceProvider);
    ref.read(settingsProvider).reminders
        ? notifications.scheduleDailyReminder(title: t.reminderTitle, body: t.reminderBody)
        : notifications.cancelReminder();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider.select((s) => s.reminders), (_, _) => _sync());
    return widget.child;
  }
}
