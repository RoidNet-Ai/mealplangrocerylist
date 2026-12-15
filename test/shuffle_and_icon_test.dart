import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/planner.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Muhammad's 1.0.0+3 test: the Shuffle button looked dead and the app
/// installed with no icon. Shuffle built a new plan whose createdAt did not
/// match the opening plan, and the stateless page ignored it; the Android
/// launcher icon was still Flutter's default transparent mark.
void main() {
  testWidgets('shuffle really changes the dinners on screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'lang': 'ar',
      'paywall_after_onboarding': true,
    });
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    final plan = Planner(repo).buildPlan(
      people: 4,
      dinners: 4,
      packId: 'levantine',
      diet: 'any',
      allowLeftovers: false,
      seed: 5,
    );
    await storage.setLastPlan(plan.toJson());
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('افتح آخر خطة'));
    await tester.pumpAndSettle();
    expect(find.text('أسبوعك'), findsOneWidget);
    // Latin digits in the Arabic summary, per Muhammad's rule.
    expect(find.textContaining('4 وجبات'), findsWidgets);

    List<String> shownDinners() => [
      for (final w in tester.widgetList<Text>(find.byType(Text)))
        if (w.data != null) w.data!,
    ];
    final before = shownDinners();
    await tester.tap(find.text('بدّل'));
    await tester.pumpAndSettle();
    final after = shownDinners();
    expect(
      after,
      isNot(equals(before)),
      reason: 'Shuffle must change the dinners shown, not rebuild the same '
          'week behind a page that ignores it',
    );
    expect(find.text('اخترنا وجبات جديدة لأسبوعك.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the launcher icon is ours, adaptive, and not Flutter default', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
    expect(manifest, contains('android:roundIcon="@mipmap/ic_launcher_round"'));
    for (final name in ['ic_launcher', 'ic_launcher_round']) {
      final xml = File(
        'android/app/src/main/res/mipmap-anydpi-v26/$name.xml',
      ).readAsStringSync();
      expect(xml, contains('adaptive-icon'));
      expect(xml, contains('@mipmap/ic_launcher_foreground'));
    }
    for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
      for (final name in [
        'ic_launcher.png',
        'ic_launcher_round.png',
        'ic_launcher_foreground.png',
      ]) {
        final file = File(
          'android/app/src/main/res/mipmap-$density/$name',
        );
        expect(file.existsSync(), isTrue, reason: file.path);
        // The Flutter default xxxhdpi mark was 1443 bytes on transparency;
        // a real full-bleed icon is larger at every density that matters.
        if (density == 'xxxhdpi' && name == 'ic_launcher.png') {
          expect(file.lengthSync(), greaterThan(3000));
        }
      }
    }
    final ios = File(
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/'
      'Icon-App-1024x1024@1x.png',
    );
    expect(ios.existsSync(), isTrue);
    expect(ios.lengthSync(), greaterThan(5000));
  });
}
