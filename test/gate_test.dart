import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/data/models.dart';
import 'package:mealplangrocerylist/upgrade/gate.dart';
import 'package:mealplangrocerylist/upgrade/pro_store.dart';

/// The gate is fail-closed and free is 35% per cuisine, capped at 100.
void main() {
  test('billing failure never unlocks the paid tier', () {
    expect(ProStore.instance.pro, isFalse);
    expect(ProStore.instance.gating, isTrue);
  });

  test('free count is 35% rounded up, capped at 100 per section', () {
    expect(Gate.freeCountFor(0), 0);
    expect(Gate.freeCountFor(5), 2);
    expect(Gate.freeCountFor(65), 23);
    expect(Gate.freeCountFor(1000), 100);
  });

  test('free recipes are 35% of every cuisine in the library', () {
    final raw = jsonDecode(
      File('assets/data/recipes_all.json').readAsStringSync(),
    ) as List<dynamic>;
    final all = [
      for (final entry in raw)
        Recipe.fromJson(entry as Map<String, dynamic>),
    ];
    final free = Gate.freeRecipeIds(all);
    final byCuisine = <String, int>{};
    final freeByCuisine = <String, int>{};
    for (final recipe in all) {
      byCuisine[recipe.cuisine] = (byCuisine[recipe.cuisine] ?? 0) + 1;
      if (free.contains(recipe.id)) {
        freeByCuisine[recipe.cuisine] =
            (freeByCuisine[recipe.cuisine] ?? 0) + 1;
      }
    }
    for (final entry in byCuisine.entries) {
      expect(
        freeByCuisine[entry.key] ?? 0,
        Gate.freeCountFor(entry.value),
        reason: entry.key,
      );
      expect(freeByCuisine[entry.key] ?? 0, greaterThan(0));
    }
    expect(free.length, lessThan(all.length));
    // A locked recipe stays locked; a rewarded unlock opens exactly it.
    final locked = all.firstWhere((r) => !free.contains(r.id));
    expect(
      Gate.isUnlocked(locked, all, pro: false, rewardedIds: const {}),
      isFalse,
    );
    expect(
      Gate.isUnlocked(locked, all, pro: false, rewardedIds: {locked.id}),
      isTrue,
    );
    expect(
      Gate.isUnlocked(locked, all, pro: true, rewardedIds: const {}),
      isTrue,
    );
  });

  test('pantry and substitutions leave something to sell', () {
    final pantry = jsonDecode(
      File('assets/data/pantry.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final packs = pantry['packs'] as List<dynamic>;
    final subs = pantry['substitutions'] as List<dynamic>;
    expect(Gate.freeCountFor(packs.length), lessThan(packs.length));
    expect(
      Gate.freeSubstitutionCount(subs.length),
      lessThan(subs.length),
    );
    expect(Gate.freeSubstitutionCount(subs.length), greaterThan(0));
  });
}
