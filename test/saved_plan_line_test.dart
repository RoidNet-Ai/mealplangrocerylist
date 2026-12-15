import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A saved plan card used to say its date and three dish names. That does not
/// tell you whether the week is a small shop or a big one, so the card now
/// carries the size of its basket.
void main() {
  const s = S('ar');

  test('the basket line agrees with its number', () {
    expect(s.basketLine(1), 'صنف واحد للتسوق');
    expect(s.basketLine(2), 'صنفان للتسوق');
    expect(s.basketLine(3), '3 أصناف للتسوق');
    expect(s.basketLine(11), '11 صنفًا للتسوق');
    expect(s.basketLine(26), '26 صنفًا للتسوق');
  });

  testWidgets('a saved plan card shows the size of its basket', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar', 'paywall_after_onboarding': true});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('خطّط وجبات الأسبوع'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('جهّز خطة الأسبوع'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('خطط محفوظة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('للتسوق'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
