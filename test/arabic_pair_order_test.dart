import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/core/strings.dart';

/// Two numbers in one Arabic sentence are a bidi hazard: digits are weak, so
/// the pair can swap and "5 من أصل 18" reads as "18 من أصل 5". This measures
/// where each number actually lands in RTL instead of trusting the eye.
List<double> _numberLefts(String text) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: const TextStyle(fontSize: 16)),
    textDirection: TextDirection.rtl,
  )..layout();
  final lefts = <double>[];
  var offset = 0;
  var inRun = false;
  for (final ch in text.characters) {
    final isDigit =
        '0123456789'.contains(
          ch,
        );
    if (isDigit && !inRun) {
      final boxes = painter.getBoxesForSelection(
        TextSelection(baseOffset: offset, extentOffset: offset + 1),
      );
      lefts.add(boxes.isEmpty ? double.nan : boxes.first.left);
    }
    inRun = isDigit;
    offset += ch.length;
  }
  return lefts.where((v) => !v.isNaN).toList();
}

void main() {
  final s = const S('ar');
  for (final key in ['step_counter', 'picked', 'week_summary']) {
    test('$key keeps the first number on the right in Arabic', () {
      final text = s.f(key, [s.digits(5), s.digits(18)]);
      final lefts = _numberLefts(text);
      expect(lefts.length, 2, reason: 'both numbers laid out: $text');
      expect(
        lefts[0],
        greaterThan(lefts[1]),
        reason: 'first number must stay rightmost: $text',
      );
    });
  }
}
