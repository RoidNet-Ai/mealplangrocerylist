import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/planner.dart';

/// The Arabic decimal separator is a different glyph from a full stop, and the
/// bundled font has to have it. This renders both at size, next to each other,
/// so the check is a pair of eyes rather than a string comparison.
void main() {
  testWidgets('qa decimal shot', (tester) async {
    if (Platform.environment['QA_SHOTS'] != '1') {
      markTestSkipped('needs QA_SHOTS=1; the emulator step takes these frames');
      return;
    }
    tester.view.physicalSize = const Size(600, 420);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.runAsync(() async {
      for (final path in [
        'assets/fonts/Almarai-Regular.ttf',
        'assets/fonts/Almarai-Bold.ttf',
      ]) {
        final bytes = ByteData.sublistView(File(path).readAsBytesSync());
        await (FontLoader('Almarai')..addFont(Future.value(bytes))).load();
      }
    });
    const s = S('ar');
    const style = TextStyle(
      fontFamily: 'Almarai',
      fontSize: 40,
      color: Color(0xFF2C2A26),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: RepaintBoundary(
          key: key,
          child: Container(
            color: const Color(0xFFF6F1E7),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.digits(Planner.formatQty(1200, 'g', arabic: true)),
                  style: style,
                ),
                const SizedBox(height: 12),
                Text(
                  Planner.formatQty(
                    1200,
                    'g',
                    arabic: true,
                  ).replaceAll('\u066B', '.'),
                  style: style,
                ),
                const SizedBox(height: 12),
                Text(
                  s.digits(Planner.formatQty(2500, 'ml', arabic: true)),
                  style: style,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final image =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 2);
      final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      File('/downloads/grocery-decimal.png')
          .writeAsBytesSync(data.buffer.asUint8List());
      image.dispose();
    });
  });
}
