import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../upgrade/pro_store.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// Rewarded, interstitial and app-open ads.
///
/// Policy shape, deliberately conservative:
/// - Subscribers never see any of them (checked here, not only by callers).
/// - Interstitials only at natural breaks the caller names, at most once
///   every [interstitialInterval].
/// - App-open only when returning from the background (never on a cold
///   start, so never over onboarding or the first paywall), at most once
///   every [appOpenInterval], never while the paywall is open, never on top
///   of another full-screen ad, and not within [fullScreenCooldown] of one
///   being dismissed. Loaded app-open ads expire after four hours, per
///   Google's rule, and are then discarded and reloaded.
/// - Rewarded only from an explicit user tap, for a real unlock.
abstract final class FullScreenAds {
  static const Duration interstitialInterval = Duration(seconds: 150);
  static const Duration appOpenInterval = Duration(minutes: 15);
  static const Duration fullScreenCooldown = Duration(seconds: 30);
  static const Duration _appOpenExpiry = Duration(hours: 4);

  static DateTime? _lastInterstitialAt;
  static DateTime? _lastAppOpenAt;
  static DateTime? _lastFullScreenDismissedAt;
  static bool _fullScreenShowing = false;

  /// While the paywall sheet is open, app-open stays away from it.
  static int paywallOpenCount = 0;

  static bool get _allowed =>
      AdConfig.isConfigured &&
      AdsInit.adsReady.value &&
      !ProStore.instance.pro;

  static AdRequest get _request => AdRequest(
    nonPersonalizedAds: AdConfig.nonPersonalized ? true : null,
  );

  static void _dismissed() {
    _fullScreenShowing = false;
    _lastFullScreenDismissedAt = DateTime.now();
  }

  /// Shows a rewarded ad. Returns true only when the reward was earned.
  static Future<bool> showRewarded() async {
    if (!AdConfig.isConfigured || ProStore.instance.pro) return false;
    await AdsInit.whenReady().timeout(
      const Duration(seconds: 10),
      onTimeout: () {},
    );
    if (!AdsInit.adsReady.value || _fullScreenShowing) return false;
    final completer = Completer<bool>();
    var earned = false;
    RewardedAd.load(
      adUnitId: AdConfig.rewardedUnitId,
      request: _request,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('${AdsInit.logTag}: rewarded loaded');
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (_) => _fullScreenShowing = true,
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _dismissed();
              if (!completer.isCompleted) completer.complete(earned);
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _dismissed();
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
          debugPrint('${AdsInit.logTag}: rewarded failed to load: $error');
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
    if (!_allowed || _fullScreenShowing) return;
    final now = DateTime.now();
    if (_lastInterstitialAt != null &&
        now.difference(_lastInterstitialAt!) < interstitialInterval) {
      return;
    }
    if (_lastFullScreenDismissedAt != null &&
        now.difference(_lastFullScreenDismissedAt!) < fullScreenCooldown) {
      return;
    }
    _lastInterstitialAt = now;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialUnitId,
      request: _request,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('${AdsInit.logTag}: interstitial loaded');
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (_) => _fullScreenShowing = true,
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _dismissed();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _dismissed();
            },
          );
          ad.show();
        },
        onAdFailedToLoad: (error) =>
            debugPrint('${AdsInit.logTag}: interstitial failed: $error'),
      ),
    );
  }

  // --- App open -----------------------------------------------------------

  static AppOpenAd? _appOpenAd;
  static DateTime? _appOpenLoadedAt;
  static bool _appOpenLoading = false;

  static void preloadAppOpen() {
    if (!_allowed || _appOpenAd != null || _appOpenLoading) return;
    _appOpenLoading = true;
    AppOpenAd.load(
      adUnitId: AdConfig.appOpenUnitId,
      request: _request,
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenLoading = false;
          _appOpenAd = ad;
          _appOpenLoadedAt = DateTime.now();
          debugPrint('${AdsInit.logTag}: app-open loaded');
        },
        onAdFailedToLoad: (error) {
          _appOpenLoading = false;
          debugPrint('${AdsInit.logTag}: app-open failed: $error');
        },
      ),
    );
  }

  /// Called only on a genuine return from the background. Every guard that
  /// policy or courtesy needs lives here so no caller can skip one.
  static void maybeShowAppOpenOnResume() {
    if (!_allowed || _fullScreenShowing || paywallOpenCount > 0) return;
    final now = DateTime.now();
    if (_lastAppOpenAt != null &&
        now.difference(_lastAppOpenAt!) < appOpenInterval) {
      return;
    }
    if (_lastFullScreenDismissedAt != null &&
        now.difference(_lastFullScreenDismissedAt!) < fullScreenCooldown) {
      return;
    }
    final ad = _appOpenAd;
    if (ad == null) {
      preloadAppOpen();
      return;
    }
    if (_appOpenLoadedAt != null &&
        now.difference(_appOpenLoadedAt!) > _appOpenExpiry) {
      ad.dispose();
      _appOpenAd = null;
      _appOpenLoadedAt = null;
      preloadAppOpen();
      return;
    }
    _appOpenAd = null;
    _appOpenLoadedAt = null;
    _lastAppOpenAt = now;
    debugPrint('${AdsInit.logTag}: app-open showing');
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _fullScreenShowing = true,
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _dismissed();
        preloadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _dismissed();
        preloadAppOpen();
      },
    );
    ad.show();
  }
}

/// Watches the app lifecycle for app-open ads.
///
/// A cold start is not a resume: the first [AppLifecycleState.resumed] after
/// launch is ignored, and a resume only counts after the app has really been
/// in the background for a few seconds (a quick app-switch flicker, a system
/// dialog or the rewarded ad itself must not trigger it).
class AppOpenAdsObserver with WidgetsBindingObserver {
  AppOpenAdsObserver._();
  static final AppOpenAdsObserver instance = AppOpenAdsObserver._();

  DateTime? _backgroundedAt;
  bool _started = false;
  DateTime? _launchedAt;

  void start() {
    if (_started) return;
    _started = true;
    _launchedAt = DateTime.now();
    WidgetsBinding.instance.addObserver(this);
    AdsInit.whenReady().then((_) => FullScreenAds.preloadAppOpen());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        // The first three minutes belong to launch/onboarding: consent forms and
        // system dialogs pause the app there, and returning from one of
        // those is not a genuine return from the background.
        if (_launchedAt != null &&
            DateTime.now().difference(_launchedAt!) <
                const Duration(seconds: 180)) {
          return;
        }
        _backgroundedAt ??= DateTime.now();
      case AppLifecycleState.resumed:
        final since = _backgroundedAt;
        _backgroundedAt = null;
        if (since == null) return; // Cold start, not a return.
        if (DateTime.now().difference(since) <
            const Duration(seconds: 10)) {
          return;
        }
        FullScreenAds.maybeShowAppOpenOnResume();
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }
}
