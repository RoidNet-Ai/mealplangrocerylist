import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mealplangrocerylist/upgrade/iap_config.dart';
import 'package:mealplangrocerylist/upgrade/upgrade_screen.dart';

class TestOffers implements StoreOffers {
  TestOffers(this.result);
  final UpgradeOffer? result;
  int reads = 0;
  @override
  Future<UpgradeOffer?> find(String productId) async {
    expect(productId, IapConfig.lifetimeId);
    reads++;
    return result;
  }
}

void main() {
  // The prompt used to open on the last onboarding step. It does not any more,
  // and the flag keeps the sheet shut even when the store would resolve an
  // offer, so the outcome is the same whichever adapter is wired. The sheet
  // itself is still exercised: with the flag off it must not draw, and it must
  // not even ask the store.
  for (final available in [false, true]) {
    testWidgets('the purchase prompt stays shut; offer available=$available', (
      tester,
    ) async {
      final offers = TestOffers(
        available
            ? UpgradeOffer(
                productId: IapConfig.lifetimeId,
                priceLabel: 'TEST',
                purchase: () async => false,
                restore: () async => false,
              )
            : null,
      );
      final prompt = UpgradePrompt(offers);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => prompt.finishOnboarding(context, ar: false),
                child: const Text('Check item'),
              ),
            ),
          ),
        ),
      );
      expect(offers.reads, 0);
      await tester.tap(find.text('Check item'));
      await tester.pumpAndSettle();
      expect(find.text(IapConfig.titleEn), findsNothing);
      expect(find.text('Unlock TEST'), findsNothing);
      expect(find.text('Continue free'), findsNothing);
      expect(find.text('Check item'), findsOneWidget);
      expect(offers.reads, 0);
    });
  }
}
