import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../../core/clock.dart';
import '../../core/providers.dart';
import '../../core/services/platform.dart';
import '../wallet/wallet_controller.dart';

/// What can be bought. Each [productId] must exist in Google Play Console
/// (and App Store Connect) with the price shown in the plan: ₹10, ₹20, ₹49, ₹10, ₹59/month.
enum StoreItem {
  hints5('hints_5', hints: 5),
  hints12('hints_12', hints: 12),
  hints35('hints_35', hints: 35),
  starter('starter_pack', hints: 10, coins: 500, consumable: false),
  pass('gaam_pass', consumable: false);

  const StoreItem(this.productId, {this.hints = 0, this.coins = 0, this.consumable = true});

  final String productId;
  final int hints;
  final int coins;
  final bool consumable;
}

enum StoreEvent { delivered, pending, failed }

/// Something to tell the player. Every notice is a new object, so the same event can be told twice.
class StoreNotice {
  StoreNotice(this.event);

  final StoreEvent event;
}

class StoreState {
  const StoreState({
    this.available = false,
    this.products = const {},
    this.starterOwned = false,
    this.passSeenDay = never,
    this.notice,
  });

  static const never = -1000;

  /// Whether the Play Store answered and has our products.
  final bool available;
  final Map<StoreItem, ProductDetails> products;
  final bool starterOwned;

  /// Last day the store confirmed an active Gaam Pass.
  final int passSeenDay;

  /// The latest news about a purchase.
  final StoreNotice? notice;

  StoreState copyWith({
    bool? available,
    Map<StoreItem, ProductDetails>? products,
    bool? starterOwned,
    int? passSeenDay,
    StoreNotice? notice,
  }) => StoreState(
    available: available ?? this.available,
    products: products ?? this.products,
    starterOwned: starterOwned ?? this.starterOwned,
    passSeenDay: passSeenDay ?? this.passSeenDay,
    notice: notice ?? this.notice,
  );
}

final storeProvider = NotifierProvider<StoreController, StoreState>(StoreController.new);

/// The pass keeps working offline for a little over a month after the store last
/// confirmed it. On Android it ends as soon as the store says it is over.
final passActiveProvider = Provider<bool>(
  (ref) => ref.watch(storeProvider).passSeenDay >= ref.watch(todayProvider) - 35,
);

/// Purchases through Google Play Billing / App Store.
///
/// Purchases are checked on the phone only. Before scaling up, verify them on a
/// server (Google Play Developer API) to stop tampered installs.
class StoreController extends Notifier<StoreState> {
  static const _starter = 'store.starterOwned';
  static const _pass = 'store.passSeenDay';
  static const _delivered = 'store.delivered';

  StreamSubscription<List<PurchaseDetails>>? _purchases;
  bool _syncing = false;

  @override
  StoreState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    if (isPhone) Future.microtask(sync);
    ref.onDispose(() => _purchases?.cancel());
    return StoreState(
      starterOwned: prefs.getBool(_starter) ?? false,
      passSeenDay: prefs.getInt(_pass) ?? StoreState.never,
    );
  }

  /// Loads the products if that has not worked yet, and catches up on purchases
  /// made earlier. Runs at start, when the app comes back and when the shop opens.
  Future<void> sync() async {
    if (!isPhone || _syncing) return;
    _syncing = true;
    try {
      final store = InAppPurchase.instance;
      _purchases ??= store.purchaseStream.listen(onPurchases);
      if (!await store.isAvailable()) return;
      final first = !state.available;
      if (first) await _loadProducts(store);
      if (Platform.isAndroid) {
        await _catchUpOnAndroid();
      } else if (first && state.available) {
        await store.restorePurchases();
      }
    } on Exception catch (error) {
      debugPrint('Store: $error'); // tried again on the next sync
    } finally {
      _syncing = false;
    }
  }

  Future<void> _loadProducts(InAppPurchase store) async {
    final response = await store.queryProductDetails({for (final item in StoreItem.values) item.productId});
    state = state.copyWith(
      available: response.productDetails.isNotEmpty,
      products: {
        for (final details in response.productDetails)
          StoreItem.values.firstWhere((i) => i.productId == details.id): details,
      },
    );
  }

  /// Delivers what was paid for but not handed over (the app closed too early),
  /// and ends a Gaam Pass that Google no longer lists.
  Future<void> _catchUpOnAndroid() async {
    final past = await InAppPurchase.instance
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (past.error != null) return;
    await onPurchases(past.pastPurchases);
    final hasPass = past.pastPurchases.any(
      (p) => p.productID == StoreItem.pass.productId && p.status == PurchaseStatus.purchased,
    );
    if (!hasPass && state.passSeenDay != StoreState.never) _setPassSeenDay(StoreState.never);
  }

  Future<void> buy(StoreItem item) async {
    final details = state.products[item];
    if (details == null) return;
    final param = PurchaseParam(productDetails: details);
    try {
      if (item.consumable) {
        // On Android the pack is used up only after its hints are saved, see onPurchases.
        await InAppPurchase.instance.buyConsumable(purchaseParam: param, autoConsume: !Platform.isAndroid);
      } else {
        await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      }
    } on Exception catch (error) {
      debugPrint('Store: $error');
      _tell(StoreEvent.failed);
    }
  }

  Future<void> restore() => Platform.isAndroid ? sync() : InAppPurchase.instance.restorePurchases();

  @visibleForTesting
  Future<void> onPurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      final item = StoreItem.values.where((i) => i.productId == purchase.productID).firstOrNull;
      switch (purchase.status) {
        case PurchaseStatus.purchased || PurchaseStatus.restored when item != null:
          await _deliver(item, purchase);
        case PurchaseStatus.pending:
          _tell(StoreEvent.pending);
        case PurchaseStatus.error:
          _tell(StoreEvent.failed);
        case _:
          break;
      }
    }
  }

  /// Hands over the goods first and only then tells the store, so closing the
  /// app halfway means it is tried again, never that the purchase is lost.
  Future<void> _deliver(StoreItem item, PurchaseDetails purchase) async {
    final isNew = switch (item) {
      StoreItem.pass => _setPassSeenDay(ref.today),
      StoreItem.starter => _deliverStarter(item),
      _ => await _deliverPack(item, purchase.verificationData.serverVerificationData),
    };
    if (isNew) _tell(StoreEvent.delivered);

    if (item.consumable && isPhone && Platform.isAndroid) {
      await InAppPurchase.instance.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().consumePurchase(
        purchase,
      );
    } else if (purchase.pendingCompletePurchase) {
      await InAppPurchase.instance.completePurchase(purchase);
    }
  }

  /// Saves the day; returns whether the pass was off before.
  bool _setPassSeenDay(int day) {
    final wasActive = ref.read(passActiveProvider);
    ref.read(sharedPreferencesProvider).setInt(_pass, day);
    state = state.copyWith(passSeenDay: day);
    return !wasActive;
  }

  bool _deliverStarter(StoreItem item) {
    if (state.starterOwned) return false; // restored on a phone that already has it
    ref.read(sharedPreferencesProvider).setBool(_starter, true);
    state = state.copyWith(starterOwned: true);
    ref.read(walletProvider.notifier).earn(coins: item.coins, hints: item.hints);
    return true;
  }

  /// The store may report one purchase several times; its [token] is delivered once.
  Future<bool> _deliverPack(StoreItem item, String token) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final done = prefs.getStringList(_delivered) ?? const [];
    if (done.contains(token)) return false;
    ref.read(walletProvider.notifier).earn(coins: item.coins, hints: item.hints);
    await prefs.setStringList(_delivered, [token, ...done.take(49)]);
    return true;
  }

  void _tell(StoreEvent event) => state = state.copyWith(notice: StoreNotice(event));
}
