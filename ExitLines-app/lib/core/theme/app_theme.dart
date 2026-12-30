import 'package:flutter/material.dart';

import 'game_palette.dart';

/// Fredoka is a variable font, so the weight is set on its axis as well.
TextStyle fredoka(double size, {int weight = 500, Color? color}) => TextStyle(
  fontFamily: 'Fredoka',
  fontSize: size,
  fontWeight: FontWeight.values.firstWhere((w) => w.value == weight),
  fontVariations: [FontVariation.weight(weight.toDouble())],
  color: color,
);

ThemeData buildTheme(GamePalette p) {
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: p.isDark ? Brightness.dark : Brightness.light,
  ).copyWith(primary: p.ink, onPrimary: p.paper, surface: p.paper, onSurface: p.ink, secondary: p.accent);

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: p.paper,
    fontFamily: 'Fredoka',
    extensions: [p],
    textTheme: TextTheme(
      headlineLarge: fredoka(40, weight: 700, color: p.accent),
      headlineSmall: fredoka(26, weight: 700, color: p.accent),
      titleMedium: fredoka(20, weight: 600, color: p.ink),
      bodyLarge: fredoka(17, color: p.ink),
      bodyMedium: fredoka(15, color: p.soft),
      labelLarge: fredoka(18, weight: 600),
    ),
    iconTheme: IconThemeData(color: p.ink, size: 26),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.ink,
        foregroundColor: p.paper,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 30),
        shape: const StadiumBorder(),
        textStyle: fredoka(18, weight: 600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 30),
        side: BorderSide(color: p.ink, width: 2),
        shape: const StadiumBorder(),
        textStyle: fredoka(18, weight: 600),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        foregroundColor: p.ink,
        selectedForegroundColor: p.paper,
        selectedBackgroundColor: p.ink,
        side: BorderSide(color: p.soft),
        textStyle: fredoka(17, weight: 600),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.paper : p.soft),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.ink : p.dot),
    ),
  );
}
