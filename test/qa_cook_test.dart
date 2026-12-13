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

void main() {
  for (final width in [375.0, 411.0]) {
    testWidgets('qa cook shot $width', (tester) async {
      if (Platform.environment['QA_SHOTS'] != '1') {
        // A green here would be a lie: the frames are taken on the emulator step.
        markTestSkipped(
          'needs QA_SHOTS=1; the emulator step takes these frames',
        );
        return;
      }
      // Render at 2x so the frame can be read at full size by eye.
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
      await tester.tap(find.text('الوصفات'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('مقلوبة دجاج').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ابدأ الطهي'));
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
          File('/downloads/$name').writeAsBytesSync(data.buffer.asUint8List());
          image.dispose();
        });
      }

      // Step one carries a duration, so the timer chip is there.
      await shot('cook-${width.toInt()}-step1.png');
      final steps = repo.recipes
          .firstWhere((r) => r.id == 'maqluba')
          .steps('ar');
      for (var i = 1; i < steps.length; i++) {
        await tester.tap(find.text('التالي'));
        await tester.pumpAndSettle();
      }
      await shot('cook-${width.toInt()}-step7.png');
    });
  }
}
