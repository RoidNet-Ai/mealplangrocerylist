import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/data/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ContentRepository repo;
  setUpAll(() async => repo = await ContentRepository.load());

  test('library has at least 45 recipes, both core cuisines present', () {
    expect(repo.recipes.length, greaterThanOrEqualTo(45));
    expect(repo.recipes.where((r) => r.cuisine == 'levantine'), isNotEmpty);
    expect(repo.recipes.where((r) => r.cuisine == 'gulf'), isNotEmpty);
    expect(
      repo.recipes.where((r) => r.hasTag('vegetarian')).length,
      greaterThanOrEqualTo(8),
    );
  });

  test('every recipe is complete in English and Arabic', () {
    for (final r in repo.recipes) {
      expect(r.nameEn.trim(), isNotEmpty, reason: r.id);
      expect(r.nameAr.trim(), isNotEmpty, reason: r.id);
      expect(r.descEn.trim(), isNotEmpty, reason: r.id);
      expect(r.descAr.trim(), isNotEmpty, reason: r.id);
      expect(r.tipsEn.trim(), isNotEmpty, reason: r.id);
      expect(r.tipsAr.trim(), isNotEmpty, reason: r.id);
      expect(r.leftoverEn.trim(), isNotEmpty, reason: r.id);
      expect(r.leftoverAr.trim(), isNotEmpty, reason: r.id);
      expect(r.stepsEn.length, greaterThanOrEqualTo(5), reason: r.id);
      expect(r.stepsAr.length, r.stepsEn.length, reason: r.id);
      expect(r.ingredients, isNotEmpty, reason: r.id);
      for (final step in r.stepsAr) {
        expect(step.trim(), isNotEmpty, reason: r.id);
      }
    }
  });

  test('every ingredient reference resolves and has a real quantity', () {
    for (final r in repo.recipes) {
      for (final item in r.ingredients) {
        expect(
          repo.ingredients.containsKey(item.ingredientId),
          isTrue,
          reason: '${r.id} -> ${item.ingredientId}',
        );
        expect(
          item.qty,
          greaterThan(0),
          reason: '${r.id} -> ${item.ingredientId}',
        );
      }
    }
  });

  test('pantry packs and substitution cards point at real ingredients', () {
    expect(repo.packs.length, 2);
    for (final pack in repo.packs) {
      expect(pack.items, isNotEmpty);
      for (final item in pack.items) {
        expect(
          repo.ingredients.containsKey(item.ingredientId),
          isTrue,
          reason: '${pack.id} -> ${item.ingredientId}',
        );
      }
    }
    expect(repo.substitutions.length, greaterThanOrEqualTo(12));
    for (final sub in repo.substitutions) {
      expect(sub.forIngredientIds, isNotEmpty);
      for (final id in sub.forIngredientIds) {
        expect(repo.ingredients.containsKey(id), isTrue, reason: id);
      }
      expect(sub.useEn.trim(), isNotEmpty);
      expect(sub.useAr.trim(), isNotEmpty);
    }
  });
}
