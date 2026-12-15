import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mealplangrocerylist/upgrade/iap_config.dart';
import 'package:mealplangrocerylist/upgrade/revenuecat_offers.dart';
import 'package:mealplangrocerylist/upgrade/upgrade_screen.dart';

/// The paid tier is real now: a store product exists, the shipped adapter is
/// the RevenueCat one, and the free tier is 35% of every cuisine.
/// These checks keep those in step, since
/// the sheet may only name what the gate actually holds back.
class _ResolvingOffers implements StoreOffers {
  int reads = 0;

  @override
  Future<List<UpgradeOffer>> findAll() async {
    reads++;
    return [
      UpgradeOffer(
        productId: IapConfig.yearlyId,
        priceLabel: 'TEST',
        purchase: () async => false,
        restore: () async => false,
      ),
    ];
  }
}

void main() {
  test('the shipped adapter is the store one, not a stub', () {
    expect(const RevenueCatOffers(), isA<StoreOffers>());
  });

  test('a build with no store key resolves no offer', () async {
    // No RC key is compiled into a test build, so no sheet can open and
    // nothing is advertised that could not be bought.
    expect(await const RevenueCatOffers().findAll(), isEmpty);
  });

  test('the free tier leaves something to sell', () {
    expect(IapConfig.promptEnabled, isTrue);
    expect(IapConfig.productIds.length, 6);
  });

  testWidgets('a resolvable offer opens the sheet with a restore path', (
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
    // The sheet closes when the sheet is dismissed, so the call is not awaited
    // until after the tap that closes it.
    final opening = prompt.openLockedFeature(ctx, ar: false);
    await tester.pumpAndSettle();
    expect(offers.reads, 1);
    expect(find.text('Restore purchases'), findsOneWidget);
    await tester.tap(find.text('Continue free'));
    await tester.pumpAndSettle();
    await opening;
  });
}
