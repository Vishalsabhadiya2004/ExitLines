import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'platform.dart';

final adsServiceProvider = Provider<AdsService>((ref) {
  final ads = AdsService()..start();
  ref.onDispose(ads.dispose);
  return ads;
});

/// Rewarded video ads ("watch an ad for a free hint"). One is always kept
/// loaded; a failed load is tried again after a growing pause.
///
/// The unit ids below are Google's public test ads, which always fill.
/// Before release, replace them with the ids from your AdMob account and put
/// your AdMob app id in AndroidManifest.xml and Info.plist.
class AdsService {
  static final _rewardedUnitId = Platform.isIOS
      ? 'ca-app-pub-3940256099942544/1712485313'
      : 'ca-app-pub-3940256099942544/5224354917';

  /// Google drops a loaded ad after an hour.
  static const _maxAge = Duration(minutes: 55);

  RewardedAd? _ad;
  bool _loading = false;
  bool _disposed = false;
  int _failures = 0;
  Timer? _timer;

  final _ready = ValueNotifier(false);

  /// Whether an ad can be shown right now.
  ValueListenable<bool> get ready => _ready;

  Future<void> start() async {
    if (!isPhone) return;
    try {
      await MobileAds.instance.initialize();
    } on Exception catch (error) {
      debugPrint('Ads did not start: $error');
    }
    preload();
  }

  void preload() {
    if (!isPhone || _disposed || _ad != null || _loading) return;
    _timer?.cancel();
    _loading = true;
    RewardedAd.load(
      adUnitId: _rewardedUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          if (_disposed) {
            ad.dispose();
            return;
          }
          _failures = 0;
          _setAd(ad);
          _timer = Timer(_maxAge, () {
            _ad?.dispose();
            _setAd(null);
            preload();
          });
        },
        onAdFailedToLoad: (_) {
          _loading = false;
          if (_disposed) return;
          _failures++;
          _timer = Timer(Duration(seconds: min(600, 15 << min(_failures, 6))), preload);
        },
      ),
    );
  }

  void _setAd(RewardedAd? ad) {
    _ad = ad;
    _ready.value = ad != null;
  }

  /// Shows an ad; completes with true if the player watched it to the end.
  Future<bool> showRewarded() {
    final ad = _ad;
    if (ad == null) return Future.value(false);
    _timer?.cancel();
    _setAd(null);
    final done = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        done.complete(earned);
        preload();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        done.complete(false);
        preload();
      },
    );
    ad.show(onUserEarnedReward: (_, _) => earned = true);
    return done.future;
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _ad?.dispose();
    _ready.dispose();
  }
}
