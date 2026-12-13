// A pushed page and a dialog both take their direction from above the Navigator, not from the
// screen that opens them. Set at the app root, every route and every dialog inherits it. Set on a
// screen, everything that screen opens falls back to the MaterialApp default, which is left to
// right: an Arabic page and six Arabic dialogs shipped laid out LTR that way in a sibling app whose
// home screen was correctly RTL.
//
// This guard holds the direction where it belongs, at the root, so a later refactor cannot move it
// back down to a screen. It asserts nothing about individual pages on purpose: when the root sets
// the direction, a per-page direction test cannot fail, and a test that cannot fail is not a guard.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The direction a route opened from here would inherit: the Navigator's own context.
Future<TextDirection> _rootDirection(WidgetTester t, String language) async {
  SharedPreferences.setMockInitialValues({'lang': language});
  final storage = Storage(await SharedPreferences.getInstance());
  final repo = (await t.runAsync(ContentRepository.load))!;
  await t.pumpWidget(MealPlanApp(storage: storage, repo: repo));
  await t.pumpAndSettle();
  return Directionality.of(t.element(find.byType(Navigator).first));
}

void main() {
  testWidgets('the app root sets the direction above the navigator', (t) async {
    expect(
      await _rootDirection(t, 'ar'),
      TextDirection.rtl,
      reason: 'Arabic must reach the Navigator, not only the home screen',
    );
  });

  testWidgets('the same root gives English its own direction', (t) async {
    expect(
      await _rootDirection(t, 'en'),
      TextDirection.ltr,
      reason: 'a root that always answers RTL would pass the Arabic case by accident',
    );
  });
}
