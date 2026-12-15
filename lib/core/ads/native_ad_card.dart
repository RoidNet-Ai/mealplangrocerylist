import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../upgrade/pro_store.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// A clearly labelled native ad inside a list.
///
/// It never looks like a recipe card: it carries an "Ad"/"إعلان" label and
/// a distinct border. The creative itself is rendered by our own platform
/// factory ([factoryId]) — Android `MediaView` bound with
/// `NativeAdView.setMediaView` + `mediaContent`, iOS `MediaView` inside a
/// `NativeAdView` factory — never the plugin template and never an
/// ImageView for the main image/video asset (AdMob validator rule).
/// It collapses to nothing until an ad has actually loaded, and Pro
/// removes it immediately.
class NativeAdCard extends StatefulWidget {
  const NativeAdCard({super.key, required this.label});

  /// Localised "Ad" label shown above the creative.
  final String label;

  /// Registered in MainActivity (Android) and AppDelegate (iOS).
  static const String factoryId = 'mealplanNativeAd';

  @override
  State<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends State<NativeAdCard> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _requested = false;

  void _onProChanged() {
    if (!mounted) return;
    if (ProStore.instance.pro) {
      _ad?.dispose();
      _ad = null;
      _requested = false;
      setState(() => _loaded = false);
    } else if (!_loaded) {
      _requested = false;
      AdsInit.whenReady().then((_) {
        if (mounted) _load();
      });
    }
  }

  void _load() {
    if (_requested || !mounted || kIsWeb) return;
    if (!AdConfig.isConfigured || ProStore.instance.pro) return;
    _requested = true;
    final ad = NativeAd(
      adUnitId: AdConfig.nativeUnitId,
      factoryId: NativeAdCard.factoryId,
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          debugPrint('${AdsInit.logTag}: native loaded');
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint(
            '${AdsInit.logTag}: native ${error.code} ${error.message}',
          );
          ad.dispose();
          if (_ad == ad) _ad = null;
          _requested = false;
        },
      ),
    );
    _ad = ad;
    debugPrint('${AdsInit.logTag}: native requesting ${AdConfig.nativeUnitId}');
    ad.load();
  }

  @override
  void initState() {
    super.initState();
    ProStore.instance.addListener(_onProChanged);
    AdsInit.whenReady().then((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    ProStore.instance.removeListener(_onProChanged);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null || ProStore.instance.pro) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Padding(
      // Clear space from tappable list items above and below, so a tap
      // meant for a recipe can never land on the ad by accident.
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            // Room for the factory layout: headline/body, the MediaView
            // main asset, icon and call-to-action.
            SizedBox(height: 280, child: AdWidget(ad: ad)),
          ],
        ),
      ),
    );
  }
}
