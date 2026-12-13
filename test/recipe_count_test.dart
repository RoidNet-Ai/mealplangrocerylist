import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/core/strings.dart';

/// The library's own count, as the screen states it.
///
/// The walk asserts the Arabic phrase on a phone, so the phrase itself has to
/// agree with its number at every value a filter can produce, not only at 53.
void main() {
  test('the Arabic count agrees with the number', () {
    final ar = S('ar');
    expect(ar.recipeCount(1), 'وصفة واحدة');
    expect(ar.recipeCount(2), 'وصفتان');
    expect(ar.recipeCount(5), '٥ وصفات');
    expect(ar.recipeCount(11), '١١ وصفة');
    expect(ar.recipeCount(53), '٥٣ وصفة');
  });

  test('the English count uses Latin digits and the right plural', () {
    final en = S('en');
    expect(en.recipeCount(1), '1 recipe');
    expect(en.recipeCount(53), '53 recipes');
  });
}
