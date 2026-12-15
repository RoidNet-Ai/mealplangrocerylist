import 'iap_config.dart';
import 'pro_store.dart';
import 'upgrade_screen.dart';

/// The real store behind [StoreOffers]. It answers only with prices the
/// store itself formatted, for the six matched product ids.
class RevenueCatOffers implements StoreOffers {
  const RevenueCatOffers();

  @override
  Future<List<UpgradeOffer>> findAll() async {
    final store = ProStore.instance;
    if (!store.configured) return const [];
    final offers = <UpgradeOffer>[];
    for (final productId in IapConfig.productIds) {
      final price = await store.priceFor(productId);
      if (price == null || price.trim().isEmpty) continue;
      offers.add(
        UpgradeOffer(
          productId: productId,
          priceLabel: price,
          purchase: () async =>
              await store.buy(productId) == PurchaseOutcome.success,
          restore: () => store.restore(),
        ),
      );
    }
    return offers;
  }
}
