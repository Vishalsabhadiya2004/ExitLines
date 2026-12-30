import 'dart:math';

/// How one line moves on screen. Looks only: the rules live in GameController.
class LineMotion {
  /// Cells the line has slid along its way out.
  double slide = 0;

  /// A short nudge toward the blocker after a wrong tap, in cells.
  double bump = 0;

  double opacity = 1;

  /// Seconds left of the red "blocked" flash.
  double flash = 0;

  /// Seconds left of the golden "look here" flash.
  double shine = 0;

  bool leaving = false;
  bool gone = false;

  double _speed = 0;
  double _bumpTime = 0;

  static const _bumpDuration = 0.3;

  /// Whether [update] still has something to animate.
  bool get isMoving => (leaving && !gone) || _bumpTime > 0 || bump != 0 || flash > 0 || shine > 0;

  /// Off the board from the start, without an animation.
  void vanish() => leaving = gone = true;

  void leave() {
    leaving = true;
    _speed = 14;
  }

  void hitBlocker({bool red = true}) {
    if (red) flash = 0.5;
    _bumpTime = _bumpDuration;
  }

  void glow() => shine = 0.7;

  void showAsBlocker() => flash = 0.35;

  /// Moves the animation on by [dt] seconds.
  void update(double dt, {required int length, required int boardSize}) {
    if (leaving && !gone) {
      _speed += dt * 90;
      slide += _speed * dt;
      if (slide > length + 3) opacity = max(0, opacity - dt * 3);
      if (slide > length + boardSize + 1 || opacity == 0) gone = true;
    }
    if (_bumpTime > 0) {
      _bumpTime -= dt;
      bump = sin((1 - max(0, _bumpTime) / _bumpDuration) * pi) * 0.35;
    } else {
      bump = 0;
    }
    if (flash > 0) flash -= dt;
    if (shine > 0) shine -= dt;
  }
}
