package com.roidnet.mealplangrocerylist

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Own native factory (MediaView for the main asset), id must match
        // NativeAdCard.factoryId in Dart.
        GoogleMobileAdsPlugin.registerNativeAdFactory(
            flutterEngine,
            "mealplanNativeAd",
            MealPlanNativeAdFactory(this),
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(
            flutterEngine,
            "mealplanNativeAd",
        )
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
