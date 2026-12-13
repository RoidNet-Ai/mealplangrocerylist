import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Runs on a real Android device: walks the Arabic flow and captures the
/// screens so a person can look at what the app actually renders.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Arabic flow on device', (tester) async {
    await binding.convertFlutterSurfaceToImage();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setString('lang', 'ar');
    final storage = await Storage.load();
    final repo = await ContentRepository.load();

    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();

    // On device the style Flutter hands the platform is what the OS draws
    // with, so this is the status bar check a screenshot cannot show: the CI
    // capture is the Flutter surface only, without the system bar.
    void expectStatusBarContrast() {
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
      );
      final bar = Theme.of(tester.element(find.byType(AppBar).first))
          .appBarTheme
          .backgroundColor!;
      expect(
        region.value.statusBarIconBrightness,
        bar.computeLuminance() >= 0.5 ? Brightness.dark : Brightness.light,
        reason: 'status bar icons would vanish on the app bar',
      );
    }

    Future<void> shot(String name) async {
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      await binding.takeScreenshot(name);
    }

    expectStatusBarContrast();
    await shot('01-home');

    await tester.tap(find.text('خطّط وجبات الأسبوع'));
    await tester.pumpAndSettle();
    await shot('02-wizard-people');

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
    }
    await shot('03-wizard-diet');

    await tester.tap(find.text('جهّز خطة الأسبوع'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await shot('04-plan');
    expectStatusBarContrast();

    await tester.tap(find.text('قائمة التسوق'));
    await tester.pumpAndSettle();
    await shot('05-grocery');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Card).first);
    await tester.pumpAndSettle();
    await shot('06-recipe');

    // The servings count sits between the two buttons: it has to read as a
    // value at one and at twelve, on a real screen.
    final minusButton = find.widgetWithIcon(IconButton, Icons.remove);
    for (var i = 0; i < 20; i++) {
      if (minusButton.evaluate().isEmpty) break;
      if (tester.widget<IconButton>(minusButton.first).onPressed == null) {
        break;
      }
      await tester.tap(minusButton.first);
      await tester.pumpAndSettle();
    }
    await shot('06b-servings-one');
    for (var i = 0; i < 11; i++) {
      await tester.tap(find.widgetWithIcon(IconButton, Icons.add).first);
      await tester.pumpAndSettle();
    }
    await shot('06c-servings-twelve');

    await tester.tap(find.text('ابدأ الطهي'));
    await tester.pumpAndSettle();
    await shot('07-cook');

    // Jump straight to the last step by tapping its bar, the way a cook
    // re-reading a step would, and prove the screen follows.
    final dots = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key as ValueKey<String>).value.startsWith('step-dot-'),
    );
    expect(dots.evaluate().length, greaterThan(1));
    await tester.tap(dots.last);
    await tester.pumpAndSettle();
    await shot('07b-cook-last-step');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await shot('08-settings');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('خطط محفوظة'));
    await tester.pumpAndSettle();
    await shot('09-saved');
  });
}
