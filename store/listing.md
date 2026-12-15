# Meal Planner & Grocery List: listing copy, and where every field lives

Written 14 Dec 2026. The copy itself lives in `fastlane/metadata/`, one file per field, and that is the only copy in this repo. This sheet maps each field to its file and records the console answers. If a value here disagrees with a file under `fastlane/metadata/`, the file is right and this sheet is stale.

Default language on both stores: English (United States). Arabic is an additional language with a full listing of its own, not a translation stub.

## Google Play

| Field | Value | Characters |
| --- | --- | --- |
| App name, en-US (limit 30) | `Meal Planner & Grocery List` | 27 / 30 |
| Short description, en-US (limit 80) | `Meal Planner for family dinners: scale portions and shop from one grocery list.` | 79 / 80 |
| Full description, en-US (limit 4,000) | `fastlane/metadata/android/en-US/full_description.txt` | 3543 / 4,000 |
| App name, ar (limit 30) | `خطة الوجبات وقائمة التسوق` | 25 / 30 |
| Short description, ar (limit 80) | `خطة الوجبات وقائمة التسوق: رتّب عشاء الأسبوع واضبط المقادير لعدد الأشخاص.` | 73 / 80 |
| Full description, ar (limit 4,000) | `fastlane/metadata/android/ar/full_description.txt` | 2755 / 4,000 |
| Category | Lifestyle |  |
| Contains ads | yes. Every ad answer on both stores is the ads-on set (see `docs/store/store-forms.md`) |  |
| In-app purchases | **no**. No billing code in this app. |  |
| Privacy policy | https://roidnet-ai.github.io/roidnet-dashboard/legal/app-privacy.html |  |
| Terms of use | https://roidnet-ai.github.io/roidnet-dashboard/legal/app-terms.html |  |
| Support email | info@roidnet.com |  |

## App Store

| Field | en-US | ar-SA |
| --- | --- | --- |
| Name | `Meal Planner & Grocery List` (27 / 30) | `خطة الوجبات وقائمة التسوق` (25 / 30) |
| Subtitle | `Weekly dinners, one list` (24 / 30) | `عشاء الأسبوع وقائمة تسوق` (24 / 30) |
| Keywords | `recipes,shopping,family,cooking,menu,pantry,portions,leftovers,ingredients,levantine,gulf` (89 / 100 bytes) | `وصفات,طبخ,مقادير,مؤونة,أكلات,عائلة,مطبخ,حصص,بواقي` (90 / 100 bytes) |
| Description | `description.txt` (2305 / 4,000) | `description.txt` (1729 / 4,000) |

| App Store record | Value |
| --- | --- |
| Category | Lifestyle |
| Age rating | 4+ |
| Privacy policy URL | https://roidnet-ai.github.io/roidnet-dashboard/legal/app-privacy.html |
| Support URL | https://roidnet.com/ |
| Default language | English (United States) |

## Contact in the listing

- Privacy policy: https://roidnet-ai.github.io/roidnet-dashboard/legal/app-privacy.html (English and Arabic on one page, written for these ten apps).
- Terms of use: https://roidnet-ai.github.io/roidnet-dashboard/legal/app-terms.html (English and Arabic, same page pair).
- Support email: info@roidnet.com, the address the app itself shows in Settings.
- Support URL for the App Store record: https://roidnet.com/ (the company site, which carries the contact address).
- No phone number goes in any listing field. This app shows no phone number at all.

## Claims in this copy, and where each was checked

| Claim | Checked against |
| --- | --- |
| over 100 recipes | `assets/data/recipes_all.json` holds 105; the copy states a floor and the test checks the floor is below the bank |
| seven kitchens | the `cuisine` field across the 105 recipes: Levantine, Gulf, Egyptian, Turkish, North African, Iraqi, Yemeni |
| 18 substitution cards | `assets/data/pantry.json`, counted by `test/store_copy_counts_test.dart` |

## Language

The UI and the recipes are in English and Arabic.

## Ads

The app carries a live Google AdMob banner. The app id and the banner unit are in `lib/core/ads/ad_config.dart`, and the SDK starts on launch behind Google's UMP consent form. The Play "contains ads" answer and every data-safety and App Privacy answer about the advertising identifier are the ads-on set, recorded in `docs/store/store-forms.md`.
