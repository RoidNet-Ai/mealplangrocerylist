import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/upgrade/iap_config.dart';
import 'package:mealplangrocerylist/upgrade/pro_store.dart';

/// The gate has to hold something back, and a build that cannot take a
/// payment has to hold nothing back. Both are cheap to state and expensive to
/// get wrong in the store.
void main() {
  test('a build with no store key locks nothing', () {
    expect(ProStore.instance.configured, isFalse);
    expect(ProStore.instance.gating, isFalse);
  });

  test('the free recipes are fewer than the library', () {
    final all = jsonDecode(
      File('assets/data/recipes_all.json').readAsStringSync(),
    ) as List<dynamic>;
    expect(all, isNotEmpty);
    expect(IapConfig.freeRecipes, greaterThan(0));
    expect(IapConfig.freeRecipes, lessThan(all.length));
  });

  test('the pantry packs leave something to sell', () {
    final pantry = jsonDecode(
      File('assets/data/pantry.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final packs = pantry['packs'] as List<dynamic>;
    final subs = pantry['substitutions'] as List<dynamic>;
    expect(packs, isNotEmpty);
    expect(subs, isNotEmpty);
    expect(IapConfig.freePacks, lessThan(packs.length));
  });
}
