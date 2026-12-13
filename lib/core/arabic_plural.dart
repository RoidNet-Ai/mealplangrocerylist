/// Arabic counts agree with their noun, and the form changes with the number:
/// one takes the singular, two has its own dual form, three to ten takes the
/// plural, and eleven and up goes back to the singular. A string that glues a
/// number to one fixed noun is wrong at most values, even when every digit in
/// it is correct.
library;

const _numerals = '٠١٢٣٤٥٦٧٨٩';

/// Arabic-Indic digits, one character at a time, leaving anything that is not
/// a digit alone.
String arDigits(Object value) => '$value'.split('').map((c) {
  final d = int.tryParse(c);
  return d == null ? c : _numerals[d];
}).join();

/// The whole phrase, numeral included, for a count of [n].
///
/// [one] and [two] carry their own phrasing ("دقيقة واحدة", "دقيقتان")
/// because Arabic does not put a numeral in front of them; [few] and [many]
/// are the bare nouns that follow a numeral.
String arCount(
  int n, {
  required String one,
  required String two,
  required String few,
  required String many,
  String? other,
}) {
  if (n == 1) return one;
  if (n == 2) return two;
  if (n >= 3 && n <= 10) return '${arDigits(n)} $few';
  if (n >= 11 && n <= 99) return '${arDigits(n)} $many';
  return '${arDigits(n)} ${other ?? many}';
}
