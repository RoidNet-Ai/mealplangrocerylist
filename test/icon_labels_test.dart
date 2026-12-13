import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An icon button with no tooltip and no semantics label announces nothing to
/// a screen reader, and its tap target is invisible to anything that addresses
/// controls by name. The guard is the class, not the screens it appeared on.

/// Icon-only tap targets that announce nothing. An InkWell around an Icon is
/// not an IconButton, so a sweep that only reads IconButton misses exactly the
/// place where cards, rows and tiles get written.
List<String> silentIconControls(WidgetTester tester) {
  final out = <String>[];
  for (final element in tester.allElements) {
    final widget = element.widget;
    if (widget is! InkWell &&
        widget is! InkResponse &&
        widget is! GestureDetector) {
      continue;
    }
    // Already covered by the IconButton rule, and it carries its own name.
    var insideNamedButton = false;
    element.visitAncestorElements((ancestor) {
      if (ancestor.widget is IconButton ||
          ancestor.widget is PopupMenuButton<Object?>) {
        insideNamedButton = true;
        return false;
      }
      // An InkWell builds its own GestureDetector; count the outer one only.
      if (widget is GestureDetector &&
          (ancestor.widget is InkWell || ancestor.widget is InkResponse)) {
        insideNamedButton = true;
        return false;
      }
      return true;
    });
    if (insideNamedButton) continue;

    var icons = 0;
    var texts = 0;
    var named = false;
    void walk(Element e) {
      final w = e.widget;
      if (w is Icon) icons++;
      if (w is Text) texts++;
      if (w is Tooltip && (w.message ?? '').isNotEmpty) named = true;
      if (w is Semantics && (w.properties.label ?? '').isNotEmpty) named = true;
      e.visitChildElements(walk);
    }

    element.visitChildElements(walk);
    if (icons > 0 && texts == 0 && !named) {
      out.add(
        '${element.widget.runtimeType} at ${element.debugGetCreatorChain(1)}',
      );
    }
  }
  return out;
}

void main() {
  test('every IconButton in lib carries a name', () {
    final offenders = <String>[];
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final src = file.readAsStringSync();
      for (final match in RegExp(
        r'(IconButton|PopupMenuButton)(\.\w+)?(<[^>]*>)?\(',
      ).allMatches(src)) {
        var depth = 0;
        var i = match.start;
        while (i < src.length) {
          if (src[i] == '(') depth++;
          if (src[i] == ')') {
            depth--;
            if (depth == 0) break;
          }
          i++;
        }
        final block = src.substring(match.start, i + 1);
        if (!block.contains('tooltip:') && !block.contains('semanticLabel')) {
          offenders.add(
            '${file.path}:${src.substring(0, match.start).split('\n').length}',
          );
        }
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'IconButtons with no tooltip or semantics label:\n'
          '${offenders.join('\n')}',
    );
  });

  testWidgets('the checker itself flags a silent icon and passes a named one', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              // Silent: an icon in an InkWell with nothing said about it.
              InkWell(
                key: const ValueKey('silent'),
                onTap: () {},
                child: const Icon(Icons.star),
              ),
              // Named: same shape, with a tooltip.
              InkWell(
                key: const ValueKey('named'),
                onTap: () {},
                child: const Tooltip(
                  message: 'مفضّل',
                  child: Icon(Icons.favorite),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final flagged = silentIconControls(tester);
    expect(flagged.length, 1, reason: 'exactly the silent one: $flagged');
  });

  testWidgets('every IconButton on a rendered Arabic screen has a tooltip', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();

    void check(String where) {
      final unnamed = tester
          .widgetList<IconButton>(find.byType(IconButton))
          .where((b) => (b.tooltip ?? '').isEmpty)
          .length;
      expect(unnamed, 0, reason: 'unnamed IconButton on the $where screen');
    }

    void checkIcons(String where) {
      final flagged = silentIconControls(tester);
      expect(
        flagged,
        isEmpty,
        reason: 'silent icon controls on $where: $flagged',
      );
    }

    check('home');
    checkIcons('home');
    await tester.tap(find.text('خطّط وجبات الأسبوع'));
    await tester.pumpAndSettle();
    check('wizard');
    checkIcons('wizard');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      check('wizard step');
      checkIcons('wizard step');
    }
    await tester.tap(find.text('جهّز خطة الأسبوع'));
    await tester.pumpAndSettle();
    check('plan');
    checkIcons('plan');
    await tester.tap(find.text('قائمة التسوق'));
    await tester.pumpAndSettle();
    check('grocery');
    checkIcons('grocery');

    // The screens where a cook actually taps things.
    // Drop the tree first: re-pumping the same widget keeps the route stack.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الوصفات').first);
    await tester.pumpAndSettle();
    checkIcons('recipes');
    final recipe = find.textContaining('مقلوبة').first;
    if (recipe.evaluate().isNotEmpty) {
      await tester.tap(recipe);
      await tester.pumpAndSettle();
      checkIcons('recipe');
      final start = find.text('ابدأ الطهي');
      if (start.evaluate().isNotEmpty) {
        await tester.tap(start);
        await tester.pumpAndSettle();
        checkIcons('cook');
      }
    }

    // The screens the first pass did not visit.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    for (final tab in ['الإعدادات', 'القائمة']) {
      final target = find.text(tab);
      if (target.evaluate().isEmpty) continue;
      await tester.tap(target.first);
      await tester.pumpAndSettle();
      checkIcons(tab);
    }
  });
}
