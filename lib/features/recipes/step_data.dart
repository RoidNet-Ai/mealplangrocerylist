import 'dart:convert';

/// What a cook step actually names, read from the sentence the cook is
/// looking at. Deliberately conservative: a cooking app that shows a wrong
/// amount is worse than one that shows none, so anything ambiguous yields
/// nothing at all.
class StepIngredient {
  const StepIngredient({required this.name, required this.amount});

  final String name;
  final String amount;
}

/// A duration the step asks for, in the order it appears.
class StepDuration {
  const StepDuration({required this.seconds, required this.label});

  final int seconds;
  final String label;
}

const _diacritics =
    '\u064B\u064C\u064D\u064E\u064F\u0650\u0651\u0652\u0670\u0640';

bool _isWordChar(int c) =>
    (c >= 0x61 && c <= 0x7A) || // a-z
    (c >= 0x41 && c <= 0x5A) || // A-Z
    (c >= 0x30 && c <= 0x39) || // 0-9
    (c >= 0x0600 && c <= 0x06FF) || // Arabic block
    (c >= 0x0660 && c <= 0x0669); // Arabic-Indic digits

/// Lower-cased, diacritics removed, and — in Arabic — the definite article
/// taken off, so "الأرز" and "أرز" are the same word.
String _normalizeWord(String w) {
  var out = '';
  for (final rune in w.runes) {
    if (_diacritics.runes.contains(rune)) continue;
    out += String.fromCharCode(rune);
  }
  out = out.toLowerCase();
  if (out.startsWith('ال') && out.length > 4) out = out.substring(2);
  return out;
}

List<String> _tokens(String text) {
  final words = <String>[];
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    if (_isWordChar(rune)) {
      buffer.writeCharCode(rune);
    } else if (buffer.isNotEmpty) {
      words.add(_normalizeWord(buffer.toString()));
      buffer.clear();
    }
  }
  if (buffer.isNotEmpty) words.add(_normalizeWord(buffer.toString()));
  return words.where((w) => w.isNotEmpty).toList();
}

/// Token span of [needle] inside [haystack], or null when it is absent or
/// only present as part of a longer word.
({int start, int end})? _findSpan(List<String> haystack, List<String> needle) {
  if (needle.isEmpty || needle.length > haystack.length) return null;
  for (var i = 0; i + needle.length <= haystack.length; i++) {
    var all = true;
    for (var j = 0; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) {
        all = false;
        break;
      }
    }
    if (all) return (start: i, end: i + needle.length);
  }
  return null;
}

/// The ingredients this step touches, with their amounts already scaled.
///
/// [amountFor] renders one ingredient's amount. An ingredient is shown only
/// when its whole name appears in the step as whole words and no other
/// ingredient's name covers it: "زيت زيتون" wins over "زيت", and a step that
/// says "the vegetables" shows nothing.
List<StepIngredient> stepIngredients({
  required String step,
  required List<({String name, String amount})> ingredients,
}) {
  final haystack = _tokens(step);
  final found = <({int start, int end, String name, String amount})>[];
  for (final ing in ingredients) {
    final span = _findSpan(haystack, _tokens(ing.name));
    if (span == null) continue;
    found.add((
      start: span.start,
      end: span.end,
      name: ing.name,
      amount: ing.amount,
    ));
  }
  final kept = <StepIngredient>[];
  for (final a in found) {
    var drop = false;
    for (final b in found) {
      if (identical(a, b)) continue;
      // The same span from two ingredients is a name that means two things.
      if (a.start == b.start && a.end == b.end) drop = true;
      // A shorter name inside a longer one is the vague reading of it.
      if (a.start >= b.start &&
          a.end <= b.end &&
          (b.end - b.start) > (a.end - a.start)) {
        drop = true;
      }
    }
    if (!drop) kept.add(StepIngredient(name: a.name, amount: a.amount));
  }
  return kept;
}

final _latinDuration = RegExp(
  r'(\d+(?:\.\d+)?)\s*(hours?|hrs?|h|minutes?|mins?|seconds?|secs?)\b',
  caseSensitive: false,
);
final _arabicDuration = RegExp(
  r'([\u0660-\u0669\d]+(?:[.,][\u0660-\u0669\d]+)?)\s*(ساعات|ساعة|دقائق|دقيقة|ثوان|ثانية)',
);

int _toInt(String raw) {
  final western = raw.replaceAllMapped(
    RegExp('[\u0660-\u0669]'),
    (m) => '${m[0]!.codeUnitAt(0) - 0x0660}',
  );
  return int.tryParse(RegExp(r'^\d+').firstMatch(western)?.group(0) ?? '') ?? 0;
}

/// Every duration the step names, in order, without duplicates. A step that
/// asks for two waits gets two timers, and neither starts on its own.
List<StepDuration> stepDurations(String step, {required bool arabic}) {
  final out = <StepDuration>[];
  void add(int seconds) {
    if (seconds <= 0 || seconds > 24 * 3600) return;
    if (out.any((d) => d.seconds == seconds)) return;
    out.add(StepDuration(seconds: seconds, label: _label(seconds, arabic)));
  }

  for (final m in _latinDuration.allMatches(step)) {
    final value = double.tryParse(m.group(1)!) ?? 0;
    final unit = m.group(2)!.toLowerCase();
    final seconds = unit.startsWith('h')
        ? (value * 3600).round()
        : unit.startsWith('m')
        ? (value * 60).round()
        : value.round();
    add(seconds);
  }
  for (final m in _arabicDuration.allMatches(step)) {
    final value = _toInt(m.group(1)!);
    final unit = m.group(2)!;
    final seconds = unit.startsWith('سا')
        ? value * 3600
        : unit.startsWith('ثو')
        ? value
        : value * 60;
    add(seconds);
  }
  return out;
}

String _label(int seconds, bool arabic) {
  if (seconds % 3600 == 0) {
    final h = seconds ~/ 3600;
    return arabic ? '$h ساعة' : '$h h';
  }
  final m = (seconds / 60).round();
  return arabic ? '$m دقيقة' : '$m min';
}

/// The clock the timers read. Overridable so a test can move time without
/// waiting for it, which is the only way to watch a countdown tick.
DateTime Function() stepTimerClock = DateTime.now;

/// Timers are stored by wall clock, so a locked screen or a trip to another
/// step does not restart them.
String timerKey(String recipeId, int step, int durationIndex) =>
    'cook_timer:$recipeId:$step:$durationIndex';

String encodeTimerEnd(DateTime end) =>
    jsonEncode({'end': end.toIso8601String()});

DateTime? decodeTimerEnd(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return DateTime.tryParse(map['end'] as String? ?? '');
  } catch (_) {
    return null;
  }
}

String clock(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}
