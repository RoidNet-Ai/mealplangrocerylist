import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/planner.dart';
import 'package:mealplangrocerylist/data/repository.dart';

/// Independent digit conversion, so the assertion never reuses app code.
String arDigits(int value) => value
    .toString()
    .split('')
    .map(
      (d) => const {
        '0': '0',
        '1': '1',
        '2': '2',
        '3': '3',
        '4': '4',
        '5': '5',
        '6': '6',
        '7': '7',
        '8': '8',
        '9': '9',
      }[d]!,
    )
    .join();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const s = S('ar');

  test('the picked label keeps digit order for non-palindromic counts', () {
    expect(s.f('picked', ['0', '25']), 'تم تجهيز 0 من أصل 25');
    expect(s.f('picked', ['0', '52']), 'تم تجهيز 0 من أصل 52');
    expect(s.f('picked', ['3', '104']), 'تم تجهيز 3 من أصل 104');
    expect(s.digits('250'), '250');
  });

  test('the real list count reaches the label unchanged', () async {
    final repo = await ContentRepository.load();
    final planner = Planner(repo);
    var sawNonPalindrome = false;
    for (var seed = 1; seed <= 12; seed++) {
      final plan = planner.buildPlan(
        people: 4,
        dinners: 4,
        packId: 'levantine',
        diet: 'any',
        allowLeftovers: true,
        seed: seed,
      );
      final total = planner.groceryList(plan).length;
      if (total.toString() != total.toString().split('').reversed.join()) {
        sawNonPalindrome = true;
      }
      expect(
        s.f('picked', ['0', '$total']),
        'تم تجهيز 0 من أصل ${arDigits(total)}',
        reason: 'seed $seed has $total grocery lines',
      );
    }
    expect(sawNonPalindrome, isTrue);
  });

  testWidgets('the counter renders in that order on an Arabic screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final capture = Platform.environment['QA_SHOTS'] == '1';
    if (capture) {
      final root = Platform.environment['FLUTTER_ROOT'] ?? '/tmp/flutter';
      await tester.runAsync(() async {
        for (final (family, path) in [
          ('Almarai', 'assets/fonts/Almarai-Regular.ttf'),
          (
            'MaterialIcons',
            '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ),
        ]) {
          final bytes = ByteData.sublistView(File(path).readAsBytesSync());
          await (FontLoader(family)..addFont(Future.value(bytes))).load();
        }
      });
    }
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: MaterialApp(
              home: Scaffold(
                backgroundColor: const Color(0xFFFDF6EE),
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final n in [25, 52, 104])
                        Text(
                          s.f('picked', ['0', '$n']),
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontFamily: 'Almarai',
                            fontSize: 18,
                            color: Color(0xFF2B2B2B),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('تم تجهيز 0 من أصل 25'), findsOneWidget);
    expect(find.text('تم تجهيز 0 من أصل 52'), findsOneWidget);
    expect(find.text('تم تجهيز 0 من أصل 104'), findsOneWidget);
    if (capture) {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('/downloads/meal-counter-digits.png')
            .writeAsBytesSync(data.buffer.asUint8List());
      });
    }
  });
}
