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

/// When this run started, so a frame older than it is one this run did not write.
final DateTime runStart = DateTime.now();

void main() {
  testWidgets('family plan and grocery complete in Arabic, ticks restored', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar', 'paywall_after_onboarding': true});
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
      final frame = File('/downloads/$name.png');
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        frame.writeAsBytesSync(data.buffer.asUint8List());
        image.dispose();
      });
      // QA_SHOTS is on, so this frame is the output of the test. If it is not
      // there, or older than this run, the shot was asked for and nothing was
      // captured - which the test would otherwise report as a pass.
      expect(frame.existsSync(), isTrue,
          reason: 'QA_SHOTS=1 and ${frame.path} was not written - the shot was '
              'asked for and the run produced nothing');
      expect(
          frame.lastModifiedSync()
              .isAfter(runStart.subtract(const Duration(seconds: 5))),
          isTrue,
          reason: '${frame.path} is older than this run, so this run did not '
              'write it');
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
    expect(find.text('4 وجبات لـ 4 أشخاص'), findsOneWidget);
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
    // the shopping filter hides what is already ticked, and puts it back
    await tester.ensureVisible(find.text('المتبقي فقط'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المتبقي فقط'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(find.byType(FilterChip)).selected, isTrue);
    expect(find.text('قهوة'), findsNothing);
    expect(find.widgetWithText(CheckboxListTile, 'قهوة'), findsNothing);
    await tester.tap(find.text('المتبقي فقط'));
    await tester.pumpAndSettle();
    expect(find.text('قهوة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved weeks list their dishes and open as the current plan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar', 'paywall_after_onboarding': true});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    final plan = Planner(repo).buildPlan(
      people: 4,
      dinners: 4,
      packId: 'levantine',
      diet: 'any',
      allowLeftovers: true,
      seed: 5,
    );
    await storage.savePlan(plan.toJson());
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
    await tester.tap(find.text('خطط محفوظة'));
    await tester.pumpAndSettle();
    final dish = plan.cookingSlots.first.recipe.name('ar');
    expect(find.textContaining(dish), findsOneWidget);
    expect(find.text('تبقى آخر 10 أسابيع على هذا الجهاز.'), findsOneWidget);
    expect(
      find.byIcon(Icons.delete_outline),
      findsNothing,
      reason: 'delete sits behind the row menu',
    );
    if (capture) {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('/downloads/meal-saved-ar.png')
            .writeAsBytesSync(data.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.tap(find.textContaining(dish).first);
    await tester.pumpAndSettle();
    expect(find.text('أسبوعك'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cook mode shows one step at a time in Arabic', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar', 'paywall_after_onboarding': true});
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
    await tester.tap(find.text('ابدأ الطهي'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'الخطوة 1 من ${recipe.steps('ar').length.toString()}'.replaceAllMapped(
          RegExp(r'[0-9]'),
          (m) => '0123456789'[int.parse(m[0]!)],
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.text('رجوع'),
      findsNothing,
      reason: 'no back button on step one',
    );
    if (capture) {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('/downloads/meal-cook-ar.png')
            .writeAsBytesSync(data.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('رجوع'), findsOneWidget);
    await tester.tap(find.text('رجوع'));
    await tester.pumpAndSettle();
    expect(find.text('رجوع'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
