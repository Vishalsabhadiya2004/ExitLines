import 'package:flutter/material.dart';

/// The game's colours. One ink on white paper, a warm accent, and water-blue drops.
@immutable
class GamePalette extends ThemeExtension<GamePalette> {
  const GamePalette({
    required this.paper,
    required this.ink,
    required this.accent,
    required this.button,
    required this.soft,
    required this.dot,
    required this.drop,
    required this.isDark,
  });

  final Color paper;
  final Color ink;
  final Color accent;
  final Color button;
  final Color soft;
  final Color dot;
  final Color drop;
  final bool isDark;

  static const blocked = Color(0xFFE5484D);
  static const clearPath = Color(0xFF2E9D63);

  /// White, Mint, Night, Lavender, High contrast.
  static const all = [
    GamePalette(
      paper: Color(0xFFFFFFFF),
      ink: Color(0xFF6B4A33),
      accent: Color(0xFFB27725),
      button: Color(0xFFFAF6F0),
      soft: Color(0xFF776452),
      dot: Color(0xFFE6DCCD),
      drop: Color(0xFF4AA3E8),
      isDark: false,
    ),
    GamePalette(
      paper: Color(0xFFE2EEE7),
      ink: Color(0xFF23473B),
      accent: Color(0xFF2F8A62),
      button: Color(0xFFF7FCF9),
      soft: Color(0xFF536E64),
      dot: Color(0xFFBFD5C9),
      drop: Color(0xFF4AA3E8),
      isDark: false,
    ),
    GamePalette(
      paper: Color(0xFF1E1B18),
      ink: Color(0xFFEAD8B8),
      accent: Color(0xFFE3A64C),
      button: Color(0xFF2C2824),
      soft: Color(0xFFA18F77),
      dot: Color(0xFF3A342D),
      drop: Color(0xFF4AA3E8),
      isDark: true,
    ),
    GamePalette(
      paper: Color(0xFFEAE6F7),
      ink: Color(0xFF2F2A5C),
      accent: Color(0xFFD0573C),
      button: Color(0xFFFFFFFF),
      soft: Color(0xFF666288),
      dot: Color(0xFFCFC9EA),
      drop: Color(0xFF4AA3E8),
      isDark: false,
    ),
    GamePalette(
      paper: Color(0xFF000000),
      ink: Color(0xFFFFFFFF),
      accent: Color(0xFFA8A8A8),
      button: Color(0xFF1C1C1C),
      soft: Color(0xFF8C8C8C),
      dot: Color(0xFF2E2E2E),
      drop: Color(0xFFFFFFFF),
      isDark: true,
    ),
  ];

  @override
  GamePalette copyWith() => this;

  @override
  GamePalette lerp(GamePalette? other, double t) => t < 0.5 || other == null ? this : other;
}

extension GamePaletteContext on BuildContext {
  GamePalette get palette => Theme.of(this).extension<GamePalette>()!;
}
