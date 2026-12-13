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

/// Frames of two dishes from the seven-dish batch, in Arabic: the fish, which
/// carries a cook safety line, and the grill. Read on a drawn screen rather
/// than trusted from the JSON.
///   QA_SHOTS=1 flutter test test/qa_batch_seven_test.dart
void main() {
  testWidgets('qa batch seven shots', (tester) async {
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

    for (final (query, name, file) in [
      ('شوربة فريكة', 'شوربة فريكة', '/downloads/new-freekeh-soup.png'),
      ('فليفلة محشية', 'فليفلة محشية', '/downloads/new-stuffed-peppers.png'),
      ('حمص باللحمة', 'حمص باللحمة', '/downloads/new-hummus-mince.png'),
    ]) {
      // A fresh app per dish: the search field and the pushed page are state,
      // and reusing them across dishes is how the second frame came out empty.
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MealPlanApp(
            key: ValueKey(query),
            storage: storage,
            repo: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('الوصفات'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, query);
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
      await shot(file);
    }
  });
}
