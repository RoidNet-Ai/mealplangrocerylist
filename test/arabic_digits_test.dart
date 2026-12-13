import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Latin digits in an Arabic screen: the class of bug, not the screens it
/// happened to appear on. Two guards, one static and one live.
///
/// Static: no Arabic string literal in lib/ may carry a Latin digit, and no
/// Arabic literal may interpolate a value without passing it through the digit
/// converter. Placeholders (%1) are not digits, so the string tables pass.
///
/// Live: every Arabic screen this test walks must render zero Latin digits.
/// That catches numbers that arrive through a formatter rather than a literal,
/// which no source scan can see.
void main() {
  final arabicLetter = RegExp(r'[\u0621-\u064A]');
  final latinDigit = RegExp(r'[0-9]');

  test('no Arabic literal in lib carries a Latin digit', () {
    final offenders = <String>[];
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        for (final match in RegExp(r"'([^'\\]|\\.)*'").allMatches(line)) {
          final literal = match.group(0)!;
          if (!arabicLetter.hasMatch(literal)) continue;
          // A regex written next to Arabic text is a pattern, not a label.
          final start = match.start;
          final isRaw = start > 0 && line[start - 1] == 'r';
          if (line.contains('RegExp(') || isRaw) continue;
          final bare = literal.replaceAll(RegExp(r'%[0-9]'), '');
          if (latinDigit.hasMatch(bare)) {
            offenders.add('${file.path}:${i + 1} $literal');
          }
        }
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Arabic text must not contain Latin digits:\n${offenders.join('\n')}',
    );
  });

  test('no Arabic literal interpolates a raw value', () {
    final offenders = <String>[];
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        for (final match in RegExp(r"'([^'\\]|\\.)*'").allMatches(line)) {
          final literal = match.group(0)!;
          if (!arabicLetter.hasMatch(literal) || !literal.contains(r'$')) {
            continue;
          }
          // Wrapped in the converter: safe by construction.
          if (RegExp(r'[dD]igits\(|[nN]um\(').hasMatch(literal) ||
              literal.contains('number(')) {
            continue;
          }
          offenders.add('${file.path}:${i + 1} $literal');
        }
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Arabic text that shows a value must pass it through digits():\n'
          '${offenders.join('\n')}',
    );
  });

  testWidgets('no Arabic screen renders a Latin digit', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();

    void checkScreen(String where) {
      final offenders = <String>[];
      for (final widget in tester.widgetList<Text>(find.byType(Text))) {
        final data = widget.data ?? widget.textSpan?.toPlainText() ?? '';
        if (latinDigit.hasMatch(data)) offenders.add(data);
      }
      expect(
        offenders,
        isEmpty,
        reason: 'Latin digits on the Arabic $where screen: $offenders',
      );
    }

    checkScreen('home');
    for (final tab in ['الوصفات', 'الخطة', 'القائمة', 'الإعدادات']) {
      final target = find.text(tab);
      if (target.evaluate().isEmpty) continue;
      await tester.tap(target.first);
      await tester.pumpAndSettle();
      checkScreen(tab);
    }
    // The recipe and cook screens are where amounts and durations live. The
    // recipe screen is a lazy list, so its lower half does not exist until it
    // is scrolled: the cook-safety line lives down there, and a check of the
    // first screenful would never have seen it. Both halves are checked, and
    // a screen that cannot be reached fails here instead of passing quietly.
    await tester.tap(find.text('الوصفات').first);
    await tester.pumpAndSettle();
    final recipe = find.textContaining('مقلوبة');
    expect(
      recipe,
      findsWidgets,
      reason: 'the recipes screen did not list مقلوبة, so nothing was checked',
    );
    await tester.tap(recipe.first);
    await tester.pumpAndSettle();
    checkScreen('recipe');
    final start = find.text('ابدأ الطهي');
    expect(
      start,
      findsOneWidget,
      reason: 'the recipe screen lost its cook button',
    );
    await tester.tap(start);
    await tester.pumpAndSettle();
    checkScreen('cook');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    checkScreen('recipe, scrolled to the cook-safety line');
  });
}
