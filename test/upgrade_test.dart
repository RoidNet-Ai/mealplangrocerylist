import 'dart:io';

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

UpgradeOffer _offer() => UpgradeOffer(
  productId: IapConfig.lifetimeId,
  priceLabel: 'TEST',
  purchase: () async => false,
  restore: () async => false,
);

void main() {
  // The prompt has one way in: a tap on something the free tier holds back.
  // Onboarding never advertises the tier, and with no price from the store the
  // sheet cannot draw at all.
  test('onboarding still does not advertise the paid tier', () {
    final wizard = File('lib/features/plan/wizard_page.dart')
        .readAsStringSync();
    expect(wizard.contains('finishOnboarding'), isFalse);
    expect(wizard.contains('openLockedFeature'), isFalse);
  });

  testWidgets('a locked tap with no store price draws nothing', (tester) async {
    final offers = TestOffers(null);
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
    await prompt.openLockedFeature(ctx, ar: false);
    await tester.pumpAndSettle();
    expect(offers.reads, 1);
    expect(find.text('Continue free'), findsNothing);
  });

  testWidgets('a locked tap with a price opens the sheet, restore included', (
    tester,
  ) async {
    final offers = TestOffers(_offer());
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
    final opening = prompt.openLockedFeature(ctx, ar: false);
    await tester.pumpAndSettle();
    expect(find.text('Unlock TEST'), findsOneWidget);
    expect(find.text('Restore purchases'), findsOneWidget);
    await tester.tap(find.text('Continue free'));
    await tester.pumpAndSettle();
    await opening;
    expect(find.text('Continue free'), findsNothing);
  });
}
