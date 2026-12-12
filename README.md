# Meal Planner & Grocery List (`com.roidnet.mealplan.grocerylist`)

Pick how many people and how many nights, choose your pantry, and get the
week's dinners plus one grocery list scaled to your table. Leftover nights are
planned in: a pot that feeds two nights is cooked once and counted twice.

- Flutter, Material 3, EN + AR with full RTL.
- 36 original recipes written for this app (26 Levantine, 10 Gulf), 249 steps,
  every one bilingual, beginner-level method, tips and leftover notes.
- Levantine and Gulf pantry packs, plus 18 substitution cards (no tahini, no
  sumac, no loomi, no ghee, stretching meat stews, and more).
- Local storage only: no account, no bank or health connection, no network
  calls. Plans, ticks and favourites live in `shared_preferences`.
- No ads SDK and no Firebase in this build (no AdMob app IDs exist for the
  package yet; shipping test IDs in a release path is not allowed).

## Structure

```
lib/
  core/config/app_config.dart   identity, links, support
  core/strings.dart             every UI string, EN + AR
  core/theme.dart               warm kitchen palette, light and dark
  data/models.dart              recipe, ingredient, pantry pack, substitution
  data/repository.dart          loads assets/data once
  data/planner.dart             plan builder, scaling, grocery aggregation
  data/storage.dart             local persistence
  features/home                 home, saved plans
  features/plan                 wizard, week plan, grocery list
  features/recipes              library and recipe detail
  features/pantry               pantry packs and substitution cards
  features/settings             language, links, disclaimer
assets/data/                    recipes_all.json, ingredients.json, pantry.json
```

## Gates

```
flutter analyze      # 0 issues
flutter test         # 13 tests: content integrity, planning, scaling, merging
```

Content rules: every recipe is original to this app, quantities are written for
the base serving count printed on each recipe and scale from there, and no recipe claims health or
nutritional benefits. The in-app disclaimer states the app is not medical,
nutritional or dietary advice and does not check allergies.

## Food safety sources

- https://www.foodsafety.gov/food-safety-charts/safe-minimum-internal-temperatures
- https://www.fda.gov/food/buy-store-serve-safe-food/safe-food-handling
- https://www.food.gov.uk/studentfood

Recipe methods were edited for safety and have not been kitchen-tested.

## Optional upgrade (staged, disabled)

A bilingual, dismissible upgrade sheet is staged as the final step of first-time setup, before entering the first generated list. It never interrupts normal checklist use, launch, or resume. The locked-feature entry point is reserved for actual paid features; none are currently displayed. The production `NoStoreOffers` provider returns no listing, so this version offers no purchase, exposes no price, and keeps the whole existing flow free. The proposed product is a one-time, non-consumable unlock; its ID is in `lib/upgrade/iap_config.dart`. Before enabling an actual adapter, implement the proposed paid features, configure matching products and entitlements in both stores and the billing service, and test purchase and restore in their sandboxes.
