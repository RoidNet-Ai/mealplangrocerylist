import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/ads/ads_init.dart';
import 'data/repository.dart';
import 'data/storage.dart';
import 'upgrade/pro_store.dart';
import 'upgrade/revenuecat_offers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await ContentRepository.load();
  final storage = await Storage.load();
  // Consent and the ads SDK run beside the first frame, never in front of it.
  // start() does not throw: a build that cannot initialise ads runs with them
  // off instead of taking the app down.
  unawaited(AdsInit.start());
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
