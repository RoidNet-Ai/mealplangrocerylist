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

  // The class of bug this guards: a string that arrives from an asset and is
  // rendered raw never passes through the digit converter, so it shows Latin
  // digits in an Arabic sentence. The widget that renders the cook-safety line
  // does convert, but the data must not depend on every future caller
  // remembering to.
  test('no Arabic string in a content file carries a Latin digit', () {
    final latinDigit = RegExp(r'[0-9]');
    final arabicLetter = RegExp(r'[\u0621-\u064A]');
    final offenders = <String>[];
    void walk(Object? node, String path) {
      if (node is Map) {
        node.forEach((k, v) => walk(v, '$path/$k'));
      } else if (node is List) {
        for (var i = 0; i < node.length; i++) {
          walk(node[i], '$path[$i]');
        }
      } else if (node is String &&
          latinDigit.hasMatch(node) &&
          arabicLetter.hasMatch(node)) {
        offenders.add(
          '$path: ${node.length > 60 ? node.substring(0, 60) : node}',
        );
      }
    }

    for (final file in Directory(
      'assets/data',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      walk(jsonDecode(file.readAsStringSync()), file.path);
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Arabic content must carry Arabic-Indic digits:\n'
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
