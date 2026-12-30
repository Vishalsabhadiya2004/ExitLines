import 'package:flutter/material.dart';

import '../theme/game_palette.dart';

/// A rounded paper panel used for cards across the app.
class PaperCard extends StatelessWidget {
  const PaperCard({required this.child, this.onTap, this.padding = const EdgeInsets.all(16), super.key});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.button,
      elevation: 2,
      shadowColor: p.ink.withValues(alpha: 0.3),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
