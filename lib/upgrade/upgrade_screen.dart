import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/ads/full_screen_ads.dart';
import '../core/config/app_config.dart';
import 'iap_config.dart';
import 'pro_store.dart';

/// The store behind the paywall. It answers only with prices the store
/// itself formatted; the app never invents a price.
abstract interface class StoreOffers {
  Future<List<UpgradeOffer>> findAll();
}

class NoStoreOffers implements StoreOffers {
  const NoStoreOffers();
  @override
  Future<List<UpgradeOffer>> findAll() async => const [];
}

class UpgradeOffer {
  const UpgradeOffer({
    required this.productId,
    required this.priceLabel,
    required this.purchase,
    required this.restore,
  });
  final String productId;
  final String priceLabel;
  final Future<bool> Function() purchase;
  final Future<bool> Function() restore;
}

/// The paywall sheet and the ways it is reached: once after onboarding
/// (after the first plan, never during the wizard, never to a
/// subscriber), and whenever a locked item is tapped. A locked recipe
/// can also be opened by one rewarded ad.
class UpgradePrompt {
  UpgradePrompt(this.store);
  final StoreOffers store;
  bool _checking = false;

  Future<void> finishOnboarding(
    BuildContext context, {
    required bool ar,
  }) async {
    if (ProStore.instance.pro) return;
    // First paywall: regular plans. Closing it immediately shows the
    // discount offer (fleet rule); closing that goes home.
    await _show(context, ar: ar, discount: false);
    if (!context.mounted || ProStore.instance.pro) return;
    await _show(context, ar: ar, discount: true);
  }

  Future<void> openLockedFeature(
    BuildContext context, {
    required bool ar,
    Future<void> Function()? onRewardedUnlock,
  }) => _show(context, ar: ar, onRewardedUnlock: onRewardedUnlock);

  Future<void> _show(
    BuildContext context, {
    required bool ar,
    Future<void> Function()? onRewardedUnlock,
    bool? discount,
  }) async {
    if (!IapConfig.promptEnabled || ProStore.instance.pro) return;
    if (_checking) return;
    _checking = true;
    var offers = const <UpgradeOffer>[];
    try {
      offers = await store.findAll();
    } catch (_) {
      offers = const [];
    } finally {
      _checking = false;
    }
    if (!context.mounted) return;
    if (discount != null) {
      offers = offers
          .where(
            (o) =>
                discount ==
                (o.productId == IapConfig.yearlyDiscountId ||
                    o.productId == IapConfig.lifetimeDiscountId),
          )
          .toList();
    }
    FullScreenAds.paywallOpenCount++;
    try {
      await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
        builder: (context) => _UpgradeSheet(
          ar: ar,
          offers: offers,
          onRewardedUnlock: onRewardedUnlock,
          discount: discount ?? false,
        ),
      );
    } finally {
      FullScreenAds.paywallOpenCount--;
    }
  }
}

class _UpgradeSheet extends StatefulWidget {
  const _UpgradeSheet({
    required this.ar,
    required this.offers,
    this.onRewardedUnlock,
    this.discount = false,
  });
  final bool ar;
  final List<UpgradeOffer> offers;
  final Future<void> Function()? onRewardedUnlock;
  final bool discount;
  @override
  State<_UpgradeSheet> createState() => _UpgradeSheetState();
}

class _UpgradeSheetState extends State<_UpgradeSheet> {
  bool busy = false;
  bool failed = false;
  String t(String en, String ar) => widget.ar ? ar : en;

  String _label(String productId) => switch (productId) {
    IapConfig.weeklyId => t('Weekly', 'أسبوعي'),
    IapConfig.monthlyId => t('Monthly', 'شهري'),
    IapConfig.yearlyId => t('Yearly', 'سنوي'),
    IapConfig.yearlyDiscountId => t('Yearly offer', 'عرض سنوي'),
    IapConfig.lifetimeId => t('Lifetime', 'مدى الحياة'),
    IapConfig.lifetimeDiscountId => t('Lifetime offer', 'عرض مدى الحياة'),
    _ => productId,
  };

  Future<void> action(Future<bool> Function() invoke) async {
    setState(() {
      busy = true;
      failed = false;
    });
    var done = false;
    try {
      done = await invoke();
    } catch (_) {
      /* Show retryable in-app state. */
    }
    if (!mounted) return;
    if (done) {
      Navigator.pop(context);
    } else {
      setState(() {
        busy = false;
        failed = true;
      });
    }
  }

  Future<void> _rewarded() async {
    setState(() {
      busy = true;
      failed = false;
    });
    final earned = await FullScreenAds.showRewarded();
    if (!mounted) return;
    if (earned && widget.onRewardedUnlock != null) {
      await widget.onRewardedUnlock!();
      if (mounted) Navigator.pop(context);
    } else {
      setState(() {
        busy = false;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.discount
                ? t('Special offer', 'عرض خاص')
                : t(IapConfig.titleEn, IapConfig.titleAr),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(t(IapConfig.benefitEn, IapConfig.benefitAr)),
          const SizedBox(height: 16),
          if (widget.offers.isEmpty)
            Text(
              t(
                'Plans are unavailable right now. You can continue for free '
                    'and try again later.',
                'الخطط غير متاحة الآن. يمكنك المتابعة مجانًا والمحاولة لاحقًا.',
              ),
            ),
          for (final offer in widget.offers) ...[
            FilledButton(
              onPressed: busy ? null : () => action(offer.purchase),
              child: Text('${_label(offer.productId)} · ${offer.priceLabel}'),
            ),
            const SizedBox(height: 8),
          ],
          if (widget.onRewardedUnlock != null) ...[
            OutlinedButton.icon(
              icon: const Icon(Icons.ondemand_video_outlined),
              onPressed: busy ? null : _rewarded,
              label: Text(
                t(
                  'Watch an ad to open this recipe',
                  'شاهد إعلانًا لفتح هذه الوصفة',
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (widget.offers.isNotEmpty)
            TextButton(
              onPressed: busy
                  ? null
                  : () => action(widget.offers.first.restore),
              child: Text(t('Restore purchases', 'استعادة المشتريات')),
            ),
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: Text(t('Continue free', 'تابع مجانًا')),
          ),
          if (failed)
            Text(
              t(
                'Nothing was unlocked. You can retry or continue for free.',
                'لم تُفتح المزايا. يمكنك المحاولة مجددًا أو المتابعة مجانًا.',
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton(
                onPressed: () => launchUrl(
                  Uri.parse(AppConfig.privacyPolicyUrl),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text(t('Privacy Policy', 'سياسة الخصوصية')),
              ),
              TextButton(
                onPressed: () => launchUrl(
                  Uri.parse(AppConfig.termsOfUseUrl),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text(t('Terms of Use (EULA)', 'شروط الاستخدام (EULA)')),
              ),
            ],
          ),
          Text(
            t(
              'Subscriptions renew automatically until cancelled in your '
                  'store account. Lifetime is a one-time payment.',
              'تتجدد الاشتراكات تلقائيًا حتى الإلغاء من حساب المتجر. '
                  'مدى الحياة دفعة واحدة.',
            ),
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
