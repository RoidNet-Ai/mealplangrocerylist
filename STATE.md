# Where this stopped

2026-12-14, mealplangrocerylist. Written so the next session resumes instead of
re-deriving.

## The library

105 recipes (was 103). The last two, both in the thinnest kitchens:

- `qima` - قيمة بالحمص, Iraqi beef and chickpea stew, 6 portions over two nights
- `kefta_tagine` - طاجين كفتة بالبيض, Maghrebi mince and egg tagine, 6 portions, one night

Ingredients used are already in `assets/data/ingredients.json`; no new ingredient
was added.

## What the count touched, and why it is now a floor

Adding two dishes moved the count in four places, because the copy was bound to
the data by tests: the paywall benefit (both languages), the store full
description (both locales), the wizard fixture (which built a five-night week
from Iraqi dishes and now needs seven), and the store art.

The decision taken with that: the copy states a floor, not an exact figure.

- paywall: "over 100 recipes" / "أكثر من ١٠٠ وصفة"
- store description: "over 100 original recipes" / "أكثر من ١٠٠ وصفة أصلية"
- feature graphic: "أكثر من ١٠٠ وصفة" (it always did)

So a future content pass moves no copy and no image. The claim is still checked:
`test/upgrade_claim_test.dart` and `test/store_copy_counts_test.dart` require the
floor to be stated as a floor, the two languages to state the same floor, and the
library to be above it.

## The art

`store/frames/{ar,en}/home.png` were re-rendered from the app after the content
pass, and `store/make_feature_graphic.py` rebuilt both graphics and rewrote
`store/art_manifest.txt`. The graphic's mock reads ١٠٥ وصفات.

## Frozen

No further content or app work until the freeze signal. When it comes: re-render
the final frames from the shipping path and report the art manifest sha256s.
