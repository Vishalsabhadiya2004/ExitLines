import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/game_palette.dart';
import '../../../engine/cell.dart';
import '../../../engine/puzzle_builder.dart';
import '../../settings/settings_controller.dart';
import '../game_controller.dart';
import '../game_feedback.dart';
import '../game_mode.dart';
import '../game_state.dart';
import 'board_geometry.dart';
import 'board_painter.dart';
import 'board_zoom.dart';

/// The square board: draws the level and turns touches into taps.
/// Tap a line to send it out; hold a line to see its path first. Sliding the
/// finger away cancels the tap. Two thumbs can tap at the same time.
class BoardView extends ConsumerStatefulWidget {
  const BoardView({required this.mode, required this.puzzle, required this.zoom, super.key});

  final GameMode mode;
  final Puzzle puzzle;
  final BoardZoom zoom;

  @override
  ConsumerState<BoardView> createState() => _BoardViewState();
}

/// A finger on the board.
class _Press {
  _Press(this.lineId, this.start);

  final int lineId;
  final Offset start;
  Timer? holdTimer;
  bool held = false;
}

class _BoardViewState extends ConsumerState<BoardView> with TickerProviderStateMixin {
  static const _holdDelay = Duration(milliseconds: 380);

  late final BoardScene _scene = BoardScene(widget.puzzle);
  late final Ticker _ticker = createTicker(_tick);
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
  Duration _lastTick = Duration.zero;

  final _presses = <int, _Press>{};

  @override
  void initState() {
    super.initState();
    // Lines that left before the game was saved do not slide out again.
    final remaining = ref.read(gameProvider(widget.mode)).remaining;
    for (final (id, motion) in _scene.motions.indexed) {
      if (!remaining.contains(id)) motion.vanish();
    }
  }

  @override
  void dispose() {
    for (final press in _presses.values) {
      press.holdTimer?.cancel();
    }
    _ticker.dispose();
    _shake.dispose();
    _scene.dispose();
    super.dispose();
  }

  // ---- animation: the ticker only runs while something moves ----

  void _wake() {
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt = min(0.05, (elapsed - _lastTick).inMicroseconds / 1e6);
    _lastTick = elapsed;
    final n = widget.puzzle.boardSize;
    for (final line in widget.puzzle.lines) {
      _scene.motions[line.id].update(dt, length: line.length, boardSize: n);
    }
    _scene.clock += dt;
    final won = ref.read(gameProvider(widget.mode)).status == GameStatus.won;
    if (won && _scene.motions.every((m) => m.gone)) _scene.reveal = min(1, _scene.reveal + dt * 1.6);
    _scene.repaint();

    final busy = _scene.hintLineId != null || (won && _scene.reveal < 1) || _scene.motions.any((m) => m.isMoving);
    if (!busy) _ticker.stop();
  }

  // ---- touch ----

  int? _lineUnder(Offset position, double width) {
    final g = BoardGeometry(width, widget.puzzle.boardSize);
    final point = g.toGrid(position);
    final controller = ref.read(gameProvider(widget.mode).notifier);
    int? best;
    var bestDistance = 1.1; // within about a cell of the finger
    for (var y = point.dy.round() - 1; y <= point.dy.round() + 1; y++) {
      for (var x = point.dx.round() - 1; x <= point.dx.round() + 1; x++) {
        final id = controller.lineAt(Cell(x, y));
        final distance = (Offset(x.toDouble(), y.toDouble()) - point).distance;
        if (id != null && distance < bestDistance) {
          best = id;
          bestDistance = distance;
        }
      }
    }
    return best;
  }

  void _onDown(PointerDownEvent event, double width) {
    if (ref.read(gameProvider(widget.mode)).status != GameStatus.playing) return;
    final id = _lineUnder(event.localPosition, width);
    if (id == null) return;
    final press = _presses[event.pointer] = _Press(id, event.position);
    press.holdTimer = Timer(_holdDelay, () {
      final game = ref.read(gameProvider(widget.mode));
      if (game.status != GameStatus.playing || !game.remaining.contains(id)) return;
      press.held = true;
      _showGuide((lineId: id, blockerId: ref.read(gameProvider(widget.mode).notifier).blockerFor(id)));
    });
  }

  void _onMove(PointerMoveEvent event) {
    final press = _presses[event.pointer];
    if (press != null && (event.position - press.start).distance > kTouchSlop) _release(event.pointer);
  }

  void _onUp(PointerUpEvent event) {
    final press = _release(event.pointer);
    if (press != null && !press.held) _tap(press.lineId);
  }

  _Press? _release(int pointer) {
    final press = _presses.remove(pointer);
    press?.holdTimer?.cancel();
    if (press != null && press.held) _showGuide(null);
    return press;
  }

  void _showGuide(({int lineId, int? blockerId})? guide) {
    _scene
      ..guide = guide
      ..repaint();
  }

  void _tap(int id) {
    final feedback = ref.read(gameFeedbackProvider);
    switch (ref.read(gameProvider(widget.mode).notifier).tap(id)) {
      case LineLeft():
        _scene.motions[id].leave();
        feedback.lineLeft();
      case LineBlocked(:final blockerId, :final shielded):
        _scene.motions[id].hitBlocker();
        _scene.motions[blockerId].showAsBlocker();
        if (!shielded) _shake.forward(from: 0);
        feedback.blocked();
      case IceCracked():
        _scene.motions[id].glow();
        feedback.lineLeft();
      case LineLocked(:final keyId):
        _scene.motions[id].hitBlocker(red: false);
        _scene.motions[keyId].glow();
        feedback.blocked();
      case TapIgnored():
        return;
    }
    _wake();
  }

  @override
  Widget build(BuildContext context) {
    // Keep the picture in step with the rules: any line that has left slides out.
    final remaining = ref.watch(gameProvider(widget.mode).select((s) => s.remaining));
    for (final (id, motion) in _scene.motions.indexed) {
      if (!remaining.contains(id) && !motion.leaving) motion.leave();
    }
    _scene
      ..palette = context.palette
      ..remaining = remaining
      ..cracked = ref.watch(gameProvider(widget.mode).select((s) => s.cracked))
      ..hintLineId = ref.watch(gameProvider(widget.mode).select((s) => s.hintLineId))
      ..showPathGuides = ref.watch(settingsProvider.select((s) => s.pathGuides));
    _wake(); // draws at least one frame with the new look

    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, box) {
          widget.zoom.side = box.maxWidth;
          return ListenableBuilder(
            listenable: widget.zoom,
            builder: (context, child) => InteractiveViewer(
              transformationController: widget.zoom,
              maxScale: BoardZoom.maxScale,
              minScale: 1,
              // Unzoomed, lines slide out past the board; zoomed, it stays in its frame.
              clipBehavior: widget.zoom.isZoomed ? Clip.hardEdge : Clip.none,
              child: child!,
            ),
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) => _onDown(e, box.maxWidth),
              onPointerMove: _onMove,
              onPointerUp: _onUp,
              onPointerCancel: (e) => _release(e.pointer),
              child: AnimatedBuilder(
                animation: _shake,
                builder: (context, child) => Transform.translate(
                  offset: Offset(sin(_shake.value * pi * 4) * 6 * (1 - _shake.value), 0),
                  child: child,
                ),
                child: RepaintBoundary(
                  child: CustomPaint(painter: BoardPainter(_scene), size: Size.infinite),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
