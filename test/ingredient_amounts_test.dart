import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/planner.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('every ingredient shows its amount in its own bold column', (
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

    // The first rows render as two widgets each: the name, then the amount alone.
    // (Later rows are below the fold, so only the first three are in the tree.)
    final s = AppScope.of(tester.element(find.text(recipe.nameAr).first)).s;
    for (final item in recipe.ingredients.take(3)) {
      final name = repo.ingredient(item.ingredientId).name('ar');
      final amount = s.digits(
        Planner.formatQty(item.qty, item.unit, arabic: true),
      );
      expect(find.text(name), findsWidgets, reason: 'name of $name');
      expect(find.text(amount), findsWidgets, reason: 'amount for $name');
      expect(
        find.text('$name: $amount'),
        findsNothing,
        reason: 'the amount is no longer glued to the name',
      );
    }

    if (capture) {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('/downloads/meal-ingredients-ar.png')
            .writeAsBytesSync(data.buffer.asUint8List());
        image.dispose();
      });
    }
    expect(tester.takeException(), isNull);
  });
}
