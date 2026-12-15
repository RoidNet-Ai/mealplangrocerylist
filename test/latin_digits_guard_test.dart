import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/core/arabic_plural.dart';
import 'package:mealplangrocerylist/core/strings.dart';

/// Muhammad's rule (2026-12-15): Latin digits (0-9) in every app and
/// language, Arabic included — never Arabic-Indic digits. This guard fails
/// if one returns in code, UI strings or bundled content, and proves the
/// conversion helpers normalise any that arrive inside content.
void main() {
  final arabicIndic = RegExp('[\\u0660-\\u0669\\u06F0-\\u06F9]');

  test('digits helpers always produce Latin digits', () {
    expect(const S('ar').digits(60), '60');
    expect(const S('ar').digits('4 وجبات'), '4 وجبات');
    expect(arDigits(105), '105');
    expect(
      const S('ar').minutes(60),
      isNot(matches(arabicIndic)),
    );
    expect(const S('ar').weekSummary(4, 4), contains('4'));
    expect(const S('ar').weekSummary(4, 4), isNot(matches(arabicIndic)));
  });

  test('no Arabic-Indic digit in lib or bundled content', () {
    final offenders = <String>[];
    for (final root in ['lib', 'assets/data']) {
      for (final entity in Directory(root).listSync(recursive: true)) {
        if (entity is! File) continue;
        if (!entity.path.endsWith('.dart') &&
            !entity.path.endsWith('.json')) {
          continue;
        }
        if (arabicIndic.hasMatch(entity.readAsStringSync())) {
          offenders.add(entity.path);
        }
      }
    }
    expect(offenders, isEmpty, reason: 'Latin digits only: $offenders');
  });
}
