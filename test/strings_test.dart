import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/core/strings.dart';

void main() {
  test('no Arabic string carries the slips that have bitten us before', () {
    final ar = S.bank;
    expect(ar.length, greaterThan(100));

    // "طهي" (cooking) must never be written "طبي". Word-initial only, so
    // "طبية" (medical) and "التطبيق" (the app) stay fine.
    final cookTypo = RegExp(r'(^|\s)طبي(?![ةيق])');
    // Bare alef where standard Arabic needs a hamza.
    final bareTo = RegExp(r'(^|\s)الى(\s|$)');
    final bareIf = RegExp(r'(^|\s)اذا(\s|$)');
    final bareSpoon = RegExp(r'(^|\s)ملعقه');

    for (final entry in ar.entries) {
      final text = entry.value;
      expect(
        cookTypo.hasMatch(text),
        isFalse,
        reason: '${entry.key}: ${entry.value}',
      );
      expect(
        bareTo.hasMatch(text),
        isFalse,
        reason: '${entry.key}: ${entry.value}',
      );
      expect(
        bareIf.hasMatch(text),
        isFalse,
        reason: '${entry.key}: ${entry.value}',
      );
      expect(
        bareSpoon.hasMatch(text),
        isFalse,
        reason: '${entry.key}: ${entry.value}',
      );
    }
  });

  test('the time chips name the work in full', () {
    final s = const S('ar');
    expect(s.t('prep'), startsWith('التحضير'));
    expect(s.t('cook'), startsWith('الطهي'));
    expect(s.f('cook', ['50']), 'الطهي 50 د');
    expect(s.f('prep', ['20']), 'التحضير 20 د');
  });
}
