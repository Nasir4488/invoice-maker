// lib/themes/app_theme.dart
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData createTheme(ColorTheme colors) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: colors.primary,
        onPrimary: colors.onPrimary,
        secondary: colors.secondary,
        surface: colors.surface,
        onSurface: colors.onSurface,
        background: colors.background,
        error: colors.error,
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.heading2(colors.onPrimary),
      ),


      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
          textStyle: AppTextStyles.buttonLarge(colors.onPrimary),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
          textStyle: AppTextStyles.buttonLarge(colors.primary),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          textStyle: AppTextStyles.buttonMedium(colors.primary),
        ),
      ),

      // Input Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colors.onSurface.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colors.onSurface.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colors.error),
        ),
        contentPadding: const EdgeInsets.all(16),
        labelStyle: AppTextStyles.bodyMedium(colors.onSurface.withOpacity(0.7)),
        hintStyle: AppTextStyles.bodyMedium(colors.onSurface.withOpacity(0.5)),
      ),

      // Text Theme
      textTheme: TextTheme(
        headlineLarge: AppTextStyles.heading1(colors.onSurface),
        headlineMedium: AppTextStyles.heading2(colors.onSurface),
        headlineSmall: AppTextStyles.heading3(colors.onSurface),
        titleLarge: AppTextStyles.heading4(colors.onSurface),
        bodyLarge: AppTextStyles.bodyLarge(colors.onSurface),
        bodyMedium: AppTextStyles.bodyMedium(colors.onSurface),
        bodySmall: AppTextStyles.bodySmall(colors.onSurface),
        labelLarge: AppTextStyles.buttonLarge(colors.onSurface),
        labelMedium: AppTextStyles.buttonMedium(colors.onSurface),
        labelSmall: AppTextStyles.caption(colors.onSurface),
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.background,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.onSurface.withOpacity(0.6),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: colors.onSurface.withOpacity(0.1),
        thickness: 1,
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        labelStyle: AppTextStyles.bodySmall(colors.onSurface),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // Predefined themes
  static ThemeData get modernBlue => createTheme(AppColors.modernBlue);
  static ThemeData get purple => createTheme(AppColors.purple);
  static ThemeData get green => createTheme(AppColors.green);
  static ThemeData get orange => createTheme(AppColors.orange);
  static ThemeData get dark => createTheme(AppColors.dark);
  static ThemeData get gray => createTheme(AppColors.gray);

  // Get theme by name
  static ThemeData getThemeByName(String themeName) {
    switch (themeName) {
      case 'purple':
        return purple;
      case 'green':
        return green;
      case 'orange':
        return orange;
      case 'dark':
        return dark;
      case 'gray':
        return gray;
      default:
        return modernBlue;
    }
  }

  // Get available theme names
  static List<String> get availableThemes => [
    'modern_blue',
    'purple',
    'green',
    'orange',
    'gray',
    'dark',
  ];
}