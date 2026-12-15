import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../upgrade/pro_store.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// The app's banner, fully visible above the bottom buttons/bar.
///
/// Policy shape: it collapses to nothing until an ad has actually loaded
/// (no empty frame on no-fill), it is centred with clear space on every
/// side so a tap aimed at a button cannot land on the ad, and Pro removes
/// it immediately (it listens to [ProStore], so a purchase on the same
/// screen takes it away without a restart).
class BannerAdBar extends StatefulWidget {
  const BannerAdBar({super.key});

  @override
  State<BannerAdBar> createState() => _BannerAdBarState();
}

class _BannerAdBarState extends State<BannerAdBar> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  int _attempts = 0;
  Timer? _retry;

  void _onProChanged() {
    if (!mounted) return;
    if (ProStore.instance.pro) {
      _retry?.cancel();
      _ad?.dispose();
      _ad = null;
      _requested = false;
      setState(() => _loaded = false);
    } else if (!_loaded) {
      _requested = false;
      _attempts = 0;
      AdsInit.whenReady().then((_) {
        if (mounted) _load();
      });
    }
  }

  Future<void> _load() async {
    if (_requested || !mounted || kIsWeb) return;
    if (!AdConfig.isConfigured || ProStore.instance.pro) return;
    _requested = true;
    _attempts++;
    try {
      // A fixed 320x50 banner, not an anchored adaptive one. The adaptive
      // size comes from a platform call made before the request, and a
      // device run that drew no ad also logged nothing at all after ready:
      // exactly what a call that hangs or throws there looks like from the
      // outside. A fixed size has nothing to hang on.
      const chosen = AdSize.banner;
      final ad = BannerAd(
        adUnitId: AdConfig.bannerUnitId,
        size: chosen,
        request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            debugPrint(
              '${AdsInit.logTag}: banner loaded '
              '${_ad?.size.width}x${_ad?.size.height}',
            );
            if (mounted) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint(
              '${AdsInit.logTag}: banner ${error.code} ${error.message}',
            );
            ad.dispose();
            if (_ad == ad) _ad = null;
            _requested = false;
            // No-fill collapses to nothing; a couple of spaced retries so
            // a transient no-fill does not silence the banner all session.
            if (mounted && _attempts < 3 && !ProStore.instance.pro) {
              _retry?.cancel();
              _retry = Timer(const Duration(seconds: 30), () {
                if (mounted) _load();
              });
            }
          },
        ),
      );
      _ad = ad;
      debugPrint(
        '${AdsInit.logTag}: banner requesting ${AdConfig.bannerUnitId}',
      );
      await ad.load();
    } catch (e) {
      debugPrint('${AdsInit.logTag}: banner load threw $e');
      _requested = false;
    }
  }

  @override
  void dispose() {
    _retry?.cancel();
    ProStore.instance.removeListener(_onProChanged);
    _ad?.dispose();
    super.dispose();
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
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null || ProStore.instance.pro) {
      return const SizedBox.shrink();
    }
    // Fully above the bottom buttons/bar wherever it is placed, centred,
    // with clear space on every side (8dp) so no tap can stray onto it.
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Center(
          heightFactor: 1,
          child: SizedBox(
            width: ad.size.width.toDouble(),
            height: ad.size.height.toDouble(),
            child: AdWidget(ad: ad),
          ),
        ),
      ),
    );
  }
}
