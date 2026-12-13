import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mealplangrocerylist/upgrade/iap_config.dart';
import 'package:mealplangrocerylist/upgrade/upgrade_screen.dart';

/// Nothing in this app is held back behind a payment and no store product
/// exists, so nothing may advertise a paid tier. Two ways in are closed:
/// onboarding does not call the prompt at all, and the flag stops the sheet
/// even if something calls it. The sheet code stays for the day both a product
/// and a gated feature exist.
///
/// A test that only checked "no sheet appeared" would pass for the wrong
/// reason, because NoStoreOffers returns null and the sheet never could. The
/// widget check below uses an offer that does resolve, so the lock under test
/// is the flag and not the empty store.
class _ResolvingOffers implements StoreOffers {
  int reads = 0;
  @override
  Future<UpgradeOffer?> find(String productId) async {
    reads++;
    return UpgradeOffer(
      productId: IapConfig.lifetimeId,
      priceLabel: 'TEST',
      purchase: () async => false,
      restore: () async => false,
    );
  }
}

void main() {
  test('the purchase prompt is off while no product exists', () {
    expect(IapConfig.promptEnabled, isFalse);
  });

  test('the shipped store adapter still resolves no offer', () {
    // If a real adapter lands, this line changes and the flag may be
    // reconsidered deliberately. Until then the two must agree, so neither can
    // be flipped on its own and start advertising a tier.
    final app = File('lib/app.dart').readAsStringSync();
    expect(
      app.contains('NoStoreOffers()'),
      isTrue,
      reason: 'app.dart no longer wires the stub adapter; revisit '
          'IapConfig.promptEnabled in the same change',
    );
  });

  test('finishing onboarding opens no purchase prompt', () {
    final wizard = File('lib/features/plan/wizard_page.dart').readAsStringSync();
    expect(
      wizard.contains('finishOnboarding'),
      isFalse,
      reason: 'the wizard advertises the paid tier again',
    );
    expect(wizard.contains('openLockedFeature'), isFalse);
  });

  testWidgets('even an offer that resolves shows nothing while the flag is off', (
    tester,
  ) async {
    final offers = _ResolvingOffers();
    final prompt = UpgradePrompt(offers);
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            ctx = context;
            return const Scaffold(body: Text('start'));
          },
        ),
      ),
    );
    await prompt.finishOnboarding(ctx, ar: false);
    await tester.pumpAndSettle();
    await prompt.openLockedFeature(ctx, ar: false);
    await tester.pumpAndSettle();
    expect(find.text(IapConfig.titleEn), findsNothing);
    expect(find.text(IapConfig.titleAr), findsNothing);
    expect(find.text(IapConfig.benefitEn), findsNothing);
    // Not even read from the store: the lock is checked before any lookup.
    expect(offers.reads, 0);
  });
}
