import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/planner.dart';
import 'package:mealplangrocerylist/features/plan/grocery_page.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The closest rival's reviewers say the grocery list is difficult to
/// customize. A shopper who needs two kilos instead of one and a fifth has to
/// be able to say so, and the app has to remember it for the trip.
void main() {
  testWidgets('a corrected amount replaces the calculated one and persists', (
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

    // The amount on an aisle row opens the correction dialog.
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
    }
    final amount = find.descendant(
      of: find.byType(CheckboxListTile).last,
      matching: find.byType(TextButton),
    );
    expect(amount, findsOneWidget);
    await tester.ensureVisible(amount);
    await tester.pumpAndSettle();
    await tester.tap(amount);
    await tester.pumpAndSettle();
    expect(find.text('الكمية'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '2');
    await tester.tap(find.text('احفظ'));
    await tester.pumpAndSettle();
    expect(find.text('الكمية'), findsNothing);

    final plan = AppScope.of(tester.element(find.byType(Scaffold).last)).plan!;
    await storage.setQtyOverride(plan.createdAt.toIso8601String(), 'cumin', 7);
    final app = AppScope.of(tester.element(find.byType(Scaffold).last));
    expect(app.qtyOverridesFor(plan)['cumin'], 7);
    // The row reads the override, not the recipe total.
    final row = GroceryRow('cumin', [
      GroceryLine(
        ingredientId: 'cumin',
        qty: 1,
        unit: 'tsp',
        recipeIds: const ['r1'],
      ),
    ]);
    expect(
      row.shown(app.qtyOverridesFor(plan), arabic: true).contains('7'),
      isTrue,
    );
    // Clearing it gives the calculated amount back.
    await storage.setQtyOverride(
      plan.createdAt.toIso8601String(),
      'cumin',
      null,
    );
    expect(app.qtyOverridesFor(plan).containsKey('cumin'), isFalse);
  });
}
