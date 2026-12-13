import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Warm kitchen palette: pomegranate red, olive green and paper cream, so the
/// app reads as food rather than as a finance or exam tool.
class AppTheme {
  const AppTheme._();

  static const Color pomegranate = Color(0xFF9B2C2C);
  static const Color olive = Color(0xFF5C6B3F);
  static const Color cream = Color(0xFFFBF5EC);
  static const Color ink = Color(0xFF2B2118);
  static const Color sand = Color(0xFFEFE3D0);

  /// The status bar follows the surface it sits on. Left to itself Flutter
  /// guesses the bar brightness from the AppBar colour and can draw white
  /// icons on cream, so the icon brightness is pinned to the real background.
  static SystemUiOverlayStyle overlayFor(Color surface) {
    final dark = surface.computeLuminance() < 0.5;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: surface,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
    );
  }

  static ThemeData light({required bool arabic}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: pomegranate,
      primary: olive,
      secondary: pomegranate,
      surface: cream,
      brightness: Brightness.light,
    );
    return _base(scheme, cream, ink, arabic);
  }

  static ThemeData dark({required bool arabic}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: pomegranate,
      primary: const Color(0xFFBACB9C),
      secondary: const Color(0xFFF3A291),
      brightness: Brightness.dark,
    );
    return _base(
      scheme,
      const Color(0xFF1A1512),
      const Color(0xFFF3E9DC),
      arabic,
    );
  }

  static ThemeData _base(
    ColorScheme scheme,
    Color background,
    Color ink,
    bool arabic,
  ) {
    final family = arabic ? 'Almarai' : 'Noto Sans';
    final text = Typography.material2021().black.apply(
      fontFamily: family,
      fontFamilyFallback: const ['Almarai', 'Noto Sans'],
      bodyColor: ink,
      displayColor: ink,
    );
    return ThemeData(
      fontFamily: family,
      fontFamilyFallback: const ['Almarai', 'Noto Sans'],
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: text.bodyLarge?.copyWith(height: 1.45),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.45),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: ink,
        systemOverlayStyle: overlayFor(background),
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: family,
            fontFamilyFallback: const ['Almarai', 'Noto Sans'],
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
