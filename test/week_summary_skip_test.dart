import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/planner.dart';
import 'package:mealplangrocerylist/data/repository.dart';

/// The line above the week used to count the dinners that were planned, not the
/// dinners that are cooked. Skip a night and the summary still claimed five
/// dinners while one card said "no cooking", which is the app arguing with
/// itself in the place a person reads first.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ContentRepository repo;
  late Planner planner;
  setUpAll(() async {
    repo = await ContentRepository.load();
    planner = Planner(repo);
  });

  test('a week with no skips reads the same as before', () {
    final plan = planner.buildPlan(
      people: 3,
      dinners: 4,
      packId: 'levantine',
      diet: 'any',
      allowLeftovers: false,
      seed: 5,
    );
    for (final code in kLocales) {
      final s = S(code);
      expect(
        s.weekSummaryLine(plan.dinners, plan.people, 0),
        s.weekSummary(plan.dinners, plan.people),
      );
    }
  });

  test('a skipped night is counted in the summary, in both languages', () {
    final plan = planner.buildPlan(
      people: 3,
      dinners: 5,
      packId: 'levantine',
      diet: 'any',
      allowLeftovers: false,
      seed: 5,
    );
    final skipped = plan.skipPot(plan.cookingSlots.first.dinnerIndex);
    expect(skipped.skipped, hasLength(1));
    expect(
      skipped.activeCookingSlots,
      hasLength(4),
      reason: 'a skipped pot is neither cooked nor shopped for',
    );
    expect(
      skipped.cookingSlots,
      hasLength(5),
      reason: 'the slot still exists, it is marked skipped',
    );

    final en = S('en').weekSummaryLine(5, 3, 1);
    expect(en, contains('4'));
    expect(en, contains('one night'));
    expect(en, isNot(contains('%')));

    final ar = S('ar').weekSummaryLine(5, 3, 1);
    expect(ar, contains('٤'));
    expect(ar, contains('ليلة واحدة'));
    expect(ar, isNot(contains('%')));
  });

  test('the Arabic night count takes its own form at each number', () {
    // 3 to 10 take the plural, 11 and up the singular: the same rule the rest
    // of the app follows, so the line does not read as machine Arabic.
    final s = S('ar');
    expect(s.weekSummaryLine(7, 3, 2), contains('ليلتين'));
    expect(s.weekSummaryLine(7, 3, 3), contains('ليالٍ'));
    expect(s.weekSummaryLine(12, 3, 11), contains('ليلة'));
  });

  test('a skipped night leaves its dish out of the shopping', () {
    final plan = planner.buildPlan(
      people: 3,
      dinners: 5,
      packId: 'levantine',
      diet: 'any',
      allowLeftovers: false,
      seed: 5,
    );
    final skipped = plan.skipPot(plan.cookingSlots.first.dinnerIndex);
    final before = plan.activeCookingSlots.map((s) => s.recipe.id).toSet();
    final after = skipped.activeCookingSlots.map((s) => s.recipe.id).toSet();
    expect(after, isNot(before));
    expect(after, hasLength(before.length - 1));
  });
}
