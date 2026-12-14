import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/data/planner.dart';

/// A counted unit agrees with its number, in both languages.
///
/// The mistake this exists for: the Arabic branch of the quantity formatter
/// glued the numeral to one fixed noun, so a recipe for twelve servings read
/// "٣ حبة" and "٩ فص" while the English branch beside it said "3 pieces" and
/// "9 cloves". Every digit was right and the sentence was still wrong, which is
/// why the check reads the phrase rather than the figure.
void main() {
  const cases = <String, List<String>>{
    // one, two, three, eleven
    'piece': ['حبة واحدة', 'حبتان', '٣ حبات', '١١ حبة'],
    'clove': ['فص واحد', 'فصان', '٣ فصوص', '١١ فصًا'],
    'bunch': ['حزمة واحدة', 'حزمتان', '٣ حزمات', '١١ حزمة'],
    'can': ['علبة واحدة', 'علبتان', '٣ علب', '١١ علبة'],
    'slice': ['شريحة واحدة', 'شريحتان', '٣ شرائح', '١١ شريحة'],
  };

  for (final entry in cases.entries) {
    test('${entry.key} agrees with its number in Arabic', () {
      final unit = entry.key;
      final want = entry.value;
      expect(Planner.formatQty(1, unit, arabic: true), want[0]);
      expect(Planner.formatQty(2, unit, arabic: true), want[1]);
      expect(Planner.formatQty(3, unit, arabic: true), want[2]);
      expect(Planner.formatQty(11, unit, arabic: true), want[3]);
      // The same numbers still pluralise in English, and the change left it
      // alone.
      expect(Planner.formatQty(1, unit, arabic: false), contains('1 '));
      expect(Planner.formatQty(3, unit, arabic: false), startsWith('3 '));
      expect(Planner.formatQty(3, unit, arabic: false), isNot(contains(' 3 ')));
    });
  }

  test('a weight is a measure, not a count, and keeps its unit', () {
    // This decides the unit and the separator; the digits themselves are the
    // screen's job (S.digits), and the Arabic digits sweep is what holds that
    // end up. So the figure here stays Latin and only the unit is checked.
    expect(Planner.formatQty(1500, 'g', arabic: true), '1٫5 كغ');
    expect(Planner.formatQty(60, 'g', arabic: true), '60 غ');
    expect(Planner.formatQty(300, 'ml', arabic: true), '300 مل');
  });
}
