import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/services/ads_service.dart';
import '../wallet/wallet_controller.dart';

/// Ways to get a hint without paying money: watch an ad, or spend coins.
class FreeHintOptions extends ConsumerWidget {
  const FreeHintOptions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    void tell(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

    Future<void> watchAd() async {
      final ads = ref.read(adsServiceProvider);
      final wallet = ref.read(walletProvider.notifier); // the sheet may be gone once the ad ends
      if (!ads.ready.value) {
        ads.preload();
        return tell(t.adNotReady);
      }
      if (await ads.showRewarded()) wallet.earn(hints: 1);
    }

    void buyWithCoins() {
      if (!ref.read(walletProvider.notifier).buyHintWithCoins()) tell(t.notEnoughCoins);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: watchAd,
          icon: const Icon(Icons.play_circle_outline),
          label: Text(t.watchAdForHint),
        ),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: buyWithCoins, child: Text(t.buyHintWithCoins(WalletController.hintPrice))),
      ],
    );
  }
}
