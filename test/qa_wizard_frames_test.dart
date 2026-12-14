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
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/features/plan/plan_page.dart';
import 'package:mealplangrocerylist/features/settings/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Frames of the two wizard answers that were telling a person the wrong thing:
/// the kitchen step with every kitchen offered, and the plan line that says a
/// kitchen could not fill the week.
///   QA_SHOTS=1 flutter test test/qa_wizard_frames_test.dart
void main() {
  testWidgets('qa wizard and plan shots', (tester) async {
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

    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MealPlanApp(storage: storage, repo: repo),
      ),
    );
    await tester.pumpAndSettle();
    // Into the wizard and forward to the kitchen question.
    await tester.tap(find.text('خطّط وجبات الأسبوع').hitTestable());
    await tester.pumpAndSettle();
    final next = find.byType(FilledButton);
    if (next.evaluate().isNotEmpty) {
      await tester.tap(next.last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
    }
    await shot('/downloads/wizard-kitchens.png');

    // The plan line, pushed through the app's own navigator so the frame
    // carries the app's theme, font and direction rather than a bare shell.
    final plan = Planner(repo).buildPlan(
      people: 3,
      dinners: 5,
      packId: 'iraqi',
      diet: 'any',
      allowLeftovers: false,
      seed: 3,
    );
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute(builder: (_) => PlanPage(plan: plan)));
    await tester.pumpAndSettle();
    await shot('/downloads/plan-kitchen-short.png');

    // The same week with one night skipped: the summary has to count what is
    // cooked, not what was planned.
    final skipped = plan.skipPot(plan.cookingSlots.first.dinnerIndex);
    nav.pushReplacement(
      MaterialPageRoute(builder: (_) => PlanPage(plan: skipped)),
    );
    await tester.pumpAndSettle();
    await shot('/downloads/plan-one-skipped.png');

    // The settings screen with a link that cannot open: the snackbar carries
    // the address so the row is not a dead end.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async => false,
    );
    nav.push(MaterialPageRoute(builder: (_) => const SettingsPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S('ar').t('contact')));
    await tester.pumpAndSettle();
    await shot('/downloads/settings-open-failed.png');
  });
}
