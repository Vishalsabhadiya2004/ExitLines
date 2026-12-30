import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/game_palette.dart';
import '../../core/widgets/paper_card.dart';
import '../wallet/wallet_bar.dart';
import 'free_hint_options.dart';
import 'store_controller.dart';

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(storeProvider.notifier).sync(); // it may have been offline before
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final store = ref.watch(storeProvider);
    ref.listen(storeProvider.select((s) => s.notice), (_, notice) {
      if (notice == null) return;
      final message = switch (notice.event) {
        StoreEvent.delivered => t.purchaseDone,
        StoreEvent.pending => t.purchasePending,
        StoreEvent.failed => t.purchaseFailed,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(t.shop, style: text.headlineSmall),
        backgroundColor: Colors.transparent,
        actions: const [WalletBar(showBricks: true)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(t.freeHint, style: text.titleMedium),
          const SizedBox(height: 12),
          const FreeHintOptions(),
          const SizedBox(height: 28),
          Text(t.hintPacks, style: text.titleMedium),
          const SizedBox(height: 12),
          if (!store.available)
            Text(t.storeUnavailable, style: text.bodyMedium)
          else ...[
            for (final item in [StoreItem.hints5, StoreItem.hints12, StoreItem.hints35])
              if (store.products[item] case final details?)
                _Product(
                  title: t.hintCount(item.hints),
                  subtitle: t.pricePerHint(_perHint(details, item.hints)),
                  badge: item == StoreItem.hints12 ? t.bestValue : null,
                  details: details,
                  onBuy: () => ref.read(storeProvider.notifier).buy(item),
                ),
            if (store.products[StoreItem.starter] case final details? when !store.starterOwned)
              _Product(
                title: t.starterPack,
                subtitle: t.starterInfo,
                details: details,
                onBuy: () => ref.read(storeProvider.notifier).buy(StoreItem.starter),
              ),
            if (store.products[StoreItem.pass] case final details?)
              _Product(
                title: t.passName,
                subtitle: '${t.passInfo}\n${t.passTerms}',
                details: details,
                price: t.pricePerMonth(details.price),
                owned: ref.watch(passActiveProvider) ? t.passActive : null,
                onBuy: () => ref.read(storeProvider.notifier).buy(StoreItem.pass),
              ),
            TextButton(onPressed: ref.read(storeProvider.notifier).restore, child: Text(t.restorePurchases)),
          ],
        ],
      ),
    );
  }

  static String _perHint(ProductDetails details, int hints) =>
      '${details.currencySymbol}${(details.rawPrice / hints).toStringAsFixed(1)}';
}

class _Product extends StatelessWidget {
  const _Product({
    required this.title,
    required this.subtitle,
    required this.details,
    required this.onBuy,
    this.badge,
    this.owned,
    this.price,
  });

  final String title;
  final String subtitle;
  final ProductDetails details;
  final VoidCallback onBuy;
  final String? badge;
  final String? owned;

  /// Shown instead of the store's plain price.
  final String? price;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PaperCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: text.titleMedium),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Text(badge!, style: text.bodyMedium?.copyWith(color: context.palette.accent)),
                      ],
                    ],
                  ),
                  Text(subtitle, style: text.bodyMedium),
                ],
              ),
            ),
            if (owned != null)
              Text(owned!, style: text.titleMedium)
            else
              FilledButton(onPressed: onBuy, child: Text(price ?? details.price)),
          ],
        ),
      ),
    );
  }
}
