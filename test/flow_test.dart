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
  testWidgets('family plan and grocery complete in Arabic, ticks restored', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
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
    Future<void> mount() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MealPlanApp(storage: storage, repo: repo),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> snap(String name) async {
      if (!capture) return;
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('/downloads/$name.png')
            .writeAsBytesSync(data.buffer.asUint8List());
        image.dispose();
      });
    }

    await mount();
    await tester.tap(find.text('خطّط وجبات الأسبوع'));
    await tester.pumpAndSettle();
    await snap('meal-people-ar');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('جهّز خطة الأسبوع'));
    await tester.pumpAndSettle();
    expect(find.text('أسبوعك'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('أسبوعك'))),
      TextDirection.rtl,
    );
    await snap('meal-plan-ar');
    await tester.tap(find.text('قائمة التسوق'));
    await tester.pumpAndSettle();
    final first = find.byType(CheckboxListTile).first;
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(first).value, isTrue);
    await snap('meal-grocery-ar');
    await tester.pumpWidget(const SizedBox.shrink());
    await mount();
    await snap("meal-timeline-home-ar");
    expect(find.text("عشاء هذا الأسبوع"), findsOneWidget);
    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('٤ وجبات لـ ٤ أشخاص'), findsOneWidget);
    await tester.tap(find.text('افتح آخر خطة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قائمة التسوق'));
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(first).value, isTrue);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('استبدال الوصفة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('استبدال الوصفة').last);
    await tester.pumpAndSettle();
    await snap('meal-swap-ar');
    final choice = find.byType(ListTile).first;
    final chosen = ((tester.widget<ListTile>(choice).title) as Text).data!;
    await tester.tap(choice);
    await tester.pumpAndSettle();
    expect(
      find.text(chosen),
      findsWidgets,
      reason: 'the pot took the new recipe',
    );
    await tester.tap(find.byTooltip('استبدال الوصفة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('لا طبخ هذه الليلة').last);
    await tester.pumpAndSettle();
    expect(find.text('لا طبخ'), findsWidgets);
    await snap('meal-plan-skip-ar');
    await tester.tap(find.text('أعدها إلى الخطة'));
    await tester.pumpAndSettle();
    expect(find.text('لا طبخ'), findsNothing);
    await tester.tap(find.text('قائمة التسوق'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('هل تحتاج شيئًا آخر؟'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'قهوة');
    await tester.tap(find.text('أضف'));
    await tester.pumpAndSettle();
    expect(find.text('قهوة'), findsOneWidget);
    expect(find.text('إضافاتي'), findsWidgets);
    await tester.tap(find.widgetWithText(CheckboxListTile, 'قهوة'));
    await tester.pumpAndSettle();
    await snap('meal-grocery-extras-ar');
    expect(tester.takeException(), isNull);
  });
}
