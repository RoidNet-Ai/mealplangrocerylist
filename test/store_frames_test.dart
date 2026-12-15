// Renders the one screen the feature graphic shows, in one language, so the
// listing art is built from this app's own UI.
//   FRAME_LANG=en STORE_FRAMES=1 flutter test test/store_frames_test.dart
// Writes store/frames/<lang>/home.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('store frame for the feature graphic', (tester) async {
    if (Platform.environment['STORE_FRAMES'] != '1') {
      markTestSkipped('needs STORE_FRAMES=1; the frame is taken locally');
      return;
    }
    final lang = Platform.environment['FRAME_LANG'] ?? 'en';
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'lang': lang});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    final key = GlobalKey();
    await tester.runAsync(() async {
      for (final (family, path) in [
        ('Almarai', 'assets/fonts/Almarai-Regular.ttf'),
        ('Noto Sans', 'assets/fonts/NotoSans-Regular.ttf'),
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
    // The recipes tab, not the empty plan card: the frame has to show what the
    // app holds rather than a first-run screen.
    await tester.tap(find.text(S(lang).t('recipes')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final image =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 3);
      final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final dir = Directory('store/frames/$lang')..createSync(recursive: true);
      File('${dir.path}/home.png').writeAsBytesSync(data.buffer.asUint8List());
      image.dispose();
    });
    // ignore: avoid_print
    print('wrote store/frames/$lang/home.png');
  });
}
