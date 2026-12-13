import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/core/count_pill.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The servings stepper has a pill that carries the count. The label beside
/// it names the value once: repeating the number there puts two copies on one
/// line, and in Arabic a second number next to the pill reads as a pair.
void main() {
  test('the servings label carries no number', () {
    for (final code in ['ar', 'en']) {
      final s = S(code);
      final label = s.t('servings_label');
      expect(
        label.contains(RegExp(r'[0-9\u0660-\u0669]')),
        isFalse,
        reason: 'label repeats a number: $label',
      );
    }
  });

  testWidgets('the recipe screen shows one number beside the stepper', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الوصفات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();

    final s = const S('ar');
    expect(find.text(s.t('servings_label')), findsOneWidget);
    // The count lives in the pill, in Arabic-Indic digits.
    final pill = tester.widgetList<CountPill>(find.byType(CountPill)).first;
    expect(
      pill.text,
      matches(RegExp(r'^[\u0660-\u0669]+$')),
      reason: 'the pill is not in Arabic-Indic digits: ${pill.text}',
    );
    // And no second copy of the number sits beside it.
    final label = tester.widget<Text>(find.text(s.t('servings_label')));
    expect(
      (label.data ?? '').contains(RegExp(r'[0-9\u0660-\u0669]')),
      isFalse,
      reason: 'the label repeats the number: ${label.data}',
    );
  });
}
