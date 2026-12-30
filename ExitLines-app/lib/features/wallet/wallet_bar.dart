import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/game_palette.dart';
import 'wallet_controller.dart';

/// Coins, hints and bricks; tapping opens the shop.
class WalletBar extends ConsumerWidget {
  const WalletBar({this.showBricks = false, super.key});

  final bool showBricks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final wallet = ref.watch(walletProvider);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.push('/shop'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Chip('🪙', wallet.coins, t.coins),
            _Chip('💡', wallet.hints, t.hints),
            if (showBricks) _Chip('🧱', wallet.bricks, t.bricks),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.emoji, this.value, this.label);

  final String emoji;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$value $label',
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Text('$emoji $value', style: fredoka(17, weight: 600, color: context.palette.ink)),
    ),
  );
}
