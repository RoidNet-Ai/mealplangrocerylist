import 'dart:math' as math;

import '../core/arabic_plural.dart';

import 'models.dart';
import 'repository.dart';

/// One dinner in a plan. A pot that covers two nights produces two slots: the
/// cooking night and the leftover night.
class MealSlot {
  const MealSlot({
    required this.recipe,
    required this.people,
    required this.servings,
    required this.dinnerIndex,
    required this.isLeftover,
  });

  final Recipe recipe;
  final int people;

  /// Portions to cook in this pot (people x nights the pot covers).
  final int servings;

  /// 1-based position of this dinner in the week.
  final int dinnerIndex;
  final bool isLeftover;
}

class Plan {
  const Plan({
    required this.people,
    required this.dinners,
    required this.packId,
    required this.diet,
    required this.allowLeftovers,
    required this.seed,
    required this.slots,
    required this.createdAt,
    this.skipped = const {},
  });

  final int people;
  final int dinners;
  final String packId;
  final String diet;
  final bool allowLeftovers;
  final int seed;
  final List<MealSlot> slots;
  final DateTime createdAt;

  /// Dinner indexes of pots the user chose not to cook (eating out, away).
  final Set<int> skipped;

  /// Distinct pots to cook, in order.
  List<MealSlot> get cookingSlots =>
      slots.where((s) => !s.isLeftover).toList(growable: false);

  /// Pots that still go on the shopping list.
  List<MealSlot> get activeCookingSlots =>
      cookingSlots.where((s) => !skipped.contains(s.dinnerIndex)).toList();

  Set<String> get usedRecipeIds => {for (final s in slots) s.recipe.id};

  Plan copyWith({List<MealSlot>? slots, Set<int>? skipped}) => Plan(
    people: people,
    dinners: dinners,
    packId: packId,
    diet: diet,
    allowLeftovers: allowLeftovers,
    seed: seed,
    slots: slots ?? this.slots,
    createdAt: createdAt,
    skipped: skipped ?? this.skipped,
  );

  /// Puts another recipe in the pot that cooks on [dinnerIndex], keeping the
  /// nights it covers and the portions it was planned for.
  Plan withRecipeAt(int dinnerIndex, Recipe recipe) {
    final next = <MealSlot>[];
    var current = recipe;
    for (final s in slots) {
      if (!s.isLeftover) {
        if (s.dinnerIndex == dinnerIndex) current = recipe;
        next.add(
          MealSlot(
            recipe: s.dinnerIndex == dinnerIndex ? recipe : s.recipe,
            people: s.people,
            servings: s.servings,
            dinnerIndex: s.dinnerIndex,
            isLeftover: false,
          ),
        );
      } else {
        next.add(
          MealSlot(
            recipe: current,
            people: s.people,
            servings: s.servings,
            dinnerIndex: s.dinnerIndex,
            isLeftover: true,
          ),
        );
      }
    }
    return copyWith(slots: next);
  }

  /// Drops this pot, and its leftover night, from the shopping list.
  Plan skipPot(int dinnerIndex) => copyWith(skipped: {...skipped, dinnerIndex});

  Plan restorePot(int dinnerIndex) =>
      copyWith(skipped: {...skipped}..remove(dinnerIndex));

  Map<String, dynamic> toJson() => {
    'people': people,
    'dinners': dinners,
    'packId': packId,
    'diet': diet,
    'allowLeftovers': allowLeftovers,
    'seed': seed,
    'createdAt': createdAt.toIso8601String(),
    'skipped': skipped.toList(),
    'slots': [
      for (final s in slots)
        {
          'recipeId': s.recipe.id,
          'servings': s.servings,
          'dinnerIndex': s.dinnerIndex,
          'isLeftover': s.isLeftover,
        },
    ],
  };

  static Plan fromJson(Map<String, dynamic> json, ContentRepository repo) {
    final people = json['people'] as int;
    return Plan(
      people: people,
      dinners: json['dinners'] as int,
      packId: json['packId'] as String,
      diet: json['diet'] as String,
      allowLeftovers: json['allowLeftovers'] as bool,
      seed: json['seed'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      skipped: ((json['skipped'] as List?) ?? const []).cast<int>().toSet(),
      slots: [
        for (final raw in (json['slots'] as List<dynamic>))
          if (repo.recipe((raw as Map<String, dynamic>)['recipeId'] as String)
              case final recipe?)
            MealSlot(
              recipe: recipe,
              people: people,
              servings: raw['servings'] as int,
              dinnerIndex: raw['dinnerIndex'] as int,
              isLeftover: raw['isLeftover'] as bool,
            ),
      ],
    );
  }
}

/// One line of the shopping list: an ingredient, its total quantity, and the
/// recipes that asked for it.
class GroceryLine {
  GroceryLine({
    required this.ingredientId,
    required this.qty,
    required this.unit,
    required this.recipeIds,
  });

  final String ingredientId;
  final double qty;
  final String unit;
  final List<String> recipeIds;
}

class Planner {
  Planner(this.repo);

  final ContentRepository repo;

  static const diets = ['any', 'vegetarian', 'chicken', 'fish'];

  List<Recipe> _candidates(String diet, [Set<String>? allowedIds]) {
    final pool = allowedIds == null
        ? repo.recipes
        : repo.recipes.where((r) => allowedIds.contains(r.id)).toList();
    return switch (diet) {
      'vegetarian' =>
        pool.where((r) => r.hasTag('vegetarian')).toList(),
      'chicken' => pool.where((r) => r.hasTag('chicken')).toList(),
      'fish' => pool.where((r) => r.hasTag('fish')).toList(),
      _ => pool.toList(),
    };
  }

  /// Stable pseudo-random score so the same seed always rebuilds the same week.
  int _score(String id, int seed) {
    var hash = 2166136261 ^ seed;
    for (final unit in id.codeUnits) {
      hash = (hash ^ unit) * 16777619 & 0xFFFFFFFF;
    }
    return hash;
  }

  static const _proteinTags = ['chicken', 'beef', 'lamb', 'fish', 'vegetarian'];

  String _protein(Recipe r) =>
      _proteinTags.firstWhere(r.hasTag, orElse: () => 'other');

  Plan buildPlan({
    required int people,
    required int dinners,
    required String packId,
    required String diet,
    required bool allowLeftovers,
    int? seed,
    Set<String>? allowedIds,
  }) {
    final planSeed = seed ?? DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF;
    final candidates = _candidates(diet, allowedIds)
      ..sort((a, b) {
        final packA = a.cuisine == packId ? 0 : 1;
        final packB = b.cuisine == packId ? 0 : 1;
        if (packA != packB) return packA.compareTo(packB);
        return _score(a.id, planSeed).compareTo(_score(b.id, planSeed));
      });

    final chosen = <Recipe>[];
    final slots = <MealSlot>[];
    var remaining = dinners;
    String? lastProtein;

    while (remaining > 0 && candidates.isNotEmpty) {
      if (chosen.length == candidates.length) chosen.clear();
      Recipe? pick;
      for (final candidate in candidates) {
        if (chosen.contains(candidate)) continue;
        final covers = allowLeftovers ? candidate.covers : 1;
        // Prefer pots that do not overshoot the remaining nights.
        if (covers > remaining) continue;
        // Prefer a different main protein from the previous dinner.
        if (pick == null ||
            (_protein(pick) == lastProtein &&
                _protein(candidate) != lastProtein)) {
          pick = candidate;
          if (_protein(candidate) != lastProtein) break;
        }
      }
      if (pick == null) {
        // Every remaining pot is larger than the nights left: take the smallest.
        final rest = candidates.where((c) => !chosen.contains(c)).toList()
          ..sort((a, b) {
            final ca = allowLeftovers ? a.covers : 1;
            final cb = allowLeftovers ? b.covers : 1;
            return ca.compareTo(cb);
          });
        if (rest.isEmpty) break;
        pick = rest.first;
      }

      final covered = math.min(allowLeftovers ? pick.covers : 1, remaining);
      final servings = people * covered;
      for (var night = 0; night < covered; night++) {
        slots.add(
          MealSlot(
            recipe: pick,
            people: people,
            servings: servings,
            dinnerIndex: dinners - remaining + night + 1,
            isLeftover: night > 0,
          ),
        );
      }
      chosen.add(pick);
      lastProtein = _protein(pick);
      remaining -= covered;
    }

    return Plan(
      people: people,
      dinners: dinners,
      packId: packId,
      diet: diet,
      allowLeftovers: allowLeftovers,
      seed: planSeed,
      slots: slots,
      createdAt: DateTime.now(),
    );
  }

  /// Recipes that could replace a pot: same diet, not already in the week.
  List<Recipe> alternatives(Plan plan, [Set<String>? allowedIds]) {
    final used = plan.usedRecipeIds;
    return _candidates(plan.diet, allowedIds).where((r) => !used.contains(r.id)).toList()
      ..sort((a, b) {
        final packA = a.cuisine == plan.packId ? 0 : 1;
        final packB = b.cuisine == plan.packId ? 0 : 1;
        if (packA != packB) return packA.compareTo(packB);
        return a.name('en').compareTo(b.name('en'));
      });
  }

  /// Totals the ingredients of every cooked pot, scaled to its servings.
  List<GroceryLine> groceryList(Plan plan) {
    final merged = <String, GroceryLine>{};
    for (final slot in plan.activeCookingSlots) {
      final factor = slot.servings / slot.recipe.baseServings;
      for (final item in slot.recipe.ingredients) {
        final normalised = _normalise(item.unit, item.qty * factor);
        final key = '${item.ingredientId}|${normalised.unit}';
        final existing = merged[key];
        if (existing == null) {
          merged[key] = GroceryLine(
            ingredientId: item.ingredientId,
            qty: normalised.qty,
            unit: normalised.unit,
            recipeIds: [slot.recipe.id],
          );
        } else {
          merged[key] = GroceryLine(
            ingredientId: existing.ingredientId,
            qty: existing.qty + normalised.qty,
            unit: existing.unit,
            recipeIds: [...existing.recipeIds, slot.recipe.id],
          );
        }
      }
    }
    final lines = merged.values.toList()
      ..sort((a, b) {
        final aisleA = repo.ingredient(a.ingredientId).aisle;
        final aisleB = repo.ingredient(b.ingredientId).aisle;
        final byAisle = aisleA.compareTo(aisleB);
        if (byAisle != 0) return byAisle;
        return a.ingredientId.compareTo(b.ingredientId);
      });
    return lines;
  }

  /// Grams and millilitres merge with their kilo and litre forms; everything
  /// else stays in its own unit.
  ({double qty, String unit}) _normalise(String unit, double qty) {
    switch (unit) {
      case 'kg':
        return (qty: qty * 1000, unit: 'g');
      case 'l':
        return (qty: qty * 1000, unit: 'ml');
      default:
        return (qty: qty, unit: unit);
    }
  }

  /// Rounds a shopping quantity to something a person can buy or measure.
  static String formatQty(double qty, String unit, {bool arabic = false}) {
    final text = _formatQty(qty, unit, arabic: arabic);
    // Arabic puts a comma-like separator between the digits, not a full stop:
    // 1.2 reads as two sentences, 1٫2 reads as one and a fifth.
    return text; // Latin digits and '.' in every language.
  }

  static String _formatQty(double qty, String unit, {bool arabic = false}) {
    switch (unit) {
      case 'g':
        if (qty >= 1000) {
          final kg = qty / 1000;
          return '${_trim(kg)} ${arabic ? 'كغ' : 'kg'}';
        }
        return '${_trim(_round(qty, 5))} ${arabic ? 'غ' : 'g'}';
      case 'ml':
        if (qty >= 1000) {
          final l = qty / 1000;
          return '${_trim(l)} ${arabic ? 'لتر' : 'L'}';
        }
        return '${_trim(_round(qty, 10))} ${arabic ? 'مل' : 'ml'}';
      // A counted unit agrees with its number in Arabic too. The English here
      // has always pluralised; the Arabic glued a numeral to one fixed noun, so
      // a recipe for twelve said "3 حبة" and "9 فص" where a reader expects
      // حبات and فصوص. arCount is the same rule the rest of the app uses.
      case 'piece':
        final n = qty.ceil();
        return arabic
            ? arCount(
                n,
                one: 'حبة واحدة',
                two: 'حبتان',
                few: 'حبات',
                many: 'حبة',
              )
            : '$n ${n == 1 ? 'piece' : 'pieces'}';
      case 'clove':
        final n = qty.ceil();
        return arabic
            ? arCount(n, one: 'فص واحد', two: 'فصان', few: 'فصوص', many: 'فصًا')
            : '$n ${n == 1 ? 'clove' : 'cloves'}';
      case 'bunch':
        final n = qty.ceil();
        return arabic
            ? arCount(
                n,
                one: 'حزمة واحدة',
                two: 'حزمتان',
                few: 'حزمات',
                many: 'حزمة',
              )
            : '$n ${n == 1 ? 'bunch' : 'bunches'}';
      case 'can':
        final n = qty.ceil();
        return arabic
            ? arCount(
                n,
                one: 'علبة واحدة',
                two: 'علبتان',
                few: 'علب',
                many: 'علبة',
              )
            : '$n ${n == 1 ? 'can' : 'cans'}';
      case 'slice':
        final n = qty.ceil();
        return arabic
            ? arCount(
                n,
                one: 'شريحة واحدة',
                two: 'شريحتان',
                few: 'شرائح',
                many: 'شريحة',
              )
            : '$n ${n == 1 ? 'slice' : 'slices'}';
      case 'tbsp':
        return '${_trim(_roundTo(qty, 0.5))} ${arabic ? 'ملعقة كبيرة' : 'tbsp'}';
      case 'tsp':
        return '${_trim(_roundTo(qty, 0.5))} ${arabic ? 'ملعقة صغيرة' : 'tsp'}';
      case 'pinch':
        // A pinch has a count like anything else: three recipes that each want
        // a pinch are three pinches, and "a pinch" for all three loses it.
        final pinches = qty.ceil();
        if (arabic) {
          return arCount(
            pinches,
            one: 'رشّة واحدة',
            two: 'رشّتان',
            few: 'رشّات',
            many: 'رشّة',
          );
        }
        return pinches == 1 ? 'a pinch' : '$pinches pinches';
      default:
        return '${_trim(qty)} $unit';
    }
  }

  static double _round(double value, int step) =>
      (value / step).ceil() * step.toDouble();

  static double _roundTo(double value, double step) =>
      (value / step).ceil() * step;

  static String _trim(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(1);
  }
}
