import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:mealplangrocerylist/features/recipes/step_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The cook screen carries three things beside the step: the amounts it
/// touches, its timers, and the step after it. Each has to be right, and the
/// timer has to survive the cook walking away from the step.
void main() {
  Future<void> openCook(WidgetTester tester) async {
    await tester.tap(find.text('الوصفات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مقلوبة دجاج').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الطهي'));
    await tester.pumpAndSettle();
  }

  testWidgets('the timer waits to be started and survives leaving the step', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var now = DateTime(2026, 12, 13, 4, 30);
    stepTimerClock = () => now;
    addTearDown(() => stepTimerClock = DateTime.now);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;

    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    await openCook(tester);

    // Step one of this recipe asks for twenty minutes, and it does not start
    // itself.
    expect(find.text('٢٠ دقيقة'), findsOneWidget);
    final countdown = find.byWidgetPredicate(
      (w) =>
          w is Text &&
          RegExp(r'^[\u0660-\u0669]+:[\u0660-\u0669]{2}$')
              .hasMatch(w.data ?? ''),
    );
    expect(countdown, findsNothing, reason: 'the timer started itself');

    await tester.tap(find.text('٢٠ دقيقة'));
    await tester.pumpAndSettle();
    expect(find.text('٢٠:٠٠'), findsOneWidget);

    // Time passes while the cook is on another step, and the count keeps up.
    now = now.add(const Duration(minutes: 3, seconds: 30));
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('رجوع'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('١٦:٣٠'), findsOneWidget);

    // Leaving the cook screen and coming back reads the stored end time, not
    // a counter that starts over with the widget.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      if (find.text('الوصفات').evaluate().isNotEmpty) break;
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
    await openCook(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('١٦:٣٠'), findsOneWidget);

    // Stopping clears it.
    await tester.tap(find.text('١٦:٣٠'));
    await tester.pumpAndSettle();
    expect(find.text('٢٠ دقيقة'), findsOneWidget);
  });

  testWidgets('a step with nothing extra still shows the next step', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    stepTimerClock = () => DateTime(2026, 12, 13, 4, 30);
    addTearDown(() => stepTimerClock = DateTime.now);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;

    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    await openCook(tester);

    // Last step of the recipe: the line says so instead of naming a step.
    final steps = repo.recipes.firstWhere((r) => r.id == 'maqluba').steps('ar');
    for (var i = 1; i < steps.length; i++) {
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
    }
    expect(find.text('آخر خطوة'), findsOneWidget);

    // And every step before it names the one after.
    await tester.tap(find.text('رجوع'));
    await tester.pumpAndSettle();
    expect(find.textContaining('بعدها:'), findsOneWidget);
  });
}
