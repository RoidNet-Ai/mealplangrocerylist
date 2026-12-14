import 'dart:convert';

import '../../core/arabic_plural.dart';

import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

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
final _arabicDigitDuration = RegExp(
  r'([\u0660-\u0669\d]+(?:[.,][\u0660-\u0669\d]+)?)\s*(ساعات|ساعة|دقائق|دقيقة|ثوان|ثانية)',
);

/// Arabic writes durations in words far more often than in digits, and this
/// is a fixed table rather than an inference: every entry is a phrase a cook
/// can point at. Anything not on the list produces no timer at all.
const _arabicWordDurations = <String, int>{
  'نصف دقيقة': 30,
  'دقيقة': 60,
  'دقيقتين': 120,
  'دقيقتان': 120,
  'ثلاث دقائق': 180,
  'ثلاثة دقائق': 180,
  'أربع دقائق': 240,
  'اربع دقائق': 240,
  'خمس دقائق': 300,
  'ست دقائق': 360,
  'سبع دقائق': 420,
  'ثماني دقائق': 480,
  'ثمان دقائق': 480,
  'تسع دقائق': 540,
  'عشر دقائق': 600,
  'ربع ساعة': 900,
  'نصف ساعة': 1800,
  'ساعة': 3600,
  'ساعتين': 7200,
  'ثلاث ساعات': 10800,
  'أربع ساعات': 14400,
};

int _toInt(String raw) {
  final western = raw.replaceAllMapped(
    RegExp('[\u0660-\u0669]'),
    (m) => '${m[0]!.codeUnitAt(0) - 0x0660}',
  );
  return int.tryParse(RegExp(r'^\d+').firstMatch(western)?.group(0) ?? '') ?? 0;
}

/// Every duration the step names, in the order it appears. A step that asks
/// for two waits gets two timers, and neither starts on its own.
List<StepDuration> stepDurations(String step, {required bool arabic}) {
  final found = <({int at, int len, int seconds})>[];

  void add(int at, int len, int seconds) {
    if (seconds <= 0 || seconds > 24 * 3600) return;
    found.add((at: at, len: len, seconds: seconds));
  }

  for (final m in _latinDuration.allMatches(step)) {
    final value = double.tryParse(m.group(1)!) ?? 0;
    final unit = m.group(2)!.toLowerCase();
    final seconds = unit.startsWith('h')
        ? (value * 3600).round()
        : unit.startsWith('m')
        ? (value * 60).round()
        : value.round();
    add(m.start, m.end - m.start, seconds);
  }
  for (final m in _arabicDigitDuration.allMatches(step)) {
    final value = _toInt(m.group(1)!);
    final unit = m.group(2)!;
    final seconds = unit.startsWith('سا')
        ? value * 3600
        : unit.startsWith('ثو')
        ? value
        : value * 60;
    add(m.start, m.end - m.start, seconds);
  }
  // Words, from a fixed table. Longest phrase first, so a phrase that sits
  // inside a longer one is recognised as the longer one.
  final phrases = _arabicWordDurations.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final phrase in phrases) {
    var from = 0;
    while (true) {
      final at = step.indexOf(phrase, from);
      if (at < 0) break;
      add(at, phrase.length, _arabicWordDurations[phrase]!);
      from = at + phrase.length;
    }
  }

  found.sort((a, b) => a.at.compareTo(b.at));
  final out = <StepDuration>[];
  for (final f in found) {
    // A phrase covered by a longer phrase is the same wait, not a second one:
    // "ساعة" inside "نصف ساعة" must not add an hour.
    final covered = found.any(
      (g) =>
          !identical(g, f) &&
          g.len > f.len &&
          g.at <= f.at &&
          g.at + g.len >= f.at + f.len,
    );
    if (covered) continue;
    if (out.any((d) => d.seconds == f.seconds)) continue;
    out.add(StepDuration(seconds: f.seconds, label: _label(f.seconds, arabic)));
  }
  return out;
}

String _label(int seconds, bool arabic) {
  // The digits are converted here, not by the caller: a duration label that
  // leaves this function with Latin numerals is a bug waiting for the first
  // screen that forgets to wrap it. The noun agrees with the number, so two
  // minutes is دقيقتان and four is ٤ دقائق, not ٤ دقيقة.
  if (seconds % 3600 == 0) {
    final h = seconds ~/ 3600;
    if (!arabic) return '$h h';
    return arCount(
      h,
      one: 'ساعة واحدة',
      two: 'ساعتان',
      few: 'ساعات',
      many: 'ساعة',
    );
  }
  final m = (seconds / 60).round();
  if (!arabic) return '$m min';
  return arCount(
    m,
    one: 'دقيقة واحدة',
    two: 'دقيقتان',
    few: 'دقائق',
    many: 'دقيقة',
  );
}

/// The clock the timers read. Overridable so a test can move time without
/// waiting for it, which is the only way to watch a countdown tick.
DateTime Function() stepTimerClock = DateTime.now;

/// What the app does when a countdown reaches zero with it open: a system alert
/// and one buzz. A test overrides this to count alerts without mocking the
/// whole platform channel, where the framework makes sounds of its own.
void Function()? timerAlertHook;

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

/// Cuts a line at a word boundary, never inside one. Flutter's own ellipsis
/// lands wherever the glyph count runs out, which turns "زيتون" into "زيتو…"
/// and makes a careful screen look unfinished.
String clipAtWord(
  String text,
  TextStyle style, {
  required double maxWidth,
  required int maxLines,
}) {
  bool fits(String candidate) {
    final painter = TextPainter(
      text: TextSpan(text: candidate, style: style),
      textDirection: ui.TextDirection.rtl,
      maxLines: maxLines,
    )..layout(maxWidth: maxWidth);
    final ok = !painter.didExceedMaxLines;
    painter.dispose();
    return ok;
  }

  if (fits(text)) return text;
  final words = text.split(' ');
  var low = 0;
  var high = words.length;
  while (low < high) {
    final mid = (low + high + 1) ~/ 2;
    if (fits('${words.take(mid).join(' ')}…')) {
      low = mid;
    } else {
      high = mid - 1;
    }
  }
  if (low == 0) return '${words.first}…';
  return '${words.take(low).join(' ')}…';
}
