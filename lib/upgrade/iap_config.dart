/// The products this app sells, matched across code, Google Play, Apple
/// and RevenueCat: four subscriptions and two lifetime unlocks, the fleet
/// pattern. Prices live in the stores (one USD base price each, set from
/// the competitor study in store/pricing.md); the app only ever shows the
/// store's own formatted price.
///
/// The benefit line names only what this build ships: the recipe library,
/// the week planner and the grocery list. Nothing here may claim a feature
/// that is not built; the recipe count in the line is bound to the library
/// by test/upgrade_claim_test.dart.
abstract final class IapConfig {
  static const bool promptEnabled = true;

  static const weeklyId = 'pro_weekly';
  static const monthlyId = 'pro_monthly';
  static const yearlyId = 'pro_yearly';
  static const yearlyDiscountId = 'pro_yrdisc';
  static const lifetimeId = 'pro_lifetime';
  static const lifetimeDiscountId = 'pro_lifetime_discount';

  /// Every product id, in paywall order.
  static const productIds = <String>[
    weeklyId,
    monthlyId,
    yearlyId,
    yearlyDiscountId,
    lifetimeId,
    lifetimeDiscountId,
  ];

  static const entitlementId = 'pro';
  static const titleEn = 'Meal Planner Plus';
  static const titleAr = 'خطة الوجبات بلس';
  static const benefitEn =
      'The whole app: over 100 recipes with full steps, the week '
      'planner with leftover nights planned in, and the grocery list scaled '
      'to your table.';
  static const benefitAr =
      'التطبيق كله: أكثر من ١٠٠ وصفة بخطواتها الكاملة، ومخطط الأسبوع مع '
      'الوجبات المتبقية، وقائمة تسوق بمقادير تكفي مائدتك.';
}
