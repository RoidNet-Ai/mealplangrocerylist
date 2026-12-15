import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/core/strings.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An Arabic screen writes its figures in Arabic-Indic digits, everywhere.
///
/// The mistake this exists for: a string builder took an int and interpolated
/// it straight into an Arabic sentence, so "الخطوة 4 من 4" and "يكفي 3 أشخاص"
/// sat beside "4 دقائق" on the same screen. Nothing in a unit test sees that,
/// because each piece is right on its own; only the rendered screen shows the
/// two numeral systems side by side. So this walks the screens the app really
/// shows, in Arabic, and fails on any Latin digit it finds.
void main() {
  testWidgets('the Arabic screens write every figure in Latin digits', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    // The icon font sits in the local Flutter cache and is not in the repo, so
    // CI has no such file: loading it unconditionally made this test red on the
    // runner while it passed here. The app's own font is in assets and always
    // there. The sweep only reads text, so a missing icon font costs nothing.
    await tester.runAsync(() async {
      for (final (family, path) in [
        ('Almarai', 'assets/fonts/Almarai-Regular.ttf'),
        (
          'MaterialIcons',
          '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ),
      ]) {
        if (!File(path).existsSync()) continue;
        final bytes = ByteData.sublistView(File(path).readAsBytesSync());
        await (FontLoader(family)..addFont(Future.value(bytes))).load();
      }
    });

    final bad = <String, List<String>>{};
    final seen = <String, int>{};
    void sweep(String where) {
      final found = <String>[];
      var count = 0;
      for (final e in find.byType(RichText).evaluate()) {
        final ro = e.renderObject;
        if (ro is! RenderParagraph) continue;
        count++;
        final text = ro.text.toPlainText();
        if (RegExp('[\u0660-\u0669\u06F0-\u06F9]').hasMatch(text)) found.add(text);
      }
      seen[where] = count;
      if (found.isNotEmpty) bad[where] = found;
    }

    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    final s = S('ar');

    sweep('home');
    await tester.tap(find.text(s.t('plan_my_week')).first);
    await tester.pumpAndSettle();
    sweep('wizard step 1');
    final next = find.byType(FilledButton);
    for (var i = 0; i < 3; i++) {
      await tester.tap(next.last);
      await tester.pumpAndSettle();
      sweep('wizard step ${i + 2}');
    }
    await tester.tap(next.last);
    await tester.pumpAndSettle();
    sweep('plan');
    await tester.tap(find.text(s.t('grocery')));
    await tester.pumpAndSettle();
    sweep('grocery');

    // A sweep over an empty tree finds nothing, so the sweep has to prove it
    // looked at a screen with text on it.
    for (final e in seen.entries) {
      expect(e.value, greaterThan(4), reason: '${e.key} drew no text: $seen');
    }
    expect(
      bad,
      isEmpty,
      reason:
          'Arabic screens showing Arabic-Indic digits: $bad. Latin digits only; pass the number through '
          'S.digits (or arDigits) instead of interpolating the int.',
    );
  });
}
