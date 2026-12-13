import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/planner.dart';

/// Two rules about dots, checked together because they pull in opposite
/// directions: a dot between two digits is a decimal separator in Arabic, and
/// a dot at the end of a sentence is a full stop and must stay one.
void main() {
  const s = S('ar');

  test('a quantity uses the Arabic decimal separator', () {
    // Two steps by design: formatQty puts the separator in, and the screen
    // runs the result through the digit converter. Both are checked here so
    // neither can be dropped without a test going red.
    expect(Planner.formatQty(1.5, 'tsp', arabic: true), '1٫5 ملعقة صغيرة');
    expect(
      s.digits(Planner.formatQty(1.5, 'tsp', arabic: true)),
      '١٫٥ ملعقة صغيرة',
    );
    expect(Planner.formatQty(1.5, 'tsp'), '1.5 tsp');
  });

  test('a full stop survives the digit converter', () {
    expect(s.digits('تم.'), 'تم.');
    expect(s.digits('اخلط ٤ دقائق. ثم اتركه.'), 'اخلط ٤ دقائق. ثم اتركه.');
    expect(
      s.digits('٤.٥'),
      '٤.٥',
      reason: 'the converter must not touch a dot at all',
    );
  });

  test('no Arabic string in the tables turns a full stop into a separator', () {
    final offenders = <String>[];
    S.all('ar').forEach((key, value) {
      if (value.contains('\u066B')) offenders.add('$key: $value');
      // A sentence that has a stop must still have one after conversion.
      final converted = s.digits(value);
      if (value.endsWith('.') && !converted.endsWith('.')) {
        offenders.add('$key lost its full stop: $converted');
      }
    });
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
