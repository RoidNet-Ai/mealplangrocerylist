import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplangrocerylist/core/theme.dart';

/// The status bar icons must contrast with the surface under the AppBar.
/// Flutter estimates that from the bar colour, so an AppBar that inherits a
/// light surface can end up with white icons on cream. These tests pin the
/// overlay to the real background in both themes.
void main() {
  for (final entry in {
    'light': AppTheme.light(arabic: true),
    'dark': AppTheme.dark(arabic: true),
  }.entries) {
    testWidgets('${entry.key} status bar icons contrast with the app bar', (
      tester,
    ) async {
      final theme = entry.value;
      final surface = theme.appBarTheme.backgroundColor!;
      final light = surface.computeLuminance() >= 0.5;

      final themed = theme.appBarTheme.systemOverlayStyle;
      expect(themed, isNotNull, reason: 'no overlay style on the AppBar theme');
      expect(
        themed!.statusBarIconBrightness,
        light ? Brightness.dark : Brightness.light,
        reason: 'theme overlay does not follow ${entry.key} surface',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            appBar: AppBar(title: const Text('x')),
            body: const SizedBox(),
          ),
        ),
      );

      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
      );
      expect(
        region.value.statusBarIconBrightness,
        light ? Brightness.dark : Brightness.light,
        reason: 'the rendered bar draws the wrong icon colour',
      );
      expect(region.value.statusBarColor, Colors.transparent);
      expect(
        region.value.systemNavigationBarIconBrightness,
        light ? Brightness.dark : Brightness.light,
      );
    });
  }
}
