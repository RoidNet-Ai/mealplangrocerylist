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

/// Reviewers of a rival list app ask to fix the name of an item they added
/// without deleting it and retyping it. Renaming must keep the tick too.
void main() {
  testWidgets('an item of your own can be renamed and keeps its tick', (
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
    await tester.tap(find.text('قائمة التسوق'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('هل تحتاج شيئًا آخر؟'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'قهوة');
    await tester.tap(find.text('أضف'));
    await tester.pumpAndSettle();
    expect(find.text('قهوة'), findsOneWidget);

    // Tick it, so a rename that loses the tick would show.
    final coffeeTile = find.ancestor(
      of: find.text('قهوة'),
      matching: find.byType(CheckboxListTile),
    );
    await tester.tap(
      find.descendant(of: coffeeTile, matching: find.byType(Checkbox)),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(of: coffeeTile, matching: find.byIcon(Icons.more_vert)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('أعد التسمية'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      'قهوة عربية',
    );
    if (capture) {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('/downloads/meal-rename-dialog-ar.png')
            .writeAsBytesSync(data.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.tap(find.text('احفظ'));
    await tester.pumpAndSettle();

    expect(find.text('قهوة عربية'), findsOneWidget);
    // The old name may still sit in the "you added before" chips; what matters
    // is that no list row carries it any more.
    expect(
      find.descendant(
        of: find.byType(CheckboxListTile),
        matching: find.text('قهوة'),
      ),
      findsNothing,
    );
    final renamed = find.ancestor(
      of: find.text('قهوة عربية'),
      matching: find.byType(CheckboxListTile),
    );
    expect(
      tester.widget<CheckboxListTile>(renamed).value,
      isTrue,
      reason: 'the tick has to survive the rename',
    );
    expect(tester.takeException(), isNull);
  });
}
