import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'ads_init.dart';

/// Rewarded and interstitial ads, loaded on demand.
///
/// Rewarded: watching one unlocks a single locked recipe permanently
/// (the caller persists the unlock only on a real reward callback).
/// Interstitial: shown at natural breaks only, at most once every
/// [interstitialInterval], never to subscribers (callers check).
abstract final class FullScreenAds {
  static const Duration interstitialInterval = Duration(seconds: 120);
  static DateTime? _lastInterstitialAt;

  static AdRequest get _request => AdRequest(
    nonPersonalizedAds: AdConfig.nonPersonalized ? true : null,
  );

  /// Shows a rewarded ad. Returns true only when the reward was earned.
  static Future<bool> showRewarded() async {
    if (!AdConfig.isConfigured) return false;
    await AdsInit.whenReady().timeout(
      const Duration(seconds: 10),
      onTimeout: () {},
    );
    if (!AdsInit.adsReady.value) return false;
    final completer = Completer<bool>();
    var earned = false;
    RewardedAd.load(
      adUnitId: AdConfig.rewardedUnitId,
      request: _request,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!completer.isCompleted) completer.complete(earned);
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!completer.isCompleted) completer.complete(false);
            },
          );
          ad.show(
            onUserEarnedReward: (ad, reward) {
              earned = true;
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('rewarded failed to load: $error');
          if (!completer.isCompleted) completer.complete(false);
        },
      ),
    );
    return completer.future.timeout(
      const Duration(minutes: 3),
      onTimeout: () => earned,
    );
  }

  /// Shows an interstitial if the interval allows. Fire-and-forget;
  /// failures are silent and never block the user flow.
  static Future<void> maybeShowInterstitial() async {
    if (!AdConfig.isConfigured || !AdsInit.adsReady.value) return;
    final now = DateTime.now();
    if (_lastInterstitialAt != null &&
        now.difference(_lastInterstitialAt!) < interstitialInterval) {
      return;
    }
    _lastInterstitialAt = now;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialUnitId,
      request: _request,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
            onAdFailedToShowFullScreenContent: (ad, error) => ad.dispose(),
          );
          ad.show();
        },
        onAdFailedToLoad: (error) =>
            debugPrint('interstitial failed to load: $error'),
      ),
    );
  }
}
