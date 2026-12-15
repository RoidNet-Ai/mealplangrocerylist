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

/// A number written in Arabic-Indic digits has to reach the screen in order,
/// not merely in the right alphabet.
///
/// The mistake this exists for: the Arabic store frame was read as ٣٠١ وصفات
/// under a chip on a library of ١٠٣ recipes. The frame was right and the read
/// was wrong: a figure run inside an Arabic line is laid out left to right
/// while the words around it run right to left, so ١٠٣ sits at the right end of
/// the line and reads ١ then ٠ then ٣ from the left. No string test can see
/// that, because the sentence was always correct; only the laid-out line shows
/// which way the figures go. So this measures the laid-out line: the drawn
/// order of the digits, read off their boxes, has to match the order they are
/// written in, and the count on the recipes screen has to be the number of
/// recipes the app actually holds.
void main() {
  final isDigit = RegExp(r'[\u0660-\u0669]');
  // A mark between two digits is still one number: it is exactly how a figure
  // run gets pulled apart and drawn backwards, so the run has to be measured
  // across it rather than split at it.
  final isMark = RegExp('[\u200E\u200F\u061C]');

  /// The figure runs in [text] whose drawn order is the reverse of the written
  /// order, as "written -> drawn" pairs. Empty means every run reads forwards.
  List<String> backwardsRuns(RenderParagraph rp) {
    final text = rp.text.toPlainText();
    final bad = <String>[];
    var i = 0;
    while (i < text.length) {
      if (!isDigit.hasMatch(text[i])) {
        i++;
        continue;
      }
      final digits = <int>[];
      final written = StringBuffer();
      while (i < text.length &&
          (isDigit.hasMatch(text[i]) || isMark.hasMatch(text[i]))) {
        if (isDigit.hasMatch(text[i])) {
          digits.add(i);
          written.write(text[i]);
        }
        i++;
      }
      if (digits.length < 2) continue;
      final placed =
          [
              for (final d in digits)
                (
                  rp.getBoxesForSelection(
                    TextSelection(baseOffset: d, extentOffset: d + 1),
                  ),
                  d,
                ),
            ].where((p) => p.$1.isNotEmpty).toList()
            ..sort((a, b) => a.$1.first.left.compareTo(b.$1.first.left));
      if (placed.length != digits.length) continue;
      final drawn = placed.map((p) => text[p.$2]).join();
      if (drawn != written.toString()) bad.add('$written -> $drawn');
    }
    return bad;
  }

  Future<void> loadFonts() async {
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
  }

  Future<(Storage, ContentRepository)> boot(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    await tester.runAsync(loadFonts);
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    return (storage, repo);
  }

  testWidgets('the library count reaches the screen in order', (tester) async {
    final (_, repo) = await boot(tester);
    final s = S('ar');
    await tester.tap(find.text(s.t('recipes')));
    await tester.pumpAndSettle();

    final n = repo.recipes.length;
    final rp = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byKey(const ValueKey('recipe-count')),
        matching: find.byType(RichText),
      ),
    );
    final drawn = rp.text.toPlainText();
    // The screen against the library, so a count that drifts from the data file
    // fails here and not only in a phone walk.
    expect(
      drawn,
      s.recipeCount(n),
      reason: 'the screen counts something other than the library holds',
    );
    // The digits, in the order the number is written.
    expect(
      drawn.contains(s.digits(n)),
      isTrue,
      reason: '"$drawn" does not hold the digits of $n in order',
    );
    // And in the order they are drawn.
    expect(
      backwardsRuns(rp),
      isEmpty,
      reason: 'the count is drawn backwards: ${backwardsRuns(rp)}',
    );
  });

  testWidgets('no Arabic screen draws a figure run backwards', (tester) async {
    await boot(tester);
    final s = S('ar');

    final bad = <String, List<String>>{};
    final measured = <String, int>{};
    void sweep(String where) {
      final found = <String>[];
      var runs = 0;
      for (final e in find.byType(RichText).evaluate()) {
        final ro = e.renderObject;
        if (ro is! RenderParagraph) continue;
        final text = ro.text.toPlainText();
        runs += RegExp('[\u0660-\u0669][\u0660-\u0669\u200E\u200F\u061C]+')
            .allMatches(text)
            .where((m) => isDigit.allMatches(m[0]!).length > 1)
            .length;
        found.addAll(backwardsRuns(ro));
      }
      measured[where] = runs;
      if (found.isNotEmpty) bad[where] = found;
    }

    sweep('home');
    await tester.tap(find.text(s.t('recipes')));
    await tester.pumpAndSettle();
    sweep('recipes');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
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

    // A sweep that measured no run has looked at nothing.
    expect(
      measured.values.fold<int>(0, (a, b) => a + b),
      greaterThan(0),
      reason: 'no figure run was measured: $measured',
    );
    expect(
      bad,
      isEmpty,
      reason: 'Arabic screens drawing a number backwards: $bad',
    );
  });
}
