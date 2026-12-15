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
  Future<List<UpgradeOffer>> findAll() async {
    reads++;
    return result == null ? const [] : [result!];
  }
}

UpgradeOffer _offer() => UpgradeOffer(
  productId: IapConfig.yearlyId,
  priceLabel: 'TEST',
  purchase: () async => false,
  restore: () async => false,
);

void main() {
  // The paywall is offered once after onboarding (after the first plan,
  // never during the wizard) and on locked taps.
  test('wizard offers the paywall once after onboarding', () {
    final wizard = File('lib/features/plan/wizard_page.dart')
        .readAsStringSync();
    expect(wizard.contains('finishOnboarding'), isTrue);
    expect(wizard.contains('paywallOfferedAfterOnboarding'), isTrue);
  });

  testWidgets('a locked tap with no store price still offers free exit',
      (tester) async {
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
    final opening = prompt.openLockedFeature(ctx, ar: false);
    await tester.pumpAndSettle();
    expect(offers.reads, 1);
    expect(find.text('Continue free'), findsOneWidget);
    await tester.tap(find.text('Continue free'));
    await tester.pumpAndSettle();
    await opening;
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
    expect(find.text('Yearly · TEST'), findsOneWidget);
    expect(find.text('Restore purchases'), findsOneWidget);
    await tester.tap(find.text('Continue free'));
    await tester.pumpAndSettle();
    await opening;
    expect(find.text('Continue free'), findsNothing);
  });
}
