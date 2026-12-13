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

/// The grocery screen is where the sums live, so it gets its own frame at both
/// widths: a merged row, a breakdown line, and a total are layout decisions
/// that a test can assert but only a person can judge.
void main() {
  for (final width in [375.0, 411.0]) {
    testWidgets('qa grocery shot $width', (tester) async {
      if (Platform.environment['QA_SHOTS'] != '1') {
        markTestSkipped(
          'needs QA_SHOTS=1; the emulator step takes these frames',
        );
        return;
      }
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = true);
      tester.view.physicalSize = Size(width * 2, 812 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({'lang': 'ar'});
      final storage = (await tester.runAsync(Storage.load))!;
      final repo = (await tester.runAsync(ContentRepository.load))!;
      final key = GlobalKey();
      await tester.runAsync(() async {
        for (final (family, path) in [
          ('Almarai', 'assets/fonts/Almarai-Regular.ttf'),
          ('Almarai', 'assets/fonts/Almarai-Bold.ttf'),
          (
            'MaterialIcons',
            '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ),
        ]) {
          final bytes = ByteData.sublistView(File(path).readAsBytesSync());
          await (FontLoader(family)..addFont(Future.value(bytes))).load();
        }
      });
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MealPlanApp(storage: storage, repo: repo),
        ),
      );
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
      Future<void> shot(String name) async {
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final image =
              await (key.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage(pixelRatio: 2);
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.png,
          ))!;
          File('/downloads/$name.png')
              .writeAsBytesSync(data.buffer.asUint8List());
          image.dispose();
        });
      }

      await shot('grocery-${width.toInt()}');
      // The quantities live below the staples, in the aisle rows.
      for (var i = 0; i < 3; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -700));
        await tester.pumpAndSettle();
      }
      await shot('grocery-${width.toInt()}-aisles');
      // The meat rows carry the decimal amounts.
      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -700));
        await tester.pumpAndSettle();
      }
      await shot('grocery-${width.toInt()}-amounts');
      // Scroll all the way to the end: the last row must clear the pinned bar.
      for (var i = 0; i < 25; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -900));
        await tester.pumpAndSettle();
      }
      await shot('grocery-${width.toInt()}-end');
      // An ingredient taken off the list: it leaves the aisle and appears in
      // the removed strip with a way back.
      final app = AppScope.of(tester.element(find.byType(Scaffold).last));
      final plan = app.plan!;
      final line = app.planner.groceryList(plan).first;
      await app.toggleRemoved(plan, line.ingredientId);
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, 900));
        await tester.pumpAndSettle();
      }
      await shot('grocery-${width.toInt()}-removed');
    });
  }
}
