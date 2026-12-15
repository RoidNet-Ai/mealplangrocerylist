import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The settings screen had two faults a person would meet in the first minute.
///
/// The language rows carried their labels as literals in the widget, one of
/// them chosen by the current language, which is the one place in this app
/// where user-visible text did not come through the table. And every link row
/// was fire and forget: a phone with no mail app answers false, and the row did
/// nothing at all with no way to tell whether it had been pressed.
void main() {
  Future<void> openSettings(WidgetTester tester, {String lang = 'ar'}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'lang': lang});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    // Settings opens from the app bar icon, not a tab.
    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();
  }

  testWidgets('the language rows are named from the string table', (
    tester,
  ) async {
    await openSettings(tester);
    for (final code in kLocales) {
      expect(
        find.text(S('ar').t('lang_$code')),
        findsOneWidget,
        reason: 'the $code row is not named from the table',
      );
    }
    // And the same rows in English, which is the case the old literal got
    // wrong: it showed the Arabic name of English while the app was in Arabic.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await openSettings(tester, lang: 'en');
    for (final code in kLocales) {
      expect(find.text(S('en').t('lang_$code')), findsOneWidget);
    }
  });

  testWidgets('a link that cannot open says so instead of doing nothing', (
    tester,
  ) async {
    // A phone with no WhatsApp/browser: the platform answers false.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async => false,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        null,
      ),
    );

    await openSettings(tester);
    await tester.tap(find.text(S('ar').t('contact')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining(S('ar').t('open_failed')),
      findsOneWidget,
      reason: 'the row swallowed the failure',
    );
    // No phone number may be shown as text, not even in the failure
    // message (owner rule: WhatsApp button only, number never displayed).
    expect(find.textContaining('+963'), findsNothing);
    expect(find.textContaining('+90'), findsNothing);
    expect(find.textContaining('wa.me'), findsNothing);
  });

  testWidgets('a link that opens shows no complaint', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async => true,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        null,
      ),
    );

    await openSettings(tester);
    await tester.tap(find.text(S('ar').t('contact')));
    await tester.pumpAndSettle();

    expect(find.textContaining(S('ar').t('open_failed')), findsNothing);
  });
}
