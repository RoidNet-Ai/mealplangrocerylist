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

/// The decimal separator has to be seen in a shopping list, not in a string:
/// a six-person week pulls at least one ingredient past a kilo, and that row
/// is where ١٫٢ and ١.٢ are different things to a shopper.
void main() {
  testWidgets('qa decimal row shot', (tester) async {
    if (Platform.environment['QA_SHOTS'] != '1') {
      markTestSkipped('needs QA_SHOTS=1; the emulator step takes these frames');
      return;
    }
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    tester.view.physicalSize = const Size(750, 1624);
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
    final app = AppScope.of(tester.element(find.byType(Scaffold).last));
    // Six people, a full week: enough food that grams roll into kilos.
    await app.setPlan(
      app.planner.buildPlan(
        people: 6,
        dinners: 7,
        packId: 'levantine',
        diet: 'any',
        allowLeftovers: true,
        seed: 424242,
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

    // Walk to the first row whose amount is in kilos or litres.
    final kgRow = find.textContaining('كغ');
    final lRow = find.textContaining('لتر');
    for (var i = 0; i < 30; i++) {
      if (kgRow.evaluate().isNotEmpty || lRow.evaluate().isNotEmpty) break;
      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
    }
    expect(
      kgRow.evaluate().isNotEmpty || lRow.evaluate().isNotEmpty,
      isTrue,
      reason: 'no kilo or litre row in this plan',
    );
    // Bring the decimal row into view rather than trusting where the drag
    // stopped.
    final target = kgRow.evaluate().isNotEmpty ? kgRow.first : lRow.first;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final image =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 2);
      final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      File('/downloads/grocery-decimal-row.png')
          .writeAsBytesSync(data.buffer.asUint8List());
      image.dispose();
    });
  });
}
