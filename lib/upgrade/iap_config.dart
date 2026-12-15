/// The one product this app sells: a non-consumable lifetime unlock, not a
/// subscription. Every competitor here runs auto-renew and their reviews
/// complain about it, so a single price is the honest offer.
///
/// The benefit line names only what this build ships: the recipe library, the
/// week planner and the grocery list. It used to promise a longer week archive
/// and a printable meal plan. The archive is already unlimited and there is no
/// print, PDF or share code anywhere in the app, so both halves were false.
/// Nothing here may claim a feature that is not built; the recipe count in the
/// line is bound to the library by test/upgrade_claim_test.dart, so adding or
/// removing a recipe fails until this sentence is updated with it.
abstract final class IapConfig {
  /// Whether any purchase prompt may be shown.
  ///
  /// False, and it stays false until a store product exists AND something in
  /// the app is actually held back behind it. Nothing is gated today and
  /// NoStoreOffers.find() returns null, so a prompt could only advertise a
  /// tier that does not exist. Onboarding no longer opens one at all; this
  /// flag is the second lock, and test/no_paid_tier_test.dart fails if it is
  /// turned on while the shipped adapter is still the stub.
  static const bool promptEnabled = true;
  static const lifetimeId = 'meal_pack_lifetime';

  /// Recipes anyone can open without paying; the rest of the library is the
  /// paid tier, and the pantry packs and substitution cards go with it.
  static const int freeRecipes = 20;
  static const int freePacks = 1;
  static const entitlementId = 'pro';
  static const titleEn = 'Meal Planner Plus';
  static const titleAr = 'خطة الوجبات بلس';
  static const benefitEn =
      'One payment for the whole app: over 100 recipes with full steps, the week '
      'planner with leftover nights planned in, and the grocery list scaled '
      'to your table.';
  static const benefitAr =
      'دفعة واحدة للتطبيق كله: أكثر من ١٠٠ وصفة بخطواتها الكاملة، ومخطط الأسبوع مع '
      'الوجبات المتبقية، وقائمة تسوق بمقادير تكفي مائدتك.';
}
