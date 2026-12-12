import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The method is on screen in cook mode; the amounts are not. One tap has to
/// bring up the list, scaled exactly as the recipe page showed it.
void main() {
  testWidgets('cook mode shows the scaled amounts without leaving the step', (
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
    final key = GlobalKey();
    final capture = Platform.environment['QA_SHOTS'] == '1';
    if (capture) {
      await tester.runAsync(() async {
        for (final (family, path) in [
          ('Almarai', 'assets/fonts/Almarai-Regular.ttf'),
          (
            'MaterialIcons',
            '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ),
        ]) {
          final bytes = ByteData.sublistView(File(path).readAsBytesSync());
          await (FontLoader(family)..addFont(Future.value(bytes))).load();
        }
      });
    }
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MealPlanApp(storage: storage, repo: repo),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('الوصفات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(recipe.nameAr).first);
    await tester.pumpAndSettle();

    // Nudge the servings up, then read the amounts the recipe page itself
    // shows. The sheet has to match them, whatever the stepper landed on.
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.widgetWithIcon(IconButton, Icons.add).first);
      await tester.pumpAndSettle();
    }
    final pageAmounts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where(
          (v) => v.contains('كغ') || v.endsWith('غ') || v.contains('ملعقة'),
        )
        .toList();
    expect(pageAmounts, isNotEmpty);

    await tester.tap(find.text('ابدأ الطهي'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.list_alt));
    await tester.pumpAndSettle();

    expect(
      find.text(repo.ingredient(recipe.ingredients.first.ingredientId).ar),
      findsWidgets,
    );
    for (final amount in pageAmounts) {
      expect(
        find.text(amount),
        findsWidgets,
        reason: 'cook mode lost the scaled amount $amount',
      );
    }

    if (capture) {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('/downloads/meal-cook-ingredients-ar.png')
            .writeAsBytesSync(data.buffer.asUint8List());
        image.dispose();
      });
    }
    expect(tester.takeException(), isNull);
  });
}
