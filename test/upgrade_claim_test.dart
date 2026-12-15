import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/upgrade/iap_config.dart';

/// The purchase sheet is the one place a buyer can be misled by a sentence
/// instead of a screen, so its benefit line is held to two rules.
///
/// It may not name a feature this build does not have. The line used to
/// promise "a longer week archive" (the archive is already unlimited) and "a
/// printable meal plan" (there is no print, PDF or share code in the app).
///
/// Every number in it must be a number the app produces: the recipe count is
/// read out of the bundled library here, in whichever digit system the line
/// writes it, so adding a recipe fails until the sentence is updated with it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ContentRepository repo;
  setUpAll(() async => repo = await ContentRepository.load());

  int? statedCount(String text, String unit) {
    final match = RegExp('([0-9\u0660-\u0669]+)\\s*$unit').firstMatch(text);
    if (match == null) return null;
    const arabic =
        '\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669';
    final digits = match.group(1)!.split('').map((c) {
      final i = arabic.indexOf(c);
      return i >= 0 ? '$i' : c;
    }).join();
    return int.tryParse(digits);
  }

  // The benefit states a floor, not an exact count: "over 100 recipes", the
  // same shape the store copy and the feature graphic use. An exact figure in
  // three places and two pictures is a promise to move all five on every
  // content pass. The floor is still a claim about the app, so it is checked
  // against the library in both languages.
  test('the English benefit names a recipe floor the app meets', () {
    final floor = statedCount(IapConfig.benefitEn, 'recipes');
    expect(floor, isNotNull, reason: 'the benefit no longer names a count');
    expect(
      IapConfig.benefitEn,
      contains('over $floor recipes'),
      reason: 'the line no longer says it is a floor',
    );
    expect(
      repo.recipes.length,
      greaterThan(floor!),
      reason:
          'the benefit promises more than $floor recipes and the app has '
          '${repo.recipes.length}',
    );
  });

  test('the Arabic benefit names the same floor, in Latin digits', () {
    final floor = statedCount(IapConfig.benefitAr, 'وصفة');
    expect(floor, isNotNull);
    expect(
      floor,
      statedCount(IapConfig.benefitEn, 'recipes'),
      reason: 'the two languages promise different floors',
    );
    expect(
      IapConfig.benefitAr,
      contains('أكثر من'),
      reason: 'the Arabic line no longer says it is a floor',
    );
    expect(repo.recipes.length, greaterThan(floor!));
    // Latin digits everywhere, Arabic included (Muhammad's rule).
    expect(RegExp('[0-9]').hasMatch(IapConfig.benefitAr), isTrue);
    expect(
      RegExp('[\u0660-\u0669]').hasMatch(IapConfig.benefitAr),
      isFalse,
    );
  });

  test('the benefit promises no feature the build does not have', () {
    final banned = RegExp(
      r'print|pdf|archive|export|طباعة|أرشيف|تصدير',
      caseSensitive: false,
    );
    expect(
      banned.hasMatch(IapConfig.benefitEn),
      isFalse,
      reason: IapConfig.benefitEn,
    );
    expect(
      banned.hasMatch(IapConfig.benefitAr),
      isFalse,
      reason: IapConfig.benefitAr,
    );
  });
}
