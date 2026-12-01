import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Material 3 theme for the child-facing app: Andika (designed for early
/// readers, single-storey "a"), large touch targets and rounded cards.
class AppTheme {
  const AppTheme._();

  /// Corner radius for cards and large buttons.
  static const double radius = 24;

  /// Minimum touch target for child-facing buttons.
  static const double minTouch = 60;

  static const String fontFamily = 'Andika';

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: Brightness.light,
      primary: AppColors.blue,
      secondary: AppColors.teal,
      surface: AppColors.surface,
      error: AppColors.danger,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.scaffold,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
            fontSize: 30, fontWeight: FontWeight.w700, color: AppColors.blueDeep),
        titleLarge: TextStyle(
            fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        bodyLarge: TextStyle(fontSize: 19, color: AppColors.textPrimary),
        bodyMedium: TextStyle(fontSize: 17, color: AppColors.textPrimary),
        bodySmall: TextStyle(fontSize: 14, color: AppColors.textSecondary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: _inputBorder(AppColors.border, 3),
        enabledBorder: _inputBorder(AppColors.border, 3),
        focusedBorder: _inputBorder(AppColors.blue, 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.scaffold,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 13, color: AppColors.blueDeep),
        ),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
}
