import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/data/repository.dart';

/// A recipe that handles raw meat, poultry, fish, shellfish or egg carries a
/// safety line, in both languages. Eight recipes used to ship without one:
/// fasolia, bamia, lamb_machboos, thareed, shrimp_biryani, shakshuka,
/// batata_harra_eggs and tuna_bulgur_salad. Thirty-six others already carried
/// a line, so those eight read as unfinished, and a beginner cooking chicken
/// through is not a style question.
///
/// The list is by ingredient id, not by name: 'eggplant' contains 'egg' and a
/// substring match over names flags it wrongly.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ContentRepository repo;
  setUpAll(() async => repo = await ContentRepository.load());

  const rawProtein = {
    'beef_cubes',
    'beef_mince',
    'chicken_breast',
    'chicken_thighs',
    'chicken_whole',
    'eggs',
    'lamb_mince',
    'lamb_shoulder',
    'shrimp',
    'tuna_can',
    'white_fish',
  };

  test('the guard has something to guard', () {
    // A set of ids that matches no recipe would make every check below pass
    // over an empty list.
    final withProtein = repo.recipes
        .where(
          (r) => r.ingredients.any((i) => rawProtein.contains(i.ingredientId)),
        )
        .toList();
    expect(withProtein.length, greaterThanOrEqualTo(20));
    expect(
      withProtein.any(
        (r) => r.ingredients.any((i) => i.ingredientId == 'eggs'),
      ),
      isTrue,
    );
    expect(
      withProtein.any(
        (r) => r.ingredients.any((i) => i.ingredientId == 'shrimp'),
      ),
      isTrue,
    );
  });

  test('every recipe with raw protein or egg carries a safety line in both languages', () {
    final missing = [
      for (final r in repo.recipes)
        if (r.ingredients.any((i) => rawProtein.contains(i.ingredientId)) &&
            (r.safetyEn.trim().isEmpty || r.safetyAr.trim().isEmpty))
          r.id,
    ];
    expect(missing, isEmpty, reason: 'no cook safety line: $missing');
  });

  test('a temperature in the English line is the same number in the Arabic line', () {
    const arabicDigits = '0123456789';
    final mismatched = <String>[];
    var checked = 0;
    for (final r in repo.recipes) {
      final match = RegExp(r'(\d{2,3})\s*°C').firstMatch(r.safetyEn);
      if (match == null) continue;
      checked++;
      final celsius = int.parse(match.group(1)!);
      final arabic = celsius
          .toString()
          .split('')
          .map((c) => arabicDigits[int.parse(c)])
          .join();
      // The Arabic line writes the number in Arabic-Indic digits and the unit
      // as °م; a line left in Latin digits would read as a different system on
      // an Arabic screen.
      if (!r.safetyAr.contains(arabic) || !r.safetyAr.contains('°م')) {
        mismatched.add('${r.id}: en $celsius°C, ar "${r.safetyAr}"');
      }
    }
    expect(
      checked,
      greaterThanOrEqualTo(25),
      reason: 'temperature lines found: $checked',
    );
    expect(mismatched, isEmpty);
  });
}
