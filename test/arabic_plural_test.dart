import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/core/arabic_plural.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/features/recipes/step_data.dart';

/// Arabic nouns agree with the number in front of them: one takes the
/// singular, two has its own dual form, three to ten takes the plural, and
/// eleven and up goes back to the singular. A count glued to one fixed noun is
/// wrong at most values even when every digit is right.
void main() {
  const s = S('ar');

  test('the count picks the right noun form at every category', () {
    String minutes(int n) => arCount(
      n,
      one: 'دقيقة واحدة',
      two: 'دقيقتان',
      few: 'دقائق',
      many: 'دقيقة',
    );
    expect(minutes(1), 'دقيقة واحدة');
    expect(minutes(2), 'دقيقتان');
    expect(minutes(3), '3 دقائق');
    expect(minutes(10), '10 دقائق');
    expect(minutes(11), '11 دقيقة');
    expect(minutes(99), '99 دقيقة');
    expect(minutes(100), '100 دقيقة');
    expect(minutes(0), '0 دقيقة');
    // Only the number one is one. A remainder of one after a hundred is not,
    // and neither is a remainder of two: 101 takes the singular that follows
    // eleven and up, and 102 is not a dual.
    expect(minutes(101), '101 دقيقة');
    expect(minutes(102), '102 دقيقة');
    expect(minutes(103), '103 دقائق');
    expect(minutes(111), '111 دقيقة');
  });

  test('a lone one is a word, not a bare stroke', () {
    expect(s.minutes(1), 'دقيقة واحدة');
    expect(s.minutes(1).contains('1'), isFalse);
  });

  test('a timer label agrees with its number', () {
    String label(String step) => stepDurations(step, arabic: true).first.label;
    expect(label('اتركه 4 دقائق'), '4 دقائق');
    expect(label('اتركه 20 دقيقة'), '20 دقيقة');
    expect(label('اتركه 1 دقيقة'), 'دقيقة واحدة');
  });

  test('a pinch count agrees too', () {
    expect(
      arCount(2, one: 'رشّة واحدة', two: 'رشّتان', few: 'رشّات', many: 'رشّة'),
      'رشّتان',
    );
    expect(
      arCount(3, one: 'رشّة واحدة', two: 'رشّتان', few: 'رشّات', many: 'رشّة'),
      '3 رشّات',
    );
    expect(
      arCount(12, one: 'رشّة واحدة', two: 'رشّتان', few: 'رشّات', many: 'رشّة'),
      '12 رشّة',
    );
  });
}
