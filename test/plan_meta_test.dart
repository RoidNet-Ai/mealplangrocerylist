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

/// Two numbers on one line need a drawn separator, not a comma or a middot:
/// in Arabic a punctuation mark between digits reads as another digit.
void main() {
  testWidgets('the plan card separates servings from time without a comma', (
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
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // A gap, not a glyph: the two labels must stand apart on the card.
    final serves = find.textContaining('يكفي').first;
    final minutes = find.textContaining('دقيقة').first;
    final a = tester.getRect(serves);
    final b = tester.getRect(minutes);
    final gap = b.left >= a.left ? b.left - a.right : a.left - b.right;
    expect(
      gap,
      greaterThanOrEqualTo(10),
      reason: 'servings and time are too close',
    );

    // No single line may carry both numbers joined by punctuation.
    final lines = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((v) => v.contains('يكفي'));
    expect(lines, isNotEmpty);
    for (final line in lines) {
      expect(
        line.contains('،'),
        isFalse,
        reason: 'comma between numbers: $line',
      );
      expect(
        line.contains('·'),
        isFalse,
        reason: 'middot between numbers: $line',
      );
    }

    if (capture) {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('/downloads/meal-plan-meta-ar.png')
            .writeAsBytesSync(data.buffer.asUint8List());
        image.dispose();
      });
    }
    expect(tester.takeException(), isNull);
  });
}
