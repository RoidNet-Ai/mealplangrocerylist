import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/repository.dart';

/// The recipe list labels each card with its kitchen. The label is built from
/// the cuisine id, so a cuisine with no label prints "pack_something" on the
/// card. The library grew from two kitchens to six; this keeps the labels and
/// the data from drifting apart in either direction.
///
/// What this cannot see: whether the label reads well next to the time and the
/// difficulty on a narrow card. The emulator frame is the check for that.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ContentRepository repo;
  setUpAll(() async => repo = await ContentRepository.load());

  test('every kitchen in the library has a label in both languages', () {
    final kitchens = repo.recipes.map((r) => r.cuisine).toSet();
    expect(kitchens.length, greaterThanOrEqualTo(6));
    for (final cuisine in kitchens) {
      for (final code in ['en', 'ar']) {
        final s = S(code);
        final label = s.t('pack_$cuisine');
        expect(
          label,
          isNot('pack_$cuisine'),
          reason: 'no $code label for the $cuisine kitchen',
        );
        expect(label.trim(), isNotEmpty);
      }
    }
  });

  test('the library covers the kitchens it claims and stays complete', () {
    final kitchens = repo.recipes.map((r) => r.cuisine).toSet();
    expect(
      kitchens,
      containsAll([
        'levantine',
        'gulf',
        'egyptian',
        'turkish',
        'maghrebi',
        'iraqi',
        'yemeni',
      ]),
    );
    expect(repo.recipes.length, greaterThanOrEqualTo(45));
    // Every kitchen should be more than one dish: a single recipe reads as a
    // sample rather than a kitchen you can cook from.
    for (final cuisine in kitchens) {
      final dishes = repo.recipes.where((r) => r.cuisine == cuisine);
      expect(
        dishes.length,
        greaterThanOrEqualTo(2),
        reason: '$cuisine has ${dishes.length} dish(es)',
      );
    }
  });
}
