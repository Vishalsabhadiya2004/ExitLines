import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/game_palette.dart';

/// A big round paper button, optionally filled with ink when [active],
/// with a small count [badge] in the corner.
class RoundButton extends StatelessWidget {
  const RoundButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.badge,
    this.active = false,
    this.size = 66,
    super.key,
  });

  final IconData icon;

  /// Read by screen readers and shown on long press.
  final String label;
  final VoidCallback? onPressed;
  final int? badge;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tooltip(
      message: label,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: active ? p.ink : p.button,
            shape: const CircleBorder(),
            elevation: 4,
            shadowColor: p.ink.withValues(alpha: 0.45),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox.square(
                dimension: size,
                child: Icon(icon, size: size * 0.45, color: active ? p.paper : p.ink),
              ),
            ),
          ),
          if (badge != null)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                constraints: const BoxConstraints(minWidth: 22),
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: const Color(0xFFE07B39), borderRadius: BorderRadius.circular(11)),
                child: Text('$badge', style: fredoka(13, weight: 600, color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }
}
