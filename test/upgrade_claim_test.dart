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
    final match = RegExp(
      '([0-9\u0660-\u0669]+)\\s*$unit',
    ).firstMatch(text);
    if (match == null) return null;
    const arabic = '\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669';
    final digits = match.group(1)!.split('').map((c) {
      final i = arabic.indexOf(c);
      return i >= 0 ? '$i' : c;
    }).join();
    return int.tryParse(digits);
  }

  test('the English benefit names the recipe count the app ships', () {
    expect(statedCount(IapConfig.benefitEn, 'recipes'), repo.recipes.length);
  });

  test('the Arabic benefit names the same count, in its own digits', () {
    expect(statedCount(IapConfig.benefitAr, 'وصفة'), repo.recipes.length);
    // The line must actually use Arabic-Indic digits; a Latin number in an
    // Arabic sentence is the mixed-system defect the rest of the app avoids.
    expect(RegExp('[0-9]').hasMatch(IapConfig.benefitAr), isFalse);
  });

  test('the benefit promises no feature the build does not have', () {
    final banned = RegExp(
      r'print|pdf|archive|export|طباعة|أرشيف|تصدير',
      caseSensitive: false,
    );
    expect(banned.hasMatch(IapConfig.benefitEn), isFalse,
        reason: IapConfig.benefitEn);
    expect(banned.hasMatch(IapConfig.benefitAr), isFalse,
        reason: IapConfig.benefitAr);
  });
}
