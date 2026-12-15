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
///   every [interstitialInterval], and only when one is already preloaded:
///   an ad that finishes loading after the break must never pop up over
///   whatever screen the user has moved on to.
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

  /// While the onboarding wizard is open, app-open stays away from it.
  static int onboardingOpenCount = 0;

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

  // --- Rewarded -----------------------------------------------------------
  // Preloaded so an explicit tap shows promptly; the entry point is always
  // a clear optional button, never forced and never click-bait.

  static RewardedAd? _rewardedAd;
  static bool _rewardedLoading = false;

  static void preloadRewarded() {
    if (!_allowed || _rewardedAd != null || _rewardedLoading) return;
    _rewardedLoading = true;
    RewardedAd.load(
      adUnitId: AdConfig.rewardedUnitId,
      request: _request,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedLoading = false;
          _rewardedAd = ad;
          debugPrint('${AdsInit.logTag}: rewarded loaded');
        },
        onAdFailedToLoad: (error) {
          _rewardedLoading = false;
          debugPrint('${AdsInit.logTag}: rewarded failed to load: $error');
        },
      ),
    );
  }

  /// Shows a rewarded ad. Returns true only when the reward was earned.
  /// Only ever called from an explicit user tap on the rewarded entry.
  static Future<bool> showRewarded() async {
    if (!AdConfig.isConfigured || ProStore.instance.pro) return false;
    await AdsInit.whenReady().timeout(
      const Duration(seconds: 10),
      onTimeout: () {},
    );
    if (!AdsInit.adsReady.value || _fullScreenShowing) return false;
    var ad = _rewardedAd;
    _rewardedAd = null;
    if (ad == null) {
      // Not preloaded (first tap before preload finished, or a no-fill):
      // load now while the user is explicitly waiting on the tap.
      final loaded = Completer<RewardedAd?>();
      RewardedAd.load(
        adUnitId: AdConfig.rewardedUnitId,
        request: _request,
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (a) {
            debugPrint('${AdsInit.logTag}: rewarded loaded');
            if (!loaded.isCompleted) loaded.complete(a);
          },
          onAdFailedToLoad: (error) {
            debugPrint('${AdsInit.logTag}: rewarded failed to load: $error');
            if (!loaded.isCompleted) loaded.complete(null);
          },
        ),
      );
      ad = await loaded.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () => null,
      );
      if (ad == null || _fullScreenShowing || ProStore.instance.pro) {
        ad?.dispose();
        preloadRewarded();
        return false;
      }
    }
    final completer = Completer<bool>();
    var earned = false;
    debugPrint('${AdsInit.logTag}: rewarded showing');
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _fullScreenShowing = true,
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _dismissed();
        preloadRewarded();
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _dismissed();
        preloadRewarded();
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    ad.show(
      onUserEarnedReward: (ad, reward) {
        earned = true;
      },
    );
    return completer.future.timeout(
      const Duration(minutes: 3),
      onTimeout: () => earned,
    );
  }

  // --- Interstitial -------------------------------------------------------
  // Preloaded, shown only at a natural break the caller names and only if
  // already loaded at that moment, at most once per [interstitialInterval]
  // and never within [fullScreenCooldown] of another full-screen ad, the
  // paywall or onboarding. Never on app open/exit or on every tap.

  static InterstitialAd? _interstitialAd;
  static bool _interstitialLoading = false;

  static void preloadInterstitial() {
    if (!_allowed || _interstitialAd != null || _interstitialLoading) return;
    _interstitialLoading = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialUnitId,
      request: _request,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialLoading = false;
          _interstitialAd = ad;
          debugPrint('${AdsInit.logTag}: interstitial loaded');
        },
        onAdFailedToLoad: (error) {
          _interstitialLoading = false;
          debugPrint('${AdsInit.logTag}: interstitial failed: $error');
        },
      ),
    );
  }

  /// Shows a preloaded interstitial if the caps allow. Fire-and-forget;
  /// failures are silent and never block the user flow.
  static Future<void> maybeShowInterstitial() async {
    if (!_allowed || _fullScreenShowing) return;
    if (paywallOpenCount > 0 || onboardingOpenCount > 0) return;
    final now = DateTime.now();
    if (_lastInterstitialAt != null &&
        now.difference(_lastInterstitialAt!) < interstitialInterval) {
      return;
    }
    if (_lastFullScreenDismissedAt != null &&
        now.difference(_lastFullScreenDismissedAt!) < fullScreenCooldown) {
      return;
    }
    final ad = _interstitialAd;
    if (ad == null) {
      preloadInterstitial();
      return;
    }
    _interstitialAd = null;
    _lastInterstitialAt = now;
    debugPrint('${AdsInit.logTag}: interstitial showing');
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _fullScreenShowing = true,
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _dismissed();
        preloadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _dismissed();
        preloadInterstitial();
      },
    );
    ad.show();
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
    if (!_allowed || _fullScreenShowing || paywallOpenCount > 0 ||
        onboardingOpenCount > 0) {
      return;
    }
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
    AdsInit.whenReady().then((_) {
      FullScreenAds.preloadAppOpen();
      FullScreenAds.preloadInterstitial();
      FullScreenAds.preloadRewarded();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        // The first minute belongs to launch: consent forms and system
        // dialogs pause the app there, and returning from one of those is
        // not a genuine return from the background. Onboarding/paywall
        // are guarded separately by their open counts.
        if (_launchedAt != null &&
            DateTime.now().difference(_launchedAt!) <
                const Duration(seconds: 60)) {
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
