import 'dart:async';
import 'dart:io';

import 'package:exit_lines/app.dart';
import 'package:exit_lines/core/clock.dart';
import 'package:exit_lines/core/l10n/generated/app_localizations.dart';
import 'package:exit_lines/core/providers.dart';
import 'package:exit_lines/core/theme/app_theme.dart';
import 'package:exit_lines/core/theme/game_palette.dart';
import 'package:exit_lines/engine/campaign.dart';
import 'package:exit_lines/engine/puzzle_difficulty.dart';
import 'package:exit_lines/engine/shapes/shape_catalog.dart';
import 'package:exit_lines/features/create/custom_puzzle.dart';
import 'package:exit_lines/features/create/widgets/draw_pad.dart';
import 'package:exit_lines/features/game/game_controller.dart';
import 'package:exit_lines/features/game/game_mode.dart';
import 'package:exit_lines/features/game/game_state.dart';
import 'package:exit_lines/features/game/widgets/board_geometry.dart';
import 'package:exit_lines/features/game/widgets/board_view.dart';
import 'package:exit_lines/features/game/widgets/result_panels.dart';
import 'package:exit_lines/features/game/win_picture.dart';
import 'package:exit_lines/features/wallet/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Touch, saving, time and layout: the things a player notices first.
void main() {
  final catalog = ShapeCatalog.fromJson(File('assets/shapes/shapes.json').readAsStringSync());
  const mode = CampaignMode(1);
  var now = DateTime(2027, 2, 10, 22);

  setUpAll(() async {
    final font = File('assets/fonts/Fredoka.ttf').readAsBytesSync();
    await (FontLoader('Fredoka')..addFont(Future.value(ByteData.sublistView(font)))).load();
  });
  setUp(() => now = DateTime(2027, 2, 10, 22));

  Future<void> openApp(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'settings.seenIntro': true, 'settings.language': 'en'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          shapeCatalogProvider.overrideWithValue(catalog),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const ExitLinesApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Lets the background isolate finish the board.
  Future<void> waitForBoard(WidgetTester tester) async {
    await tester.pump();
    for (var i = 0; i < 40 && find.byType(BoardView).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<ProviderContainer> openLevel1(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Play'));
    await waitForBoard(tester);
    return ProviderScope.containerOf(tester.element(find.byType(BoardView)));
  }

  /// Where to touch each line that can leave now.
  List<Offset> freeLines(WidgetTester tester, ProviderContainer c, {bool free = true}) {
    final game = c.read(gameProvider(mode).notifier);
    final state = c.read(gameProvider(mode));
    final rect = tester.getRect(find.byType(BoardView));
    final g = BoardGeometry(rect.width, state.puzzle!.boardSize);
    return [
      for (final id in state.remaining)
        if ((game.blockerFor(id) == null) == free)
          rect.topLeft +
              g.toCanvas(Offset(state.puzzle!.lines[id].tail.x.toDouble(), state.puzzle!.lines[id].tail.y.toDouble())),
    ];
  }

  void sendToBackAndReturn(WidgetTester tester, void Function() meanwhile) {
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    meanwhile();
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
  }

  testWidgets('two thumbs can tap at once, and sliding away cancels a tap', (tester) async {
    await openApp(tester);
    final c = await openLevel1(tester);
    int left() => c.read(gameProvider(mode)).remaining.length;
    final all = left();
    final at = freeLines(tester, c);

    final a = await tester.startGesture(at[0], pointer: 11);
    final b = await tester.startGesture(at[1], pointer: 12);
    await a.up();
    await b.up();
    await tester.pump(const Duration(milliseconds: 500));
    expect(left(), all - 2);

    final slide = await tester.startGesture(at[2], pointer: 13);
    await slide.moveBy(const Offset(30, 0));
    await slide.up();
    expect(left(), all - 2);

    await tester.tapAt(at[2], pointer: 14);
    await tester.pump(const Duration(milliseconds: 50));
    expect(left(), all - 3);
  });

  testWidgets('taps land on the right line while zoomed in', (tester) async {
    await openApp(tester);
    final c = await openLevel1(tester);
    final before = c.read(gameProvider(mode)).remaining;
    final rect = tester.getRect(find.byType(BoardView));
    // The free line nearest the middle stays on screen at 2x.
    final at = freeLines(tester, c)..sort((a, b) => (a - rect.center).distance.compareTo((b - rect.center).distance));
    await tester.tap(find.byTooltip('Zoom'));
    await tester.pump();
    final zoomed = rect.center + (at.first - rect.center) * 2;
    expect(rect.contains(zoomed), isTrue);
    await tester.tapAt(zoomed);
    await tester.pump(const Duration(milliseconds: 50));
    expect(c.read(gameProvider(mode)).remaining, hasLength(before.length - 1));
    expect(c.read(gameProvider(mode)).mistakes, 0);
  });

  testWidgets('the board rests when nothing moves', (tester) async {
    await openApp(tester);
    final c = await openLevel1(tester);
    await tester.tapAt(freeLines(tester, c).first);
    for (var i = 0; i < 3; i++) {
      final hint = c.read(gameProvider(mode)).hintLineId; // the first level keeps lines glowing at first
      if (hint == null) break;
      c.read(gameProvider(mode).notifier).tap(hint);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle(); // times out if it keeps asking for frames
  });

  testWidgets('an unfinished board is still there after leaving', (tester) async {
    await openApp(tester);
    var c = await openLevel1(tester);
    await tester.tapAt(freeLines(tester, c).first);
    await tester.tapAt(freeLines(tester, c, free: false).first);
    await tester.pump(const Duration(seconds: 1));
    final before = c.read(gameProvider(mode));
    expect(before.mistakes, 1);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    c = await openLevel1(tester);
    final after = c.read(gameProvider(mode));
    expect(after.remaining, before.remaining);
    expect(after.lives, before.lives);
    expect(after.mistakes, 1);

    await tester.tap(find.byTooltip('Restart'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Start again?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(c.read(gameProvider(mode)).remaining, before.remaining);
  });

  testWidgets('time in the background does not count, and a replay is not paid', (tester) async {
    await openApp(tester);
    final c = await openLevel1(tester);
    final game = c.read(gameProvider(mode).notifier);
    void solve() {
      while (c.read(gameProvider(mode)).remaining.isNotEmpty) {
        game.tap(c.read(gameProvider(mode)).remaining.firstWhere((id) => game.blockerFor(id) == null));
      }
    }

    now = now.add(const Duration(seconds: 20));
    sendToBackAndReturn(tester, () => now = now.add(const Duration(minutes: 30)));
    now = now.add(const Duration(seconds: 5));
    solve();
    expect(c.read(gameProvider(mode)).win!.timeMs, 25000);
    final paid = c.read(walletProvider);

    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byTooltip('Restart'));
    await waitForBoard(tester);
    solve();
    expect(c.read(gameProvider(mode)).status, GameStatus.won);
    expect(c.read(walletProvider).coins, paid.coins);
    expect(c.read(walletProvider).bricks, paid.bricks);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the next morning brings a new gift without a restart', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Claim'));
    await tester.pumpAndSettle();
    expect(find.text('Daily gift'), findsNothing);
    sendToBackAndReturn(tester, () => now = DateTime(2027, 2, 11, 9));
    await tester.pumpAndSettle();
    expect(find.text('Daily gift'), findsOneWidget);
  });

  testWidgets('a puzzle that cannot be built says so', (tester) async {
    await openApp(tester);
    final empty = CustomPuzzle(
      name: 'Empty',
      source: PictureShape(List.filled(PictureShape.side * PictureShape.side, false)),
      difficulty: PuzzleDifficulty.easy,
      seed: 1,
    );
    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/play/custom?code=${empty.encode()}');
    final report = FlutterError.onError;
    FlutterError.onError = (_) {}; // the failure is reported as well
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    FlutterError.onError = report;
    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Back'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Play'), findsOneWidget);
  });

  testWidgets('drawing up and down does not scroll the page', (tester) async {
    await openApp(tester);
    await tester.tap(find.byIcon(Icons.brush_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Draw'));
    await tester.pumpAndSettle();
    final pad = tester.getRect(find.byType(DrawPad));
    await tester.timedDragFrom(pad.center, const Offset(0, -120), const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(DrawPad)), pad);
    await tester.scrollUntilVisible(
      find.text('Name'),
      100,
      scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first,
    );
  });

  testWidgets('ice needs two taps, and a lock needs its key', (tester) async {
    await openApp(tester);
    for (final (number, tip) in [(Campaign.firstIceLevel, 'ice lines'), (Campaign.firstLockLevel, 'locked lines')]) {
      final special = CampaignMode(number);
      unawaited(GoRouter.of(tester.element(find.byType(NavigationBar))).push('/play/level/$number'));
      await waitForBoard(tester);
      expect(find.textContaining(tip), findsOneWidget);
      final c = ProviderScope.containerOf(tester.element(find.byType(BoardView)));
      final game = c.read(gameProvider(special).notifier);
      GameState state() => c.read(gameProvider(special));

      for (final MapEntry(key: locked, value: key) in state().puzzle!.specials.keys.entries) {
        final lives = state().lives;
        expect(game.tap(locked), isA<LineLocked>().having((r) => r.keyId, 'key', key));
        expect(state().lives, lives, reason: 'a lock costs no drop');
      }
      var cracks = 0;
      while (state().remaining.isNotEmpty) {
        final id = state().remaining.firstWhere(game.canLeave);
        if (game.tap(id) is IceCracked) cracks++;
      }
      expect(cracks, state().puzzle!.specials.ice.length);
      await tester.pump(const Duration(seconds: 2));
      expect(state().status, GameStatus.won);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a missed day is played from the calendar', (tester) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Daily calendar'));
    await tester.pumpAndSettle();
    expect(find.text('February 2027'), findsOneWidget);
    await tester.tap(find.text('11')); // tomorrow stays closed
    await tester.pumpAndSettle();
    expect(find.text('February 2027'), findsOneWidget);
    await tester.tap(find.text('5'));
    await waitForBoard(tester);
    expect(
      tester.widget<BoardView>(find.byType(BoardView)).mode,
      isA<DailyMode>().having((m) => m.isLate, 'late', isTrue),
    );
  });

  testWidgets('the win picture is a real PNG', (tester) async {
    await tester.runAsync(() async {
      final png = await winPicture(
        mask: catalog.byId('peacock').maskFor(22),
        appName: 'Exit Lines',
        title: 'Peacock',
        time: 'Time 1:05',
        stars: 2,
      );
      final image = await decodeImageFromList(png);
      expect((image.width, image.height), (1080, 1350));
    });
  });

  for (final language in ['en', 'gu']) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('result panels fit a small phone ($language, text x$scale)', (tester) async {
        final t = lookupAppLocalizations(Locale(language));
        for (final panel in [
          LostPanel(fails: 2, canGetEasier: true, onRetry: () {}, onNewLayout: () {}, onWatchAd: () {}),
          WinPanel(
            stars: 3,
            title: 'Peacock',
            subtitle: 'મોર',
            notes: [t.perfectRun, t.time('2:10'), t.gotReward('🪙 +30  🧱 +2'), t.newSticker],
            primaryLabel: t.done,
            onPrimary: () {},
            onShare: () {},
          ),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: buildTheme(GamePalette.all.first),
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: Center(child: SizedBox(width: 340, height: 440, child: panel)),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  test('body text is readable in every theme', () {
    for (final (i, p) in GamePalette.all.indexed) {
      for (final background in [p.paper, p.button]) {
        final (a, b) = (p.soft.computeLuminance(), background.computeLuminance());
        final contrast = a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
        expect(contrast, greaterThanOrEqualTo(4.5), reason: 'theme $i');
      }
    }
  });
}
