import 'package:deal_dash/presentation/theme/window_size_class.dart';
import 'package:flutter/material.dart';

/// The standard Material 3 TextTheme includes the following properties, in order of decreasing size:
///
/// displayLarge, displayMedium, displaySmall
///
/// headlineLarge, headlineMedium, headlineSmall
///
/// titleLarge, titleMedium, titleSmall
///
/// labelLarge, labelMedium, labelSmall
///
/// bodyLarge, bodyMedium, bodySmall
TextTheme textThemeFor(WindowSize size) {
// choose between small/compact/medium/large typographies
  if (size is WindowSmall) {
    return TextTheme(
      displayLarge: TextStyle(fontSize: 48, letterSpacing: _adaptiveLetterSpacing(48)),
      displayMedium: TextStyle(fontSize: 40, letterSpacing: _adaptiveLetterSpacing(40)),
      displaySmall: TextStyle(fontSize: 32, letterSpacing: _adaptiveLetterSpacing(32)),

      headlineLarge: TextStyle(fontSize: 28, letterSpacing: _adaptiveLetterSpacing(28)),
      headlineMedium: TextStyle(fontSize: 24, letterSpacing: _adaptiveLetterSpacing(24)),
      headlineSmall: TextStyle(fontSize: 20, letterSpacing: _adaptiveLetterSpacing(20)),

      titleLarge: TextStyle(fontSize: 23, letterSpacing: _adaptiveLetterSpacing(23)),
      titleMedium: TextStyle(fontSize: 18, letterSpacing: _adaptiveLetterSpacing(18)),
      titleSmall: TextStyle(fontSize: 16, letterSpacing: _adaptiveLetterSpacing(16)),

      labelLarge: TextStyle(fontSize: 14, letterSpacing: _adaptiveLetterSpacing(14)),
      labelMedium: TextStyle(fontSize: 12, letterSpacing: _adaptiveLetterSpacing(12)),
      labelSmall: TextStyle(fontSize: 10, letterSpacing: _adaptiveLetterSpacing(10)),

      bodyLarge: TextStyle(fontSize: 14, letterSpacing: _adaptiveLetterSpacing(14)),
      bodyMedium: TextStyle(fontSize: 12, letterSpacing: _adaptiveLetterSpacing(12)),
      bodySmall: TextStyle(fontSize: 10, letterSpacing: _adaptiveLetterSpacing(10)),
    );
  } else if (size is WindowCompact) {
    return TextTheme(
      displayLarge: TextStyle(fontSize: 52, letterSpacing: _adaptiveLetterSpacing(52)),
      displayMedium: TextStyle(fontSize: 44, letterSpacing: _adaptiveLetterSpacing(44)),
      displaySmall: TextStyle(fontSize: 36, letterSpacing: _adaptiveLetterSpacing(36)),

      headlineLarge: TextStyle(fontSize: 32, letterSpacing: _adaptiveLetterSpacing(32)),
      headlineMedium: TextStyle(fontSize: 28, letterSpacing: _adaptiveLetterSpacing(28)),
      headlineSmall: TextStyle(fontSize: 24, letterSpacing: _adaptiveLetterSpacing(24)),

      titleLarge: TextStyle(fontSize: 26, letterSpacing: _adaptiveLetterSpacing(26)),
      titleMedium: TextStyle(fontSize: 20, letterSpacing: _adaptiveLetterSpacing(20)),
      titleSmall: TextStyle(fontSize: 18, letterSpacing: _adaptiveLetterSpacing(18)),

      labelLarge: TextStyle(fontSize: 16, letterSpacing: _adaptiveLetterSpacing(16)),
      labelMedium: TextStyle(fontSize: 14, letterSpacing: _adaptiveLetterSpacing(14)),
      labelSmall: TextStyle(fontSize: 12, letterSpacing: _adaptiveLetterSpacing(12)),

      bodyLarge: TextStyle(fontSize: 16, letterSpacing: _adaptiveLetterSpacing(16)),
      bodyMedium: TextStyle(fontSize: 14, letterSpacing: _adaptiveLetterSpacing(14)),
      bodySmall: TextStyle(fontSize: 12, letterSpacing: _adaptiveLetterSpacing(12)),
    );
  } else if (size is WindowMedium) {
    return TextTheme(
      displayLarge: TextStyle(fontSize: 56, letterSpacing: _adaptiveLetterSpacing(56)),
      displayMedium: TextStyle(fontSize: 48, letterSpacing: _adaptiveLetterSpacing(48)),
      displaySmall: TextStyle(fontSize: 40, letterSpacing: _adaptiveLetterSpacing(40)),

      headlineLarge: TextStyle(fontSize: 36, letterSpacing: _adaptiveLetterSpacing(36)),
      headlineMedium: TextStyle(fontSize: 32, letterSpacing: _adaptiveLetterSpacing(32)),
      headlineSmall: TextStyle(fontSize: 28, letterSpacing: _adaptiveLetterSpacing(28)),

      titleLarge: TextStyle(fontSize: 30, letterSpacing: _adaptiveLetterSpacing(30)),
      titleMedium: TextStyle(fontSize: 22, letterSpacing: _adaptiveLetterSpacing(22)),
      titleSmall: TextStyle(fontSize: 20, letterSpacing: _adaptiveLetterSpacing(20)),

      labelLarge: TextStyle(fontSize: 18, letterSpacing: _adaptiveLetterSpacing(18)),
      labelMedium: TextStyle(fontSize: 16, letterSpacing: _adaptiveLetterSpacing(16)),
      labelSmall: TextStyle(fontSize: 14, letterSpacing: _adaptiveLetterSpacing(14)),

      bodyLarge: TextStyle(fontSize: 18, letterSpacing: _adaptiveLetterSpacing(18)),
      bodyMedium: TextStyle(fontSize: 16, letterSpacing: _adaptiveLetterSpacing(16)),
      bodySmall: TextStyle(fontSize: 14, letterSpacing: _adaptiveLetterSpacing(14)),
    );
  } else {
    // WindowLarge
    return TextTheme(
      displayLarge: TextStyle(fontSize: 60, letterSpacing: _adaptiveLetterSpacing(60)),
      displayMedium: TextStyle(fontSize: 52, letterSpacing: _adaptiveLetterSpacing(52)),
      displaySmall: TextStyle(fontSize: 44, letterSpacing: _adaptiveLetterSpacing(44)),

      headlineLarge: TextStyle(fontSize: 40, letterSpacing: _adaptiveLetterSpacing(40)),
      headlineMedium: TextStyle(fontSize: 36, letterSpacing: _adaptiveLetterSpacing(36)),
      headlineSmall: TextStyle(fontSize: 32, letterSpacing: _adaptiveLetterSpacing(32)),

      titleLarge: TextStyle(fontSize: 39, letterSpacing: _adaptiveLetterSpacing(39)),
      titleMedium: TextStyle(fontSize: 25, letterSpacing: _adaptiveLetterSpacing(25)),
      titleSmall: TextStyle(fontSize: 22, letterSpacing: _adaptiveLetterSpacing(22)),

      labelLarge: TextStyle(fontSize: 20, letterSpacing: _adaptiveLetterSpacing(20)),
      labelMedium: TextStyle(fontSize: 18, letterSpacing: _adaptiveLetterSpacing(18)),
      labelSmall: TextStyle(fontSize: 16, letterSpacing: _adaptiveLetterSpacing(16)),

      bodyLarge: TextStyle(fontSize: 26, letterSpacing: _adaptiveLetterSpacing(26)),
      bodyMedium: TextStyle(fontSize: 29, letterSpacing: _adaptiveLetterSpacing(29)),
      bodySmall: TextStyle(fontSize: 16, letterSpacing: _adaptiveLetterSpacing(16)),
    );
  }
}

double _adaptiveLetterSpacing(double fontSize) {
  if (fontSize <= 16) return 0.1 * fontSize;
  if (fontSize <= 24) return 0.25 * fontSize;
  if (fontSize <= 32) return 0.32 * fontSize;
  return 0.5 * fontSize;
}
