import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The step that used to read ١.٥ لتر. A full stop between two Arabic-Indic
/// digits reads as the end of a sentence, so this renders the real step text
/// from the content file and lets a person see the separator.
void main() {
  testWidgets('qa kibbeh step text shot', (tester) async {
    if (Platform.environment['QA_SHOTS'] != '1') {
      markTestSkipped('needs QA_SHOTS=1; the emulator step takes these frames');
      return;
    }
    // A real phone's surface, not a small box: a long step fits here the way
    // it fits on the device, so a frame that is cut means the app cut it.
    tester.view.physicalSize = const Size(822, 1782);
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
    final recipes = jsonDecode(
      File('assets/data/recipes_all.json').readAsStringSync(),
    ) as List;
    final kibbeh = recipes.firstWhere(
      (r) => (r as Map)['id'] == 'baked_kibbeh',
    );
    final steps = (kibbeh['steps'] as Map)['ar'] as List;
    final step = steps.cast<String>().firstWhere((s) => s.contains('٫'));
    expect(step, isNot(contains('١.٥')), reason: 'old full stop is back');
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: RepaintBoundary(
          key: key,
          child: Container(
            color: const Color(0xFFF6F1E7),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            alignment: Alignment.centerRight,
            child: Text(
              step,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Almarai',
                fontSize: 30,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C2A26),
              ),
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
      File('/downloads/kibbeh-step.png')
          .writeAsBytesSync(data.buffer.asUint8List());
      image.dispose();
    });
  });
}
