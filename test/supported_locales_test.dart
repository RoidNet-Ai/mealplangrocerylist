// The app carries a string table for every language in kLocales. Until now it
// declared none of them: no supportedLocales, no delegates. It rendered Arabic
// through a Directionality wrapper, so every one of our own strings was right
// and every framework string was English: the date picker's buttons, the back
// button tooltip, the semantics labels. Direction was solved; localisation was
// never declared.
//
// Two guards, both reading something real rather than a typed list. The first
// compares the app's supportedLocales against kLocales and against the tables
// behind them, so a language cannot be declared without strings or shipped
// without being declared. The second asserts the language the framework
// actually resolved to, not the one the app says it supports.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _open(WidgetTester t, String language) async {
  SharedPreferences.setMockInitialValues({'lang': language});
  final storage = Storage(await SharedPreferences.getInstance());
  final repo = (await t.runAsync(ContentRepository.load))!;
  await t.pumpWidget(MealPlanApp(storage: storage, repo: repo));
  await t.pumpAndSettle();
}

void main() {
  test(
    'every language in kLocales has a table, and no table is undeclared',
    () {
      expect(S.tables.keys.toSet(), kLocales.toSet());
      for (final code in kLocales) {
        expect(S.tables[code], isNotNull, reason: 'no table for $code');
        expect(S.tables[code]!.keys, contains('app_name'));
      }
    },
  );

  testWidgets('the app declares exactly the languages it ships tables for', (
    t,
  ) async {
    await _open(t, 'ar');
    final app = t.widget<MaterialApp>(find.byType(MaterialApp));
    final declared = app.supportedLocales.map((l) => l.languageCode).toList();
    expect(
      declared,
      kLocales,
      reason: 'supportedLocales must be exactly the tables in kLocales',
    );
    expect(
      app.locale?.languageCode,
      'ar',
      reason: 'the store says Arabic, so the app must be in Arabic',
    );
  });

  testWidgets('the framework speaks the app language too', (t) async {
    await _open(t, 'ar');
    final context = t.element(find.byType(Navigator).first);
    expect(Localizations.localeOf(context).languageCode, 'ar');
    // The framework's word, not ours: our Arabic table has its own cancel
    // label, so an English word here means the delegate never loaded.
    expect(
      MaterialLocalizations.of(context).cancelButtonLabel,
      isNot('Cancel'),
    );
    expect(WidgetsLocalizations.of(context).textDirection, TextDirection.rtl);
  });

  testWidgets('English stays English', (t) async {
    await _open(t, 'en');
    final context = t.element(find.byType(Navigator).first);
    expect(Localizations.localeOf(context).languageCode, 'en');
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'Cancel');
  });
}
