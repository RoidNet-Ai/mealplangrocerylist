import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/data/planner.dart';
import 'package:mealplangrocerylist/data/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ContentRepository repo;
  late Planner planner;
  setUpAll(() async {
    repo = await ContentRepository.load();
    planner = Planner(repo);
  });

  test('plan has exactly the nights asked for', () {
    for (final dinners in [3, 4, 5, 6, 7]) {
      final plan = planner.buildPlan(
        people: 4,
        dinners: dinners,
        packId: 'levantine',
        diet: 'any',
        allowLeftovers: true,
        seed: 42,
      );
      expect(plan.slots.length, dinners);
      expect(plan.cookingSlots.length, lessThanOrEqualTo(dinners));
      expect(plan.slots.map((s) => s.dinnerIndex), [
        for (var i = 1; i <= dinners; i++) i,
      ]);
    }
  });

  test('servings cover people times the nights a pot feeds', () {
    final plan = planner.buildPlan(
      people: 3,
      dinners: 6,
      packId: 'gulf',
      diet: 'any',
      allowLeftovers: true,
      seed: 7,
    );
    for (final slot in plan.cookingSlots) {
      final nights = plan.slots
          .where((s) => s.recipe.id == slot.recipe.id)
          .length;
      expect(slot.servings, 3 * nights);
    }
  });

  test('same seed rebuilds the same week', () {
    Plan build() => planner.buildPlan(
      people: 2,
      dinners: 4,
      packId: 'levantine',
      diet: 'any',
      allowLeftovers: true,
      seed: 99,
    );
    expect(
      build().cookingSlots.map((s) => s.recipe.id).toList(),
      build().cookingSlots.map((s) => s.recipe.id).toList(),
    );
  });

  test('vegetarian plans only use vegetarian recipes', () {
    for (var seed = 0; seed < 20; seed++) {
      final plan = planner.buildPlan(
        people: 4,
        dinners: 5,
        packId: 'levantine',
        diet: 'vegetarian',
        allowLeftovers: true,
        seed: seed,
      );
      for (final slot in plan.cookingSlots) {
        expect(
          slot.recipe.hasTag('vegetarian'),
          isTrue,
          reason: '${slot.recipe.id} at seed $seed',
        );
      }
    }
  });

  test('leftovers off means one pot per night', () {
    final plan = planner.buildPlan(
      people: 4,
      dinners: 5,
      packId: 'levantine',
      diet: 'any',
      allowLeftovers: false,
      seed: 5,
    );
    expect(plan.cookingSlots.length, 5);
    expect(plan.slots.where((s) => s.isLeftover), isEmpty);
    for (final slot in plan.cookingSlots) {
      expect(slot.servings, 4);
    }
  });

  test('grocery list scales with the number of people', () {
    GroceryLine line(String id, int people) => planner
        .groceryList(
          planner.buildPlan(
            people: people,
            dinners: 3,
            packId: 'levantine',
            diet: 'any',
            allowLeftovers: false,
            seed: 11,
          ),
        )
        .firstWhere((l) => l.ingredientId == id);

    final small = line('salt', 2);
    final big = line('salt', 8);
    expect(big.qty, closeTo(small.qty * 4, 0.001));
    expect(small.unit, big.unit);
  });

  test('grocery list merges an ingredient used by two pots', () {
    final plan = planner.buildPlan(
      people: 4,
      dinners: 7,
      packId: '',
      diet: 'any',
      allowLeftovers: true,
      seed: 3,
    );
    final lines = planner.groceryList(plan);
    final ids = lines.map((l) => '${l.ingredientId}|${l.unit}').toList();
    expect(ids.toSet().length, ids.length, reason: 'duplicate grocery line');
    expect(lines.any((l) => l.recipeIds.length > 1), isTrue);
  });

  test('quantities format the way a shopper reads them', () {
    expect(Planner.formatQty(1200, 'g'), '1.2 kg');
    expect(Planner.formatQty(320, 'g'), '320 g');
    expect(Planner.formatQty(2500, 'ml'), '2.5 L');
    expect(Planner.formatQty(1.4, 'tsp'), '1.5 tsp');
    expect(Planner.formatQty(2.2, 'piece'), '3 pieces');
    // Arabic separates the digits with a comma, not a full stop.
    expect(Planner.formatQty(1200, 'g', arabic: true), '1\u066B2 كغ');
    expect(Planner.formatQty(1200, 'g'), '1.2 kg');
  });

  test('a pot can be swapped without losing its nights or the plan id', () {
    final plan = planner.buildPlan(
      people: 4,
      dinners: 6,
      packId: 'levantine',
      diet: 'any',
      allowLeftovers: true,
      seed: 11,
    );
    final pot = plan.cookingSlots.first;
    final alt = planner.alternatives(plan).first;
    final next = plan.withRecipeAt(pot.dinnerIndex, alt);
    expect(
      next.createdAt,
      plan.createdAt,
      reason: 'shopping ticks stay attached',
    );
    expect(next.slots.length, plan.slots.length);
    expect(
      next.cookingSlots
          .firstWhere((s) => s.dinnerIndex == pot.dinnerIndex)
          .servings,
      pot.servings,
    );
    var seen = false;
    for (final slot in next.slots.where(
      (s) => s.dinnerIndex >= pot.dinnerIndex,
    )) {
      if (!slot.isLeftover) {
        if (seen) break;
        seen = true;
      }
      expect(slot.recipe.id, alt.id);
    }
    final lines = planner.groceryList(next).map((l) => l.ingredientId).toSet();
    expect(
      alt.ingredients.any((i) => lines.contains(i.ingredientId)),
      isTrue,
      reason: 'the shopping list follows the new recipe',
    );
  });

  test('skipping a night drops its shopping lines and can be undone', () {
    final plan = planner.buildPlan(
      people: 3,
      dinners: 5,
      packId: 'gulf',
      diet: 'any',
      allowLeftovers: true,
      seed: 3,
    );
    final pot = plan.cookingSlots.first;
    final before = planner.groceryList(plan).length;
    final skipped = plan.skipPot(pot.dinnerIndex);
    expect(
      skipped.activeCookingSlots.length,
      plan.activeCookingSlots.length - 1,
    );
    expect(planner.groceryList(skipped).length, lessThan(before));
    final back = Plan.fromJson(skipped.toJson(), repo);
    expect(back.skipped, {pot.dinnerIndex});
    expect(
      planner.groceryList(back).length,
      planner.groceryList(skipped).length,
    );
    final restored = skipped.restorePot(pot.dinnerIndex);
    expect(restored.skipped, isEmpty);
    expect(planner.groceryList(restored).length, before);
  });
}
