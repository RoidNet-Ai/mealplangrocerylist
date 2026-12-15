import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mealime's reviewers: "you can't remove ingredients and have it calculate
/// for you". A shopper who already has cumin, or whose family will not eat it,
/// takes it off the list — and can put it back without rebuilding the week.
void main() {
  testWidgets('an ingredient can be taken off the list and put back', (
    tester,
  ) async {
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('قائمة التسوق'));
    await tester.pumpAndSettle();

    final app = AppScope.of(tester.element(find.byType(Scaffold).last));
    final plan = app.plan!;
    final line = app.planner.groceryList(plan).first;
    await app.toggleRemoved(plan, line.ingredientId);
    expect(app.removedFor(plan).contains(line.ingredientId), isTrue);

    // The row leaves the aisle list and appears in the removed strip.
    await tester.pumpAndSettle();
    // It is persisted against this plan, not just held in memory.
    final reloaded = await tester.runAsync(Storage.load);
    expect(
      reloaded!.removedFor(plan.createdAt.toIso8601String()),
      contains(line.ingredientId),
    );
    // The removed strip is below the staples, so scroll to it rather than
    // assume it is on screen.
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('أزلت'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('أزلت'), findsOneWidget);

    // Putting it back clears the removal.
    await app.toggleRemoved(plan, line.ingredientId);
    expect(app.removedFor(plan).contains(line.ingredientId), isFalse);
  });
}
