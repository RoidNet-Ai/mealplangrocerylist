import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Arabic numbers use a decimal separator that is not a full stop. A step that
/// says ١.٥ لتر reads as a sentence ending after the one, and a cook scaling a
/// recipe cannot tell ١٫٥ from ١٥.
void main() {
  final badPair = RegExp(r'[\u0660-\u0669]\.[\u0660-\u0669]');

  test('no content file puts a full stop between Arabic-Indic digits', () {
    final offenders = <String>[];
    for (final file in Directory(
      'assets/data',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final text = file.readAsStringSync();
      for (final match in badPair.allMatches(text)) {
        final start = match.start < 40 ? 0 : match.start - 40;
        final end = match.end + 20 > text.length ? text.length : match.end + 20;
        offenders.add('${file.path}: …${text.substring(start, end)}…');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Arabic amounts must use the Arabic decimal separator:\n'
          '${offenders.join('\n')}',
    );
  });

  test('the content actually parses and keeps its Arabic steps', () {
    final raw = File('assets/data/recipes_all.json').readAsStringSync();
    final recipes = jsonDecode(raw) as List;
    expect(recipes, isNotEmpty);
    final withAmounts = recipes.where((r) {
      final steps = (r as Map)['steps'];
      if (steps is! Map) return false;
      final ar = steps['ar'];
      return ar is List && ar.any((s) => s is String && s.contains('٫'));
    });
    expect(withAmounts, isNotEmpty, reason: 'expected some scaled amounts');
  });
}
