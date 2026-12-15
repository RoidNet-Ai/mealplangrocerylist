import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A line whose first strong character is a digit resolves its paragraph left
/// to right, so ١ من ١٤ renders as fourteen of one. Every Arabic line that
/// begins with a numeral has to carry its direction explicitly.
void main() {
  final startsWithDigit = RegExp(r'^[\u0660-\u0669]');
  // A single number and its unit (٥٠٠ غ) has nothing to swap with, so it is
  // not this defect. Two numbers in one line are, because their order is what
  // the reader gets wrong.
  // A decimal or thousands separator joins one number, it does not separate two. ١٫١ كغ is a
  // single quantity, and counting ٫ as a separator made this gate fail on it, which is a false
  // positive: there is no order for the reader to get wrong in a single decimal.
  final hasTwoNumbers = RegExp(
    r'[\u0660-\u0669]+\s*[^\u0660-\u0669\s\u066B\u066C][^\u0660-\u0669]*[\u0660-\u0669]+',
  );

  testWidgets(
    'no Arabic line starting with a digit is left to resolve itself',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({'lang': 'ar'});
      final storage = (await tester.runAsync(Storage.load))!;
      final repo = (await tester.runAsync(ContentRepository.load))!;
      await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
      await tester.pumpAndSettle();

      final offenders = <String>[];
      // The denominator: a matcher that matches nothing passes silently, so the gate says how many
      // digit-leading lines it actually looked at.
      var examined = 0;
      void check(String where) {
        for (final w in tester.widgetList<Text>(find.byType(Text))) {
          final data = w.data ?? '';
          if (!startsWithDigit.hasMatch(data)) continue;
          examined++;
          if (!hasTwoNumbers.hasMatch(data)) continue;
          if (w.textDirection == TextDirection.rtl) continue;
          offenders.add('$where: $data');
        }
      }

      check('home');
      await tester.tap(find.text('الوصفات'));
      await tester.pumpAndSettle();
      check('recipes');
      await tester.tap(find.textContaining('مقلوبة').first);
      await tester.pumpAndSettle();
      check('recipe');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('خطّط وجبات الأسبوع'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('التالي'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('جهّز خطة الأسبوع'));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      check('plan');
      await tester.tap(find.text('قائمة التسوق'));
      await tester.pumpAndSettle();
      check('grocery');

      expect(
        examined,
        greaterThan(0),
        reason:
            'no Arabic line starting with a digit was examined at all: the matcher saw nothing, '
            'so a pass here would mean nothing',
      );
      expect(offenders, isEmpty, reason: offenders.join('\n'));
    },
  );
}
