import 'dart:async';
import 'dart:io';

import 'package:exit_lines/app.dart';
import 'package:exit_lines/core/providers.dart';
import 'package:exit_lines/engine/cell.dart';
import 'package:exit_lines/engine/shapes/shape_catalog.dart';
import 'package:exit_lines/features/game/game_controller.dart';
import 'package:exit_lines/features/game/game_mode.dart';
import 'package:exit_lines/features/game/progress_controller.dart';
import 'package:exit_lines/features/game/widgets/board_geometry.dart';
import 'package:exit_lines/features/game/widgets/board_view.dart';
import 'package:exit_lines/features/wallet/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalog = ShapeCatalog.fromJson(File('assets/shapes/shapes.json').readAsStringSync());
  const level1 = CampaignMode(1);

  Future<void> openApp(WidgetTester tester, {bool seenIntro = true, String language = 'en', bool settle = true}) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'settings.seenIntro': seenIntro, 'settings.language': language});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          shapeCatalogProvider.overrideWithValue(catalog),
        ],
        child: const ExitLinesApp(),
      ),
    );
    if (!settle) return tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle(); // translations load before the first real frame
  }

  Future<ProviderContainer> openLevel1(WidgetTester tester) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    // The level is built on a background isolate.
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    await tester.pump(const Duration(milliseconds: 100)); // the board animates every frame, so it never settles
    return ProviderScope.containerOf(tester.element(find.byType(BoardView)));
  }

  /// Taps the middle of [cell] on the board, the way a player would.
  Future<void> tapCell(WidgetTester tester, Cell cell, int boardSize) async {
    final rect = tester.getRect(find.byType(BoardView));
    final g = BoardGeometry(rect.width, boardSize);
    await tester.tapAt(rect.topLeft + g.toCanvas(Offset(cell.x.toDouble(), cell.y.toDouble())));
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('new players start on a guided first level', (tester) async {
    await openApp(tester, seenIntro: false, settle: false);
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Tap the glowing line'), findsOneWidget);
    final container = ProviderScope.containerOf(tester.element(find.byType(BoardView)));
    final state = container.read(gameProvider(level1));
    expect(state.hintLineId, isNotNull);

    await tapCell(tester, state.puzzle!.lines[state.hintLineId!].tail, state.puzzle!.boardSize);
    expect(container.read(gameProvider(level1)).remaining, hasLength(state.remaining.length - 1));
    expect(container.read(walletProvider).hints, 5, reason: 'the guide costs no hints');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Play'), findsOneWidget);
  });

  testWidgets('clearing every line wins the level, pays out and moves on', (tester) async {
    final container = await openLevel1(tester);
    final game = container.read(gameProvider(level1).notifier);
    final puzzle = container.read(gameProvider(level1)).puzzle!;
    final coinsBefore = container.read(walletProvider).coins;
    expect(find.text('Level 1'), findsWidgets);

    while (container.read(gameProvider(level1)).remaining.isNotEmpty) {
      final free = container.read(gameProvider(level1)).remaining.firstWhere((id) => game.blockerFor(id) == null);
      await tapCell(tester, puzzle.lines[free].tail, puzzle.boardSize);
    }
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Cleared!'), findsOneWidget);
    expect(container.read(gameProvider(level1)).mistakes, 0);
    expect(container.read(currentLevelProvider), 2);
    expect(container.read(progressProvider).starsOn(1), 3);
    expect(container.read(walletProvider).coins, greaterThan(coinsBefore));
  });

  testWidgets('a blocked tap costs a drop', (tester) async {
    final container = await openLevel1(tester);
    final game = container.read(gameProvider(level1).notifier);
    final state = container.read(gameProvider(level1));
    final puzzle = state.puzzle!;

    final blocked = puzzle.lines.firstWhere((l) => game.blockerFor(l.id) != null);
    await tapCell(tester, blocked.tail, puzzle.boardSize);

    expect(container.read(gameProvider(level1)).lives, state.lives - 1);
    expect(container.read(gameProvider(level1)).remaining, contains(blocked.id));
    await tester.pump(const Duration(seconds: 1));
  });

  for (final language in ['en', 'gu']) {
    testWidgets('every screen fits a small phone ($language)', (tester) async {
      await openApp(tester, language: language);
      final tabs = [Icons.map_rounded, Icons.brush_rounded, Icons.cottage_rounded, Icons.collections_rounded];
      for (final icon in [...tabs, Icons.home_rounded]) {
        await tester.tap(find.byIcon(icon));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$icon');
      }
      for (final route in ['/shop', '/settings', '/calendar']) {
        unawaited(GoRouter.of(tester.element(find.byType(NavigationBar))).push(route));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: route);
        Navigator.of(tester.element(find.byType(AppBar))).pop();
        await tester.pumpAndSettle();
      }
    });
  }
}
