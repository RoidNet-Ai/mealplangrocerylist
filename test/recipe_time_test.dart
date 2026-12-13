import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The prep and cook chips used to read "التحضير ١٥ د" and "الطهي ٤٠ د": a bare
/// د stands for a letter, not a word, and it never agrees with the number in
/// front of it. The chips now carry the noun through the plural helper, so
/// every number arrives with its own form: دقيقتان, ٤ دقائق, ٤٠ دقيقة.
///
/// What this test cannot see: it reads the widget tree, not the ink. A chip
/// whose label is right but whose glyphs are clipped or reordered still passes.
/// The emulator frames are the check for that.
void main() {
  testWidgets('prep and cook chips name their unit and agree with it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    final recipe = repo.recipes.first;
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الوصفات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(recipe.nameAr).first);
    await tester.pumpAndSettle();

    final s = AppScope.of(tester.element(find.text(recipe.nameAr).first)).s;
    final prep = find.text('${s.t('prep_label')} ${s.minutes(recipe.prepMin)}');
    final cook = find.text('${s.t('cook_label')} ${s.minutes(recipe.cookMin)}');
    expect(prep, findsOneWidget, reason: 'prep chip reads with its noun');
    expect(cook, findsOneWidget, reason: 'cook chip reads with its noun');

    // Nothing on the page may fall back to the bare letter.
    for (final label in tester.widgetList<Text>(find.byType(Text))) {
      final text = label.data;
      if (text == null) continue;
      expect(
        RegExp(r'\sد$').hasMatch(text),
        isFalse,
        reason: 'a chip still abbreviates the unit: $text',
      );
    }
  });
}
