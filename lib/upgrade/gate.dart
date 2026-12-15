import 'dart:math' as math;

import '../data/models.dart';

/// The free/paid gate, in one place so every entry point agrees.
///
/// Muhammad's rule: 35% of each section is free, capped at 100 open items
/// per section. Here a section is a cuisine (kitchen). The free set is
/// computed from the whole library, never from a filtered/search result,
/// so searching for a locked recipe cannot pull it into the free window.
abstract final class Gate {
  static const double freeFraction = 0.35;
  static const int freeCapPerSection = 100;

  /// Free items in a section of [total]: 35% rounded up, capped at 100.
  static int freeCountFor(int total) {
    if (total <= 0) return 0;
    return math.min(freeCapPerSection, (total * freeFraction).ceil());
  }

  /// Ids of the free recipes: the first [freeCountFor] of each cuisine,
  /// in library order.
  static Set<String> freeRecipeIds(List<Recipe> all) {
    final byCuisine = <String, List<Recipe>>{};
    for (final recipe in all) {
      byCuisine.putIfAbsent(recipe.cuisine, () => []).add(recipe);
    }
    final free = <String>{};
    for (final section in byCuisine.values) {
      free.addAll(section.take(freeCountFor(section.length)).map((r) => r.id));
    }
    return free;
  }

  /// True when [recipe] may be opened: subscriber, free section item, or
  /// unlocked by a rewarded ad. Fail-closed: anything else stays locked,
  /// including when billing is unreachable or unconfigured.
  static bool isUnlocked(
    Recipe recipe,
    List<Recipe> all, {
    required bool pro,
    required Set<String> rewardedIds,
  }) {
    if (pro || rewardedIds.contains(recipe.id)) return true;
    return freeRecipeIds(all).contains(recipe.id);
  }

  /// Every recipe id a non-subscriber may use (planner, swaps, lists).
  static Set<String> allowedRecipeIds(
    List<Recipe> all, {
    required bool pro,
    required Set<String> rewardedIds,
  }) {
    if (pro) return all.map((r) => r.id).toSet();
    return {...freeRecipeIds(all), ...rewardedIds};
  }

  /// Free substitution cards: 35% of the cards, capped like any section.
  static int freeSubstitutionCount(int total) => freeCountFor(total);
}
