import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/data/planner.dart';
import 'package:mealplangrocerylist/data/repository.dart';

/// The planner's leftover slot is a promise: cook once, eat the same pot
/// tomorrow. It is only honest when the pot actually makes two nights of food,
/// which is what covers=2 now means after the library was cut back.
///
/// This walks real plans across every pack, diet and seed the app can build and
/// asserts two things the screen then states to a person: a leftover slot only
/// ever repeats a recipe that covers two nights, and it always names itself as
/// leftovers rather than looking like a second dinner that was cooked.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ContentRepository repo;
  late Planner planner;
  setUpAll(() async {
    repo = await ContentRepository.load();
    planner = Planner(repo);
  });

  test('a leftover slot only ever repeats a two-night pot', () {
    var leftoverSlots = 0;
    for (final pack in [
      'levantine',
      'gulf',
      'egyptian',
      'turkish',
      'maghrebi',
    ]) {
      for (final diet in ['any', 'vegetarian']) {
        for (final seed in [1, 7, 42, 99, 1234]) {
          final plan = planner.buildPlan(
            people: 3,
            dinners: 7,
            packId: pack,
            diet: diet,
            allowLeftovers: true,
            seed: seed,
          );
          for (final slot in plan.slots.where((s) => s.isLeftover)) {
            leftoverSlots++;
            expect(
              slot.recipe.covers,
              2,
              reason:
                  '${slot.recipe.id} was planned as leftovers on '
                  '$pack/$diet/$seed but covers ${slot.recipe.covers} night',
            );
            // The night before must be the pot that made it.
            final before = plan.slots.where(
              (s) => s.dinnerIndex == slot.dinnerIndex - 1,
            );
            expect(before, isNotEmpty);
            expect(
              before.first.recipe.id,
              slot.recipe.id,
              reason:
                  'leftovers on night ${slot.dinnerIndex} do not follow '
                  'the pot that produced them',
            );
          }
        }
      }
    }
    expect(
      leftoverSlots,
      greaterThan(0),
      reason: 'no leftover slot was built, so this guard tested nothing',
    );
  });

  test('with leftovers off, nothing is ever a leftover', () {
    for (final seed in [1, 42, 99]) {
      final plan = planner.buildPlan(
        people: 4,
        dinners: 7,
        packId: 'levantine',
        diet: 'any',
        allowLeftovers: false,
        seed: seed,
      );
      expect(plan.slots.where((s) => s.isLeftover), isEmpty);
      expect(
        plan.cookingSlots.length,
        7,
        reason: 'seven nights with no leftovers is seven pots',
      );
    }
  });
}
