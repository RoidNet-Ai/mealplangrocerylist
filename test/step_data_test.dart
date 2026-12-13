import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/features/recipes/step_data.dart';

/// A wrong amount in a cooking app is worse than no amount, so every rule
/// here is about silence rather than about coverage.
void main() {
  List<({String name, String amount})> list(List<(String, String)> pairs) =>
      pairs.map((p) => (name: p.$1, amount: p.$2)).toList();

  test('a name that appears as whole words shows its amount', () {
    final out = stepIngredients(
      step: 'اقلِ البصل المقطع في نفس القدر ٦ دقائق.',
      ingredients: list([('بصل', '٢ حبة'), ('ثوم', '٤ فصوص')]),
    );
    expect(out.map((e) => e.name), ['بصل']);
    expect(out.single.amount, '٢ حبة');
  });

  test('the definite article does not hide a match', () {
    final out = stepIngredients(
      step: 'ضع الباذنجان المشوي فوقه.',
      ingredients: list([('باذنجان', '٢ حبة')]),
    );
    expect(out.map((e) => e.name), ['باذنجان']);
  });

  test('a partial word inside a longer one is not a match', () {
    final out = stepIngredients(
      step: 'رشّ زيتونًا أسود على الوجه.',
      ingredients: list([('زيت', '٣ ملاعق')]),
    );
    expect(out, isEmpty, reason: 'زيت must not match inside زيتونًا');
  });

  test('a name inside a longer name is dropped as the vague reading', () {
    final out = stepIngredients(
      step: 'أضف ملعقتين زيت زيتون واشوِها.',
      ingredients: list([('زيت', '٣ ملاعق'), ('زيت زيتون', '٢ ملعقة')]),
    );
    expect(out.map((e) => e.name), ['زيت زيتون']);
  });

  test('a step that names nothing shows nothing', () {
    final out = stepIngredients(
      step: 'اترك الخليط جانبًا حتى يبرد.',
      ingredients: list([('بصل', '٢ حبة'), ('ملح', '١ ملعقة')]),
    );
    expect(out, isEmpty);
  });

  test('two ingredients with the same name both stay out', () {
    final out = stepIngredients(
      step: 'أضف الملح.',
      ingredients: list([('ملح', '١ ملعقة'), ('ملح', '٢ ملعقة')]),
    );
    expect(out, isEmpty, reason: 'the same word cannot mean two amounts');
  });

  test('durations are read in both languages, in order', () {
    expect(
      stepDurations(
        'Roast at 220°C for 20 minutes.',
        arabic: false,
      ).map((d) => d.seconds),
      [1200],
    );
    expect(
      stepDurations(
        'اتركه ١٥ دقيقة ثم اشوِه ٢٠ دقيقة.',
        arabic: true,
      ).map((d) => d.seconds),
      [900, 1200],
    );
    expect(
      stepDurations('اقلِ ٦ دقائق، ثم اتركه ٦ دقائق.', arabic: true).length,
      1,
    );
    expect(stepDurations('قطّع الدجاجة إلى ثماني قطع.', arabic: true), isEmpty);
  });

  test('durations written as Arabic words are read from a fixed table', () {
    int? one(String text) {
      final list = stepDurations(text, arabic: true);
      return list.isEmpty ? null : list.first.seconds;
    }

    expect(one('حمّص الصنوبر في مقلاة جافة دقيقتين.'), 120);
    expect(one('اتركه خمس دقائق ثم اقلبه.'), 300);
    expect(one('اتركه عشر دقائق.'), 600);
    expect(one('اتركه ربع ساعة.'), 900);
    expect(one('اتركه نصف ساعة.'), 1800);
    expect(one('اتركه ساعة كاملة.'), 3600);
    expect(one('اتركه ساعتين.'), 7200);
    expect(one('اتركه دقيقة واحدة.'), 60);
    // "نصف ساعة" must not also count as a whole hour.
    expect(stepDurations('اتركه نصف ساعة.', arabic: true).length, 1);
    // A phrase that is not on the table stays silent.
    expect(one('اتركه حتى ينضج تمامًا.'), isNull);
  });

  test('a timer reads from the wall clock, so it survives a rebuild', () {
    final end = DateTime(2026, 12, 13, 4, 30);
    final decoded = decodeTimerEnd(encodeTimerEnd(end));
    expect(decoded, end);
    expect(decodeTimerEnd(null), isNull);
    expect(decodeTimerEnd('not json'), isNull);
  });
}
