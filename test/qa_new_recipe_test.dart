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

/// Frames of a recipe added in the content pass, in Arabic: the recipe page and
/// the first cook step. The point is to read the new Arabic on a drawn screen
/// rather than trusting that the JSON looks right.
///   QA_SHOTS=1 flutter test test/qa_new_recipe_test.dart
void main() {
  testWidgets('qa new recipe shot', (tester) async {
    if (Platform.environment['QA_SHOTS'] != '1') {
      markTestSkipped('needs QA_SHOTS=1; the emulator step takes these frames');
      return;
    }
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    final key = GlobalKey();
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
    Future<void> shot(String path) async {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File(path).writeAsBytesSync(data.buffer.asUint8List());
        image.dispose();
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
    await shot('/downloads/meal-library-count.png');
    // The library is long now, so the search field is the honest way in.
    await tester.enterText(find.byType(TextField).first, 'فحسة');
    await tester.pumpAndSettle();
    await tester.tap(find.text('فحسة باللحم').first);
    await tester.pumpAndSettle();
    await shot('/downloads/meal-fahsa-recipe.png');

    final start = find.text('ابدأ الطهي');
    if (start.evaluate().isNotEmpty) {
      await tester.tap(start);
      await tester.pumpAndSettle();
      await shot('/downloads/meal-fahsa-step.png');
    }
  });
}
