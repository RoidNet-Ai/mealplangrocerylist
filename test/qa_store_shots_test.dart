import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'frame_edges.dart';

/// Store listing screenshots, rendered from the real app root at 1080 by 2160.
///
/// 2:1 is the tallest a Play listing screenshot may be, so this is 360 by 720
/// at a pixel ratio of three: the shape of a phone, at a width a store page
/// shows without scaling down.
///   QA_SHOTS=1 flutter test test/qa_store_shots_test.dart
void main() {
  testWidgets('mealplan store shots', (tester) async {
    if (Platform.environment['QA_SHOTS'] != '1') {
      markTestSkipped('needs QA_SHOTS=1; the frames are taken locally');
      return;
    }
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final lang = Platform.environment['SHOT_LANG'] ?? 'ar';
    SharedPreferences.setMockInitialValues({'lang': lang});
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

    final s = S(lang);

    // Every frame starts and ends in a band of space: no letter sliced by the
    // app bar or the nav bar. Pages without a scrolling body have nothing to
    // align, and are left where they are.
    Future<void> align(String label, {bool fromEnd = false}) async {
      final scrolls = find
          .byType(Scrollable, skipOffstage: false)
          .evaluate()
          .any(
            (e) =>
                ((e as StatefulElement).state as ScrollableState)
                    .position
                    .axis ==
                Axis.vertical,
          );
      if (scrolls) {
        await alignFrameEdges(tester, label: label, fromEnd: fromEnd);
      }
    }

    Future<void> shot(String name) async {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage(pixelRatio: 3);
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('/downloads/store-$lang-$name.png').writeAsBytesSync(
          data.buffer.asUint8List(),
        );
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

    // The week is built before anything is shot: the first frame of a store
    // listing is the one people see, and an empty state sells nothing. Home
    // is shot last of the three, with the plan already on it.
    await tester.tap(find.text(s.t('plan_my_week')).first);
    await tester.pumpAndSettle();
    final next = find.byType(FilledButton);
    for (var i = 0; i < 3; i++) {
      await tester.tap(next.last);
      await tester.pumpAndSettle();
    }
    await align('store-05-wizard');
    await shot('05-wizard');
    await tester.tap(next.last);
    await tester.pumpAndSettle();
    await align('store-06-plan');
    await shot('06-plan');

    // The basket the plan makes. The grocery tab lives on the plan screen, so
    // it is shot here rather than from home.
    await tester.tap(find.text(s.t('grocery')));
    await tester.pumpAndSettle();
    await align('store-07-grocery');
    await shot('07-grocery');
    for (var i = 0; i < 3; i++) {
      final back = find.byType(BackButton);
      if (back.evaluate().isEmpty) break;
      await tester.tap(back.first);
      await tester.pumpAndSettle();
      if (find.text(s.t('recipes')).evaluate().isNotEmpty) break;
    }

    // Home, now carrying the week that was just built.
    await align('store-01-home');
    await shot('01-home');

    await tester.tap(find.text(s.t('recipes')));
    await tester.pumpAndSettle();
    await align('store-02-recipes');
    await shot('02-recipes');

    await tester.tap(find.text('مقلوبة دجاج').first);
    await tester.pumpAndSettle();
    await align('store-03-recipe');
    await shot('03-recipe');

    final start = find.text(s.t('cook_now'));
    if (start.evaluate().isNotEmpty) {
      await tester.tap(start.first);
      await tester.pumpAndSettle();
      await align('store-04-cook');
      await shot('04-cook');
      await tester.tap(find.byType(BackButton).first);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();

    // Back to the home screen, wherever the cook flow left us.
    for (var i = 0; i < 3; i++) {
      if (find.text(s.t('plan_my_week')).evaluate().isNotEmpty ||
          find.text(s.t('grocery')).evaluate().isNotEmpty) {
        break;
      }
      final back = find.byType(BackButton);
      if (back.evaluate().isEmpty) break;
      await tester.tap(back.first);
      await tester.pumpAndSettle();
    }
  });
}
