import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/data/repository.dart';

/// The store listing says how many recipes and how many substitution cards the
/// app has. Those numbers live in two places, the copy and the data, and the
/// copy is the one nobody re-reads after a content pass: the library grew from
/// 36 dishes to 47 today and the Arabic line still said ٣٦.
///
/// Each claim is read out of the copy by its own phrase and compared with the
/// loaded data. A phrase that stops matching is a failure, not a skip, because
/// a reworded line would otherwise drop out of the gate silently.
///
/// What this cannot see: any claim the copy makes without one of these phrases,
/// and anything a store rewrites at upload time. It checks the numbers it knows
/// how to find, in both languages.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const files = {
    'en': 'fastlane/metadata/android/en-US/full_description.txt',
    'ar': 'fastlane/metadata/android/ar/full_description.txt',
  };

  int fromClaim(String text, String phrase, {required bool arabic}) {
    final digits = arabic ? r'[\u0660-\u0669]+' : r'\d+';
    final match = RegExp('($digits)\\s*$phrase').firstMatch(text);
    expect(
      match,
      isNotNull,
      reason: 'the copy no longer says "<number> $phrase"',
    );
    final raw = match!.group(1)!;
    return int.parse(
      arabic ? raw.split('').map((c) => '٠١٢٣٤٥٦٧٨٩'.indexOf(c)).join() : raw,
    );
  }

  late ContentRepository repo;
  setUpAll(() async => repo = await ContentRepository.load());

  test(
    'the recipe count in the store copy is the recipe count in the data',
    () {
      final en = File(files['en']!).readAsStringSync();
      final ar = File(files['ar']!).readAsStringSync();
      expect(
        fromClaim(en, 'original recipes', arabic: false),
        repo.recipes.length,
      );
      expect(fromClaim(ar, 'وصفة أصلية', arabic: true), repo.recipes.length);
    },
  );

  test('the substitution count in the copy is the card count in the data', () {
    final en = File(files['en']!).readAsStringSync();
    final ar = File(files['ar']!).readAsStringSync();
    expect(
      fromClaim(en, 'substitution cards', arabic: false),
      repo.substitutions.length,
    );
    expect(
      fromClaim(ar, 'بطاقة بديل', arabic: true),
      repo.substitutions.length,
    );
  });

  test('the pantry packs the copy names are the packs the app ships', () {
    final en = File(files['en']!).readAsStringSync();
    expect(repo.packs.length, 2);
    for (final pack in repo.packs) {
      // The copy says "Levantine and Gulf pantry packs"; the pack is named
      // "Levantine pantry". Compare the word that tells them apart.
      final word = pack.nameEn.split(' ').first;
      expect(
        en.contains(word),
        isTrue,
        reason: 'the listing never mentions the $word pantry',
      );
    }
  });
}
