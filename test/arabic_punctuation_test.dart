import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Two punctuation faults that only show up in Arabic: a sentence that ends
/// on an Arabic comma instead of a full stop, and the Arabic decimal
/// separator (٫) used as punctuation between clauses instead of between
/// digits. Both read as unfinished to an Arabic reader.
final _arabic = RegExp('[\u0600-\u06FF]');
final _digits = RegExp('[\u0660-\u0669\\d]');

List<String> faultsIn(String text) {
  final out = <String>[];
  // A literal that ends on "، " is a joiner between two parts, which is
  // correct Arabic; only a comma with nothing after it ends a sentence.
  if (text.endsWith('\u060c')) out.add('sentence ends on a comma: $text');
  if (text.endsWith(',')) out.add('sentence ends on a latin comma: $text');
  for (var i = 0; i < text.length; i++) {
    if (text[i] != '\u066b') continue;
    final before = i > 0 ? text[i - 1] : '';
    final after = i + 1 < text.length ? text[i + 1] : '';
    if (!_digits.hasMatch(before) || !_digits.hasMatch(after)) {
      out.add('decimal separator used as punctuation: $text');
      break;
    }
  }
  if (_arabic.hasMatch(text) && text.contains(',')) {
    out.add('latin comma inside Arabic: $text');
  }
  return out;
}

void main() {
  test('no data string carries either fault', () {
    final faults = <String>[];
    for (final file in Directory(
      'assets/data',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      void walk(Object? node) {
        if (node is Map) {
          for (final value in node.values) {
            walk(value);
          }
        } else if (node is List) {
          for (final value in node) {
            walk(value);
          }
        } else if (node is String && _arabic.hasMatch(node)) {
          faults.addAll(faultsIn(node).map((f) => '${file.path}: $f'));
        }
      }

      walk(jsonDecode(file.readAsStringSync()));
    }
    expect(faults, isEmpty, reason: faults.join('\n'));
  });

  test('no UI string carries either fault', () {
    final faults = <String>[];
    for (final code in ['ar', 'en']) {
      S.all(code).forEach((key, value) {
        faults.addAll(faultsIn(value).map((f) => '$code/$key $f'));
      });
    }
    expect(faults, isEmpty, reason: faults.join('\n'));
  });

  testWidgets('no screen shows either fault', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;

    final faults = <String>[];
    void audit(String where) {
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        final data = t.data;
        if (data == null || !_arabic.hasMatch(data)) continue;
        faults.addAll(faultsIn(data).map((f) => '$where: $f'));
      }
    }

    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    audit('home');
    await tester.tap(find.text('خطّط وجبات الأسبوع'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      audit('wizard $i');
      final next = find.text('التالي');
      if (next.evaluate().isEmpty) break;
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    final cook = find.text('جهّز خطة الأسبوع');
    if (cook.evaluate().isNotEmpty) {
      await tester.tap(cook);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      audit('plan');
      final list = find.text('قائمة التسوق');
      if (list.evaluate().isNotEmpty) {
        await tester.tap(list);
        await tester.pumpAndSettle();
        audit('grocery');
      }
    }
    expect(faults, isEmpty, reason: faults.join('\n'));
  });
}
