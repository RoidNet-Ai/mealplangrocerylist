import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Muhammad's rule (2026-12-15): Latin digits (0-9) in every language,
/// Arabic included. Content files must not carry Arabic-Indic digits, and
/// amounts keep the Latin decimal point.
void main() {
  final arabicIndic = RegExp('[\\u0660-\\u0669\\u06F0-\\u06F9]');

  test('no content file carries an Arabic-Indic digit', () {
    final offenders = <String>[];
    for (final file in Directory(
      'assets/data',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      if (arabicIndic.hasMatch(file.readAsStringSync())) {
        offenders.add(file.path);
      }
    }
    expect(offenders, isEmpty, reason: 'Latin digits only: $offenders');
  });

  test('the content actually parses and keeps its Arabic steps', () {
    final raw = File('assets/data/recipes_all.json').readAsStringSync();
    final recipes = jsonDecode(raw) as List;
    expect(recipes, isNotEmpty);
    final withAmounts = recipes.where((r) {
      final steps = (r as Map)['steps'];
      if (steps is! Map) return false;
      final ar = steps['ar'];
      return ar is List &&
          ar.any((s) => s is String && RegExp(r'[0-9]').hasMatch(s));
    });
    expect(withAmounts, isNotEmpty, reason: 'expected some scaled amounts');
  });
}
