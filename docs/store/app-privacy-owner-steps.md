# App Store Connect owner steps for mealplangrocerylist 1.0 (build 5)

Apple submit attempt run 49683172120 (2026-12-16) was blocked by Apple with:
- STATE_ERROR.APP_DATA_USAGES_REQUIRED: published App Privacy answers needed.
- Compliance form SECURITYASF395E pending.
- Compliance form AIGENERATEFD1DE pending.
There is no public ASC API resource for appDataUsages or appComplianceForms
(probe run 49670378870 in budgetplanner: all 404 PATH_ERROR), so these three
forms can only be completed by the account owner in App Store Connect.
Everything else is ready and read-back verified: build 5 VALID attached
(ios-build 49679074215 macos-26, ios_publish 49682218463), version 1.0
PREPARE_FOR_SUBMISSION MANUAL, copyright 2026 RoidNet, availability 175/175,
screenshots 10/10 COMPLETE en/ar x iPhone 6.7/6.1/iPad, header+search placed
en/ar, descriptions carry Terms of Use (EULA) + Privacy Policy links, and the
6 products + subscription group are already added to review submission
727e6601-34c8-40f5-8d3f-9a717243c1e0 (READY_FOR_REVIEW). After the forms are
done, re-run asc_submit.yml mode=submit version=1.0; only the version item
remains. Google Play production 1.0.0 (5) was already sent for review
(play_production run 49649830584, read-back 49650252352).

## App Privacy answers (App Privacy section -> Get Started / Edit)
Privacy policy URL: https://roidnet.com/links/app-privacy.html
Data collection: Yes, data is collected (by Google AdMob ads and RevenueCat
purchases). Nothing is used to track the user across apps or websites.
Declare exactly:
- Identifiers -> Device ID: collected, NOT linked to identity, NOT tracking,
  purpose: Third-Party Advertising.
- Usage Data -> Advertising Data: collected, NOT linked, NOT tracking,
  purpose: Third-Party Advertising.
- Usage Data -> Product Interaction: collected, NOT linked, NOT tracking,
  purposes: Third-Party Advertising, Analytics.
- Diagnostics -> Crash Data + Performance Data: collected, NOT linked,
  NOT tracking, purposes: Third-Party Advertising, Analytics.
- Purchases -> Purchase History: collected, NOT linked, NOT tracking,
  purpose: App Functionality.
Everything else (contact info, location, health, financial info, contacts,
user content, browsing/search history, sensitive info): NOT collected.
Meal plans and grocery lists stay on the phone; there is no account.
Then Publish the answers.

## Compliance forms
- Security form (SECURITYASF395E): the app uses only standard HTTPS/TLS, no
  custom or non-exempt encryption (ITSAppUsesNonExemptEncryption = false),
  no account or passwords stored.
- AI-generated content form (AIGENERATEFD1DE): the app contains no
  AI-generated content shown to users and no generative AI feature; all
  recipes are fixed, reviewed text bundled with the app.
