import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/app.dart';
import 'package:mealplangrocerylist/data/repository.dart';
import 'package:mealplangrocerylist/data/storage.dart';
import 'package:mealplangrocerylist/features/recipes/step_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// People lock the phone while they cook. The countdown already counted from a
/// stored end time, so it did not lose time; what it did not do was tell anyone
/// it had finished, and it did not catch up the moment the app came back.
///
/// Two guards: a timer that reaches zero with the app open plays one alert and
/// buzzes once, and coming back from a locked screen shows the truth without
/// waiting for the next tick.
/// The framework rejects a jump straight from paused to resumed, so a lock and
/// an unlock go the way a phone does it.
void _lock(WidgetTester tester) {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

void _unlock(WidgetTester tester) {
  for (final state in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

void main() {
  Future<void> openCook(WidgetTester tester) async {
    await tester.tap(find.text('الوصفات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مقلوبة دجاج').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الطهي'));
    await tester.pumpAndSettle();
  }

  Future<(List<String>, DateTime Function(), DateTime)> setUp(
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var now = DateTime(2026, 12, 13, 4, 30);
    stepTimerClock = () => now;
    addTearDown(() => stepTimerClock = DateTime.now);

    // The alert is counted through the app's own hook. The platform channel is
    // no good for this: the framework plays system sounds of its own, and a
    // count of SystemSound.play is four before anyone touches a timer.
    final calls = <String>[];
    timerAlertHook = () => calls.add('alert');
    addTearDown(() => timerAlertHook = null);

    SharedPreferences.setMockInitialValues({'lang': 'ar'});
    final storage = (await tester.runAsync(Storage.load))!;
    final repo = (await tester.runAsync(ContentRepository.load))!;
    await tester.pumpWidget(MealPlanApp(storage: storage, repo: repo));
    await tester.pumpAndSettle();
    await openCook(tester);
    return (calls, () => now, now);
  }

  testWidgets('a finished timer sounds once, not every second', (tester) async {
    final (calls, _, _) = await setUp(tester);

    await tester.tap(find.text('٢٠ دقيقة'));
    await tester.pumpAndSettle();
    expect(calls, isEmpty, reason: 'starting a timer must not alert');

    // The clock runs past the end while the ticker is still ticking.
    stepTimerClock = () =>
        DateTime(2026, 12, 13, 4, 30).add(const Duration(minutes: 21));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('انتهى الوقت'), findsOneWidget);
    expect(
      calls,
      hasLength(1),
      reason: 'the alert has to fire exactly once, not once per second',
    );
  });

  testWidgets('coming back from a locked screen shows the truth at once', (
    tester,
  ) async {
    await setUp(tester);

    await tester.tap(find.text('٢٠ دقيقة'));
    await tester.pumpAndSettle();
    expect(find.text('٢٠:٠٠'), findsOneWidget);

    // The screen goes off. No ticks happen, and the clock runs past the end.
    _lock(tester);
    stepTimerClock = () =>
        DateTime(2026, 12, 13, 4, 30).add(const Duration(minutes: 25));

    // Back to the app, and not a second of ticking allowed before the check:
    // the chip has to be right because it read the clock, not because a tick
    // happened to arrive.
    _unlock(tester);
    await tester.pump();

    expect(
      find.text('انتهى الوقت'),
      findsOneWidget,
      reason: 'the countdown still showed a time after the end had passed',
    );
  });

  testWidgets('a timer still running across a lock keeps counting down', (
    tester,
  ) async {
    await setUp(tester);

    await tester.tap(find.text('٢٠ دقيقة'));
    await tester.pumpAndSettle();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    stepTimerClock = () =>
        DateTime(2026, 12, 13, 4, 30).add(const Duration(minutes: 5));
    _unlock(tester);
    await tester.pump();

    expect(find.text('١٥:٠٠'), findsOneWidget);
  });
}
