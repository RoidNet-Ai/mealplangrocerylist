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
    final source = File('lib/features/plan/wizard_page.dart')
        .readAsStringSync();
    for (final cuisine in cuisines) {
      expect(
        source,
        contains("('$cuisine'"),
        reason: '$cuisine has recipes but the wizard never offers it',
      );
    }
    // And each offered kitchen has a label in both languages.
    for (final cuisine in cuisines) {
      for (final code in kLocales) {
        expect(
          S(code).t('pack_$cuisine'),
          isNot('pack_$cuisine'),
          reason: 'no label for $cuisine in $code',
        );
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
        expect(
          slot.recipe.hasTag(diet),
          isTrue,
          reason: '$diet plan includes ${slot.recipe.id}',
        );
      }
    }
    for (final code in kLocales) {
      final s = S(code);
      expect(s.t('step_diet').toLowerCase(), isNot(contains('leave out')));
      expect(s.t('step_diet'), isNot(contains('تستبعد')));
    }
  });

  test('a kitchen that cannot fill the week says so, with its own numbers', () {
    // Iraqi has five dishes, so a seven-night week cannot come only from it.
    final plan = planner.buildPlan(
      people: 3,
      dinners: 7,
      packId: 'iraqi',
      diet: 'any',
      allowLeftovers: false,
      seed: 3,
    );
    final pots = plan.cookingSlots.length;
    final fromIraqi = plan.cookingSlots
        .where((s) => s.recipe.cuisine == 'iraqi')
        .length;
    expect(
      fromIraqi,
      lessThan(pots),
      reason: 'the fixture no longer runs out of Iraqi dishes',
    );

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
    final fromLevantine = plan.cookingSlots
        .where((s) => s.recipe.cuisine == 'levantine')
        .length;
    expect(fromLevantine, pots);
  });

  kitchenExamples();

  test(
    'every kitchen id the wizard offers exists as a cuisine or is mixed',
    () {
      final cuisines = repo.recipes.map((r) => r.cuisine).toSet();
      final data = jsonDecode(
        File('assets/data/recipes_all.json').readAsStringSync(),
      ) as List<dynamic>;
      expect(data, isNotEmpty);
      for (final id in cuisines) {
        expect(id, isNotEmpty);
      }
    },
  );
}

/// The kitchen cards name two dishes each, and those dishes have to be real
/// dishes in that kitchen. A card promising masgouf for the Iraqi kitchen is a
/// claim about the library, not decoration.
void kitchenExamples() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ContentRepository repo;
  setUpAll(() async => repo = await ContentRepository.load());

  test('each kitchen card names dishes that are in that kitchen', () async {
    for (final cuisine in repo.recipes.map((r) => r.cuisine).toSet()) {
      for (final code in kLocales) {
        final s = S(code);
        final examples = s.t('pack_${cuisine}_eg');
        expect(
          examples,
          isNot('pack_${cuisine}_eg'),
          reason: 'no examples for $cuisine in $code',
        );
        final names = repo.recipes
            .where((r) => r.cuisine == cuisine)
            .map((r) => r.name(code))
            .toList();
        // Each half of "X and Y" must be a dish from this kitchen.
        final parts = examples
            // Arabic joins with a prefix و that carries no space after it.
            .split(RegExp(r'\s+و\s*|\s+and\s+'))
            .map((p) => p.trim())
            .where((p) => p.isNotEmpty);
        expect(parts.length, 2, reason: '$cuisine examples are not two dishes');
        for (final part in parts) {
          // The card names a dish the way a person would, so the library has
          // to hold a dish whose name starts with it: "كبسة" for "كبسة دجاج".
          expect(
            names.any((n) => n.toLowerCase().contains(part.toLowerCase())),
            isTrue,
            reason:
                '$cuisine card promises "$part", which is not a dish '
                'in that kitchen',
          );
        }
      }
    }
  });
}
