import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The step bar is also the way back to an earlier step, so each segment is a
/// button. The bar itself is 6 px tall, which is the right weight for a line of
/// progress and the wrong size for a finger at the stove: the segment used to
/// offer a 22 px tall target. Material asks for 48.
///
/// What this cannot see: whether the segments are distinguishable from one
/// another by colour alone, or whether the bar is reachable one-handed. It
/// measures the hit box.
void main() {
  testWidgets('each step segment offers a 48 px tall target', (tester) async {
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
    await tester.tap(find.text(repo.recipes.first.nameAr).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الطهي'));
    await tester.pumpAndSettle();

    final first = find.byKey(const ValueKey('step-dot-0'));
    expect(first, findsOneWidget);
    final size = tester.getSize(first);
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, greaterThanOrEqualTo(40));
  });
}
