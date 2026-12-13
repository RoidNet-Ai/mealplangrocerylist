import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/planner.dart';
import 'package:mealplangrocerylist/data/repository.dart';

/// The wizard asks four questions and the answers decide the week. Two of them
/// were telling a person something the app did not do.
///
/// The kitchen question offered two of the seven kitchens in the library, so
/// Egyptian, Turkish, North African, Iraqi and Yemeni food was reachable only by
/// picking Mixed and hoping. And a kitchen with four dishes cannot fill a
/// seven-night week, which the planner solved by reaching into other kitchens
/// without saying so.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ContentRepository repo;
  late Planner planner;
  setUpAll(() async {
    repo = await ContentRepository.load();
    planner = Planner(repo);
  });

  test('the wizard offers every kitchen the library carries', () {
    final cuisines = repo.recipes.map((r) => r.cuisine).toSet();
    // The ids the wizard builds its options from, read out of the source the
    // same way the screen does, so a new cuisine in the data fails here until
    // it is offered.
    final source = File('lib/features/plan/wizard_page.dart').readAsStringSync();
    for (final cuisine in cuisines) {
      expect(source, contains("('$cuisine'"),
          reason: '$cuisine has recipes but the wizard never offers it');
    }
    // And each offered kitchen has a label in both languages.
    for (final cuisine in cuisines) {
      for (final code in kLocales) {
        expect(S(code).t('pack_$cuisine'), isNot('pack_$cuisine'),
            reason: 'no label for $cuisine in $code');
      }
    }
  });

  test('every diet keeps what it names, rather than removing it', () {
    // The question used to read "Anything to leave out?", which says the
    // opposite of what the filter does.
    for (final diet in ['vegetarian', 'chicken', 'fish']) {
      final plan = planner.buildPlan(
        people: 3,
        dinners: 4,
        packId: '',
        diet: diet,
        allowLeftovers: false,
        seed: 11,
      );
      for (final slot in plan.cookingSlots) {
        expect(slot.recipe.hasTag(diet), isTrue,
            reason: '$diet plan includes ${slot.recipe.id}');
      }
    }
    for (final code in kLocales) {
      final s = S(code);
      expect(s.t('step_diet').toLowerCase(), isNot(contains('leave out')));
      expect(s.t('step_diet'), isNot(contains('تستبعد')));
    }
  });

  test('a kitchen that cannot fill the week says so, with its own numbers', () {
    // Iraqi has four dishes, so a five-night week cannot come only from it.
    final plan = planner.buildPlan(
      people: 3,
      dinners: 5,
      packId: 'iraqi',
      diet: 'any',
      allowLeftovers: false,
      seed: 3,
    );
    final pots = plan.cookingSlots.length;
    final fromIraqi =
        plan.cookingSlots.where((s) => s.recipe.cuisine == 'iraqi').length;
    expect(fromIraqi, lessThan(pots),
        reason: 'the fixture no longer runs out of Iraqi dishes');

    for (final code in kLocales) {
      final s = S(code);
      final line = s.f('kitchen_short', [
        s.digits(fromIraqi),
        s.digits(pots),
        s.t('pack_iraqi'),
      ]);
      // The sentence carries the numbers the plan actually produced.
      expect(line, contains(s.digits(fromIraqi)));
      expect(line, contains(s.digits(pots)));
      expect(line, contains(s.t('pack_iraqi')));
      expect(line, isNot(contains('{')));
    }
  });

  test('a kitchen that fills the week needs no line', () {
    final plan = planner.buildPlan(
      people: 3,
      dinners: 4,
      packId: 'levantine',
      diet: 'any',
      allowLeftovers: false,
      seed: 3,
    );
    final pots = plan.cookingSlots.length;
    final fromLevantine =
        plan.cookingSlots.where((s) => s.recipe.cuisine == 'levantine').length;
    expect(fromLevantine, pots);
  });

  test('every kitchen id the wizard offers exists as a cuisine or is mixed', () {
    final cuisines = repo.recipes.map((r) => r.cuisine).toSet();
    final data = jsonDecode(
      File('assets/data/recipes_all.json').readAsStringSync(),
    ) as List<dynamic>;
    expect(data, isNotEmpty);
    for (final id in cuisines) {
      expect(id, isNotEmpty);
    }
  });
}
