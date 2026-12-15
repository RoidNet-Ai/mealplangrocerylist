import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The planner treats a pot that covers two nights as its selling point: it
/// buys for it, cooks it once and fills tomorrow's slot with it. That only
/// works if the pot actually makes enough food for two nights.
///
/// Half the library was tagged that way at one point, including dips, breads
/// and four-portion trays that are one dinner for a family. A tag sprinkled on
/// ordinary dishes is not a feature; it is a claim the shopping list then has to
/// honour.
///
/// The rule is the one the shopping depends on: six portions or more. Six is
/// two nights for a household of three, or two nights and a lunch for two.
void main() {
  final recipes = jsonDecode(
    File('assets/data/recipes_all.json').readAsStringSync(),
  ) as List<dynamic>;

  test('a pot that covers two nights makes at least six portions', () {
    final twoNight = <String, int>{};
    for (final r in recipes.cast<Map<String, dynamic>>()) {
      if (r['covers'] == 2) {
        twoNight[r['id'] as String] = r['baseServings'] as int;
      }
    }
    expect(
      twoNight,
      isNotEmpty,
      reason: 'nothing covers two nights, so this guard tests nothing',
    );
    for (final entry in twoNight.entries) {
      expect(
        entry.value,
        greaterThanOrEqualTo(6),
        reason: '${entry.key} claims two nights on ${entry.value} portions',
      );
    }
  });

  test('most of the library is still a single dinner', () {
    final twoNight = recipes
        .cast<Map<String, dynamic>>()
        .where((r) => r['covers'] == 2)
        .length;
    // The feature has to stay a feature. If most pots cover two nights, the
    // tag has stopped distinguishing anything and the planner has no choice
    // left to make.
    expect(
      twoNight / recipes.length,
      lessThan(0.35),
      reason: '$twoNight of ${recipes.length} recipes cover two nights',
    );
  });
}
