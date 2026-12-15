import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'device_wait.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Runs on a real Android device: walks the Arabic flow and captures the
/// screens so a person can look at what the app actually renders.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Arabic flow on device', (tester) async {
    // How this walk addresses things: by what they say. Every row it taps is
    // named - the kibbeh recipe, the settings icon, the step bars by their own
    // keys - so a reordered list cannot quietly move the walk onto another row.
    // The two places that still use a bare position (the first plan card, the
    // search field) are screens where the frame only needs one of something and
    // nothing on them reorders; keep it that way rather than letting the habit
    // spread to the grocery list, which does reorder as things are ticked.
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

    // Nothing on a screen may look like a control and do nothing. A disabled
    // button renders dimmed and is honest; a ripple, a row or a chevron with
    // no action behind it reads as a broken app. Every screenshot runs this.
    void expectNoDeadControls(String where) {
      final dead = <String>[];
      final tapTarget = find.byWidgetPredicate(
        (w) =>
            (w is InkWell && w.onTap != null) ||
            (w is GestureDetector && w.onTap != null) ||
            (w is IconButton && w.onPressed != null) ||
            (w is ListTile && w.onTap != null) ||
            (w is Checkbox && w.onChanged != null) ||
            (w is Switch && w.onChanged != null),
      );
      // A disabled Material button draws its own ink surface with no handler,
      // and renders dimmed on purpose: that is honest, not dead.
      final insideButton = find.byWidgetPredicate(
        (w) => w is ButtonStyleButton || w is IconButton || w is ListTile,
      );
      // Material paints its own ink surface as an InkWell with no handler on
      // every card and sheet. That one is paint, not a control, so it is
      // recognised by the private _InkFeatures widget above it.
      // Material paints its own ink surface as an InkWell with no handler,
      // and that surface sits directly under _InkFeatures. Anything the app
      // builds lives deeper than that, so depth is what tells them apart.
      bool isPaintSurface(InkWell w) {
        var paint = false;
        var depth = 0;
        find.byWidget(w).evaluate().first.visitAncestorElements((a) {
          depth++;
          if (depth > 3) return false;
          if (a.widget.runtimeType.toString() == '_InkFeatures') {
            paint = true;
            return false;
          }
          return true;
        });
        return paint;
      }

      for (final w in tester.widgetList<InkWell>(find.byType(InkWell))) {
        if (w.onTap != null || isPaintSurface(w)) continue;
        final button = find
            .ancestor(of: find.byWidget(w), matching: insideButton)
            .evaluate();
        if (button.isEmpty) dead.add('$where/InkWell');
      }
      for (final w in tester.widgetList<ListTile>(find.byType(ListTile))) {
        final inside = find
            .descendant(of: find.byWidget(w), matching: tapTarget)
            .evaluate();
        if (w.onTap == null && inside.isEmpty) dead.add('$where/ListTile');
      }
      for (final icon in tester.widgetList<Icon>(find.byType(Icon))) {
        final data = icon.icon;
        final chevron =
            data == Icons.chevron_right ||
            data == Icons.chevron_left ||
            data == Icons.arrow_forward_ios ||
            data == Icons.keyboard_arrow_down ||
            data == Icons.keyboard_arrow_up;
        if (!chevron) continue;
        final under = find
            .ancestor(of: find.byWidget(icon), matching: tapTarget)
            .evaluate();
        if (under.isEmpty) dead.add('$where/chevron');
      }
      expect(dead, isEmpty, reason: 'dead controls: $dead');
    }

    Future<void> shot(String name) async {
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expectNoDeadControls(name);
      await binding.takeScreenshot(name);
    }

    expectStatusBarContrast();
    await shot('01-home');

    await tester.tap(find.text('خطّط وجبات الأسبوع'));
    await until(tester, find.text('التالي'));
    await shot('02-wizard-people');

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
    }
    await shot('03-wizard-diet');

    await tester.tap(find.text('جهّز خطة الأسبوع'));
    // Generating a plan writes it to the device before the plan screen can
    // render it, so wait for the screen instead of for a settle.
    await until(tester, find.text('قائمة التسوق'));
    await shot('04-plan');
    expectStatusBarContrast();

    await tester.tap(find.text('قائمة التسوق'));
    await tester.pumpAndSettle();
    await shot('05-grocery');
    // The pantry block fills the first screen, so the aisle headers and their
    // rules are only in view once the list is scrolled. Keep that frame too.
    await tester.drag(find.byType(ListView).first, const Offset(0, -560));
    await tester.pumpAndSettle();
    await shot('05b-grocery-aisles');
    // The end of the list, so the last row can be seen whole above the action
    // bar rather than assumed to be reachable.
    await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    await shot('05c-grocery-end');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Card).first);
    await until(tester, find.text('ابدأ الطهي'));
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
    await until(tester, find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('step-dot-')));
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

    // The step that carries 1٫5 has to be seen whole on a real screen. The
    // week's plan is generated, so it cannot be relied on to hold that step on
    // any given day; the recipe library can. The walk goes home, opens the
    // recipes, searches for the dish by name, and walks its steps to the one
    // that carries the separator. The finder is the step body itself (the 30pt
    // line), never any text on the screen, because the next-step line quotes
    // the following step and would match on its own. If the text is taller
    // than the space the screen gives it, the step scrolls, so the bottom is
    // dragged into view and kept as its own frame rather than trusted to fit.
    final stepBodyWithDecimal = find.byWidgetPredicate(
      (w) =>
          w is Text && w.style?.fontSize == 30 && (w.data ?? '').contains('٫'),
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // The size the library states, taken from the formatter and the file the
    // walk itself loaded, not typed in: the sentence was written by hand as
    // "103 وصفة" when the library went to 103, and stayed behind when the
    // formatter moved to the plural its last unit takes (ثلاث وصفات). A walk
    // bound this way cannot drift from the app it is walking, and the store
    // copy gate is what keeps the claimed number and the data file in step.
    final libraryCount = S('ar').recipeCount(repo.recipes.length);
    await tester.ensureVisible(find.text('الوصفات'));
    await tester.tap(find.text('الوصفات'));
    await until(tester, find.text(libraryCount));
    // The library is content, so it gets a frame of its own before the search
    // narrows it: the kitchens and the dish names are what a reader judges.
    await shot('07e-recipes-library');
    // The library states its own size, and this is the line a reader checks the
    // listing against, so a screen that states a different number than the file
    // it was handed fails here on a phone as well as in the copy gate.
    expect(
      find.text(libraryCount),
      findsOneWidget,
      reason: 'the library is not the size the listing claims: '
          '"$libraryCount" for ${repo.recipes.length} recipes',
    );
    // The library's first screen is all one kitchen, because that is the order
    // the file is in. Search for a dish from one of the newer kitchens so the
    // frame shows the label actually changing, not just a longer list.
    await tester.enterText(find.byType(TextField).first, 'كشري');
    await tester.pumpAndSettle();
    await shot('07f-recipes-egyptian');
    // A dish from the last content pass, so the newest kitchens are seen on a
    // phone and not only in the library list. Yemeni had two dishes before
    // this pass and has four now.
    await tester.enterText(find.byType(TextField).first, 'زربيان');
    await tester.pumpAndSettle();
    // The keyboard takes half the screen and the list builds only what it
    // shows, so a card can be missing from the tree rather than merely
    // off-screen. Dismiss the keyboard before looking for a dish by name.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('زربيان باللحم'));
    await until(tester, find.text('ابدأ الطهي'));
    await shot('07g-recipes-yemeni');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    // Typing straight after a pop loses the text on a device: the keyboard is
    // requested while the incoming route is still being served, the platform
    // drops the request, and the field never receives what was typed. Focus the
    // field with a tap, let the frame settle, and only then type.
    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'كبة');
    // One wait in this file: until() rather than a settle, so a search that
    // never lands fails naming the dish it waited for and the labels the screen
    // does show.
    await until(tester, find.text('كبة بالصينية'));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('كبة بالصينية'));
    await until(tester, find.text('ابدأ الطهي'));
    await tester.tap(find.text('ابدأ الطهي'));
    await until(tester, find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('step-dot-')));

    final bars = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key as ValueKey<String>).value.startsWith('step-dot-'),
    );
    var decimalFound = false;
    for (var i = 0; i < bars.evaluate().length; i++) {
      if (stepBodyWithDecimal.evaluate().isNotEmpty) {
        decimalFound = true;
        break;
      }
      await tester.tap(bars.at(i));
      await tester.pumpAndSettle();
    }
    expect(decimalFound, isTrue, reason: 'the kibbeh steps lost 1٫5');
    await shot('07c-cook-decimal-step');
    final scroller = find.byType(SingleChildScrollView);
    if (scroller.evaluate().isNotEmpty) {
      await tester.drag(scroller.first, const Offset(0, -400));
      await tester.pumpAndSettle();
    }
    await shot('07d-cook-decimal-bottom');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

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
