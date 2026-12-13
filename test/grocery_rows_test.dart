import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/data/planner.dart';
import 'package:mealplangrocerylist/features/plan/grocery_page.dart';

/// A shopping list answers "how much do I need". Two recipes wanting one and
/// two teaspoons of the same spice have to read as three teaspoons, not as two
/// amounts the shopper adds up in the aisle.
void main() {
  GroceryRow row(List<(double, String)> amounts, {int recipes = 1}) =>
      GroceryRow('cumin', [
        for (var i = 0; i < amounts.length; i++)
          GroceryLine(
            ingredientId: 'cumin',
            qty: amounts[i].$1,
            unit: amounts[i].$2,
            recipeIds: ['r${i % recipes}'],
          ),
      ]);

  test('amounts in the same unit are summed', () {
    expect(row([(1, 'tsp'), (2, 'tsp')]).totals(arabic: false), '3 tsp');
  });

  test('units that cannot be added stay separate', () {
    final text = row([(1, 'tsp'), (2, 'pinch')]).totals(arabic: false);
    expect(text.contains('1 tsp'), isTrue);
    expect(text.contains('2 pinches'), isTrue);
    expect(text, contains(' + '));
  });

  test('the breakdown names the recipes only when more than one asked', () {
    final single = row([(1, 'tsp')]);
    expect(single.breakdown((id) => 'وصفة'), '');
    final shared = row([(1, 'tsp'), (2, 'tsp')], recipes: 2);
    expect(shared.breakdown((id) => 'وصفة $id'), 'وصفة r0، وصفة r1');
  });
}
