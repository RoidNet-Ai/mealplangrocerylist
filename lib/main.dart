import 'dart:async';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/ads/ads_init.dart';
import 'core/ads/full_screen_ads.dart';
import 'data/repository.dart';
import 'data/storage.dart';
import 'upgrade/pro_store.dart';
import 'upgrade/revenuecat_offers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Capture builds only: the store set is taken in the language of the listing
  // it goes into, and this app keeps its own language setting rather than
  // following the device. A shipped build never reaches this.
  if (const bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode) {
    const captureLocale = String.fromEnvironment('CAPTURE_LOCALE', defaultValue: 'en');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', captureLocale);
  }
  final repo = await ContentRepository.load();
  final storage = await Storage.load();
  // Consent and the ads SDK run beside the first frame, never in front of it.
  // start() does not throw: a build that cannot initialise ads runs with them
  // off instead of taking the app down.
  unawaited(AdsInit.start());
  // App-open only on a genuine return from the background, never cold.
  AppOpenAdsObserver.instance.start();
  // The store is read beside the first frame: a slow or missing store never
  // holds the app back, and the free recipes keep working without one.
  unawaited(ProStore.instance.start());
  runApp(
    MealPlanApp(
      repo: repo,
      storage: storage,
      storeOffers: const RevenueCatOffers(),
    ),
  );
}
